begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(13);

-- ---------------------------------------------------------------------------
-- A receipt a site reports is recorded together with its letter, or not at
-- all.
--
-- collection_attachments.collection_id must name an existing receipt, so the
-- two rows cannot be written in the "file first, row second" order on their
-- own, and a site user has no delete path to clean up a receipt whose letter
-- was then refused (a duplicate scan). The owner ruled the letter mandatory
-- (Q22) and deletion theirs alone (Q21), so public.record_site_collection
-- writes both rows in one statement: either both stay, or neither does.
--
-- It is security invoker: every existing policy still decides. The bucket is
-- fixed to finance_authority inside the function, never named by the caller.
-- ---------------------------------------------------------------------------
create schema t21;

create function t21.id(name text) returns uuid
language sql stable as $$ select current_setting('t21.' || name)::uuid $$;

grant usage on schema t21 to authenticated;
grant execute on all functions in schema t21 to authenticated;

select set_config('t21.s_a', tests.create_user('t21-site-a@example.test', 'site_user')::text, true);

select set_config('t21.a', gen_random_uuid()::text, true);
select set_config('t21.b', gen_random_uuid()::text, true);

insert into public.sites (id, code, name, is_active) values
  (t21.id('a'), 'T21-SITE-A', 'T21 Site A', true),
  (t21.id('b'), 'T21-SITE-B', 'T21 Site B', true);

insert into public.user_sites (user_id, site_id) values (t21.id('s_a'), t21.id('a'));

-- 2099-05-20 is in the second half of May, so its letter belongs under
-- '<site>/2099/5/2/'.
create function t21.record(
  p_site uuid, p_amount numeric, p_reference text, p_path text, p_sha text
) returns int language sql as $$
  select count(*)::int from public.record_site_collection(
    p_site_id => p_site,
    p_collected_on => '2099-05-20',
    p_amount => p_amount,
    p_reference => p_reference,
    p_declared_collected_total => 90000.00,
    p_storage_path => p_path,
    p_file_name => 'letter.pdf',
    p_mime => 'application/pdf',
    p_size_bytes => 120000,
    p_sha256 => p_sha
  )
$$;

create function t21.path(site uuid, leaf text) returns text language sql stable as $$
  select site::text || '/2099/5/2/' || leaf
$$;

create function t21.sha(n int) returns text language sql immutable as $$
  select repeat('b', 63) || n::text
$$;

create function t21.receipts(p_reference text) returns int language sql stable as $$
  select count(*)::int from public.site_collections where reference = p_reference
$$;

-- 1-3: the function exists, runs as the caller, and anon cannot call it.
select has_function('public', 'record_site_collection',
  array['uuid', 'date', 'numeric', 'text', 'numeric', 'text', 'text', 'text', 'integer', 'text'],
  'public.record_site_collection exists');

select is(
  (select prosecdef from pg_proc
   where oid = 'public.record_site_collection(uuid, date, numeric, text, numeric, text, text, text, integer, text)'::regprocedure),
  false,
  'record_site_collection is security invoker, so RLS still decides'
);

select is(
  has_function_privilege('anon',
    'public.record_site_collection(uuid, date, numeric, text, numeric, text, text, text, integer, text)',
    'execute'),
  false,
  'anon may not record a collection'
);

select tests.act_as(t21.id('s_a'));

-- 4-7: a site records a receipt with its letter.
select lives_ok(
  $$select t21.record(t21.id('a'), 2500.00, 'R21-OK', t21.path(t21.id('a'), 'ok.pdf'), t21.sha(1))$$,
  'a site user records a receipt with its letter for its own site'
);

select is(
  (select bucket from public.site_collections where reference = 'R21-OK'),
  'finance_authority',
  'the bucket is finance_authority, chosen by the function'
);

select is(
  (select declared_collected_total from public.site_collections where reference = 'R21-OK'),
  90000.00::numeric,
  'the declared collected total is stored as given'
);

select is(
  (select count(*)::int from public.collection_attachments ca
   join public.site_collections c on c.id = ca.collection_id
   where c.reference = 'R21-OK' and ca.storage_path = t21.path(t21.id('a'), 'ok.pdf')),
  1,
  'the letter row belongs to the new receipt'
);

-- 8-9: a duplicate scan refuses the letter, and the receipt goes with it.
select throws_ok(
  $$select t21.record(t21.id('a'), 300.00, 'R21-DUP', t21.path(t21.id('a'), 'dup.pdf'), t21.sha(1))$$,
  '23505', null, 'a byte-identical letter is refused'
);

select is(t21.receipts('R21-DUP'), 0,
  'a refused letter leaves no receipt behind');

-- 10-11: a letter under the wrong half refuses the whole write.
select throws_ok(
  $$select t21.record(t21.id('a'), 300.00, 'R21-PATH', t21.id('a')::text || '/2099/5/1/bad.pdf', t21.sha(3))$$,
  '42501', null, 'a letter path that does not match the receipt date is refused'
);

select is(t21.receipts('R21-PATH'), 0,
  'a refused path leaves no receipt behind');

-- 12-13: the existing site insert policy still decides.
select throws_ok(
  $$select t21.record(t21.id('b'), 300.00, 'R21-B', t21.path(t21.id('b'), 'b.pdf'), t21.sha(4))$$,
  '42501', null, 'a site user may not record for another site'
);

select throws_ok(
  $$select t21.record(t21.id('a'), -300.00, 'R21-NEG', t21.path(t21.id('a'), 'neg.pdf'), t21.sha(5))$$,
  '42501', null, 'a site user may not record a negative amount'
);

select tests.reset_role();

select * from finish();
rollback;
