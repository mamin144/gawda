# Site Entry Two Forms Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give the site user one entry page with two forms — الاختبارات (period, amount, declared cumulative tests, certificate scan) and التحصيلات (letter date, amount, declared cumulative collected, letter scan) — and show the admin the difference between what a site declares and what the database computes.

**Architecture:** The declared figures are two new nullable `numeric(18,2)` columns that no total reads, so the computed figures keep their current meaning. `public.site_cumulative_totals` gains a second tests total that includes certificates still under review; the variance compares the declared figure against that inclusive total in integer minor units. The site user gains an INSERT-only path into `site_collections` plus a new `collection_attachments` table that mirrors `attachments`. No site-user deletion affordance survives this change.

**Tech Stack:** Flutter 3.47.6 / Dart 3.13.5, `flutter_bloc` 9.1.1 Cubit + sealed states, `go_router` 18.1.4, `supabase_flutter` 2.18.3, `fpdart` 1.2.0, `freezed` + `json_serializable`, `mocktail` + `bloc_test`; Postgres 17 on Supabase, pgTAP via `bash supabase/tests/run_remote.sh`.

**Spec:** `docs/superpowers/specs/2026-11-28-site-entry-two-forms-design.md`

## Global Constraints

- Money is never a `double`. Every money value is exact decimal `String` in Dart, `numeric(18,2)` in Postgres, and every money column leaves PostgREST cast `::text`. Totals are computed in PostgreSQL.
- Comparisons of money happen in integer minor units through `amountToSignedMinorUnits` (`app/lib/features/cumulative/domain/money_minor_units.dart`). Rounding is to the piastre.
- Code, identifiers, comments and commit messages in English. Every user-facing string in Arabic through `app/lib/l10n/app_ar.arb` then `flutter gen-l10n`. Never a hardcoded string. Digits are Western `0-9`.
- Schema changes only through new files made with `supabase migration new`. The Supabase MCP stays read-only. No destructive command against the remote database.
- Every table has RLS enabled and a pgTAP test. Never `user_metadata` for authorization. New policies name their role with `TO authenticated` and carry an ownership predicate.
- A new pgTAP file lives at `supabase/tests/database/NN_<name>.test.sql`, starts with `begin;` as its first SQL statement, then `\set tests_in_transaction true` and `\ir _helpers.sql`, declares `select plan(N);` whose N equals the number of assertions, and ends `select * from finish(); rollback;`. The runner globs the directory, so no registration step. Next free numbers are 17 onward.
- New migration filenames must sort after `20261126091500`.
- `declared_tests_total` and `declared_collected_total` are read by no total. `public.site_cumulative_totals`, `public.quality_grand_total` and `public.site_collection_summary` never reference them.
- Attachment limits, unchanged: 2097152 bytes (`maxAttachmentBytes`), mime in `application/pdf`, `image/jpeg`, `image/png`, `sha256` lowercase hex 64, storage path exactly five segments `site_id/YYYY/M/{1|2}/name`.
- The site user may not delete anything (owner ruling, 28 Nov 2026: "علشان يحذف حاجه لازم ياخد برميشن منى"). Deletion remains an admin path.
- An attachment is mandatory: a collection cannot be recorded without a letter scan, and a certificate cannot be submitted without its certificate scan.
- The variance is information. It never fails a validator and never blocks a save.
- Due days 18 (half 1, same month) and 3 (half 2, next month) are information only; out of scope for this plan.
- `dart format lib test` (page width 100), `flutter analyze`, `flutter test` must be clean before any task is called done.

## Review Focus

Five inputs the spec implies and no task's happy path exercises, each pinned to the task that owns the code:

1. **A declared figure typed with grouping separators or Arabic-Indic digits** ("١٢٣٤" or "1,234.00"). `amountToSignedMinorUnits` throws `FormatException`; the variance must become `Unreadable`, not an uncaught throw. — Task 7, step 1.
2. **The same amount written differently** ("1000" against "1000.00", "0" against "0.00"). These must compare equal, or every site sees a permanent warning. — Task 7, step 1.
3. **An editable draft whose stored period is outside the 24 periods the dropdown offers.** `DropdownButtonFormField` asserts when `initialValue` matches no item. The picker must widen its list to include the stored period. — Task 8, step 1.
4. **A letter scan that is byte-identical to one already uploaded** (same site re-submitting, or two sites with the same scan). The global live-row `sha256` unique index rejects it; the form must show `attachmentDuplicate`, never a raw Postgres message. — Task 9, step 5.
5. **A collection whose row inserts and whose attachment upload then fails.** The row would exist without its mandatory scan. The form must upload first and insert only on success. — Task 9, step 1.

