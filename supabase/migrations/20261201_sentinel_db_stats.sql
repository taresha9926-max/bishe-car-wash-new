-- =====================================================================
-- Sentinel: database size statistics (READ-ONLY, sizes only — no data)
-- Run once in Supabase -> SQL Editor (live project). Safe to run again.
-- Lets the Sentinel's "Quota & Database" tab show database size per table
-- against the free-tier limit. Returns no customer or money data.
-- After the Security prompt (staff logins), change the GRANT to the
-- 'sentinel' role only.
-- =====================================================================
create or replace function public.sentinel_db_stats()
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'database_bytes', pg_database_size(current_database()),
    'tables', coalesce((
      select jsonb_agg(t order by (t->>'total_bytes')::bigint desc)
      from (
        select jsonb_build_object(
          'table', c.relname,
          'total_bytes', pg_total_relation_size(c.oid),
          'approx_rows', greatest(c.reltuples, 0)::bigint
        ) as t
        from pg_class c
        join pg_namespace n on n.oid = c.relnamespace
        where n.nspname = 'public' and c.relkind = 'r'
      ) x
    ), '[]'::jsonb)
  );
$$;

revoke all on function public.sentinel_db_stats() from public;
grant execute on function public.sentinel_db_stats() to anon, authenticated;
