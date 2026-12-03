// BISHE Car Wash — AI Executive server function (Supabase Edge Function).
//
// The app sends its Gemini request here instead of calling Google directly, so the
// Gemini key lives ONLY in this function's secrets and never reaches a browser.
//
// Secrets (Supabase > Edge Functions > Secrets):
//   GEMINI_API_KEY   your Google AI Studio key (required)
//   SUPABASE_URL, SUPABASE_ANON_KEY are provided by Supabase automatically.
//
// Only signed-in, active staff may call it (checked against staff_profiles).

const MODELS = [
  "gemini-flash-lite-latest",
  "gemini-3.1-flash-lite",
  "gemini-3.5-flash-lite",
  "gemini-flash-latest",
  "gemini-3.8-flash",
];

const ALLOWED_ORIGINS = [
  "https://bishecarwash.vercel.app",
  "http://localhost",
  "http://127.0.0.1",
];

function corsHeaders(origin: string | null): Record<string, string> {
  const ok = origin !== null &&
    ALLOWED_ORIGINS.some((o) => origin === o || origin.startsWith(o + ":"));
  return {
    "Access-Control-Allow-Origin": ok ? origin! : ALLOWED_ORIGINS[0],
    "Access-Control-Allow-Headers": "authorization, apikey, content-type, prefer, x-client-info",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Vary": "Origin",
  };
}

function reply(body: unknown, status: number, origin: string | null): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders(origin), "Content-Type": "application/json" },
  });
}

/** True when the bearer token belongs to an active staff member. */
async function isActiveStaff(authHeader: string): Promise<boolean> {
  const url = Deno.env.get("SUPABASE_URL");
  const anon = Deno.env.get("SUPABASE_ANON_KEY");
  if (!url || !anon) return false;
  const userRes = await fetch(`${url}/auth/v1/user`, {
    headers: { apikey: anon, Authorization: authHeader },
  });
  if (!userRes.ok) return false;
  const user = await userRes.json();
  if (!user?.id) return false;
  // RLS lets staff read their own profile; the caller's own token is used.
  const profRes = await fetch(
    `${url}/rest/v1/staff_profiles?id=eq.${encodeURIComponent(user.id)}&select=is_active&limit=1`,
    { headers: { apikey: anon, Authorization: authHeader } },
  );
  if (!profRes.ok) return false;
  const rows = await profRes.json();
  return Array.isArray(rows) && rows.length === 1 && rows[0].is_active !== false;
}

Deno.serve(async (req) => {
  const origin = req.headers.get("Origin");
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders(origin) });
  if (req.method !== "POST") return reply({ error: "Method not allowed" }, 405, origin);

  const auth = req.headers.get("Authorization") ?? "";
  if (!auth.startsWith("Bearer ") || !(await isActiveStaff(auth))) {
    return reply({ error: "Staff sign-in required" }, 401, origin);
  }

  const key = Deno.env.get("GEMINI_API_KEY");
  if (!key) return reply({ error: "AI server has no GEMINI_API_KEY secret" }, 503, origin);

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return reply({ error: "Bad request" }, 400, origin);
  }
  // Pass on only the fields Gemini needs; keep the size sensible.
  const payload = JSON.stringify({
    contents: body.contents,
    tools: body.tools,
    generationConfig: body.generationConfig,
  });
  if (payload.length > 6_000_000) return reply({ error: "Request too large" }, 413, origin);

  let lastStatus = 0;
  for (const model of MODELS) {
    try {
      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json", "x-goog-api-key": key },
          body: payload,
          signal: AbortSignal.timeout(15_000),
        },
      );
      if (res.ok) return reply(await res.json(), 200, origin);
      lastStatus = res.status;
      // Model unavailable or retired: try the next one.
      if (res.status === 404 || res.status === 503) continue;
      return reply({ error: `HTTP ${res.status} from ${model}` }, 502, origin);
    } catch {
      continue;
    }
  }
  return reply({ error: `No Gemini model answered${lastStatus ? ` (last HTTP ${lastStatus})` : ""}` }, 502, origin);
});
