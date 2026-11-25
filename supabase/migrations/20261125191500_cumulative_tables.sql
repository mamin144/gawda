-- Cumulative financial quality layer, part 1: storage.
--
-- Three numbers per site drive this app: إجمالي الاختبارات, إجمالي المحصل and
-- المتبقي, cumulative over the life of the site. Two things have to be stored
-- before they can be summed:
--   * the collections themselves, receipt by receipt, each in the bucket the
--     source workbook puts it in;
--   * the historical figures from before the app existed, per site, with the
--     date they stop at, so loading history can never double-count what the
--     app already holds.
-- The rule that decides which bucket counts toward إجمالي المحصل is reference
-- data, not code: the workbook treats فائض عام inconsistently (35 of its 40
-- rows exclude it, and its own budget formula subtracts it), so the rule has
-- to be changeable by one update instead of a code change.
-- See docs/superpowers/specs/2026-11-25-cumulative-financial-layer-design.md.

-- ---------------------------------------------------------------------------
-- Bucket reference data (R1, R3)
-- ---------------------------------------------------------------------------
create table public.collection_buckets (
  code text primary key,
  label_ar text not null,
  counts_as_collected boolean not null,
  sort_order smallint not null
);

alter table public.collection_buckets enable row level security;

insert into public.collection_buckets (code, label_ar, counts_as_collected, sort_order) values
  ('finance_authority', 'شؤون مالية',      true,  1),
  ('under_review',      'تحت المراجعة',     true,  2),
  ('supply_deposit',    'إيداعات التموين',  true,  3),
  ('correction',        'تسويات',           false, 4),
  ('rejected_receipt',  'إيصالات مرفوضة',   false, 5),
  ('surplus',           'فائض عام',         false, 6);

comment on table public.collection_buckets is
  'The workbook''s collection columns. counts_as_collected decides which ones '
  'add up to إجمالي المحصل; changing the rule is an update, not a deployment.';

-- Reference data: readable by any signed-in user, written only by migrations.
create policy collection_buckets_select_active
on public.collection_buckets for select to authenticated
using ((select private.is_active_user()));

