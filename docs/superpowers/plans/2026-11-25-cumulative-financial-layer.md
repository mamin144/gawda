# Cumulative financial quality layer — implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans
> (chosen: inline, same session, SDD ledger at
> `<repo-root>/.superpowers/sdd/2026-11-25-cumulative-financial-layer/progress.md`).
> REQUIRED SUB-SKILL: superpowers:test-driven-development for every task.
> REQUIRED SUB-SKILL: superpowers:systematic-debugging for any failure.
> REQUIRED SUB-SKILL: superpowers:verification-before-completion before any
> completion claim. Skills per phase: the P6 row of
> `docs/OPENCODE_PROMPT.md` ("Skills per phase") plus
> `supabase-postgres-best-practices`. One task at a time, commit per task,
> never claim a command passed without its real output.

**Goal:** the owner opens the app and sees, per site and in total,
إجمالي الاختبارات / إجمالي المحصل / المتبقي — cumulative, computed in
PostgreSQL, reproducing the source workbook and correct where the workbook is
not.

**Architecture:** three new tables (bucket reference data, receipts, per-site
opening balances), three read-only aggregate functions, and one Flutter
feature `cumulative` in the project's Clean Architecture layout. No money
arithmetic in Dart; every money value crosses the wire as `text`.

**Tech Stack:** PostgreSQL 15 / Supabase (migrations + pgTAP), Flutter 3.47.6,
`flutter_bloc` 9.1.1 Cubits, `fpdart` `Result<T>`, `freezed` 4,
`supabase_flutter` 2.18.3, `go_router` 18.1.4, `mocktail` + `bloc_test`.

**Spec:** `docs/superpowers/specs/2026-11-25-cumulative-financial-layer-design.md`

## Global Constraints

- Money is `numeric(18,2)` in PostgreSQL and `String` in Dart, end to end.
  Every function returns money as `text`; no aggregate function returns
  `numeric` (PostgREST serializes `numeric` as a JSON number — the P5 crash).
- Every total is a PostgreSQL sum. Dart never adds, subtracts or rounds money.
- Every new table has RLS enabled with pgTAP tests. Site isolation lives in
  RLS; the app never passes a site filter to enforce it.
- All aggregate functions are `security invoker` with `set search_path = ''`;
  execute is revoked from `public, anon` and granted to `authenticated`.
- Mutating RPCs follow the project pattern: `private.<name>` security definer
  does the work and audits through `private.write_audit`; `public.<name>` is a
  `security invoker` wrapper.
- Identifiers, comments and commits in English; every user-facing string in
  `app/lib/l10n/app_ar.arb`, Arabic, RTL. Run `flutter gen-l10n` after adding
  a key.
- `dart format` before `flutter analyze` (page width 100).
- Schema changes only through files in `supabase/migrations/`, applied with
  `supabase db push --remote --yes`. The Supabase MCP stays read-only.
- The source workbook and its per-site data never enter the repository.

## Review Focus

1. A site with an opening balance row but no certificates and no receipts
   must return its opening figures, not zeros, and a remainder of `0.00`.
2. A certificate or receipt dated exactly on `cutoff_date` is historical and
   must not be counted again (boundary is `>` cutoff, not `>=`).
3. A site with no opening balance row must still appear, with zeros, and with
   every certificate and receipt counted (no cutoff to exclude them).
4. A negative receipt (returned) must reduce the collected total rather than
   being rejected or ignored.
5. `quality_grand_total()` called by a site user must equal the sum of only
   the rows that user can see, never the whole table.

---

## File structure

**Database**
- Create: `supabase/migrations/<ts>_cumulative_tables.sql` — buckets, opening
  balances, collections, RLS, audit, soft-delete RPC.
- Create: `supabase/migrations/<ts>_cumulative_totals.sql` — the three
  aggregate functions and their grants.
- Create: `supabase/tests/14_cumulative_tables.sql` — tables, constraints, RLS.
- Create: `supabase/tests/15_cumulative_totals.sql` — the three formulas.