---

### Task 1: Two cumulative tests totals

**Files:**
- Create: `supabase/migrations/<ts>_cumulative_totals_inclusive.sql`
- Create: `supabase/tests/database/17_cumulative_totals_inclusive.test.sql`
- Modify: `app/lib/features/cumulative/domain/entities/site_cumulative_total.dart`
- Modify: `app/lib/features/cumulative/domain/entities/quality_grand_total.dart`
- Modify: `app/lib/features/cumulative/data/repositories/cumulative_repository_impl.dart` (`_totalFromRow`, `_grandTotalFromRow`, `_emptyGrandTotal`)
- Test: `app/test/features/cumulative/data/cumulative_repository_impl_test.dart`

**Interfaces:**
- Consumes: nothing.
- Produces: `SiteCumulativeTotal.testsTotalInclusive` and `.remainingInclusive` (both `String`), `QualityGrandTotal.testsTotalInclusive` and `.remainingInclusive` (both `String`). SQL columns `tests_total_inclusive` and `remaining_inclusive` on both functions, both cast `::text`.

- [ ] **Step 1: Write the failing pgTAP test**

`supabase/tests/database/17_cumulative_totals_inclusive.test.sql`, one site with an opening balance, one approved certificate and one certificate `in_review`, asserting:
- `site_cumulative_totals` returns a `tests_total_inclusive` column equal to `tests_total + tests_pending`;
- `remaining_inclusive = tests_total_inclusive - collected_total`, signed, with no clamping;
- `tests_total` and `remaining` are unchanged by the presence of the `in_review` row;
- `quality_grand_total` returns the same two columns, summed over visible sites;
- for a site with no pending certificate, `tests_total_inclusive = tests_total`.

- [ ] **Step 2: Run it to see it fail**

Run: `bash supabase/tests/run_remote.sh supabase/tests/database/17_cumulative_totals_inclusive.test.sql`
Expected: FAIL — column `tests_total_inclusive` does not exist.

- [ ] **Step 3: Write the migration**

`supabase migration new cumulative_totals_inclusive`. In it: `drop function public.site_cumulative_totals(uuid);` and `drop function public.quality_grand_total();`, then recreate both from `supabase/migrations/20261125193000_cumulative_totals.sql` with the two added columns, keeping every existing column, its order, its `::text` cast and the functions' `security invoker` / `set search_path = ''` settings and grants. The inclusive figures are derived from the columns already computed — no new scan of `certificates`.

- [ ] **Step 4: Apply it and run the test to see it pass**

Run: `supabase db push` then `bash supabase/tests/run_remote.sh supabase/tests/database/17_cumulative_totals_inclusive.test.sql`
Expected: PASS, planned count equals ok count.

- [ ] **Step 5: Write the failing Dart test**

In `app/test/features/cumulative/data/cumulative_repository_impl_test.dart`, add a row fixture carrying `tests_total_inclusive` and `remaining_inclusive` and assert `siteTotals()` and `grandTotal()` map them onto the new entity fields, and that the empty grand total reports `'0'` for both.

- [ ] **Step 6: Run it to see it fail, then add the fields**

Run: `cd app && flutter test test/features/cumulative/data/cumulative_repository_impl_test.dart`
Then add `required String testsTotalInclusive` and `required String remainingInclusive` to both `@freezed` entities, read them in `_totalFromRow` / `_grandTotalFromRow` through `cumulativeMoneyFromJson`, extend `_emptyGrandTotal`, and run `dart run build_runner build --delete-conflicting-outputs`.

- [ ] **Step 7: Run the suite**

Run: `cd app && dart format lib test && flutter analyze && flutter test`
Expected: analyze clean, all tests pass. Existing construction sites of both entities must be updated.

- [ ] **Step 8: Commit**

```bash
git add supabase/migrations supabase/tests/database/17_cumulative_totals_inclusive.test.sql app/lib app/test
git commit -F -
```
Body: `feat(cumulative): report tests totals with and without certificates under review` plus the owner ruling in one line.

---

### Task 2: The declared figures, their columns and their grants

**Files:**
- Create: `supabase/migrations/<ts>_declared_figures.sql`
- Create: `supabase/tests/database/18_declared_figures.test.sql`

**Interfaces:**
- Consumes: Task 1 (the totals must already be in their final shape before a test asserts they ignore these columns).
- Produces: `public.certificates.declared_tests_total numeric(18,2) null check (>= 0)` and `public.site_collections.declared_collected_total numeric(18,2) null check (>= 0)`, both insertable and updatable by `authenticated` through the column-scoped grants.

