-- The letter scan behind a collection receipt.
--
-- The owner asked for the letter to have a place of its own ("مرفق الجواب
-- عايزله مكان"). It gets a table of its own rather than a nullable column on
-- public.attachments: that table belongs to a certificate in its foreign key,
-- its kind enum, its path check and its policies, and widening it would touch
-- every one of them. This is purely additive.
--
-- The file lives in the existing private certificates bucket, under the same
-- five-segment path private.path_site_id already validates, with the year,
-- month and half taken from the receipt's own collected_on:
--
--   site_id / year(collected_on) / month(collected_on) / half(collected_on) / name
--
-- So the bucket's existing object policies cover it and there is no Storage
-- migration here. size_bytes and mime keep matching the bucket's own two
-- megabytes and three types.
--
-- Clients may select and insert, nothing else. The soft-delete columns are for
-- the admin path, which goes through the owner's permission.

-- ---------------------------------------------------------------------------
-- Table
-- ---------------------------------------------------------------------------
create table public.collection_attachments (
  id uuid primary key default gen_random_uuid(),
  collection_id uuid not null references public.site_collections (id),
  storage_path text not null unique,
  file_name text not null,
  mime text not null check (mime in ('application/pdf', 'image/jpeg', 'image/png')),
  size_bytes integer not null check (size_bytes between 1 and 2097152),
  sha256 text not null check (sha256 ~ '^[0-9a-f]{64}$'),
  uploaded_by uuid not null default auth.uid() references public.profiles (id),
  uploaded_at timestamptz not null default now(),
  deleted_at timestamptz,
  deleted_by uuid references public.profiles (id),
  delete_reason text
);

-- One live row per file content, as on public.attachments. A soft-deleted row
-- does not block a re-upload of the same file.
create unique index collection_attachments_active_sha256
on public.collection_attachments (sha256)
where deleted_at is null;

-- The RLS join to the parent receipt.
create index collection_attachments_collection_id_idx
on public.collection_attachments (collection_id);

alter table public.collection_attachments enable row level security;

-- ---------------------------------------------------------------------------
-- Path check. Security invoker, mirroring private.attachment_path_matches: it
-- reads the parent receipt under the caller's own RLS, compares text segments
-- only, and returns false rather than raising on malformed input.
-- ---------------------------------------------------------------------------
create function private.collection_attachment_path_matches(p_path text, p_collection_id uuid)
returns boolean
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce((
    select cardinality(s.seg) = 5
           and s.seg[5] <> ''
           and not (s.seg && array['', '.', '..'])
           and s.seg[1] = c.site_id::text
           and s.seg[2] = extract(year from c.collected_on)::int::text
           and s.seg[3] = extract(month from c.collected_on)::int::text
           and s.seg[4] = public.period_half(c.collected_on)::text
    from public.site_collections c
    cross join (select string_to_array(p_path, '/') as seg) s
    where c.id = p_collection_id
      and c.deleted_at is null
  ), false)
$$;

revoke execute on function private.collection_attachment_path_matches(text, uuid)
  from public, anon, service_role;
grant execute on function private.collection_attachment_path_matches(text, uuid)
  to authenticated;

-- ---------------------------------------------------------------------------
-- RLS policies. Select and insert only: there is no correction path and no
-- removal path for a client, admin or site user.
-- ---------------------------------------------------------------------------
create policy collection_attachments_select_with_access
on public.collection_attachments
for select
to authenticated
using (
  exists (
    select 1 from public.site_collections c
    where c.id = collection_attachments.collection_id
      and private.has_site_access(c.site_id)
  )
);

create policy collection_attachments_insert_with_access
on public.collection_attachments
for insert
to authenticated
with check (
  uploaded_by = (select auth.uid())
  and private.collection_attachment_path_matches(storage_path, collection_id)
  and exists (
    select 1 from public.site_collections c
    where c.id = collection_attachments.collection_id
      and c.deleted_at is null
      and private.has_site_access(c.site_id)
  )
);

-- ---------------------------------------------------------------------------
-- Grants: only what the policies allow. uploaded_by is filled by its default,
-- so a client never names it.
-- ---------------------------------------------------------------------------
revoke all on table public.collection_attachments
  from public, anon, authenticated, service_role;

grant select on table public.collection_attachments to authenticated;
grant insert (collection_id, storage_path, file_name, mime, size_bytes, sha256)
on table public.collection_attachments to authenticated;

grant select on table public.collection_attachments to service_role;