**App** (`app/lib/features/cumulative/`)
- `domain/entities/site_cumulative_total.dart`, `quality_grand_total.dart`,
  `collection_bucket.dart`, `site_collection.dart`,
  `site_opening_balance.dart`
- `domain/repositories/cumulative_repository.dart`
- `data/services/cumulative_service.dart`
- `data/repositories/cumulative_repository_impl.dart`
- `presentation/bloc/cumulative_dashboard_cubit.dart`,
  `site_finance_cubit.dart`
- `presentation/pages/cumulative_dashboard_page.dart`,
  `site_finance_page.dart`
- `presentation/widgets/grand_total_header.dart`,
  `site_totals_table.dart`, `opening_balance_form.dart`,
  `collection_form.dart`, `collections_list.dart`, `money_text.dart`
- Modify: `app/lib/core/router/app_router.dart`,
  `app/lib/features/admin/presentation/pages/admin_home_page.dart` (nav
  entry), `app/lib/features/home/...` site shell, `app/lib/l10n/app_ar.arb`

---

### Task 1: Tables, RLS and the receipt soft-delete RPC

**Files:**
- Create: `supabase/migrations/<ts>_cumulative_tables.sql`
- Test: `supabase/tests/14_cumulative_tables.sql`

**Interfaces:**
- Consumes: `public.sites`, `public.profiles`, `private.is_admin()`,
  `private.has_site_access(uuid)`, `private.set_updated_at()`,
  `private.write_audit(...)`, `tests.create_user`, `tests.act_as`.
- Produces: tables `public.collection_buckets`, `public.site_collections`,
  `public.site_opening_balances`; RPC
  `public.delete_site_collection(p_id uuid, p_reason text default null)
  returns public.site_collections`.

- [ ] **Step 1: Write the failing pgTAP file** `supabase/tests/14_cumulative_tables.sql`

Schema `t14` with `t14.id(name text)`, two sites (one archived), an admin, a
site user mapped to site 1 only. Assertions:

```
has_table('public','collection_buckets'); has_table('public','site_collections');
has_table('public','site_opening_balances');
-- RLS is on for all three (pg_class.relrowsecurity)
-- the six buckets are seeded, and exactly finance_authority, under_review,
--   supply_deposit have counts_as_collected = true
-- amount = 0 is rejected (check amount <> 0); a negative amount is accepted
-- settled_first + settled_second > works_to_cutoff is rejected
-- a second opening balance row for the same site is rejected (primary key)
-- an unknown bucket code is rejected (foreign key)
-- as a site user: select on site_collections returns own site's rows only
-- as a site user: insert into site_collections is denied (admin only)
-- as a site user: insert into site_opening_balances is denied
-- as an admin: delete_site_collection soft-deletes, writes an audit row with
--   entity 'site_collection', and a second call raises 'already_deleted'
-- a soft-deleted receipt is invisible to select (deleted_at is null policy)
-- no delete policy exists on any of the three tables
```

- [ ] **Step 2: Run it against DEV to verify it fails**

Run: `bash supabase/tests/run_remote.sh supabase/tests/14_cumulative_tables.sql`
Expected: FAIL — `relation "public.collection_buckets" does not exist`.

- [ ] **Step 3: Write the migration**

Three tables exactly as the spec's Schema section defines them, with the
seeded bucket rows (`finance_authority` / شؤون مالية,
`under_review` / تحت المراجعة, `supply_deposit` / إيداعات التموين,
`correction` / تسويات, `rejected_receipt` / إيصالات مرفوضة,
`surplus` / فائض عام; the first three count), `set_updated_at` triggers on
collections and opening balances, the partial index
`site_collections_site_date_idx on (site_id, collected_on) where deleted_at is
null`, the RLS policies the spec lists, and
`private.delete_site_collection` + its `public` wrapper following
`private.delete_certificate` in `20261123083117_transitions.sql:191` (admin
only, `for update` lock, `already_deleted`, `write_audit`).

- [ ] **Step 4: Push and run the test**

