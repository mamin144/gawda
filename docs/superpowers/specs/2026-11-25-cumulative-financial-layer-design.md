# Cumulative financial quality layer — design

**Status:** approved by the owner's instruction "ابدأ التراكمي" (25 Nov 2026),
which overrides the P6 line "Do NOT build cumulative totals" in
`docs/OPENCODE_PROMPT.md` and opens gate G1 for the three numbers named below
and nothing else.

## Intent, in the owner's words

> "رقم واحد الجوده الماليه تراكميه فا رقم واحد لازم ارفع الداتا القديمه
> الشيت دا بيديني ايه اجمالي الاختبارات و اجمالي المدفوع و اجمالي المتبقي
> لكل موقع … دلوقتي الداش بورد المطلوب تحققلي نفس الي الشيت بيعمله"

Three cumulative numbers per site — **إجمالي الاختبارات**, **إجمالي المحصل**,
**المتبقي** — plus their grand total, reproducing what the source workbook
produces today, computed in PostgreSQL, and correct where the workbook is not.

## Goals

1. Per site, cumulative over the whole life of the site, not per period:
   tests total, collected total, remaining.
2. A grand total over every site the caller may see, summed by the database.
3. Carry the historical pre-app figures per site so the cumulative numbers
   start where the workbook starts, instead of at zero.
4. Record collections as individual receipts, each with its bucket, date,
   reference and note, because the workbook's collected figure is three
   buckets plus hand-written reconciliation notes hidden in cell comments.
5. A site user sees their own site's three numbers; isolation stays in RLS.

## Non-goals (this phase)

- **Budgets.** `الجودة اجمالي` holds three budgets with overlapping dates and
  two carry-overs that only the owner can explain — Q2. Per-site cumulative
  totals do not need them.
- **"المطلوب من المواقع" as a stored, overridable figure.** Q3 is unanswered.
- **Clamping a negative remainder to zero.** The workbook does this by hand on
  five rows. Pending Q28 below, the app shows the signed truth.
- **Excel import.** P8 stays locked. The historical figures reach the database
  through the admin screen in this phase, or through P8 when the owner unlocks
  it. The workbook never enters the repository.
- **Per-period dashboards.** P6 Task 1 already shipped those functions; they
  stay as they are and are not replaced.

## Anti-goals

- A number the app computes in Dart. Every total is a PostgreSQL sum; money
  crosses the wire as `text` (PostgREST serializes `numeric` as a JSON number,
  which is the P5 crash class).
- A hand-maintained total row. The workbook's own total row undercounts the
  tests figure by 5,634,024.00 because its formula stops at May 2025, which is
  exactly the failure this layer is built to end.
- Inventing a financial rule. Every rule below is either the workbook's own
  dominant formula, or deferred to an open question.

## What the workbook actually computes (verified, all 40 rows)

| Workbook | Meaning | Formula |
|---|---|---|
| `C` | works from project start to the old cutoff | literal |
| `D` | settled to balance budget 1 (2023-04-14) | literal |
| `E` | settled (2025-01-30) | literal |
| `F` | `C − D − E`, the unsettled old remainder | deliberately excluded |
| `BX` | sum of the monthly test columns since the cutoff | monthly sum |
| `BY` | collected, شؤون مالية | literal |
| `BZ` | collected, تحت المراجعة | literal |
| `CA` | collected, إيداعات التموين | literal |
| `CD` | فائض عام | literal |
| `CF` | **إجمالي الاختبارات** | `D + E + BX` |
| `CG` | **إجمالي المحصل** | `D + E + BY + BZ + CA` |
| `CF − CG` | **المتبقي** | the dashboard's own definition |

`D + E` sits on both sides: it is the historically closed portion, tested and
paid. So the remainder reduces to `BX − (BY + BZ + CA)`, the post-cutoff
difference. The historical figures matter for the two big numbers the owner
recognizes, not for the remainder.

## Rulings (evidence, not guesses)

