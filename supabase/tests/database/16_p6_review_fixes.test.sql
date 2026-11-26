begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(7);

-- Two defects found by the whole-branch review of the cumulative layer:
--   F2: saving an opening balance from the app is refused with 42501,
--       because PostgREST's generated upsert assigns the conflict column
--       (site_id) in its `do update set` list and `authenticated` was not
--       granted UPDATE on that column.
--   F3: the audit trigger skips every soft delete of a receipt, on the
--       assumption that private.delete_site_collection audited it. A soft
--       delete that does not come through that RPC is then never audited.

create schema t16;

create function t16.id(name text) returns uuid
language sql stable as $$ select current_setting('t16.' || name)::uuid $$;

grant usage on schema t16 to authenticated, service_role;
grant execute on all functions in schema t16 to authenticated, service_role;

select set_config('t16.admin', tests.create_user('t16-admin@example.test', 'admin')::text, true);

select set_config('t16.site1', gen_random_uuid()::text, true);
insert into public.sites (id, code, name, is_active)
values (t16.id('site1'), 'T16-SITE-1', 'T16 Site 1', true);

select set_config('t16.r_direct', gen_random_uuid()::text, true);
select set_config('t16.r_rpc', gen_random_uuid()::text, true);

insert into public.site_collections (id, site_id, bucket, amount, collected_on, created_by) values
  (t16.id('r_direct'), t16.id('site1'), 'finance_authority', 100.00, '2026-01-10', t16.id('admin')),
  (t16.id('r_rpc'),    t16.id('site1'), 'finance_authority', 200.00, '2026-01-11', t16.id('admin'));

-- ---------------------------------------------------------------------------
-- 1-3 (F2): the exact statement PostgREST sends for an opening-balance upsert.
-- ---------------------------------------------------------------------------

select tests.act_as(t16.id('admin'));

select lives_ok(
  format($$insert into public.site_opening_balances
      (site_id, cutoff_date, works_to_cutoff, settled_first, settled_second, source_note)
    values (%L, '2025-12-31', 500.00, 100.00, 50.00, 'first')
    on conflict (site_id) do update set
      site_id = excluded.site_id,
      cutoff_date = excluded.cutoff_date,
      works_to_cutoff = excluded.works_to_cutoff,
      settled_first = excluded.settled_first,
      settled_second = excluded.settled_second,
      source_note = excluded.source_note$$, t16.id('site1')),
  'an admin can save an opening balance the way PostgREST writes it'
);

select lives_ok(
  format($$insert into public.site_opening_balances
      (site_id, cutoff_date, works_to_cutoff, settled_first, settled_second, source_note)
    values (%L, '2025-12-31', 600.00, 200.00, 50.00, 'second')
    on conflict (site_id) do update set
      site_id = excluded.site_id,
      cutoff_date = excluded.cutoff_date,
      works_to_cutoff = excluded.works_to_cutoff,
      settled_first = excluded.settled_first,
      settled_second = excluded.settled_second,
      source_note = excluded.source_note$$, t16.id('site1')),
  'the same statement edits the opening balance that is already there'
);

select is(
  (select works_to_cutoff from public.site_opening_balances where site_id = t16.id('site1')),
  600.00::numeric(18,2),
  'the second save replaced the figures of the first'
);

-- ---------------------------------------------------------------------------
-- 4 (F3): a soft delete that bypasses the RPC is audited all the same.
-- ---------------------------------------------------------------------------

select tests.reset_role();
select tests.act_as_service();

update public.site_collections
   set deleted_at = now(), deleted_by = t16.id('admin')
 where id = t16.id('r_direct');

select tests.reset_role();

select is(
  (select count(*) from public.audit_logs
    where entity = 'site_collection' and entity_id = t16.id('r_direct')
      and action = 'update_site_collection'),
  1::bigint,
  'a soft delete that does not go through the RPC is still audited'
);

-- ---------------------------------------------------------------------------
-- 5-7 (F3): the RPC path keeps auditing exactly once, under its own action.
-- ---------------------------------------------------------------------------

select tests.act_as(t16.id('admin'));

select lives_ok(
  format($$select public.delete_site_collection(%L, 'wrong receipt')$$, t16.id('r_rpc')),
  'an admin can soft delete a receipt through the RPC'
);

select tests.reset_role();

select is(
  (select count(*) from public.audit_logs
    where entity = 'site_collection' and entity_id = t16.id('r_rpc')
      and action = 'delete_site_collection'),
  1::bigint,
  'the RPC writes exactly one delete audit row'
);

select is(
  (select count(*) from public.audit_logs
    where entity = 'site_collection' and entity_id = t16.id('r_rpc')
      and action = 'update_site_collection'),
  0::bigint,
  'the RPC path does not also audit the soft delete as an update'
);

select finish();
rollback;
