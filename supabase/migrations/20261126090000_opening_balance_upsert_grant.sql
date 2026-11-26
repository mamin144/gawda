-- PostgREST sends an upsert as
--   insert ... on conflict (site_id) do update set site_id = excluded.site_id, ...
-- It assigns the conflict column too, so saving an opening balance from the
-- app needs UPDATE on site_id, which the column grants left out: every save
-- was refused with 42501. Only an admin can reach the update path at all --
-- site_opening_balances_update_admin demands is_admin() in both `using` and
-- `with check` -- and site_id still has to point at a real site through its
-- foreign key, so widening the grant does not widen who may write what.
grant update (site_id) on table public.site_opening_balances to authenticated;