- [ ] **Step 1: Write the failing pgTAP test**

`supabase/tests/database/18_declared_figures.test.sql` asserting:
- both columns exist, are nullable and are `numeric`;
- a negative value is rejected on each table;
- `null` is accepted on each table;
- a site user may set `declared_tests_total` when inserting their own draft and may update it while the certificate is a draft;
- `site_cumulative_totals`, `quality_grand_total` and `site_collection_summary` return identical figures before and after a declared value is written (the totals do not move).

- [ ] **Step 2: Run it to see it fail**

Run: `bash supabase/tests/run_remote.sh supabase/tests/database/18_declared_figures.test.sql`
Expected: FAIL — column does not exist.

- [ ] **Step 3: Write the migration**

`supabase migration new declared_figures`. Two `alter table ... add column`, each with its check constraint and a comment naming the owner ruling. Then extend the two grant lists from `supabase/migrations/20261123081000_certificates.sql` — `grant insert (site_id, certificate_date, amount, notes, declared_tests_total)` and `grant update (certificate_date, amount, notes, declared_tests_total) on table public.certificates to authenticated` — and add `declared_collected_total` to the `site_collections` insert grant in `supabase/migrations/20261125191500_cumulative_tables.sql`. Re-issue the whole grant, since a column-scoped grant is additive but must name every column the app writes.

- [ ] **Step 4: Apply and run to see it pass**

Run: `supabase db push` then `bash supabase/tests/run_remote.sh supabase/tests/database/18_declared_figures.test.sql`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations supabase/tests/database/18_declared_figures.test.sql
git commit -F -
```
Body: `feat(db): record the figures a site declares beside the computed totals`.

---

### Task 3: The site user records a collection

**Files:**
- Create: `supabase/migrations/<ts>_site_collections_site_insert.sql`
- Create: `supabase/tests/database/19_site_collections_site_insert.test.sql`

**Interfaces:**
- Consumes: Task 2 (`declared_collected_total` must be insertable).
- Produces: policy `site_collections_insert_with_access` on `public.site_collections`.

- [ ] **Step 1: Write the failing pgTAP test**

`supabase/tests/database/19_site_collections_site_insert.test.sql` asserting, as a site user with access to site 1 only:
- inserting a `finance_authority` row for site 1 with a positive amount succeeds;
- the same for site 2 is refused;
- a bucket other than `finance_authority` is refused;
- amount `0` is refused and a negative amount is refused;
- `update` on an own row is refused and `delete` on an own row is refused;
- an admin may still insert into any bucket for any site (the existing policy is unaffected).

- [ ] **Step 2: Run it to see it fail**

Run: `bash supabase/tests/run_remote.sh supabase/tests/database/19_site_collections_site_insert.test.sql`
Expected: FAIL — the site-user insert is refused.

- [ ] **Step 3: Write the migration**

`supabase migration new site_collections_site_insert`, containing exactly the policy quoted in the spec (section 4), with `to authenticated`, `(select private.has_site_access(site_id))`, `bucket = 'finance_authority'` and `amount > 0`. No UPDATE or DELETE policy is added: a correction goes through `public.delete_site_collection(p_id, p_reason)`, which is admin-only.

- [ ] **Step 4: Apply and run to see it pass**

Run: `supabase db push` then `bash supabase/tests/run_remote.sh supabase/tests/database/19_site_collections_site_insert.test.sql`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations supabase/tests/database/19_site_collections_site_insert.test.sql
git commit -F -
```
Body: `feat(db): let a site record its own collection receipts`.

---

### Task 4: A home for the letter attachment

**Files:**
- Create: `supabase/migrations/<ts>_collection_attachments.sql`
- Create: `supabase/tests/database/20_collection_attachments.test.sql`

**Interfaces:**
- Consumes: Task 3 (a site user must be able to own a collection row to attach to).
- Produces: table `public.collection_attachments`, function `private.collection_attachment_path_matches(p_path text, p_collection_id uuid) returns boolean`.

- [ ] **Step 1: Write the failing pgTAP test**

`supabase/tests/database/20_collection_attachments.test.sql` asserting:
- the table exists and RLS is enabled;
- a site user may insert a row for their own collection and may select it back;
- a row for another site's collection is refused;
- a path whose first segment is not the collection's site is refused by `private.collection_attachment_path_matches`, and a path with four or six segments is refused;
- a second live row with the same `sha256` is refused, and one whose original was soft-deleted is accepted;
- `size_bytes` of 0 and of 2097153 are refused;
- a mime outside the three allowed values is refused;
- `update` and `delete` by the site user are refused.

