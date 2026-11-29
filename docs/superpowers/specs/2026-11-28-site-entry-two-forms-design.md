# Site-user entry page: two forms, declared totals, letter attachments — design

**Status: approved.** The owner approved the approach on 28 Nov 2026 (option (ج)
of the three put to them: "دا الي عايزاعمله بظبط") and the same day answered every
open question, closing with "كدا انا جاوبت ع كل الاسئله المفتوحه". Their answers
are folded into the sections below and recorded in `docs/OPEN_QUESTIONS.md`.

## Intent, in the owner's words

> "هنعدل شويه في صفحت ادخال الداتا بالنسبة الي اليوزر / عايز يسجل حاجتين /
> 1- الاختبارات / تاريخ الشهاده وهو بيكون عباره عن الفتره + الشهر + السنه مش لازم
> يدخله مانيوال / يعني التاريخ عن فتره 1:15 شهر نوفمبر 2026 / المبلغ عن الفتره /
> اجمالي الاختبارات حتي تاريخه / وكمان يرفع اتاتش بالشهاده / 2- التحصيلات /
> تاريخ اخر جواب / المبلغ المدفوع في الجواب / اجمالي ما تم تحصيله / وكمان يرفع
> اتاتش بالجواب"

and, on the one open question (the two sources of truth for a cumulative figure):

> "هسيب اليوزر يدخل اجماليه عادي لان هو بيحسب بطريقته كموقع وانا بحسب بطريقتي بس
> الاساس الارقام الي في الشيت عندي بس بسيبه يدخل اجماليه عشان يظهرلي تقرير كادمن
> في صفحةالمراجعه بالرقم مابين الي هو دخله و الي السيستم بيحسبه /
> التحصيلات متبقاش مقفوله ع الادمن بس / مرفق الجواب عايزله مكان /
> اجمالي (اجمالي المتحصل من كولوم CG) في صفحة 2025"

The site employee is the one holding the paper. They scan the certificate, type
the numbers printed on it, and the owner reviews and signs. Two papers reach the
site, not one: the **شهادة** (the tests certificate for a half-month period) and
the **جواب** (the letter that says what was paid). Today the app records only the
first, and only the admin can record a collection. That is the gap.

## Goals

1. The site user records a **certificate** without typing a date: they pick the
   period (half + month + year), and the system turns it into a date.
2. The site user records a **collection** (the last letter): its date, the amount
   paid in it, their own cumulative figure, and a scan of the letter.
3. Each form takes the user's **declared cumulative** figure — the number printed
   on the paper — and shows the **system's computed** figure beside it, read-only.
4. The difference between the two becomes a **variance report for the admin on the
   review page**, visible before they sign. Never a block, always a warning.
5. The sheet's numbers stay the authoritative basis: the declared figure is
   recorded as what the paper says, and never feeds any total the app computes.
6. A site user can only ever touch their own site. Isolation stays in RLS, tested
   with pgTAP, exactly as everything else in this project.

## Non-goals

- **Changing how a total is computed.** `public.site_cumulative_totals` already
  produces the workbook's CF, CG and CF − CG. Nothing here alters that function's
  arithmetic, and the declared figures are never summed into it.
- **Letting the site user choose a collection bucket.** The six buckets are the
  owner's accounting vocabulary, not the site's.
- **Letting the site user edit or delete a collection.** See "My calls" below.
- **Reconciling the workbook's CE against CF − CG** (33,539.37 apart). Answered on
  28 Nov 2026: the authoritative remaining is `CF − CG`, with no minimum claim
  ("لا يوجد حد ادنى من المطالبه"), so the gap is a hand-typed error in the sheet,
  not a business rule. Correcting the sheet is not this app's job.
- **Excel import.** P8 stays locked. The workbook never enters the repository.

## Anti-goals — this change has failed, even if it works, if

- A certificate's `certificate_date` stops matching its `period_year/month/half`,
  because the Storage path and the one-per-period unique index both depend on
  that agreement.
- A declared figure ever reaches a dashboard total, a grand total, or a report
  that the owner reads as the app's own arithmetic.
- A site user can write a row for a site that is not theirs, or write a bucket
  that counts as collected in a way the owner did not intend.
- The variance warning blocks a submission. The paper is the record; the owner
  decides what the difference means.

## Constraints found in the code (recon, 28 Nov 2026)

