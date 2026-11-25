-- P5: indexes for the admin audit log viewer.
--
-- The viewer lists audit_logs newest first with a stable tiebreak
-- (created_at desc, id desc) and pages with PostgREST range(), so the ordering
-- must be served by an index instead of a sort over the whole table. It also
-- embeds the actor (actor:profiles(full_name)), which joins on actor_id.
--
-- No data, policy or function changes: audit_logs stays append-only and
-- readable by admins only.

create index if not exists audit_logs_created_at_idx
  on public.audit_logs (created_at desc, id desc);

create index if not exists audit_logs_actor_id_idx
  on public.audit_logs (actor_id);