- **R1 — فائض عام (`CD`) is not collected.** The dominant per-row formula
  excludes it (35 of 40 rows), and the workbook's own budget-level formula
  subtracts it. It is kept as its own bucket so it stays visible and the rule
  can be reversed by one row update. Cost if wrong: the collected total is
  understated for the five rows that include it; one `update` fixes it with no
  schema change.
- **R2 — المتبقي is `tests − collected`, signed.** That is what the workbook's
  dashboard computes. The `CE` column disagrees on six rows by 33,539.37 in
  total: five are negative remainders hand-written as 0, one is 1,177.60
  hand-written as 0. Those are courtesy overrides, not a formula. Cost if
  wrong: the owner sees negative numbers he used to hide — visible, not
  silent, and Q28 settles it.
- **R3 — the counting rule for a bucket is data, not code.** A lookup table
  carries `counts_as_collected` per bucket, because the workbook itself treats
  `CD` inconsistently and Q3 is open. Cost if wrong: none; it is strictly more
  flexible than an enum branch.
- **R4 — the official tests total counts approved certificates only, and the
  pending amount is returned beside it.** The owner's own description of the
  flow is "تجيلي في فورم براجع عليها و بمضيها، قد يكون في تعديلات في
  الاعتماد": the number becomes final when he signs it. Draft never counts (it
  never reached him). `in_review`, `returned` and `awaiting_signature` are
  summed into a separate `tests_pending` column, so nothing is hidden and the
  owner can see what is on its way. Cost if wrong: a label and a column choice
  in the UI, no schema or math change — both numbers are already returned.
  Q29 settles it.
- **R5 — history is cut off by date, per site.** The opening balance row
  carries `cutoff_date`; the cumulative functions count only certificates and
  collections dated after it, so loading history can never double-count. A
  site with no opening row has no cutoff and no history: everything counts and
  the opening figures are zero. Cost if wrong: none; it is the only way to
  load history into a live table safely.

## Schema

### `public.collection_buckets` (reference data)

| column | type | note |
|---|---|---|
| `code` | `text` primary key | `finance_authority`, `under_review`, `supply_deposit`, `correction`, `rejected_receipt`, `surplus` |
| `label_ar` | `text not null` | the workbook's own column heading |
| `counts_as_collected` | `boolean not null` | R1/R3: true for the first three, false for the rest |
| `sort_order` | `smallint not null` | display order |

RLS: select to `authenticated`; no insert, update or delete policy —
migrations only. Seeded by the migration; the headings are the workbook's
labels, not its data.

### `public.site_collections`

| column | type | note |
|---|---|---|
| `id` | `uuid pk default gen_random_uuid()` | |
| `site_id` | `uuid not null references public.sites` | |
| `bucket` | `text not null references public.collection_buckets (code)` | |
| `amount` | `numeric(18,2) not null check (amount <> 0)` | a returned receipt is a negative row, which is what the workbook's cell comments record by hand |
| `collected_on` | `date not null` | |
| `reference` | `text` | receipt or letter number |
| `notes` | `text` | the 18 cell comments belong here |
| `created_by` | `uuid not null default auth.uid() references public.profiles` | |
| `deleted_at` / `deleted_by` | soft delete, as certificates | |
| `created_at` / `updated_at` | `timestamptz not null default now()` | |

Index: `(site_id, collected_on) where deleted_at is null`.