-- ---------------------------------------------------------------------------
-- Collection receipts
-- ---------------------------------------------------------------------------
create table public.site_collections (
  id uuid primary key default gen_random_uuid(),
  site_id uuid not null references public.sites (id),
  bucket text not null references public.collection_buckets (code),
  -- A returned receipt is a negative row, which is how the workbook's cell
  -- comments record one by hand. Zero records nothing, so it is refused.
  amount numeric(18,2) not null check (amount <> 0),
  collected_on date not null,
  reference text,
  notes text,
  created_by uuid not null default auth.uid() references public.profiles (id),
  deleted_at timestamptz,
  deleted_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index site_collections_site_date_idx
on public.site_collections (site_id, collected_on)
where deleted_at is null;

create index site_collections_bucket_idx
on public.site_collections (bucket)
where deleted_at is null;

alter table public.site_collections enable row level security;

create trigger set_updated_at
before update on public.site_collections
for each row execute function private.set_updated_at();

comment on table public.site_collections is
  'One collected amount, in one bucket, on one date. Never hard-deleted: '
  'public.delete_site_collection soft-deletes and audits.';

create policy site_collections_select_with_access
on public.site_collections for select to authenticated
using ((select private.has_site_access(site_id)) and deleted_at is null);

create policy site_collections_insert_admin
on public.site_collections for insert to authenticated
with check ((select private.is_admin()));

create policy site_collections_update_admin
on public.site_collections for update to authenticated
using ((select private.is_admin()) and deleted_at is null)
with check ((select private.is_admin()) and deleted_at is null);

-- No delete policy: history is never erased.

-- ---------------------------------------------------------------------------
-- Per-site opening balance (R5)
-- ---------------------------------------------------------------------------
create table public.site_opening_balances (
  site_id uuid primary key references public.sites (id),
  -- Everything the app holds dated after this is counted; everything on or
  -- before it is already inside the three figures below.
  cutoff_date date not null,
  works_to_cutoff numeric(18,2) not null default 0 check (works_to_cutoff >= 0),
  settled_first numeric(18,2) not null default 0 check (settled_first >= 0),
  settled_second numeric(18,2) not null default 0 check (settled_second >= 0),
  source_note text,
  created_by uuid not null default auth.uid() references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint site_opening_balances_settled_within_works
    check (settled_first + settled_second <= works_to_cutoff)
);

alter table public.site_opening_balances enable row level security;

create trigger set_updated_at
before update on public.site_opening_balances
for each row execute function private.set_updated_at();

comment on table public.site_opening_balances is
  'The workbook''s C, D and E per site: works to the old cutoff, and the two '
  'settled amounts. The unsettled remainder (C - D - E) is derived, never '
  'stored, and the check keeps it from going negative.';

create policy site_opening_balances_select_with_access
on public.site_opening_balances for select to authenticated
using ((select private.has_site_access(site_id)));

create policy site_opening_balances_insert_admin
on public.site_opening_balances for insert to authenticated
with check ((select private.is_admin()));

create policy site_opening_balances_update_admin
on public.site_opening_balances for update to authenticated
using ((select private.is_admin()))
with check ((select private.is_admin()));

-- ---------------------------------------------------------------------------
-- Audit. Financial figures are reviewed and signed, so every write to them is
-- recorded. The soft-delete RPC writes its own audit row, so the update
-- trigger steps aside for that one update and records nothing twice.
-- ---------------------------------------------------------------------------
create function private.audit_finance_write()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_entity text;
  v_entity_id uuid;
  v_action text;
  v_before jsonb;
begin
  if tg_table_name = 'site_collections' then
    v_entity := 'site_collection';
    v_entity_id := new.id;
  else
    v_entity := 'site_opening_balance';
    v_entity_id := new.site_id;
  end if;

  if tg_op = 'INSERT' then
    v_action := 'insert_' || v_entity;
    v_before := null;
  else
    -- The soft delete is audited by private.delete_site_collection itself.
    if tg_table_name = 'site_collections'
       and old.deleted_at is null and new.deleted_at is not null then
      return new;
    end if;
    v_action := 'update_' || v_entity;
    v_before := to_jsonb(old);
  end if;

  perform private.write_audit(
    (select auth.uid()),
    v_action,
    v_entity,
    v_entity_id,
    v_before,
    to_jsonb(new),
    null
  );

  return new;
end;
$$;

revoke execute on function private.audit_finance_write() from public, anon, authenticated;

create trigger audit_write
after insert or update on public.site_collections
for each row execute function private.audit_finance_write();

create trigger audit_write
after insert or update on public.site_opening_balances
for each row execute function private.audit_finance_write();

-- ---------------------------------------------------------------------------
-- Soft delete, the same shape as private.delete_certificate.
-- ---------------------------------------------------------------------------
create function private.delete_site_collection(p_id uuid, p_reason text default null)
returns public.site_collections
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_old public.site_collections;
  v_new public.site_collections;
begin
  select * into v_old from public.site_collections where id = p_id for update;
  if not found then
    raise exception 'not_found';
  end if;

  if not (select private.is_admin()) then
    raise exception 'forbidden';
  end if;

  if v_old.deleted_at is not null then
    raise exception 'already_deleted';
  end if;

  update public.site_collections
  set deleted_at = now(), deleted_by = (select auth.uid())
  where id = p_id
  returning * into v_new;

  perform private.write_audit(
    (select auth.uid()),
    'delete_site_collection',
    'site_collection',
    p_id,
    jsonb_build_object('bucket', v_old.bucket, 'amount', v_old.amount,
                       'collected_on', v_old.collected_on, 'reference', v_old.reference),
    jsonb_build_object('deleted_at', v_new.deleted_at, 'deleted_by', v_new.deleted_by),
    p_reason
  );

  return v_new;
end;
$$;

create function public.delete_site_collection(p_id uuid, p_reason text default null)
returns public.site_collections
language plpgsql
security invoker
set search_path = ''
as $$
begin
  return private.delete_site_collection(p_id, p_reason);
end;
$$;

comment on function public.delete_site_collection(uuid, text) is
  'Soft-deletes one collection receipt, admin only, writing an audit row. '
  'A receipt entered twice is removed this way; nothing is ever hard-deleted.';

-- ---------------------------------------------------------------------------
-- Grants. The app role reaches these tables only through the columns a form
-- fills: created_by, deleted_at and deleted_by are set by defaults and by the
-- RPC, never by a client.
-- ---------------------------------------------------------------------------
revoke all on table public.collection_buckets from public, anon, authenticated;
grant select on table public.collection_buckets to authenticated;
grant select, insert, update, delete on table public.collection_buckets to service_role;

revoke all on table public.site_collections from public, anon, authenticated;
grant select on table public.site_collections to authenticated;
grant insert (site_id, bucket, amount, collected_on, reference, notes)
  on table public.site_collections to authenticated;
grant update (bucket, amount, collected_on, reference, notes)
  on table public.site_collections to authenticated;
grant select, insert, update, delete on table public.site_collections to service_role;

revoke all on table public.site_opening_balances from public, anon, authenticated;
grant select on table public.site_opening_balances to authenticated;
grant insert (site_id, cutoff_date, works_to_cutoff, settled_first, settled_second, source_note)
  on table public.site_opening_balances to authenticated;
grant update (cutoff_date, works_to_cutoff, settled_first, settled_second, source_note)
  on table public.site_opening_balances to authenticated;
grant select, insert, update, delete on table public.site_opening_balances to service_role;

revoke execute on function private.delete_site_collection(uuid, text) from public, anon, service_role;
revoke execute on function public.delete_site_collection(uuid, text) from public, anon, service_role;
grant execute on function private.delete_site_collection(uuid, text) to authenticated;
grant execute on function public.delete_site_collection(uuid, text) to authenticated;