Run: `supabase db push --remote --yes` then
`bash supabase/tests/run_remote.sh supabase/tests/14_cumulative_tables.sql`
Expected: PASS, all tests ok.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations supabase/tests/14_cumulative_tables.sql
git commit -m "feat(db): collections, opening balances and bucket reference data"
```

---

### Task 2: The three cumulative functions

**Files:**
- Create: `supabase/migrations/<ts>_cumulative_totals.sql`
- Test: `supabase/tests/15_cumulative_totals.sql`

**Interfaces:**
- Consumes: Task 1's three tables; `public.certificates`, `public.sites`.
- Produces: `public.site_cumulative_totals(p_site_id uuid default null)`,
  `public.quality_grand_total()`,
  `public.site_collection_summary(p_site_id uuid)` — column lists exactly as
  the spec's Functions section gives them, every money column `text`.

- [ ] **Step 1: Write the failing pgTAP file** `supabase/tests/15_cumulative_totals.sql`

Schema `t15`. Fixtures, with every expected figure hand-computed in the file:

- site A: opening `cutoff_date 2098-12-31`, `works_to_cutoff 1000.00`,
  `settled_first 400.00`, `settled_second 100.00` (so `F = 500.00`);
  certificates after the cutoff: approved 300.00, approved 200.00,
  `in_review` 50.00, draft 7.00, soft-deleted approved 999.00; a certificate
  dated **on** the cutoff, approved 888.00; receipts after the cutoff:
  `finance_authority` 250.00, `under_review` 100.00, `supply_deposit` 50.00,
  `finance_authority` −20.00, `surplus` 1000.00, soft-deleted
  `finance_authority` 777.00; a receipt dated **on** the cutoff 666.00.
- site B: no opening row; one approved certificate 10.00, one
  `finance_authority` receipt 40.00 — so the remainder is −30.00.
- site C: archived, with data.
- site D: an opening row and nothing else.

Assertions:

```
-- site A: opening_settled 500.00, opening_unsettled 500.00,
--   tests_since_cutoff 500.00, tests_pending 50.00,
--   collected_since_cutoff 380.00, tests_total 1000.00,
--   collected_total 880.00, remaining 120.00
-- site B: all opening columns 0, tests_total 10.00, collected_total 40.00,
--   remaining -30.00   (negative, unclamped)
-- site D: tests_total = opening_settled, remaining 0.00
-- site C is absent (archived)
-- p_site_id narrows to one row
-- site_collection_summary(site A) lists six buckets with their totals and
--   counts_as_collected, surplus marked false and its 1000.00 excluded from
--   collected_since_cutoff above
-- quality_grand_total as admin: site_count 3, totals = the sum of A+B+D
-- as the site user mapped to site B only, with no argument passed:
--   site_cumulative_totals returns site B alone and quality_grand_total
--   equals site B's row
```

- [ ] **Step 2: Run it to verify it fails**

Run: `bash supabase/tests/run_remote.sh supabase/tests/15_cumulative_totals.sql`
Expected: FAIL — `function public.site_cumulative_totals(uuid) does not exist`.

- [ ] **Step 3: Write the migration**

`site_cumulative_totals`: `public.sites s` left joined to
`public.site_opening_balances b`, with two lateral or filtered aggregate
subqueries — certificates (`deleted_at is null`, `certificate_date >
coalesce(b.cutoff_date, '-infinity'::date)`, split by status into approved and
pending) and collections (`deleted_at is null`, `collected_on >
coalesce(b.cutoff_date, '-infinity'::date)`, joined to
`collection_buckets` on `counts_as_collected`). `where s.archived_at is null
and (p_site_id is null or s.id = p_site_id)`, `order by s.code`. Every money
expression wrapped `::text` after `coalesce(..., 0)`.

`quality_grand_total`: aggregates over
`public.site_cumulative_totals()` with `::numeric` casts inside the sums and
`::text` on the way out, so the grand total is one PostgreSQL sum of the same
rows the caller sees.

`site_collection_summary`: `collection_buckets` left joined to the site's live
receipts, ordered by `sort_order`, so a bucket with nothing still shows.

Index the collections aggregate needs beyond Task 1's: none — the partial
`(site_id, collected_on)` index already covers it. Add
`certificates_site_date_idx on public.certificates (site_id,
certificate_date) where deleted_at is null` for the certificate side.

- [ ] **Step 4: Push and run the test**

Run: `supabase db push --remote --yes` then
`bash supabase/tests/run_remote.sh supabase/tests/15_cumulative_totals.sql`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add supabase/migrations supabase/tests/15_cumulative_totals.sql
git commit -m "feat(db): cumulative tests, collected and remaining per site"
```

