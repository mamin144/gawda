begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(3);

-- P5: the admin audit viewer orders by (created_at desc, id desc), pages with
-- range() and embeds the actor through audit_logs.actor_id -> profiles. These
-- assertions guard the indexes that ordering and that embed rely on.
-- Index existence is checked through pg_indexes rather than has_index(), whose
-- three-argument form is ambiguous between (schema, table, index) and
-- (table, index, column).

select is(
  (
    select count(*)
    from pg_indexes
    where schemaname = 'public'
      and tablename = 'audit_logs'
      and indexdef like '%created_at DESC%'
  ),
  1::bigint,
  'exactly one audit_logs index orders created_at descending'
);

select is(
  (
    select count(*)
    from pg_indexes
    where schemaname = 'public'
      and tablename = 'audit_logs'
      and indexdef like '%(actor_id)%'
  ),
  1::bigint,
  'exactly one audit_logs index covers actor_id alone'
);

-- A second foreign key on actor_id would make the PostgREST embed
-- actor:profiles(full_name) ambiguous.
select is(
  (
    select count(*)
    from pg_constraint c
    where c.conrelid = 'public.audit_logs'::regclass
      and c.contype = 'f'
      and c.conkey = array[
        (
          select a.attnum
          from pg_attribute a
          where a.attrelid = 'public.audit_logs'::regclass
            and a.attname = 'actor_id'
        )
      ]::smallint[]
  ),
  1::bigint,
  'audit_logs.actor_id has exactly one foreign key'
);

select finish();
rollback;
