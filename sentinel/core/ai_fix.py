"""
BISHE Super AI Sentinel — AI Fix Assistant
For a failed health check: finds the matching code in the Flutter project on this laptop,
asks Gemini for the likely cause, and returns a ready-to-paste prompt for a coding assistant
(Claude or Antigravity) that carries the project's own rules (AGENTS.md).
Works offline too (template prompt) when Gemini is unavailable.
Nothing is changed in the project or the database.
"""

import json
import os
import urllib.request

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SEARCH_DIRS = ["lib", "supabase"]
SEARCH_EXT = (".dart", ".sql")
MAX_SNIPPETS = 6
CONTEXT_LINES = 6
MAX_CONTEXT_CHARS = 9000

SAFETY_LINES = (
    "Do NOT git push or deploy. Do NOT insert, edit or delete live data. "
    "Work against the TEST Supabase project. Keep all existing features."
)

# The project's binding rules (AGENTS.md / bishe-rules), repeated so any assistant follows them.
PROJECT_RULES = (
    "Project rules (read AGENTS.md first): explain your plan and ask before changing existing working logic; "
    "minimal change; when the problem is one example of a pattern, fix it app-wide; every user-facing text goes "
    "through state.tr('key') with English, Afaan Oromoo and Amharic in app_strings.dart; anything changed for the "
    "Cashier desk must be mirrored on the Operational Manager desk; a new database change is a migration in "
    "supabase/migrations run on TEST first; tests are hermetic (no real Supabase)."
)


def find_code_snippets(keywords: list[str], root: str = PROJECT_ROOT) -> list[dict]:
    """Returns up to MAX_SNIPPETS code excerpts that mention the keywords (most mentions first)."""
    hits = []
    for folder in SEARCH_DIRS:
        base = os.path.join(root, folder)
        if not os.path.isdir(base):
            continue
        for dirpath, _, files in os.walk(base):
            if any(part.startswith(".") or part in ("build", "prototypes") for part in dirpath.split(os.sep)):
                continue
            for name in files:
                if not name.endswith(SEARCH_EXT):
                    continue
                path = os.path.join(dirpath, name)
                try:
                    with open(path, encoding="utf-8", errors="ignore") as f:
                        lines = f.read().splitlines()
                except OSError:
                    continue
                for i, line in enumerate(lines):
                    matched = [k for k in keywords if k and k in line]
                    if matched:
                        start, end = max(0, i - CONTEXT_LINES), min(len(lines), i + CONTEXT_LINES + 1)
                        hits.append({
                            "file": os.path.relpath(path, root).replace(os.sep, "/"),
                            "line": i + 1,
                            "score": len(matched),
                            "code": "\n".join(f"{n + 1:5}: {lines[n]}" for n in range(start, end)),
                        })
    hits.sort(key=lambda h: (-h["score"], h["file"], h["line"]))
    chosen, seen_files = [], {}
    for h in hits:  # max 2 excerpts per file so several files are represented
        if seen_files.get(h["file"], 0) >= 2:
            continue
        seen_files[h["file"]] = seen_files.get(h["file"], 0) + 1
        chosen.append(h)
        if len(chosen) >= MAX_SNIPPETS:
            break
    return chosen


def template_prompt(check: dict, snippets: list[dict]) -> str:
    files = sorted({s["file"] for s in snippets})
    examples = "\n".join(f"- {x}" for x in check.get("items", [])[:6]) or "- (see summary)"
    return (
        f"{SAFETY_LINES}\n{PROJECT_RULES}\n\n"
        f"Problem found by the Sentinel health check \"{check.get('title')}\":\n"
        f"{check.get('summary')}\n"
        f"Examples:\n{examples}\n\n"
        f"Why it matters: {check.get('why')}\n\n"
        f"Fix: {check.get('fix_hint')}\n\n"
        + (f"Start by looking at: {', '.join(files)}.\n" if files else "")
        + "Add a hermetic test (MockClient, no network) that reproduces the problem and passes after the fix. "
          "Run flutter test and list changed files."
    )


def _gemini(api_key: str, prompt: str) -> str | None:
    payload = json.dumps({
        "contents": [{"role": "user", "parts": [{"text": prompt}]}],
        "generationConfig": {"temperature": 0.2, "maxOutputTokens": 1800},
    }).encode("utf-8")
    for model in ["models/gemini-flash-latest", "models/gemini-flash-lite-latest", "models/gemini-pro-latest"]:
        url = f"https://generativelanguage.googleapis.com/v1beta/{model}:generateContent?key={api_key}"
        req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=30) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            parts = (data.get("candidates") or [{}])[0].get("content", {}).get("parts", [])
            if parts and parts[0].get("text"):
                return parts[0]["text"].strip()
        except Exception:
            continue
    return None


def diagnose(check: dict, gemini_api_key: str = "", root: str = PROJECT_ROOT) -> dict:
    snippets = find_code_snippets(check.get("code_keywords") or [], root)
    fallback = template_prompt(check, snippets)
    result = {
        "check_id": check.get("id"),
        "files": [f"{s['file']}:{s['line']}" for s in snippets],
        "source": "template",
        "analysis": "",
        "fix_prompt": fallback,
        "antigravity_prompt": fallback,  # older consoles read this name
    }
    if not gemini_api_key:
        result["analysis"] = "Gemini is not configured — showing a ready template prompt based on the check."
        return result

    context = ""
    for s in snippets:
        block = f"\n--- {s['file']} (around line {s['line']}) ---\n{s['code']}\n"
        if len(context) + len(block) > MAX_CONTEXT_CHARS:
            break
        context += block

    question = (
        "You are helping the developer of BISHE Car Wash (Flutter web + Supabase) fix a live data problem.\n"
        "A read-only health check failed. Using ONLY the facts and code below:\n"
        "1. Explain the most likely cause in 2-4 plain sentences (name file and line when the code shows it).\n"
        "2. List the fix steps (max 6 bullets).\n"
        "3. Write ONE prompt for a coding assistant (Claude or Antigravity) inside a ```text code block. It must start with: "
        f"\"{SAFETY_LINES}\" followed by \"{PROJECT_RULES}\", be specific about files and behaviour, "
        "and require a hermetic test.\n"
        "If the code shown is not enough to be sure, say what to check first. Do not invent files.\n\n"
        f"HEALTH CHECK:\n{json.dumps({k: check.get(k) for k in ('title', 'status', 'summary', 'items', 'why', 'fix_hint')}, ensure_ascii=False, indent=1)}\n\n"
        f"CODE EXCERPTS FROM THE PROJECT:{context or ' (none found)'}"
    )
    answer = _gemini(gemini_api_key, question)
    if not answer:
        result["analysis"] = "Gemini did not answer (offline or quota). Showing the template prompt instead."
        return result

    prompt = fallback
    if "```" in answer:
        try:
            block = answer.split("```", 2)[1]
            prompt = block.split("\n", 1)[1].strip() if block.lower().startswith("text") else block.strip()
        except IndexError:
            pass
    if PROJECT_RULES not in prompt:
        prompt = prompt.replace(SAFETY_LINES, f"{SAFETY_LINES}\n{PROJECT_RULES}", 1) if SAFETY_LINES in prompt \
            else f"{SAFETY_LINES}\n{PROJECT_RULES}\n\n{prompt}"
    result.update({"source": "gemini", "analysis": answer, "fix_prompt": prompt, "antigravity_prompt": prompt})
    return result