---

### Task 3: Whole pgTAP suite against DEV

**Files:** none (verification only).

- [ ] **Step 1: Run the whole suite in the background**

Run: `bash supabase/tests/run_remote.sh` (background — the full run exceeds
the 120 s foreground timeout; redirect to a file in the scratchpad and read
its tail).
Expected: `Files=16, Result: PASS`.

- [ ] **Step 2: If anything regressed, use systematic-debugging; do not
  weaken a test to make it pass.**

- [ ] **Step 3: Ledger the result** (no commit — nothing changed).

---

### Task 4: App data layer

**Files:**
- Create: `app/lib/features/cumulative/domain/entities/{site_cumulative_total,quality_grand_total,collection_bucket,site_collection,site_opening_balance}.dart`
- Create: `app/lib/features/cumulative/domain/repositories/cumulative_repository.dart`
- Create: `app/lib/features/cumulative/data/services/cumulative_service.dart`
- Create: `app/lib/features/cumulative/data/repositories/cumulative_repository_impl.dart`
- Test: `app/test/features/cumulative/data/cumulative_repository_impl_test.dart`
- Test: `app/test/features/cumulative/data/cumulative_money_parsing_test.dart`

**Interfaces:**
- Consumes: `Result<T>` / `AppFailure` (`app/lib/core/error/`),
  `mapExceptionToFailure`, the `_guard` pattern and
  `certificateAmountFromJson` in
  `app/lib/features/certificates/data/services/certificates_service.dart`.
- Produces:

```dart
class SiteCumulativeTotal {  // every money field is String
  final String siteId, siteCode, siteName;
  final String openingSettled, openingUnsettled;
  final String testsSinceCutoff, testsPending, collectedSinceCutoff;
  final String testsTotal, collectedTotal, remaining;
  bool get isOverpaid;       // remaining starts with '-'
}
class QualityGrandTotal {
  final int siteCount;
  final String testsTotal, collectedTotal, remaining, testsPending;
}
class CollectionBucketTotal {
  final String bucket, labelAr, bucketTotal;
  final bool countsAsCollected;
  final int receiptCount;
}
class SiteCollection {
  final String id, siteId, bucket, amount;
  final DateTime collectedOn;
  final String? reference, notes;
}
class SiteOpeningBalance {
  final String siteId, worksToCutoff, settledFirst, settledSecond;
  final DateTime cutoffDate;
  final String? sourceNote;
}

abstract class CumulativeRepository {
  Future<Result<List<SiteCumulativeTotal>>> siteTotals({String? siteId});
  Future<Result<QualityGrandTotal>> grandTotal();
  Future<Result<List<CollectionBucketTotal>>> collectionSummary(String siteId);
  Future<Result<List<CollectionBucket>>> buckets();
  Future<Result<SiteOpeningBalance?>> openingBalance(String siteId);
  Future<Result<SiteOpeningBalance>> saveOpeningBalance(SiteOpeningBalance input);
  Future<Result<List<SiteCollection>>> collections(String siteId);
  Future<Result<SiteCollection>> addCollection(SiteCollection input);
  Future<Result<void>> deleteCollection(String id, {String? reason});
}
```

- [ ] **Step 1: Write the failing tests**

With `mocktail` over the service: `siteTotals` maps rows to entities in order;
a `PostgrestException(code: '42501')` becomes `ForbiddenFailure`;
`grandTotal` on an empty project still yields one entity with `'0'` strings;
`isOverpaid` is true for `'-30.00'` and false for `'0.00'`; and the money
parser accepts both a JSON string and a JSON number (the P5 crash class) and
throws `FormatException` on anything else.

- [ ] **Step 2: Run them to verify they fail**

