begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(12);

-- ---------------------------------------------------------------------------
-- "Late" by due day (owner, Q26): the first half of a month is due on the
-- 18th of that month, the second half on the 3rd of the next. Lateness is
-- information for the owner, never a block. Dates are compared in
-- Africa/Cairo, so a certificate submitted at 23:30 UTC on the 18th - already
-- the 19th in Cairo - is late. Sites are listed by name (Q27).
-- ---------------------------------------------------------------------------
create schema t22;

create function t22.id(name text) returns uuid
language sql stable as $$ select current_setting('t22.' || name)::uuid $$;

grant usage on schema t22 to authenticated;
grant execute on all functions in schema t22 to authenticated;

select set_config('t22.admin', tests.create_user('t22-admin@example.test', 'admin')::text, true);
select set_config('t22.s1', tests.create_user('t22-s1@example.test', 'site_user')::text, true);

select set_config('t22.zulu', gen_random_uuid()::text, true);
select set_config('t22.alpha', gen_random_uuid()::text, true);
select set_config('t22.mike', gen_random_uuid()::text, true);
select set_config('t22.kilo', gen_random_uuid()::text, true);
select set_config('t22.echo', gen_random_uuid()::text, true);
select set_config('t22.foxtrot', gen_random_uuid()::text, true);

-- Codes and names deliberately sort differently, so name order is visible.
insert into public.sites (id, code, name, is_active) values
  (t22.id('zulu'),    'T22-1', 'Zulu Site',    true),
  (t22.id('alpha'),   'T22-2', 'Alpha Site',   true),
  (t22.id('mike'),    'T22-3', 'Mike Site',    true),
  (t22.id('kilo'),    'T22-4', 'Kilo Site',    true),
  (t22.id('echo'),    'T22-5', 'Echo Site',    true),
  (t22.id('foxtrot'), 'T22-6', 'Foxtrot Site', false);

insert into public.user_sites (user_id, site_id) values (t22.id('s1'), t22.id('zulu'));

-- March 2020, first half: due 2020-03-18.
--   zulu    nothing at all                          -> not_submitted
--   alpha   a draft only                            -> not_submitted, has_draft
--   mike    submitted 2020-03-19 10:00 Cairo        -> submitted_late
--   kilo    submitted 2020-03-18 20:00 Cairo        -> on time, absent
--   echo    submitted 2020-03-18 23:30 UTC (19th in Cairo) -> submitted_late
--   foxtrot archived, nothing                       -> absent
insert into public.certificates
  (site_id, certificate_date, amount, status, submitted_at, created_by) values
  (t22.id('alpha'), '2020-03-05', 10.00, 'draft',     null,                      t22.id('admin')),
  (t22.id('mike'),  '2020-03-05', 20.00, 'in_review', '2020-03-19 10:00+02',     t22.id('admin')),
  (t22.id('kilo'),  '2020-03-05', 30.00, 'approved',  '2020-03-18 20:00+02',     t22.id('admin')),
  (t22.id('echo'),  '2020-03-05', 40.00, 'in_review', '2020-03-18 23:30+00',     t22.id('admin'));

-- 1-4: the due day of a period.
select is(public.period_due_date(2026, 11, 1), '2026-11-18'::date,
  'the first half of November is due on 18 November');
select is(public.period_due_date(2026, 11, 2), '2026-12-03'::date,
  'the second half of November is due on 3 December');
select is(public.period_due_date(2026, 12, 2), '2027-01-03'::date,
  'the second half of December is due on 3 January of the next year');
select is(public.period_due_date(2026, 2, 2), '2026-03-03'::date,
  'the second half of February is due on 3 March');

-- 5-7, 9: the admin's view.
select tests.act_as(t22.id('admin'));

select results_eq(
  $$select site_code, lateness, has_draft from public.period_lateness(2020, 3, 1)
    where site_code like 'T22-%'$$,
  $$values ('T22-2'::text, 'not_submitted'::text, true),
           ('T22-5', 'submitted_late', false),
           ('T22-3', 'submitted_late', false),
           ('T22-1', 'not_submitted', false)$$,
  'late sites by name: nothing or a draft is not submitted, after the due day in Cairo is late'
);

select is(
  (select array_agg(distinct due_on) from public.period_lateness(2020, 3, 1)
   where site_code like 'T22-%'),
  array['2020-03-18'::date],
  'every late row carries the period''s due day'
);

select is_empty(
  $$select 1 from public.period_lateness(2099, 7, 1) where site_code like 'T22-%'$$,
  'a period whose due day has not come is never late'
);

select results_eq(
  $$select site_code from public.certificate_period_sums(2020, 3, 1)
    where site_code like 'T22-%'$$,
  $$values ('T22-2'::text), ('T22-5'), ('T22-4'), ('T22-3'), ('T22-1')$$,
  'the period sums list active sites by name'
);

-- 8: the site user's view comes through RLS alone.
select tests.act_as(t22.id('s1'));

select results_eq(
  $$select site_code from public.period_lateness(2020, 3, 1) where site_code like 'T22-%'$$,
  $$values ('T22-1'::text)$$,
  'a site user sees only their own site''s lateness'
);

select tests.reset_role();

-- 10-12: the functions run as the caller, and anon cannot call them.
select is(
  has_function_privilege('anon', 'public.period_lateness(integer, integer, integer)', 'execute'),
  false,
  'anon may not read lateness'
);

select is(
  has_function_privilege('anon', 'public.period_due_date(integer, integer, integer)', 'execute'),
  false,
  'anon may not call period_due_date'
);

select is(
  (select prosecdef from pg_proc
   where oid = 'public.period_lateness(integer, integer, integer)'::regprocedure),
  false,
  'period_lateness is security invoker, so RLS decides which sites come back'
);

select * from finish();
rollback;
