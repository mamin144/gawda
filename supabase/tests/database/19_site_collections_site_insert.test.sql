begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(11);

-- ---------------------------------------------------------------------------
-- A site records its own collection receipts.
--
-- The owner asked for the collections side to stop being the admin's alone
-- ("التحصيلات متبقاش مقفوله ع الادمن بس"). A site may now insert a receipt for
-- its own site, and only the plainest kind: money actually received from the
-- finance authority, a positive amount. Every other bucket stays the admin's,
-- because the other buckets are corrections, rejections and surplus, which are
-- the owner's accounting and not the site's.
--
-- A site may not change or remove a receipt once it is recorded. The owner
-- ruled that deleting anything needs the owner's permission
-- ("علشان يحذف حاجه لازم ياخد برميشن مني"), so there is no update or delete
-- path for a site user here at all.
-- ---------------------------------------------------------------------------
create schema t19;

create function t19.id(name text) returns uuid
language sql stable as $$ select current_setting('t19.' || name)::uuid $$;

create function t19.rows_affected(stmt text) returns bigint
language plpgsql as $$
declare
  n bigint;
begin
  execute stmt;
  get diagnostics n = row_count;
  return n;
end;
$$;

grant usage on schema t19 to authenticated;
grant execute on all functions in schema t19 to authenticated;

select set_config('t19.admin', tests.create_user('t19-admin@example.test', 'admin')::text, true);
select set_config('t19.s_a', tests.create_user('t19-site-a@example.test', 'site_user')::text, true);

select set_config('t19.a', gen_random_uuid()::text, true);
select set_config('t19.b', gen_random_uuid()::text, true);

insert into public.sites (id, code, name, is_active) values
  (t19.id('a'), 'T19-SITE-A', 'T19 Site A', true),
  (t19.id('b'), 'T19-SITE-B', 'T19 Site B', true);

-- The site user is mapped to site A only.
insert into public.user_sites (user_id, site_id) values (t19.id('s_a'), t19.id('a'));

-- 1: the policy is in place under the name the rest of the schema refers to.
select is(
  (select count(*)::int from pg_policies
   where schemaname = 'public'
     and tablename = 'site_collections'
     and policyname = 'site_collections_insert_with_access'),
  1,
  'site_collections carries an insert policy for site users'
);

select tests.act_as(t19.id('s_a'));

-- 2-3: the one insert a site is allowed to make.
select lives_ok(
  format($$insert into public.site_collections (site_id, bucket, amount, collected_on, reference)
           values (%L, 'finance_authority', 500.00, '2099-05-10', 'R19-1')$$, t19.id('a')),
  'a site user may record a finance authority receipt for its own site'
);

select is(
  (select created_by from public.site_collections where reference = 'R19-1'),
  t19.id('s_a'),
  'the receipt is attributed to the site user who recorded it'
);

-- 4-7: everything else a site might try.
select throws_ok(
  format($$insert into public.site_collections (site_id, bucket, amount, collected_on, reference)
           values (%L, 'finance_authority', 500.00, '2099-05-10', 'R19-2')$$, t19.id('b')),
  '42501', null, 'a site user may not record a receipt for a site it has no access to'
);

select throws_ok(
  format($$insert into public.site_collections (site_id, bucket, amount, collected_on, reference)
           values (%L, 'surplus', 500.00, '2099-05-10', 'R19-3')$$, t19.id('a')),
  '42501', null, 'a site user may not record anything but a finance authority receipt'
);

select throws_ok(
  format($$insert into public.site_collections (site_id, bucket, amount, collected_on, reference)
           values (%L, 'finance_authority', -500.00, '2099-05-10', 'R19-5')$$, t19.id('a')),
  '42501', null, 'a site user may not record a negative receipt: a returned one is the owner''s entry'
);

-- 8-9: recorded is recorded. No correction path, no removal path.
select is(
  t19.rows_affected(
    $$update public.site_collections set amount = 600.00 where reference = 'R19-1'$$),
  0::bigint,
  'a site user cannot change a receipt it recorded'
);

select throws_ok(
  $$delete from public.site_collections where reference = 'R19-1'$$,
  '42501', null, 'a site user cannot delete a receipt it recorded'
);

-- 10: the site sees what it recorded.
select is(
  (select count(*)::int from public.site_collections where site_id = t19.id('a')),
  1,
  'the site user can read back the receipt it recorded'
);

select tests.reset_role();

-- 10-11: nothing about the admin path changed. The admin policy permits any
-- amount, so this is also the only place the table's own constraint against a
-- receipt of nothing is visible: for a site user the policy refuses it first.
select tests.act_as(t19.id('admin'));

select lives_ok(
  format($$insert into public.site_collections (site_id, bucket, amount, collected_on, reference)
           values (%L, 'surplus', -75.00, '2099-05-11', 'R19-6')$$, t19.id('b')),
  'an admin may still record any bucket, any sign, for any site'
);

select throws_ok(
  format($$insert into public.site_collections (site_id, bucket, amount, collected_on, reference)
           values (%L, 'finance_authority', 0, '2099-05-11', 'R19-7')$$, t19.id('b')),
  '23514', null, 'a receipt of nothing is rejected by the table itself'
);

select tests.reset_role();

select finish();
rollback;