Run: `cd app && flutter test test/features/cumulative/`
Expected: FAIL — target of URI doesn't exist.

- [ ] **Step 3: Implement the entities, the service (`rpc` calls to the three
  functions plus table reads and writes) and the repository impl.**

The service reads money through the same `switch` the certificates service
uses, so a `numeric` that arrives as a JSON number is still accepted.

- [ ] **Step 4: Run the tests and the analyzer**

Run: `cd app && dart format . && flutter analyze && flutter test test/features/cumulative/`
Expected: 0 analyzer issues, all tests pass.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/cumulative app/test/features/cumulative
git commit -m "feat(app): cumulative totals data layer"
```

---

### Task 5: Admin cumulative dashboard

**Files:**
- Create: `app/lib/features/cumulative/presentation/bloc/cumulative_dashboard_cubit.dart`
- Create: `app/lib/features/cumulative/presentation/pages/cumulative_dashboard_page.dart`
- Create: `app/lib/features/cumulative/presentation/widgets/{grand_total_header,site_totals_table,money_text}.dart`
- Modify: `app/lib/core/router/app_router.dart` (add `/admin/cumulative`),
  the admin navigation, `app/lib/l10n/app_ar.arb`
- Test: `app/test/features/cumulative/presentation/cumulative_dashboard_cubit_test.dart`
- Test: `app/test/features/cumulative/presentation/cumulative_dashboard_page_test.dart`

**Interfaces:**
- Consumes: Task 4's repository; `LoadingView`, `ErrorView`, `EmptyView`,
  `kAdminListMaxWidth`, `AppSpacing`, `AppStatusColors`, `wrapLocalized`.
- Produces: `CumulativeDashboardCubit` with sealed states
  (`CumulativeInitial`, `CumulativeLoading`, `CumulativeLoaded(grandTotal,
  rows)`, `CumulativeFailed(failure)`) and `load()` / `refresh()`.

- [ ] **Step 1: Write the failing tests**

`bloc_test`: `load()` emits loading then loaded with both the grand total and
the rows; a failure on either call emits `CumulativeFailed`. Widget test:
`LoadingView` while loading, the three Arabic headings and the grand total
figures once loaded, a row's remainder shown with the overpaid marker when
negative, and `ErrorView` with a retry on failure.

- [ ] **Step 2: Run them to verify they fail**

Run: `cd app && flutter test test/features/cumulative/presentation/`
Expected: FAIL.

- [ ] **Step 3: Implement the cubit, the page and the widgets; add the ARB
  keys and run `flutter gen-l10n`.**

New ARB keys: `cumulativeTitle` (الجودة المالية التراكمية),
`totalTests` (إجمالي الاختبارات), `totalCollected` (إجمالي المحصل),
`totalRemaining` (المتبقي), `pendingTests` (قيد المراجعة),
`overpaidMarker` (محصل بالزيادة), `openingSettled` (مسدد سابق),
`openingUnsettled` (متبقي من الموازنة السابقة), `siteCount` (عدد المواقع).

Money is rendered by `MoneyText`, which groups the digits of the string it is
given and never parses it to a number.

- [ ] **Step 4: Run the tests and the analyzer**

Run: `cd app && dart format . && flutter analyze && flutter test`
Expected: 0 issues, whole suite green.

- [ ] **Step 5: Commit**

```bash
git add app/lib app/test
git commit -m "feat(app): admin cumulative financial dashboard"
```

---

### Task 6: Opening balance and collections entry (admin)

**Files:**
- Create: `app/lib/features/cumulative/presentation/bloc/site_finance_cubit.dart`
- Create: `app/lib/features/cumulative/presentation/pages/site_finance_page.dart`
- Create: `app/lib/features/cumulative/presentation/widgets/{opening_balance_form,collection_form,collections_list}.dart`
- Modify: `app/lib/core/router/app_router.dart` (`/admin/cumulative/:siteId`),
  `app/lib/l10n/app_ar.arb`
- Test: `app/test/features/cumulative/presentation/site_finance_cubit_test.dart`
- Test: `app/test/features/cumulative/presentation/site_finance_page_test.dart`

**Interfaces:**
- Consumes: Task 4's repository, Task 5's `MoneyText`.
- Produces: `SiteFinanceCubit` with `load(siteId)`,
  `saveOpening(SiteOpeningBalance)`, `addCollection(SiteCollection)`,
  `deleteCollection(String id, String? reason)`.

- [ ] **Step 1: Write the failing tests**

Cubit: `saveOpening` reloads the totals on success and emits the failure
unchanged on `ForbiddenFailure`; `addCollection` with a zero amount never
reaches the repository (client-side guard matching the `amount <> 0` check);
`deleteCollection` removes the row from the loaded state. Widget: the form
renders the four money fields and the date picker, rejects a non-numeric
amount with the Arabic validation message, and the bucket dropdown lists the
buckets from the database rather than a hardcoded list.

- [ ] **Step 2: Run them to verify they fail**

Run: `cd app && flutter test test/features/cumulative/presentation/site_finance_cubit_test.dart test/features/cumulative/presentation/site_finance_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement the cubit, the page, the three widgets and the ARB
  keys; run `flutter gen-l10n`.**