RLS: select with `private.has_site_access(site_id) and deleted_at is null` (a
site user sees their own site's receipts); insert and update admin only; no
delete policy — a soft-delete RPC, like certificates. Every write is audited
through `private.write_audit` with entity `site_collection`.

### `public.site_opening_balances`

| column | type | note |
|---|---|---|
| `site_id` | `uuid primary key references public.sites` | one row per site |
| `cutoff_date` | `date not null` | R5 |
| `works_to_cutoff` | `numeric(18,2) not null default 0 check (>= 0)` | `C` |
| `settled_first` | `numeric(18,2) not null default 0 check (>= 0)` | `D` |
| `settled_second` | `numeric(18,2) not null default 0 check (>= 0)` | `E` |
| `source_note` | `text` | where the figures came from |
| `created_by` / `created_at` / `updated_at` | as elsewhere | |

Check: `settled_first + settled_second <= works_to_cutoff`, so `F` can never
be negative. `unsettled_to_cutoff` (`F`) is derived, never stored.

RLS: select with site access; insert and update admin only; no delete.
Audited as entity `site_opening_balance`.

## Functions (all `security invoker`, `set search_path = ''`, money as `text`)

```
public.site_cumulative_totals(p_site_id uuid default null)
returns table (
  site_id uuid, site_code text, site_name text,
  opening_settled text,        -- D + E
  opening_unsettled text,      -- F, shown but excluded from the totals
  tests_since_cutoff text,     -- approved certificate amounts after cutoff
  tests_pending text,          -- in_review + returned + awaiting_signature
  collected_since_cutoff text, -- counting buckets after cutoff
  tests_total text,            -- opening_settled + tests_since_cutoff    (CF)
  collected_total text,        -- opening_settled + collected_since_cutoff (CG)
  remaining text               -- tests_total - collected_total, signed    (R2)
)
```

One row per non-archived site the caller may see, ordered by `code`; a site
with nothing returns explicit zeros. `p_site_id` narrows it.

```
public.quality_grand_total()
returns table (
  site_count bigint, tests_total text, collected_total text,
  remaining text, tests_pending text
)
```

The owner's `الجودة اجمالي` row, summed by the database over exactly the sites
the caller may see. One row, always.

```
public.site_collection_summary(p_site_id uuid)
returns table (bucket text, label_ar text, counts_as_collected boolean,
               receipt_count bigint, bucket_total text)
```

The breakdown behind one site's collected figure, so a difference can be
chased to a bucket the way the owner chases it today.

Grants: execute revoked from `public, anon`, granted to `authenticated`.

## App

Feature `app/lib/features/cumulative/`, Clean Architecture as elsewhere
(`data/{models,services,repositories}`, `domain/{entities,repositories}`,
`presentation/{bloc,pages,widgets}`), Cubit with sealed states, `Result<T>`,
money as `String` end to end, Arabic RTL through `app_ar.arb`.

1. **Admin cumulative dashboard** — the grand-total header (three numbers),
   then the per-site table with the three numbers, the pending column, and a
   negative remainder marked as overpaid rather than hidden. Reuses
   `kAdminListMaxWidth`, `LoadingView` / `ErrorView` / `EmptyView`.
2. **Opening balance form** (admin) — per site: cutoff date, `C`, `D`, `E`,
   source note. This is how the old data gets in without the workbook entering
   the repository.
3. **Collections entry** (admin) — per site: bucket, amount, date, reference,
   note; a site's receipt list with its bucket breakdown.
4. **Site-user cumulative card** on `/site` — their own site's three numbers,
   with no client-side site filter.

## Verification

`flutter analyze`, `flutter test`, and `bash supabase/tests/run_remote.sh`
with a new `14_cumulative.sql` proving: the three formulas against
hand-computed fixtures; the cutoff excluding pre-cutoff rows; `surplus`
excluded while `finance_authority`, `under_review` and `supply_deposit` are
included; a soft-deleted receipt and a soft-deleted certificate counting
toward nothing; a draft certificate counting toward nothing; a negative
remainder surviving unclamped; an archived site absent; a site user seeing
only their own sites with no filter passed; and the grand total equalling the
sum of the visible rows.

## New open questions

- **Q28** — a negative remainder (the site paid more than it was tested for):
  show the signed value, or write zero as the workbook does by hand on five
  rows? `[المقترح: show the signed value and mark it, because hiding it is how
  the 33,539.37 difference between CE and CF−CG arose]`
- **Q29** — does the cumulative tests total count only the certificates the
  owner signed (approved), or also the ones still under review?
  `[المقترح: approved is the official figure, with the pending amount shown
  beside it]`
- **Q30** — the workbook's `C`, `D`, `E` and the cutoff date for all 40 sites:
  entered through the admin screen, or loaded by P8 once it is unlocked?