- [ ] **Step 2: Run it to see it fail**

Run: `bash supabase/tests/run_remote.sh supabase/tests/database/20_collection_attachments.test.sql`
Expected: FAIL — relation does not exist.

- [ ] **Step 3: Write the migration**

`supabase migration new collection_attachments`. Use `supabase/migrations/20261123083946_attachments.sql` as the template: the DDL quoted in the spec (section 5), the partial unique index on `sha256 where deleted_at is null`, `revoke all ... from public, anon, authenticated, service_role`, `grant select` and a column-scoped `grant insert`, SELECT and INSERT policies only, and `private.collection_attachment_path_matches` declared `language sql stable security invoker set search_path = ''` requiring `cardinality(seg) = 5` with the first segment equal to the collection's `site_id`. The storage bucket and its two object policies are untouched: the path keeps the five-segment shape `private.path_site_id` already validates, with the year, month and half taken from the collection's `collected_on`.

- [ ] **Step 4: Apply and run to see it pass**

Run: `supabase db push` then `bash supabase/tests/run_remote.sh supabase/tests/database/20_collection_attachments.test.sql`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations supabase/tests/database/20_collection_attachments.test.sql
git commit -F -
```
Body: `feat(db): store the letter scan behind each collection receipt`.

---

### Task 5: The declared tests total through the certificate layer

**Files:**
- Modify: `app/lib/features/certificates/data/models/certificate_row.dart`
- Modify: `app/lib/features/certificates/data/services/certificates_service.dart` (`certColumns`)
- Modify: `app/lib/features/certificates/data/repositories/certificates_repository_impl.dart` (the `createDraft` and `updateDraft` value maps)
- Modify: `app/lib/features/certificates/domain/entities/certificate.dart`
- Modify: `app/lib/features/certificates/domain/repositories/certificates_repository.dart`
- Modify: `app/lib/features/certificates/presentation/bloc/certificate_cubit.dart`
- Test: `app/test/features/certificates/data/certificates_repository_impl_test.dart`, `app/test/features/certificates/presentation/certificate_cubit_test.dart`

**Interfaces:**
- Consumes: Task 2 (the column and its grants).
- Produces:
  - `Certificate.declaredTestsTotal` → `String?`
  - `CertificatesRepository.createDraft({required String siteId, required DateTime certificateDate, required String amount, String? notes, String? declaredTestsTotal})`
  - `CertificatesRepository.updateDraft(String id, {DateTime? certificateDate, String? amount, String? notes, String? declaredTestsTotal})`
  - `CertificateCubit.saveDraft({required String? siteId, required DateTime date, required String amount, String? notes, String? declaredTestsTotal})` and the same added optional parameter on `scheduleAutoSave`.

- [ ] **Step 1: Write the failing tests**

Repository test: a row whose `declared_tests_total` is the JSON number `1234.5` maps to the `String` `'1234.50'`; a row where it is `null` maps to `null`; `createDraft` with a declared total posts the key `declared_tests_total`, and without one omits the key entirely rather than posting `null`. Cubit test: `saveDraft` with a declared total reaches `updateDraft` with it, and a second `saveDraft` with it unchanged still succeeds.

- [ ] **Step 2: Run them to see them fail**

Run: `cd app && flutter test test/features/certificates/data/certificates_repository_impl_test.dart test/features/certificates/presentation/certificate_cubit_test.dart`
Expected: FAIL — no such named parameter.

- [ ] **Step 3: Implement**

Add `declared_tests_total:declared_tests_total::text` to `certColumns`. Add `@JsonKey(name: 'declared_tests_total') @JsonKey(fromJson: nullableCertificateAmountFromJson) String? declaredTestsTotal` to `CertificateRow`, with a new top-level `String? nullableCertificateAmountFromJson(Object? value)` beside the existing converter that returns `null` for `null` and otherwise delegates to it. Thread the optional parameter through the signatures in the Interfaces block, adding the key to each value map only when non-null. Regenerate with `dart run build_runner build --delete-conflicting-outputs`.

- [ ] **Step 4: Run them to see them pass, then the suite**

Run: `cd app && dart format lib test && flutter analyze && flutter test`
Expected: analyze clean, all tests pass.

- [ ] **Step 5: Commit**

```bash
git add app/lib app/test
git commit -F -
```
Body: `feat(certificates): carry the declared cumulative tests total`.

---

### Task 6: The declared collected total and the letter attachment through the cumulative layer

**Files:**
- Modify: `app/lib/features/cumulative/domain/entities/site_collection.dart`
- Create: `app/lib/features/cumulative/domain/entities/collection_attachment.dart`
- Modify: `app/lib/features/cumulative/data/services/cumulative_service.dart` (`_collectionColumns`, three new methods)
- Modify: `app/lib/features/cumulative/data/repositories/cumulative_repository_impl.dart`
- Modify: `app/lib/features/cumulative/domain/repositories/cumulative_repository.dart`
- Test: `app/test/features/cumulative/data/cumulative_repository_impl_test.dart`

**Interfaces:**
- Consumes: Tasks 2, 3 and 4.
- Produces:
  - `SiteCollection.declaredCollectedTotal` → `String?`
  - `CollectionAttachment` (`@freezed`): `id`, `collectionId`, `storagePath`, `fileName`, `mime`, `sizeBytes` (`int`), `sha256`, `uploadedAt` (`DateTime`)
  - `CumulativeRepository.collectionAttachments(String collectionId)` → `Future<Result<List<CollectionAttachment>>>`
  - `CumulativeRepository.uploadCollectionAttachment({required String collectionId, required String storagePath, required List<int> bytes, required String fileName, required String mime, required String sha256Hex})` → `Future<Result<CollectionAttachment>>`
  - `CumulativeRepository.collectionAttachmentUrl(CollectionAttachment attachment)` → `Future<Result<String>>`, a 300-second signed URL, never cached
  - `buildCollectionStoragePath({required String siteId, required DateTime collectedOn, required String fileName, required String Function() newId})` in `app/lib/features/cumulative/domain/collection_files.dart`, producing the same five-segment shape as `buildStoragePath`

- [ ] **Step 1: Write the failing tests**

Path test: `buildCollectionStoragePath` for a letter dated 2026-11-20 under site `S` yields `S/2026/11/2/<id><ext>`, and one dated 2026-11-15 yields half `1`. Repository tests: `addCollection` posts `declared_collected_total` when set and omits the key when null; a collections row maps `declared_collected_total` to exact text or `null`; `uploadCollectionAttachment` uploads to the `certificates` bucket then inserts the row, and when the upload fails it does not insert; a duplicate-`sha256` Postgres error surfaces as the app failure the entry form maps to `attachmentDuplicate`.

- [ ] **Step 2: Run them to see them fail**

Run: `cd app && flutter test test/features/cumulative`
Expected: FAIL — undefined names.

- [ ] **Step 3: Implement**

Add `declared_collected_total:declared_collected_total::text` to `_collectionColumns` and the field to `SiteCollection` and `_collectionFromRow`. Add the three service methods against `collection_attachments` and the `certificates` storage bucket, reusing the existing `uploadFile` / `signedUrl` shape from `certificates_service.dart`. Regenerate the freezed files.

- [ ] **Step 4: Run them to see them pass, then the suite**

Run: `cd app && dart format lib test && flutter analyze && flutter test`

- [ ] **Step 5: Commit**

```bash
git add app/lib app/test
git commit -F -
```
Body: `feat(cumulative): carry the declared collected total and the letter scan`.

---

### Task 7: The variance

**Files:**
- Create: `app/lib/features/cumulative/domain/declared_variance.dart`
- Test: `app/test/features/cumulative/domain/declared_variance_test.dart`

**Interfaces:**
- Consumes: `amountToSignedMinorUnits` from `app/lib/features/cumulative/domain/money_minor_units.dart`.
- Produces:
  ```dart
  sealed class DeclaredVariance { const DeclaredVariance(); }
  final class NoDeclaredFigure extends DeclaredVariance { const NoDeclaredFigure(); }
  final class Matches extends DeclaredVariance { const Matches(); }
  final class Differs extends DeclaredVariance {
    const Differs(this.signedMinorUnits);
    final int signedMinorUnits; // declared - computed
  }
  final class Unreadable extends DeclaredVariance { const Unreadable(); }

  DeclaredVariance declaredVariance({required String? declared, required String computed});
  ```

- [ ] **Step 1: Write the failing test**

`declaredVariance` returns: `NoDeclaredFigure` for `null` and for `''`; `Matches` for `'1000'` against `'1000.00'` and for `'0'` against `'0.00'`; `Differs(2500)` for `'1025.00'` against `'1000.00'` and `Differs(-2500)` for `'975.00'` against `'1000.00'`; `Unreadable` for `'1,000.00'`, for `'١٢٣٤'`, for `'abc'` and for `'10.005'`; `Unreadable` when the computed side itself is unparsable. **Review Focus 1 and 2.**

- [ ] **Step 2: Run it to see it fail**

Run: `cd app && flutter test test/features/cumulative/domain/declared_variance_test.dart`
Expected: FAIL — `declared_variance.dart` does not exist.

- [ ] **Step 3: Implement `declaredVariance` in `app/lib/features/cumulative/domain/declared_variance.dart`**

Integer arithmetic only, both `FormatException`s caught and turned into `Unreadable`. No `double` anywhere, no `num.parse`.

- [ ] **Step 4: Run it to see it pass**

Run: `cd app && flutter test test/features/cumulative/domain/declared_variance_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/cumulative/domain/declared_variance.dart app/test/features/cumulative/domain/declared_variance_test.dart
git commit -F -
```
Body: `feat(cumulative): compare a declared figure against the computed one`.

---

### Task 8: The period picker

**Files:**
- Create: `app/lib/features/certificates/presentation/widgets/period_picker.dart`
- Modify: `app/lib/l10n/app_ar.arb`
- Modify: `app/lib/features/certificates/presentation/certificate_labels.dart`
- Test: `app/test/features/certificates/presentation/widgets/period_picker_test.dart`

**Interfaces:**
- Consumes: `PeriodRef` and `recentPeriods(DateTime now, {int count = 24})` from `app/lib/features/certificates/domain/certificate_periods.dart`.
- Produces:
  - `const kPeriodPickerKey = Key('period-picker');`
  - `class PeriodPicker extends StatelessWidget` with `PeriodPicker({super.key, required PeriodRef value, required ValueChanged<PeriodRef> onChanged, required DateTime now})`
  - `DateTime canonicalPeriodDate(PeriodRef period)` in `certificate_labels.dart` — day 1 for half 1, day 16 for half 2
  - `String periodPickerLabel(PeriodRef period, AppLocalizations l10n)` in `certificate_labels.dart`
  - New arb keys: `periodHalfFirstLabel` ("١ : ١٥ {month} {year}"), `periodHalfSecondLabel` ("١٦ : آخر الشهر {month} {year}"), `certificatePeriodPicker` ("فترة الشهادة"), and twelve `monthName1`…`monthName12`. `periodLabel` is left untouched — the admin filter bar and the admin certificate page both depend on its current text.

- [ ] **Step 1: Write the failing widget test**

The picker renders one item per recent period, newest first; the item for 2026-11 half 1 reads "١ : ١٥ نوفمبر 2026" and for half 2 "١٦ : آخر الشهر نوفمبر 2026"; selecting an item calls `onChanged` with that `PeriodRef`; `canonicalPeriodDate` gives day 1 and day 16. And: given `value` equal to a period two years before `now`, the picker still renders and shows it selected rather than asserting. **Review Focus 3.**

- [ ] **Step 2: Run it to see it fail**

Run: `cd app && flutter test test/features/certificates/presentation/widgets/period_picker_test.dart`
Expected: FAIL — `period_picker.dart` does not exist.

- [ ] **Step 3: Implement**

A single `DropdownButtonFormField<PeriodRef>` following the precedent at `app/lib/features/certificates/presentation/widgets/certificate_filter_bar.dart:110-180` (`isExpanded: true`, `isDense: true`, `initialValue`). Build the item list as `recentPeriods(now)` and, when `value` is not in it, prepend `value` so the selection always has an item. Add the arb keys with the placeholder block pattern used by `periodLabel`, then `flutter gen-l10n`.

- [ ] **Step 4: Run it to see it pass**

Run: `cd app && flutter test test/features/certificates/presentation/widgets/period_picker_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib app/test
git commit -F -
```
Body: `feat(certificates): pick a certificate period instead of a date`.

---

### Task 9: The two forms

**Files:**
- Modify: `app/lib/features/certificates/presentation/pages/certificate_entry_page.dart` (the date `ListTile` and `_pickDate` at about :374 go away; the attachment remove button and the `certificateDelete` button are withdrawn)
- Modify: `app/lib/features/certificates/presentation/pages/site_shell.dart` (`_EntryTab`)
- Create: `app/lib/features/cumulative/presentation/pages/site_collection_entry_body.dart`
- Create: `app/lib/features/cumulative/presentation/bloc/site_collection_cubit.dart`
- Modify: `app/lib/features/certificates/presentation/certificate_labels.dart` (the `isEditableStatus` doc comment, which still says a site user may delete)
- Modify: `app/lib/l10n/app_ar.arb`
- Test: `app/test/features/certificates/presentation/certificate_entry_page_test.dart`, `app/test/features/cumulative/presentation/site_collection_entry_body_test.dart`, `app/test/features/certificates/presentation/site_shell_test.dart`

**Interfaces:**
- Consumes: Tasks 5, 6, 7, 8.
- Produces:
  - `SiteCollectionCubit(CumulativeRepository repo)` with sealed `SiteCollectionLoading` / `SiteCollectionLoaded({required String siteId, required List<CollectionBucket> buckets, required SiteCumulativeTotal totals, AppFailure? actionError, bool actionInFlight})` / `SiteCollectionError`, and `Future<bool> record({required DateTime collectedOn, required String amount, String? reference, required String? declaredCollectedTotal, required List<int> bytes, required String fileName, required String mime, required String sha256Hex})`
  - `const kTestsTabKey = Key('entry-tab-tests');` and `const kCollectionsTabKey = Key('entry-tab-collections');`
  - New arb keys: `entryTabTests` ("الاختبارات"), `entryTabCollections` ("التحصيلات"), `declaredTestsTotalLabel` ("إجمالي الاختبارات حتى تاريخه"), `declaredCollectedTotalLabel` ("إجمالي ما تم تحصيله"), `computedBySystemLabel` ("حسب النظام"), `declaredVarianceHint`, `letterDateLabel` ("تاريخ آخر جواب"), `letterAmountLabel` ("المبلغ المدفوع في الجواب"), `letterAttachmentLabel` ("مرفق الجواب"), `attachmentRequired` ("المرفق مطلوب"), `collectionRecorded`.

- [ ] **Step 1: Write the failing collections-form test**

The form shows the letter date, amount, declared total and a required attachment field; submitting with no attachment shows `attachmentRequired` and calls nothing on the repository; submitting with one uploads the scan **before** inserting the row, and when the upload fails no insert is attempted; the bucket is never shown and the recorded row carries `finance_authority`; the site's own `collectedTotal` is displayed and no receipt list is rendered. **Review Focus 5.**

- [ ] **Step 2: Run it to see it fail**

Run: `cd app && flutter test test/features/cumulative/presentation/site_collection_entry_body_test.dart`
Expected: FAIL — file does not exist.

- [ ] **Step 3: Implement the collections form and its cubit**

Reuse the field layout of `app/lib/features/cumulative/presentation/widgets/collection_form.dart` with the bucket dropdown removed and the bucket fixed. Validate mime, size and sha256 exactly as `_upload` in `certificate_entry_page.dart` does, build the path with `buildCollectionStoragePath`, upload, then insert.

- [ ] **Step 4: Run it to see it pass, then write the failing tests tab test**

The entry tab shows both tabs with the keys above; the tests tab shows the `PeriodPicker` and no date `ListTile`; it shows the declared tests field and, beside it, the computed inclusive total; a declared figure that differs shows the warning and the form still saves; a declared figure that is unreadable shows the warning and the form still saves; no attachment-remove button and no delete button appear in any status.

- [ ] **Step 5: Run it to see it fail, then implement the tests tab**

Replace the date `ListTile` with `PeriodPicker`, pass `canonicalPeriodDate(period)` into every write path, and select the picker from the loaded certificate's `periodYear/periodMonth/periodHalf`. Add the declared field, the computed figure and the inline variance warning from Task 7. Delete the two deletion affordances and correct the `isEditableStatus` doc comment. Wrap both bodies in a `TabBar` + `TabBarView` inside `_EntryTab`. A duplicate `sha256` from either upload path shows `attachmentDuplicate`. **Review Focus 4.**

- [ ] **Step 6: Run the suite**

Run: `cd app && dart format lib test && flutter analyze && flutter test`
Expected: analyze clean, all tests pass; existing entry-page tests that drove the date picker or the delete buttons are updated, not deleted, where the behaviour still exists.

- [ ] **Step 7: Commit**

```bash
git add app/lib app/test
git commit -F -
```
Body: `feat(site): one entry page with a tests form and a collections form`.

---

### Task 10: The variance on the admin review page

**Files:**
- Modify: `app/lib/features/certificates/presentation/bloc/admin_certificate_cubit.dart`
- Modify: `app/lib/features/certificates/presentation/pages/admin_certificate_page.dart` (the row goes into `_LoadedView`'s `ListView` immediately above the `_actions(context, cubit, busy)` call)
- Modify: `app/lib/l10n/app_ar.arb`
- Test: `app/test/features/certificates/presentation/admin_certificate_page_test.dart`

**Interfaces:**
- Consumes: Tasks 1, 5, 7.
- Produces: `AdminCertificateCubit(CertificatesRepository certs, SitesRepository sites, CumulativeRepository cumulative)`; `AdminCertificateLoaded.siteTotals` → `SiteCumulativeTotal?` (null when RLS hides it or the read fails); arb keys `declaredVarianceTitle`, `declaredVarianceMatches`, `declaredVarianceDiffers`, `declaredVarianceMissing`, `declaredVarianceUnreadable`.

- [ ] **Step 1: Write the failing test**

With a certificate carrying `declaredTestsTotal` `'1025.00'` and site totals whose `testsTotalInclusive` is `'1000.00'`, the page shows the declared figure, the computed figure and the signed difference, above the approve action; with equal figures it shows the match line; with `null` it shows the missing line; with site totals `null` it renders without the row and without throwing; the approve and return actions still work unchanged.

- [ ] **Step 2: Run it to see it fail**

Run: `cd app && flutter test test/features/certificates/presentation/admin_certificate_page_test.dart`
Expected: FAIL — the cubit takes two arguments.

- [ ] **Step 3: Implement**

Add the third constructor argument and read `cumulative.siteTotals(siteId: record.siteId)` inside `open`, tolerating a failure as `null`. Add the field to `AdminCertificateLoaded` and to its hand-written `==`, `hashCode` and `copyWith`. Add the row to `_LoadedView` using `declaredVariance`, and pass `context.read<CumulativeRepository>()` in the page's `BlocProvider`.

- [ ] **Step 4: Run it to see it pass, then the suite**

Run: `cd app && dart format lib test && flutter analyze && flutter test`

- [ ] **Step 5: Commit**

```bash
git add app/lib app/test
git commit -F -
```
Body: `feat(admin): show the gap between a declared total and the computed one`.

---

### Task 11: Verification

**Files:** none.

**Interfaces:** consumes every task.

- [ ] **Step 1: Run the full pgTAP suite**

Run, in the background (it exceeds 120 seconds): `bash supabase/tests/run_remote.sh`
Expected: `Result: PASS` with the file count at 21.

- [ ] **Step 2: Run the Dart verification set**

Run: `cd app && dart format lib test && flutter analyze && flutter test`
Expected: `No issues found!` and every test passing.

- [ ] **Step 3: Build the targets that exist**

Run: `cd app && flutter build apk --debug` and `cd app && flutter build web`
Expected: both succeed.

- [ ] **Step 4: Report**

Append to `docs/SKILLS_LOG.md` and write the phase report: SKILLS LOADED, what was built, the commands above with their real output summary, the tests added, deviations (none expected), and any new open question.

---

## Self-review

**1. Spec coverage.** Section 1 (period picker) → Task 8 and Task 9 step 5. Section 2 (declared columns) → Tasks 2, 5, 6. Section 3 (variance) → Tasks 7, 9, 10. Section 4 (collections for the site user) → Tasks 3, 9. Section 5 (letter attachment) → Tasks 4, 6, 9. Section 6 (the page) → Task 9. Owner answer 1 (two totals) → Task 1. Owner answer 5 (no site deletion) → Task 9 steps 5 and 6. Owner answer 6 (totals only for the site user) → Task 9 step 1. Owner answer 7 (due days) is explicitly out of scope and belongs to the P6 dashboard plan — recorded there, not here. No section is unclaimed.

**2. Step scan.** Every step names a command, a signature or a set of assertions. The only code block is the sealed class in Task 7, which later tasks switch over and so must match exactly.

**3. Type consistency.** `declaredTestsTotal` and `declaredCollectedTotal` are `String?` everywhere; `testsTotalInclusive` and `remainingInclusive` are `String` everywhere; `Differs.signedMinorUnits` is `int` and is produced in Task 7 and consumed in Tasks 9 and 10 under that name; `SiteCumulativeTotal` is the type passed into `AdminCertificateLoaded.siteTotals` and into `SiteCollectionLoaded.totals`.

**4. Review Focus.** All five lines have an owning step: 1 and 2 → Task 7 step 1; 3 → Task 8 step 1; 4 → Task 9 step 5; 5 → Task 9 step 1.

**5. Proportion.** Eleven tasks against a six-section spec, with signatures rather than bodies. The database half is four tasks because each is one migration with its own RLS test and a reviewer could reject any one of them alone.

## Execution handoff

Plan complete and saved to `docs/superpowers/plans/2026-11-28-site-entry-two-forms.md`.

For this plan I recommend **Subagent-driven**, because the eleven tasks hand each other exact interfaces (the inclusive total, the declared columns and their grants, the sealed `DeclaredVariance`), four of them change RLS on financial data where a shipped mistake either exposes another site's figures or silently refuses a save, and a fresh reviewer per task catches a wrong grant list before the next task builds on it.
