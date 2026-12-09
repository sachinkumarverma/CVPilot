-- Migration: Add ping_health_check RPC for write-based keep-alive heartbeats
-- Description: Updates updated_at on the fixed health-check row (id=1) so keep-alive pings
--              generate real PostgreSQL write/WAL activity without granting broad UPDATE access.

CREATE OR REPLACE FUNCTION public.ping_health_check()
RETURNS TABLE (id integer, status text, updated_at timestamptz)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
#variable_conflict use_column
BEGIN
    INSERT INTO public._health_check (id, status, updated_at)
    VALUES (1, 'ok', now())
    ON CONFLICT (id) DO UPDATE
        SET status = 'ok',
            updated_at = now();

    RETURN QUERY
    SELECT h.id, h.status, h.updated_at
    FROM public._health_check AS h
    WHERE h.id = 1;
END;
$$;

REVOKE ALL ON FUNCTION public.ping_health_check() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ping_health_check() TO anon, authenticated;