- [ ] **Step 4: Run the tests and the analyzer**

Run: `cd app && dart format . && flutter analyze && flutter test`
Expected: 0 issues, whole suite green.

- [ ] **Step 5: Commit**

```bash
git add app/lib app/test
git commit -m "feat(app): opening balance and collections entry per site"
```

---

### Task 7: Site-user cumulative card

**Files:**
- Modify: the `/site` shell page, `app/lib/l10n/app_ar.arb`
- Create: `app/lib/features/cumulative/presentation/widgets/site_cumulative_card.dart`
- Test: `app/test/features/cumulative/presentation/site_cumulative_card_test.dart`

**Interfaces:**
- Consumes: `CumulativeDashboardCubit` (Task 5) with **no** site argument —
  RLS scopes it.
- Produces: `SiteCumulativeCard`.

- [ ] **Step 1: Write the failing test**

The card shows the site user's own three numbers; it calls `siteTotals()` with
`siteId` null, proving the app passes no filter; with two rows returned it
renders both rather than assuming one.

- [ ] **Step 2: Run it to verify it fails**

Run: `cd app && flutter test test/features/cumulative/presentation/site_cumulative_card_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement the card and mount it on `/site`.**

- [ ] **Step 4: Run the tests and the analyzer**

Run: `cd app && dart format . && flutter analyze && flutter test`
Expected: 0 issues, whole suite green.

- [ ] **Step 5: Commit**

```bash
git add app/lib app/test
git commit -m "feat(app): site user sees their own cumulative figures"
```

---

### Task 8: Verification, documentation and final review

**Files:**
- Modify: `docs/OPEN_QUESTIONS.md` (add Q28, Q29, Q30 from the spec),
  `docs/PROJECT_PLAN.md` §7 (the deferred-entities note: `Payments` is now
  `site_collections`, `Budgets` stays deferred), `docs/SKILLS_LOG.md`

- [ ] **Step 1: Run every verification command and keep the real output**

Run: `cd app && flutter analyze`, `cd app && flutter test`,
`bash supabase/tests/run_remote.sh` (background),
`cd app && flutter build apk --debug`.
Expected: 0 analyzer issues; whole Dart suite green; `Files=16, Result: PASS`;
APK build succeeds.

- [ ] **Step 2: Check the DEV advisors**

Run the Supabase advisors (security, then performance) and fix anything the
new objects introduced. Expected: no new error- or warning-level advisory
attributable to this phase.

- [ ] **Step 3: Write the docs changes and the SKILLS LOG entry.**

- [ ] **Step 4: Commit**

```bash
git add docs
git commit -m "docs: cumulative layer questions Q28-Q30 and skills log"
```

- [ ] **Step 5: Final whole-branch review**

Build the review package from the merge base and review the whole branch with
a fresh reviewer on the most capable model, with this plan's Review Focus
section verbatim and a pointer to the ledger's `Ruling:` lines. Fix Critical
and Important findings in one pass, each with a test that failed first; ledger
the minors.
