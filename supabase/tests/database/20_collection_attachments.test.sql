begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(15);

-- ---------------------------------------------------------------------------
-- The letter scan behind a collection receipt.
--
-- The owner asked for the letter to have a place of its own
-- ("مرفق الجواب عايزله مكان"). It gets a table of its own rather than a
-- nullable column on public.attachments, which belongs to a certificate in
-- its type, its policies and its path check.
--
-- The file itself lives in the existing private certificates bucket, under the
-- five-segment path private.path_site_id already validates, with the year,
-- month and half taken from the receipt's own collected_on. So there is no
-- Storage migration here at all.
--
-- A site user may add a letter and read it back. There is no update and no
-- delete path: the owner ruled that removing anything needs permission.
-- ---------------------------------------------------------------------------
create schema t20;

create function t20.id(name text) returns uuid
language sql stable as $$ select current_setting('t20.' || name)::uuid $$;

grant usage on schema t20 to authenticated;
grant execute on all functions in schema t20 to authenticated;

select set_config('t20.admin', tests.create_user('t20-admin@example.test', 'admin')::text, true);
select set_config('t20.s_a', tests.create_user('t20-site-a@example.test', 'site_user')::text, true);

select set_config('t20.a', gen_random_uuid()::text, true);
select set_config('t20.b', gen_random_uuid()::text, true);

insert into public.sites (id, code, name, is_active) values
  (t20.id('a'), 'T20-SITE-A', 'T20 Site A', true),
  (t20.id('b'), 'T20-SITE-B', 'T20 Site B', true);

-- The site user is mapped to site A only.
insert into public.user_sites (user_id, site_id) values (t20.id('s_a'), t20.id('a'));

-- One receipt per site, both recorded by the admin. 2099-05-10 falls in the
-- first half of May, so a letter for site A belongs under '2099/5/1'.
select set_config('t20.coll_a', gen_random_uuid()::text, true);
select set_config('t20.coll_b', gen_random_uuid()::text, true);

insert into public.site_collections
  (id, site_id, bucket, amount, collected_on, reference, created_by) values
  (t20.id('coll_a'), t20.id('a'), 'finance_authority', 500.00, '2099-05-10', 'R20-A', t20.id('admin')),
  (t20.id('coll_b'), t20.id('b'), 'finance_authority', 500.00, '2099-05-10', 'R20-B', t20.id('admin'));

-- The path a letter for site A's receipt must carry, and the hash of the file.
create function t20.path_a(leaf text) returns text language sql stable as $$
  select t20.id('a')::text || '/2099/5/1/' || leaf
$$;

create function t20.sha(n int) returns text language sql immutable as $$
  select repeat('a', 63) || n::text
$$;

-- 1-2: the table is there and it is not readable past RLS.
select has_table('public', 'collection_attachments',
  'public.collection_attachments exists');

select is(
  (select relrowsecurity from pg_class where oid = 'public.collection_attachments'::regclass),
  true,
  'collection_attachments has row level security enabled'
);

select tests.act_as(t20.id('s_a'));

-- 3-4: the letter a site may add, and read back.
select lives_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'letter.pdf', 'application/pdf', 120000, %L)$$,
    t20.id('coll_a'), t20.path_a('letter.pdf'), t20.sha(1)),
  'a site user may attach a letter to a receipt for its own site'
);

select is(
  (select count(*)::int from public.collection_attachments
   where collection_id = t20.id('coll_a')),
  1,
  'the site user reads back the letter it attached'
);

-- 5: another site's receipt is out of reach, path and all.
select throws_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'letter.pdf', 'application/pdf', 120000, %L)$$,
    t20.id('coll_b'), t20.id('b')::text || '/2099/5/1/other.pdf', t20.sha(2)),
  '42501', null, 'a site user may not attach a letter to another site''s receipt'
);

-- 6-8: the path must name the receipt it belongs to, in five segments.
select throws_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'letter.pdf', 'application/pdf', 120000, %L)$$,
    t20.id('coll_a'), t20.id('b')::text || '/2099/5/1/wrong-site.pdf', t20.sha(3)),
  '42501', null, 'a path under another site is refused'
);

select throws_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'letter.pdf', 'application/pdf', 120000, %L)$$,
    t20.id('coll_a'), t20.id('a')::text || '/2099/5/short.pdf', t20.sha(4)),
  '42501', null, 'a path of four segments is refused'
);

select throws_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'letter.pdf', 'application/pdf', 120000, %L)$$,
    t20.id('coll_a'), t20.id('a')::text || '/2099/5/1/deep/long.pdf', t20.sha(5)),
  '42501', null, 'a path of six segments is refused'
);

-- 9-10: one live row per file. A soft-deleted one does not stand in the way.
select throws_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'again.pdf', 'application/pdf', 120000, %L)$$,
    t20.id('coll_a'), t20.path_a('again.pdf'), t20.sha(1)),
  '23505', null, 'the same file cannot be attached twice while the first is live'
);

select tests.reset_role();

update public.collection_attachments
set deleted_at = now(), deleted_by = t20.id('admin'), delete_reason = 'uploaded twice'
where sha256 = t20.sha(1);

select tests.act_as(t20.id('s_a'));

select lives_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'again.pdf', 'application/pdf', 120000, %L)$$,
    t20.id('coll_a'), t20.path_a('again.pdf'), t20.sha(1)),
  'the same file may be attached again once the first row is soft-deleted'
);

-- 11-13: the file itself must be one the bucket would take.
select throws_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'empty.pdf', 'application/pdf', 0, %L)$$,
    t20.id('coll_a'), t20.path_a('empty.pdf'), t20.sha(6)),
  '23514', null, 'a letter of no bytes is refused'
);

select throws_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'huge.pdf', 'application/pdf', 2097153, %L)$$,
    t20.id('coll_a'), t20.path_a('huge.pdf'), t20.sha(7)),
  '23514', null, 'a letter over the bucket''s two megabytes is refused'
);

select throws_ok(
  format($$insert into public.collection_attachments
             (collection_id, storage_path, file_name, mime, size_bytes, sha256)
           values (%L, %L, 'letter.gif', 'image/gif', 120000, %L)$$,
    t20.id('coll_a'), t20.path_a('letter.gif'), t20.sha(8)),
  '23514', null, 'a type the bucket does not take is refused'
);

-- 14-15: attached is attached. No correction path, no removal path.
select throws_ok(
  $$update public.collection_attachments set file_name = 'renamed.pdf'$$,
  '42501', null, 'a site user cannot change a letter it attached'
);

select throws_ok(
  $$delete from public.collection_attachments$$,
  '42501', null, 'a site user cannot delete a letter it attached'
);

select tests.reset_role();

select finish();
rollback;