1. **The period picker needs no schema change.**
   `app/lib/features/certificates/domain/certificate_periods.dart` already holds
   `PeriodRef {year, month, half}` and `recentPeriods(DateTime now, {count = 24})`,
   newest first, half 1 = days 1–15, half 2 = day 16 onward, pure.
   `supabase/migrations/20261123081000_certificates.sql` derives
   `period_year/period_month/period_half` as `generated always as (...) stored`
   from `certificate_date`, and
   `supabase/migrations/20261123083946_attachments.sql`'s
   `private.attachment_path_matches` compares the Storage path's segments against
   those generated columns. So the picker must produce a `certificate_date`, not
   replace it.
2. **Collections are admin-only today.** `site_collections_insert_admin` and
   `site_collections_update_admin` in
   `supabase/migrations/20261125191500_cumulative_tables.sql` are both
   `(select private.is_admin())`; a site user holds SELECT and nothing else.
   `CumulativeRepository.addCollection` is documented "Admin only".
   Letting the site user record one needs a new migration and new pgTAP tests.
3. **The letter attachment has no home.** `public.attachments.certificate_id` is
   `not null`, and `public.attachment_kind` is the enum `('initial','signed')`.
   Nothing in the schema can hold a file that belongs to a collection.
4. **Both computed figures already exist.** `public.site_cumulative_totals`
   returns `tests_total` (the workbook's CF) and `collected_total` (CG) per site,
   as text, computed in PostgreSQL. The owner's "اجمالي المتحصل من كولوم CG" is
   exactly `collected_total`; `docs/PROJECT_PLAN.md:146` records
   `CG = إجمالي المحصل = CA + BZ + BY + E + D`.
5. **The certificates grant is column-scoped.**
   `grant insert (site_id, certificate_date, amount, notes) on public.certificates
   to authenticated` — a new column the site user writes must be added to that
   grant, or the insert fails with a permission error and not an RLS one.
6. **The guard trigger blocks admin value edits.**
   `private.guard_certificate_update` raises `admin_cannot_edit_values` for any
   admin update of a certificate, and `certificate_locked` once the status leaves
   draft/returned. The declared figure inherits both, which is what we want: the
   site's declared number is the site's, and it freezes when the paper is filed.

## Approaches considered

The question that mattered was: once the site user types their own cumulative
figure, which number is the truth — theirs, or the one the database computes?

**(أ) The system's figure only.** Do not take a declared total at all; show the
computed `tests_total` / `collected_total` read-only and let the user check it
against the paper themselves.
*Trades off:* nothing new to store, nothing to reconcile, and no risk of a wrong
number reaching a report. But the paper's figure is then lost, and the owner
cannot see where a site's arithmetic diverges from theirs — which is the thing
they do manually today.

**(ب) The user's figure only.** Store the declared total and show it as the site's
cumulative figure.
*Trades off:* faithful to the paper and no reconciliation UI at all, but it makes
the app's number only as good as the weakest site's arithmetic, and the owner
said plainly the sheet's numbers are the basis.

**(ج) Both, with the difference made visible.** Store the declared figure as what
the paper says; compute the system's figure as today; show them side by side in
the form; and turn a non-zero difference into a warning in the form and a report
on the admin's review page, before signing. — **the owner picked this.**
*Trades off:* one more column per form and a variance widget to build, in return
for the paper being preserved with the number actually printed on it, and the
owner seeing the disagreement at review time instead of discovering it later.

**The workbook settles this independently.** Read on 28 Nov 2026 with the owner's
permission, sheet `2025` already carries the mechanism approach (ج) describes:
column `CH` is headed **"المحصل طبقا لجواابات الموقع"** — collected according to
the site's letters — and column `CI` is **"الفرق (الاداره - الجوابات)"**, the
variance between the administration's figure and the letters'. `CI = CG − CH`
(verified on row 16: 2,627,255.26 − (−81,981.16) = 2,709,236.42 = `CI16`). So the
declared figure and its variance are not new product ideas; they are two columns
the sheet reserved and never filled in (`CH` is `0` or empty on every row). This
change automates a column that already exists on paper.

## The owner's answers that shape this design (28 Nov 2026)

Each item is the owner's own words, then what it does to this design. The full set
is in `docs/OPEN_QUESTIONS.md`.

1. **Two cumulative tests totals, not one** (Q29, the question that was blocking):
   "يظهرلى الاتنين، يظهرهالى مره شامله المراجعه ومره غير شامله المراجعه". The app
   shows both an inclusive total (approved + under review) and an approved-only
   total. **My call, open to correction:** the figure a site declares is compared
   against the **inclusive** total, because that is the counterpart of the number on
   the site's own paper — a site counts what it sent, not what has been signed.
   The approved-only total is the owner's official figure. Producing the second
   total changes `public.site_cumulative_totals`, which this design had listed as
   untouched; that change belongs to the dashboard task of P6 and is a dependency
   of the variance row here, not part of the entry page itself.
2. **The collected total keeps the shape already built** (Q31): "ياخد المحصل من
   الكولمن اللى قولتلك عليه اللى هو شامل المتحصلات 1 و 2 و 3، وزود عليهم كل شهر
   الجديد". No فائض عام bucket is modelled at all. Collected = the opening balance
   taken from column `CG` at the cutoff (which already bundles `BY` + `BZ` + `CA`)
   plus every collection the app records after it. This confirms the implementation
   as it stands rather than changing it.
3. **Remaining is a plain signed subtraction** (Q28 and Q3): "انا عايز يجبلى
   المتبقى اللى هو اجمالى الاختبارات ناقص المحصل", and no minimum claim. No
   clamping to zero, no "فائض" tag. The negative values in the sheet were an
   artefact of the surplus column.
4. **The attachment is mandatory** (Q22): "معنديش مانع" to requiring one. The
   collections form cannot be saved without a letter scan, and a certificate cannot
   be submitted for review without its certificate scan.
5. **Deleting anything needs the owner's permission** (Q21): "علشان يحذف حاجه لازم
   ياخد برميشن منى". This reverses what P4 shipped — a site user could soft-delete
   an attachment while the certificate was draft or returned — and it extends to the
   certificate itself, superseding Q13. So "My calls" item 3 below (the site user
   records but does not edit) is the owner's rule now rather than my call, and it
   applies to attachments as well.
6. **The site user sees totals only; the admin sees the detail** (Q6): "بالنسبه
   لليوزر تظهرله اجمالى فقط، بالنسبه للادمن تظهرله تفصيلى". This settles the open
   builder question at the end of this document: the collections tab shows the site
   user their totals and no receipt list. The per-receipt detail is an admin screen.
7. **Real due dates exist** (Q26): "لو الشهاده اترفعت متأخره عن يوم 3 او يوم 18 فى
   الشهر يدينى زى معلومه". Half 1 (1:15) is due by day 18 of the same month; half 2
   (16:end) by day 3 of the next month. It is information for the owner, never a
   block, so the entry page does not refuse a late upload.
8. **Order and search by site name** (Q27 and Q24): "البحث باسم الموقع".

## The design

### 1. The period picker (الاختبارات)

Replace the `ListTile` + `showDatePicker` at
`app/lib/features/certificates/presentation/pages/certificate_entry_page.dart:374`
with a single `DropdownButtonFormField<PeriodRef>` fed by
`recentPeriods(DateTime.now())`, newest first, labelled through l10n as
"١ : ١٥ نوفمبر ٢٠٢٦" / "١٦ : آخر الشهر نوفمبر ٢٠٢٦" — the owner's own phrasing.
`_pickDate` and the date `ListTile` go away.

The picked period becomes a canonical `certificate_date` before it reaches the
cubit: **day 1 for half 1, day 16 for half 2**. `period_half(d)` in the database
then regenerates exactly the picked half, the one-per-period unique index keeps
its meaning, and the Storage path segments keep matching. Every existing write
path (`createDraft`, `updateDraft`, `saveDraft`, `scheduleAutoSave`) keeps its
`DateTime` parameter untouched.

Reading back is the inverse: a certificate's stored `periodYear/Month/Half`
(already on the entity) selects the dropdown value. No date arithmetic in the UI.

**Consequence to state plainly:** saving an existing editable draft rewrites its
`certificate_date` to the canonical day of its period. Only `draft` and
`returned` rows can be written at all, so nothing filed is touched, and the
period itself never changes.

### 2. The declared cumulative figures

Two new nullable columns, both `numeric(18,2)` with `check (... >= 0)`:

- `public.certificates.declared_tests_total` — "اجمالي الاختبارات حتي تاريخه"
- `public.site_collections.declared_collected_total` — "اجمالي ما تم تحصيله"

Nullable because the paper does not always carry the figure, and because every
row already in the database predates it. Both are added to the relevant
`grant insert (...)` / `grant update (...)` column lists for `authenticated`.
Neither is ever read by `site_cumulative_totals`, `quality_grand_total` or
`site_collection_summary`, and a pgTAP test asserts the totals do not move when a
declared figure changes.

In the Dart layer each becomes a nullable `String?` on its entity — money stays a
string end to end, per `AGENTS.md`. Comparison happens in integer minor units
through the existing `amountToSignedMinorUnits` in
`app/lib/features/cumulative/domain/money_minor_units.dart`.

### 3. The variance

A small pure function, `app/lib/features/cumulative/domain/declared_variance.dart`:
given a declared string and a computed string it returns a sealed result —
`NoDeclaredFigure`, `Matches`, `Differs(signedMinorUnits)`, or `Unreadable` when
either string is not a number the database could have produced (the chart widgets
already take that defensive line, and a function-returned `text` can in principle
be anything). Integer arithmetic only; no `double` anywhere.

The computed side of the comparison is the **inclusive** cumulative tests total
(approved plus under review) for the certificate form, and `collected_total` for
the collections form — see item 1 of the owner answers above.

It is used in three places:

- **In each form**, under the declared field: the computed figure read-only, and
  when they differ, an inline warning naming the difference. Never a validator
  error, so it never stops a save or a submit.
- **On the admin review page**
  (`app/lib/features/certificates/presentation/pages/admin_certificate_page.dart`):
  a variance row in the certificate's detail, above the sign action, showing the
  site's declared figure, the system's figure, and the difference — so the owner
  sees it before they sign and not after.
- **Nowhere else.** No dashboard, no grand total, no report.

### 4. Collections for the site user

A new migration adds a site-scoped INSERT policy to `public.site_collections`,
beside the admin one that stays as it is:

```sql
create policy site_collections_insert_with_access
on public.site_collections for insert to authenticated
with check (
  (select private.has_site_access(site_id))
  and bucket = 'finance_authority'
  and amount > 0
);
```

RLS stays the gate — no new RPC, nothing `security definer`, and the rule is
declarative and testable. The admin policy keeps the full bucket vocabulary and
negative amounts (a returned receipt); the site user gets one bucket and positive
amounts only. `has_site_access(null)` is true for an admin, so the policy is
written against the row's own `site_id`, which is `not null`.

No UPDATE and no DELETE for the site user: history is never erased, and a
mistaken row is soft-deleted by the admin through the existing
`public.delete_site_collection(p_id, p_reason)`.

The letter number goes in the existing `reference` column; "تاريخ اخر جواب" is
`collected_on`; "المبلغ المدفوع في الجواب" is `amount`.

pgTAP, in a new `supabase/tests/` file, must assert: a site user can insert for
their own site; cannot for another site; cannot choose another bucket; cannot
insert a negative or zero amount; cannot update or delete any row; and an admin
is unaffected.

### 5. A home for the letter attachment

A new table, not a change to `public.attachments`:

```sql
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
```

with a `unique index ... (sha256) where deleted_at is null` mirroring the
certificate one, RLS enabled, SELECT and INSERT for a caller who has access to
the parent row's site, and no UPDATE or DELETE — the same shape as `attachments`.

**Mandatory, and never deleted by the site.** A collection row without a letter
scan is not accepted by the form (owner answer 4), and no delete affordance is
offered to the site user anywhere (owner answer 5). The soft-delete columns stay
for the admin path, which goes through the owner's permission.

**Storage.** The same private `certificates` bucket, under a path the existing
parser accepts unchanged: `private.path_site_id(name)` requires exactly five
segments, segment 1 a uuid, 2 four digits, 3 a month 1–12, 4 a half 1 or 2. So a
letter's object path is

```
site_id / year(collected_on) / month(collected_on) / half(collected_on) / unique_name
```

— the letter's own date in the period slots. The bucket's existing
`certificates_objects_select` / `_insert` policies then already cover it, with no
Storage migration at all, and `size_bytes` / `mime` keep matching the bucket's own
2 MB and three-type limits. A new check function,
`private.collection_attachment_path_matches(p_path, p_collection_id)`, mirrors
the certificate one against the collection's `collected_on`, so a path cannot be
attached to the wrong row.

**Why a new table and not a nullable `certificate_id`:** widening
`public.attachments` means changing a `not null` foreign key that the attachment
RLS policies, `private.attachment_path_matches`, the `attachment_kind` enum, the
repository, the cubit and eighteen pgTAP files all read as "an attachment belongs
to a certificate". The new table is purely additive: nothing that works today is
touched, at the cost of a second upload path in the app — mostly reuse, since the
picking, hashing and size checks are already factored out of the entry page.

### 6. The page

The entry page becomes two forms under one `TabBar`, Arabic RTL first:
**الاختبارات** and **التحصيلات**. The tests tab is today's form with the period
dropdown and the declared field added; the collections tab is new, and reuses
`app/lib/features/cumulative/presentation/widgets/collection_form.dart` where it
fits, with the bucket field hidden and fixed. Every string goes through
`app/lib/l10n/app_ar.arb` and `flutter gen-l10n`; nothing is hardcoded.

## My calls (the owner did not decide these; correct any of them)

1. **The canonical day.** Half 1 → day 1, half 2 → day 16. Any day inside the
   half would generate the same period columns; a fixed day makes the stored date
   predictable and the Storage path reproducible.
2. **The bucket for a site-recorded collection** is `finance_authority`
   ("شؤون مالية"), hidden from the site user. It is the first bucket in the
   owner's own sort order and it counts as collected.
   *Corrected after the builder check:* an earlier draft offered `under_review`
   as the alternative "until the owner confirms it". That was wrong —
   `collection_buckets` gives **both** `finance_authority` and `under_review`
   `counts_as_collected = true`, so moving the bucket would not keep an
   unconfirmed site figure out of `collected_total`. Keeping a site-recorded
   letter out of the authoritative total needs a different mechanism (a pending
   flag, or an admin confirmation step), which is **owner question 2** below.
3. **The site user records but does not edit.** No UPDATE or DELETE policy for
   them on `site_collections`, matching "history is never erased"; corrections go
   through the admin's existing soft delete.
4. **A new `collection_attachments` table** rather than widening
   `public.attachments` (reasoning above).
5. **The letter's Storage path uses the letter's own date** in the period
   segments, so the existing bucket policies and path parser need no change.
6. **The declared figure is nullable and optional.** A paper without the figure
   still gets recorded.
7. **The variance never blocks.** It is a warning in the form and a report at
   review; the owner decides what a difference means.
8. **Where the variance shows for the admin:** in the certificate's detail on the
   review page, above the sign action — not as a separate screen.

## What is left to the builder

- The exact l10n keys and Arabic wording of the period labels, the declared
  fields, and the variance warning.
- ~~Whether the collections tab lists the site's previous collections beneath its
  form.~~ **Answered by the owner (Q6):** no list for the site user — totals only.
  The per-receipt detail belongs to the admin.
- Migration filenames and ordering, per `supabase migration new`.
- Widget-test coverage per the project's existing patterns, test-first.

## Verification before this is called done

`dart format lib test`, `flutter analyze`, `flutter test`,
`bash supabase/tests/run_remote.sh`, with real output summarised in the report —
per `AGENTS.md`, nothing is claimed done without them.

## Settled by the builder check (answers now in this document)

An independent reviewer read this design on 28 Nov 2026. Five of its questions
the conversation and the code already answered, and the answers are recorded
here so the builder does not have to re-derive them:

1. **The canonical day is safe.** `PeriodRef` stores `{year, month, half}`; day 1
   and day 16 both fall inside their own half under
   `certificate_period_half(date)`, so no stored date can land in the wrong half.
2. **`private.has_site_access` already tests `is_active`**, so the new INSERT
   policy needs no extra activity check.
3. **The Storage path fits `private.path_site_id` unchanged** —
   `site_id/year/month/half/unique_name` keeps the site id in the first segment,
   which is all that parser reads.
4. **`audit_logs.action` is free text**, so a new action name for a collection
   attachment needs no enum migration.
5. **pgTAP test files need no registration** — `run_remote.sh` globs
   `database/*.test.sql`; a new file only needs a leading `begin;`.

**My call on the one minor point:** the `sha256` uniqueness on
`collection_attachments` is **global** (a partial unique index over live rows),
matching the `attachments` table rather than per-collection. Two letters with
byte-identical scans are a duplicate upload, not two documents.

## Open questions

**None blocking.** Q29 was blocking and is answered: both totals are shown, and
the declared figure is compared against the inclusive one. Q28, Q3, Q31, Q2, Q22,
Q21, Q14, Q25, Q6, Q26, Q27, Q24, Q23, Q8, Q9, Q10, Q1, Q7 and Q32 are all
answered too — see the owner answers section above and `docs/OPEN_QUESTIONS.md`.

Still open, and not in the way of this change:

- **Q5 — the certificate fields.** "هبعتلك مرفق بصوره الشهاده" — the image has not
  arrived. The fields stay as designed; if the image adds a field, that is another
  column, not another design.
- **Q30 — loading the opening balances** for the forty sites was left to me: manual
  entry per site from the admin screen now, bulk import in P8. The four sites with
  no opening balance (sheet rows 18, 42, 43, 44) start at zero, because they began
  after the cutoff.
- The four DEV actions still owed by the owner (the `INVITE_REDIRECT_URL` secret,
  leaked password protection, the SMTP decision, rotating the three seed users'
  passwords) do not touch this change.
