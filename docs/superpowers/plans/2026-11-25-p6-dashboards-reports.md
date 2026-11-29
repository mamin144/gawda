# P6 — Dashboards and reports with raw sums and CSV export

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans
> (chosen: inline, same session, SDD ledger at
> `<repo-root>/.superpowers/sdd/2026-11-25-p6-dashboards-reports/progress.md`).
> REQUIRED SUB-SKILL: superpowers:test-driven-development for every task.
> REQUIRED SUB-SKILL: superpowers:systematic-debugging for any failure.
> REQUIRED SUB-SKILL: superpowers:verification-before-completion before any
> completion claim. Skills per phase: `docs/OPENCODE_PROMPT.md` ("Skills per
> phase", row P6 = the P4 list plus `supabase-postgres-best-practices`). Work
> one task at a time, commit per task, never claim a command passed without
> its real output.

## Goal

An admin sees, for any half-month period, how many certificates sit in each
status, which sites still owe one, and the **raw sum of the amounts entered**
per site — and can take any of those lists away as a CSV. A site user sees the
same numbers for their own site only.

Concretely, after P6:

1. `/admin` stops being a welcome placeholder and becomes the dashboard: a
   status-count panel, a site-comparison table of raw sums, and a
   "تحتاج انتباه" list, all under one site + period filter;
2. every number on it is computed in PostgreSQL, never in Dart, and every
   money figure crosses the wire as `text`;
3. the site-comparison table and the admin records list each export to a CSV
   that opens correctly in Excel in Arabic;
4. `/site` shows the signed-in site user their own site's period totals, with
   the same functions and no client-side site filter — RLS does the scoping;
5. no cumulative total, "required from sites", budget or any other derived
   financial figure appears anywhere (gate G1).

## Amendment, 29 November 2026 — read this before anything below

The plan below was written on 25 November. Four owner rulings since then change
its ground; where this section and the original text disagree, **this section
wins**. The original text is kept for history.

**What changed, and why**

1. **Gate G1 is overridden** (owner, 28 November): the dashboard shows total
   tests, total collected, total remaining, the same three per site, and
   charts. Global Constraint 2, R8 (the "raw sums only" note) and Goal item 5
   are withdrawn. Nothing invented is added: no "required from sites", no
   budget arithmetic, no carry-over.
2. **`/admin` is already the cumulative dashboard** with hand-built charts
   (P6 Task 4A, done). Goal item 1's status panel, period comparison and
   "تحتاج انتباه" list are not a separate page: they become a **period section
   at the bottom of that dashboard** (Task 4B below). Charts are no longer out
   of scope; they are done.
3. **"متأخر" has real due days** (Q26): the first half (days 1–15) is due on
   the **18th of the same month**, the second half (16–end) on the **3rd of the
   next month**. Lateness is information for the owner and never blocks a
   submission. R4's "missing or draft for the period" definition is replaced
   by Task 2's `period_lateness`.
4. **Ordering and search are by site name** (Q27, Q24), not by code.

**Already done:** Task 1 (`20261125174359_p6_dashboard_aggregates.sql`,
`13_p6_dashboard`, PASS) and Task 4A (the cumulative dashboard at `/admin`).

**My calls (the owner did not decide these; each is a ledgered ruling):**

- C1 — Dates are compared in **Africa/Cairo** (`now() at time zone 'Africa/Cairo'`,
  `submitted_at at time zone 'Africa/Cairo'`): a certificate submitted at
  01:00 Cairo time on the 19th is late, though it is still the 18th in UTC.
- C2 — "Submitted late" reads the certificate's current `submitted_at`. A
  certificate returned and re-submitted after the due day therefore shows as
  late. Cost if wrong: a site that met the deadline once shows late after a
  return.
- C3 — A period whose due day has not passed is never late, even with nothing
  submitted.
- C4 — The period section has its own period and site filter, defaulting to
  the period that most recently fell due, because that is the one lateness
  can already say something about.
- C5 — The CSV exports are the cumulative site table (the five figures per
  site) and the records list. The period sums are on screen only.

### Task 2 (amended): lateness and name ordering in SQL, and the dashboard data layer

**Files:**
- Create: `supabase/migrations/<ts>_p6_period_lateness.sql` (`supabase migration new p6_period_lateness`)
- Create: `supabase/tests/database/22_p6_period_lateness.test.sql`
- Create: `app/lib/features/dashboard/domain/entities/dashboard_totals.dart`
- Create: `app/lib/features/dashboard/domain/repositories/dashboard_repository.dart`
- Create: `app/lib/features/dashboard/data/services/dashboard_service.dart`
- Create: `app/lib/features/dashboard/data/repositories/dashboard_repository_impl.dart`
- Test: `app/test/features/dashboard/dashboard_totals_test.dart`, `app/test/features/dashboard/dashboard_repository_test.dart`

**Interfaces:**
- Produces (SQL, all `stable` or `immutable`, `security invoker`, `set search_path = ''`, execute revoked from `public, anon`, granted to `authenticated`):
  - `public.period_due_date(p_year int, p_month int, p_half int) returns date` — `make_date(y, m, 18)` for half 1; the 3rd of the following month for half 2.
  - `public.period_lateness(p_year int, p_month int, p_half int) returns table (site_id uuid, site_code text, site_name text, due_on date, lateness text, submitted_at timestamptz, has_draft boolean)` — one row per active, non-archived site that is late for the period: `lateness = 'not_submitted'` when it has no live non-draft certificate and today (Cairo) is after `due_on`; `lateness = 'submitted_late'` when its live non-draft certificate's `submitted_at` (Cairo date) is after `due_on`. Ordered by `site_name`.
  - `public.certificate_period_sums(...)` re-created with `order by s.name, s.code`; signature, return type and grants unchanged.
- Produces (Dart): `SitePeriodTotal` and `StatusCount` exactly as in the original Task 2; `MissingCertificate` is replaced by
  ```dart
  enum Lateness { notSubmitted, submittedLate }
  final class PeriodLateness {
    final String siteId, siteCode, siteName;
    final DateTime dueOn;          // a date, read as UTC midnight
    final Lateness lateness;
    final DateTime? submittedAt;
    final bool hasDraft;
  }
  abstract interface class DashboardRepository {
    Future<Result<List<StatusCount>>> statusCounts(PeriodRef period, {String? siteId});
    Future<Result<List<SitePeriodTotal>>> sitePeriodTotals(PeriodRef period, {String? siteId});
    Future<Result<List<PeriodLateness>>> periodLateness(PeriodRef period);
  }
  ```

- [x] **Step 1: Write the failing pgTAP test** `22_p6_period_lateness` asserting: `period_due_date(2026, 11, 1) = '2026-11-18'`, `(2026, 11, 2) = '2026-12-03'`, `(2026, 12, 2) = '2027-01-03'`, `(2026, 2, 2) = '2026-03-03'`; for a period long past, a site with no certificate is `not_submitted`, a draft-only site is `not_submitted` with `has_draft`, a site submitted the day after the due day is `submitted_late`, a site submitted on the due day is absent; a period whose due day is in the future returns no row for a site with nothing; an archived site never appears; a site user sees only their own site's row; `certificate_period_sums` returns sites in name order; anon cannot execute either new function.
- [x] **Step 2: Run it to see it fail** — `bash supabase/tests/run_remote.sh supabase/tests/database/22_p6_period_lateness.test.sql`. Expected: FAIL, the functions do not exist.
- [x] **Step 3: Write the migration, push it** (`supabase db push --remote --include-all --yes`) **and run the test to see it pass.**
- [x] **Step 4: Write the failing Dart tests** — the original Task 2 Steps 1 and 3, with `PeriodLateness.fromJson` mapping both `lateness` strings, throwing on an unknown one, reading `due_on` as a date and `submitted_at` as nullable; the repository passes the period's three fields to `period_lateness`.
- [x] **Step 5: Implement the data layer; run the tests, then format, analyze and the suite.**
- [x] **Step 6: Commit** `feat(dashboard): lateness by due day and the period data layer`.

### Task 3: unchanged.

### Task 4B (replaces Task 4): the period section of the admin dashboard

**Files:**
- Create: `app/lib/features/dashboard/presentation/bloc/dashboard_cubit.dart`
- Create: `app/lib/features/dashboard/presentation/widgets/period_section.dart` (filter + `status_count_panel.dart` + `period_totals_table.dart` + `needs_attention_list.dart` beside it)
- Modify: `app/lib/features/cumulative/presentation/pages/cumulative_dashboard_page.dart` (the section is the last child of its list)
- Modify: `app/lib/app.dart`, `app/lib/main.dart`, `app/lib/l10n/app_ar.arb`, `app/test/app_test.dart`, `app/test/core/router/app_router_test.dart`
- Test: `app/test/features/dashboard/dashboard_cubit_test.dart`, `app/test/features/dashboard/period_section_test.dart`

**Interfaces:** the original Task 4 `DashboardCubit` and `DashboardLoaded`, with `missing` replaced by `List<PeriodLateness> late`, and its default period = the most recent period whose due day has passed (C4), computed in Dart from `recentPeriods(now)` by the same two due-day rules.

- [x] **Step 1: Write the failing cubit test** — the original Task 4 Step 1 cases, plus: with `now = DateTime(2026, 11, 20)` the default period is `PeriodRef(2026, 11, 1)` (due 18 November, passed); with `now = DateTime(2026, 11, 10)` it is `PeriodRef(2026, 10, 2)` (due 3 November).
- [x] **Step 2: Run it to see it fail; implement the cubit; run it to see it pass.**
- [x] **Step 3: Write the failing section test** — five status tiles with Arabic labels and explicit zeros; the period table in name order with each `totalAmount` through `MoneyText`; "تحتاج انتباه" lists late sites (`not_submitted` → "لم تُرفع حتى موعد {date}", `submitted_late` → "رُفعت متأخرة في {date}"), then in-review and returned certificates, each tappable to `/admin/review/<id>`; an empty list shows its own message; at 360 px nothing overflows; the cumulative figures above are unchanged.
- [x] **Step 4: Add the arb keys, implement the widgets, wire `DashboardRepository` into `app.dart`/`main.dart`; run the tests, then format, analyze and the suite.**
- [x] **Step 5: Commit** `feat(admin): period section with status counts, period sums and lateness`.

### Task 5 (amended): CSV exports

As the original Task 5, except: the dashboard export is `cumulativeTotalsCsv(List<SiteCumulativeTotal>, AppLocalizations)` in `app/lib/features/cumulative/domain/cumulative_csv.dart`, exporting site name, code and the five figures (`testsTotal`, `testsTotalInclusive`, `collectedTotal`, `remaining`, `remainingInclusive`) verbatim, rows in name order; the export button sits on the cumulative dashboard's site table. The records-list export is unchanged.

### Task 6 (amended): the site dashboard says when the site is late

`SiteDashboardPage` reads `DashboardRepository.periodLateness` for the default period (C4); RLS returns only the user's own sites. When a row comes back it shows an information banner — `not_submitted` → "شهادة فترة {period} لم تُرفع وموعدها كان {date}", `submitted_late` → "رُفعت شهادة فترة {period} بعد موعدها {date}" — and nothing when none does. Never a block. Widget tests: both banner texts, no banner on an empty result, a failed read shows no banner and no error page (information only).

### Task 7: unchanged, plus the whole-branch review, one fix pass and the P6 phase report.

## Spec

Binding sources, in this order:

- `docs/PROJECT_PLAN.md` §11 ("**Admin:** قائمة جانبية على الويب. لوحة أرقام
  علوية، مقارنة المواقع، قائمة "تحتاج انتباه" (متأخر، قيد المراجعة، مرتجع)،
  فلتر ثابت للموقع والفترة"; status colours: green = approved, yellow = needs
  review, red = late/returned, grey = archived; "إمكانية وصول (تباين ≥ 4.5:1،
  أهداف لمس ≥ 48dp، دعم تكبير الخط)"; and the binding last line: "المجاميع في
  اللوحات = **مجاميع خام للقيم المدخلة فقط** إلى أن تُعتمد قواعد الحساب (البند
  13)"), §3 (roles matrix: "لوحة شاملة ومقارنة المواقع" admin only, "تقارير
  وتصدير" = all sites for admin / own site for a site user; and "عزل المواقع
  يُفرض في **قاعدة البيانات (RLS)** وليس الواجهة"), §12 row P6 ("لوحات وتقارير
  بمجاميع خام وتصدير"), §13 Q1–Q4 (the unanswered financial questions that
  gate G1).
- `docs/OPENCODE_PROMPT.md` §P6, verbatim: "Admin dashboard: counts per
  status, sites missing the current period's certificate, **raw sums of
  entered amounts** per site and period (computed in PostgreSQL). **Do NOT
  build cumulative totals, "required from sites", budgets or any derived
  financial figure**; these wait for gate G1. Export of lists to CSV.
  Site-user dashboard shows only their site."
- `docs/OPEN_QUESTIONS.md` Q26 (what "تحتاج انتباه" means) and Q27 (ordering
  of the site comparison). Both carry a `[المقترح: …]` bracket; P6 implements
  the proposals and the owner can overturn them.
- `AGENTS.md` (mandatory skills, safety, language, reporting).

Explicitly **out of scope**: any derived financial figure (G1); notifications
(P7); an export of the audit log (not asked for); a PDF or Excel export (the
spec says CSV); charts (the spec asks for a number panel and a comparison
table, not a chart library).

## Architecture

Already in place and reused as-is:

| Layer | What exists | Where |
| --- | --- | --- |
| Period columns | `certificates.period_year/period_month/period_half`, all `generated always … stored` from `certificate_date` | `supabase/migrations/20261123075043_enums_and_period.sql`, `…081000_certificates.sql` |
| Money | `certificates.amount numeric(18,2) not null check (amount >= 0)`; never a Dart `double` | `…081000_certificates.sql` |
| Site isolation | `private.has_site_access(site_id)` — true for any active admin, true for a site user only on their `user_sites` rows — drives `certificates_select_with_access` and `sites_select_with_access` | `…075750_profiles_sites.sql` |
| Soft delete | `certificates.deleted_at`; the select policy already filters `deleted_at is null` | `…081000_certificates.sql` |
| Periods in Dart | `PeriodRef`, `recentPeriods(now, count: 24)`, `periodLabel(...)`, `periodHalfOf(...)` | `features/certificates/domain/certificate_periods.dart` |
| Admin shell | `AdminShell` with the six destinations; `/admin` is already registered and already renders the overview body | `features/admin/presentation/admin_shell.dart`, `core/router/app_router.dart` |
| Records query | `CertificatesRepository.listAll({siteIds, year, month, half, status, sort, limit, offset})` | `features/certificates/…` |
| Shared UI | `LoadingView`, `ErrorView`, `EmptyView`, `PagingFooter`, `kAdminListMaxWidth`, `AppSpacing`/`AppRadii`/`AppStatusColors`, `CertificateStatusChip`, `CertificateFilterBar` | `core/widgets/`, `core/theme/`, `features/certificates/presentation/widgets/` |

New database objects — three read-only aggregate functions and one index:

```
supabase/migrations/<ts>_p6_dashboard_aggregates.sql
  public.certificate_status_counts(p_year, p_month, p_half, p_site_id)
  public.certificate_period_sums(p_year, p_month, p_half, p_site_id)
  public.sites_missing_certificate(p_year, p_month, p_half)
  index certificates_period_idx (period_year, period_month, period_half)
         where deleted_at is null
supabase/tests/database/13_p6_dashboard.test.sql
```

New Flutter code, feature-first clean architecture as everywhere else:

```
core/csv/
  csv.dart                      (encodeCsv — pure, RFC 4180 + injection guard)
  csv_exporter.dart             (abstract CsvExporter)
  file_picker_csv_exporter.dart (FilePicker.platform.saveFile)
features/dashboard/
  domain/entities/dashboard_totals.dart      (SitePeriodTotal, StatusCount,
                                              MissingCertificate)
  domain/repositories/dashboard_repository.dart
  data/services/dashboard_service.dart       (abstract + Supabase RPC impl)
  data/repositories/dashboard_repository_impl.dart
  presentation/bloc/dashboard_cubit.dart     (both dashboards)
  presentation/pages/admin_dashboard_page.dart
  presentation/widgets/status_count_panel.dart
  presentation/widgets/site_totals_table.dart
  presentation/widgets/needs_attention_list.dart
```

Routing is untouched: `/admin` and `/site` already exist, so P6 replaces the
bodies behind them. `app.dart` and `main.dart` gain one `DashboardRepository`
provider.

## Tech Stack

Flutter 3.47.6 / Dart 3.13.5, `flutter_bloc` Cubit with sealed states,
`go_router` 18, `supabase_flutter` 2.18 (`client.rpc`), `fpdart`
(`Result<T> = Either<AppFailure, T>`), `mocktail` + `bloc_test`, Material 3
with the existing theme extensions, Arabic-only localization from
`lib/l10n/app_ar.arb` (regenerate with `flutter gen-l10n` after every key).
Database: Postgres 17 on Supabase DEV `kbjsonvnbbhvczttvzhv`, migrations via
`supabase db push --remote --yes`, pgTAP through
`bash supabase/tests/run_remote.sh`. **No new package**: `file_picker`
10.3.10 is already a dependency and its `saveFile(fileName:, bytes:)` covers
the CSV download on web and on Android.

## Global Constraints

1. **No business rule invented.** Q26 and Q27 are recorded with proposals;
   P6 implements exactly those proposals and nothing beyond them. Anything
   else undecided goes to `docs/OPEN_QUESTIONS.md` and is not implemented.
2. **Gate G1 is absolute.** Only `sum()` of `certificates.amount` for one
   period appears. No cumulative total, no "required from sites", no budget,
   no difference, no percentage of a target, no forecast — in SQL, in Dart,
   or in a label.
3. **Every total is computed in PostgreSQL.** Dart never adds, subtracts or
   averages a money value; it only renders strings it was given.
4. **Money is never a `double` and never a JSON number.** Every amount an
   aggregate returns is declared `text` in SQL and typed `String` in Dart.
5. **Site isolation is RLS, never a client-side filter.** The three functions
   are `security invoker`, so the same call returns all sites to an admin and
   one site to a site user.
6. **Arabic UI only through `app_ar.arb`.** No hardcoded user-facing string,
   no raw enum name on screen.
7. **English code, identifiers, comments and commit messages.**
8. **Status is never conveyed by colour alone** — every status colour carries
   its Arabic label (WCAG; `ui-ux-pro-max` priority 1 and 10).
9. **Touch targets ≥ 48 dp** and ≥ 8 px apart (`PROJECT_PLAN.md` §11).
10. `flutter analyze` must print "No issues found!" and `flutter test` must be
    fully green at the end of every task. Run `dart format` on every touched
    Dart file before `flutter analyze` (`page_width: 100`).
11. Every commit message ends with
    `Co-Authored-By: Claude Opus 5 <noreply@anthropic.com>`.
12. Never run a destructive command against the remote database or storage.
13. Append a per-task entry to `docs/SKILLS_LOG.md` (SKILLS APPLIED).

## Rulings taken while planning

- **R1 — Three `security invoker` SQL functions, no `private.*` wrapper.**
  The `private.*` SECURITY DEFINER + `public.*` INVOKER pair exists in this
  schema to let a guard read rows the caller cannot. These three functions
  need the opposite: they must see exactly what the caller may see, so RLS
  does the site scoping for free and `PROJECT_PLAN.md` §3's "عزل المواقع
  يُفرض في قاعدة البيانات" holds by construction. They are therefore plain
  `public`, `language sql`, `stable`, `security invoker`,
  `set search_path = ''`, `revoke execute … from public, anon` +
  `grant execute … to authenticated`. *Cost if wrong:* none to correctness; a
  future need to show a site user a cross-site figure would need a new
  DEFINER function and its own policy decision.
- **R2 — Aggregate amounts are returned as `text`.** This is the P5 APK bug
  class: PostgREST serializes `numeric` as a JSON number, and
  `json['x'] as String` then throws at runtime on the device while every
  widget test passes. `sum(c.amount)` is cast with `::text` and the function's
  `returns table` column is declared `text`. A pgTAP assertion pins the
  declared return type so a later refactor cannot silently widen it.
  *Cost if wrong:* none; `text` is what Dart wants anyway.
- **R3 — `certificate_period_sums` LEFT JOINs from `sites`.** A site with no
  certificate in the period must still appear, with `certificate_count = 0`
  and `total_amount = '0'`; that row is the whole point of a comparison
  table. Archived sites (`archived_at is not null`) are excluded.
  *Cost if wrong:* an archived site's history is not comparable from the
  dashboard; it is still reachable from the records list.
- **R4 — "تحتاج انتباه" = Q26's proposal, assembled from three sources.**
  Late: `sites_missing_certificate` (active site, no live certificate for the
  period, or one still `draft`). In review: `listAll(status: inReview)`.
  Returned: `listAll(status: returned)`. The two `listAll` calls run in a
  `Future.wait` beside the three aggregate calls rather than becoming a fourth
  SQL function, because they return full certificates the list must render
  and `listAll` is already tested. *Cost if wrong:* five round trips instead
  of one on dashboard load; acceptable for a screen opened once per session.
- **R5 — One `DashboardCubit` serves both dashboards.** The admin page and the
  site page ask the same three questions of the same three functions; only
  what they render differs, and the row set differs by RLS, not by code. The
  cubit takes `loadNeedsAttention` (false for the site page, which has no
  review duty) and an injected `DateTime Function() now` so the current
  period is deterministic in tests. *Cost if wrong:* the site page loads one
  list it does not show; guarded by the flag.
- **R6 — CSV: pure encoder in `core/csv/`, platform write behind an
  interface.** `encodeCsv(header, rows)` is a pure function (RFC 4180:
  `"` doubled, any field containing `,` `"` CR or LF quoted, CRLF line
  endings). `CsvExporter.save({fileName, csv})` is an interface; the real
  implementation prepends the UTF-8 BOM (`﻿`) and calls
  `FilePicker.platform.saveFile(fileName:, bytes:)`, which already works on
  web and Android with the dependency the project has. Tests inject a fake, so
  no platform channel is touched. *Cost if wrong:* on a platform where
  `saveFile` returns null we show "تم الإلغاء"; a real failure throws and is
  mapped to a message.
- **R7 — CSV formula injection is escaped.** Site names and certificate notes
  are user-entered text that lands in a spreadsheet. A field whose first
  character is `=`, `+`, `@`, TAB or CR is prefixed with a single quote so
  Excel treats it as text. `-` is deliberately **not** escaped: amounts are
  `check (amount >= 0)` so no legitimate value starts with it, and escaping it
  would be the only change that mangles a plain number. *Cost if wrong:* a
  site deliberately named `=cmd|…` shows a leading `'` in Excel, which is the
  intended, visible trade.
- **R8 — The raw-sums disclaimer is on screen, not only in the plan.**
  `PROJECT_PLAN.md` §11's last line is a product rule, so the dashboard
  renders `l10n.dashboardRawSumsNote` ("المجاميع المعروضة مجاميع خام للقيم
  المدخلة فقط…") above the totals, and a widget test asserts it is there.
  *Cost if wrong:* none; it is the cheapest guard against someone reading a
  raw sum as a receivable before G1.
- **R9 — Period options come from the clock, as in P5 (R7 there).**
  `recentPeriods(now, count: 24)` feeds the dashboard's period dropdown, with
  the current period selected on open. The same open question (Q25) covers
  certificates older than 12 months. *Cost if wrong:* already recorded.
- **R10 — pgTAP may be blocked when Task 1 runs.** An orphaned backend
  (`idle in transaction` since 2026-11-25 13:25:19, with
  `idle_in_transaction_session_timeout = 0`) holds the `tests` schema lock, and
  terminating it needs the owner — the Supabase MCP is read-only and
  `pg_terminate_backend` was denied. If `run_remote.sh` still fails on the
  lock, Task 1 verifies the migration with read-only MCP queries against
  `pg_proc`/`pg_indexes` instead, records the substitution as a ruling in the
  ledger, and the pgTAP file stays in the tree to run once the owner clears
  the lock. *Cost if wrong:* the three functions ship with MCP-verified
  signatures and Dart-level tests but without a pgTAP run; the file that
  proves it is already written and committed.

## Review Focus

Input classes and failure modes the tests below do **not** exercise; the final
reviewer checks each deliberately:

1. An amount that reaches Dart as a JSON number rather than a string (R2) —
   the P5 APK bug. Every aggregate field holding money must survive
   `as String`; a `numeric` accidentally left uncast is invisible in widget
   tests and fatal on the device.
2. A site user calling the three functions: only their own site's rows may
   come back, with no `siteId` argument involved, and an admin with zero
   `user_sites` rows must still see every site (the admin arm of
   `private.has_site_access`).
3. A site name or a note containing `,` `"` CR LF or a leading `=` — the CSV
   must still parse into the right number of columns and must not become a
   formula (R6, R7).
4. A soft-deleted certificate and an archived site: the deleted certificate
   must not count toward any sum or status count, and the archived site must
   not appear in "تحتاج انتباه" or the comparison table (R3).
5. A period in which nothing exists at all: the status panel must render
   explicit zeros and the comparison table must still list every active site
   at `0`, rather than collapsing to an empty state that reads as a failure.
6. The dashboard opened by an admin whose only certificates are `approved`:
   "تحتاج انتباه" must be empty with its own message, not a spinner.
7. RTL at 360 px: the comparison table must scroll horizontally inside itself
   without the page scrolling, and at ≥ 1200 px the content must stay
   constrained by `kAdminListMaxWidth`, not stretch.
8. A `saveFile` that returns null (the user cancelled) versus one that throws:
   the first is a neutral message, the second a mapped failure. Neither may
   leave a spinner on screen.

---

### Task 1: SQL aggregates and the period index

**Files:**
- Create `supabase/migrations/<timestamp>_p6_dashboard_aggregates.sql`
- Create `supabase/tests/database/13_p6_dashboard.test.sql`

**Interfaces:** produces, all `language sql`, `stable`, `security invoker`,
`set search_path = ''`, granted to `authenticated` only:

```sql
public.certificate_status_counts(
  p_year integer, p_month integer, p_half integer, p_site_id uuid default null)
returns table (status public.certificate_status, certificate_count bigint)

public.certificate_period_sums(
  p_year integer, p_month integer, p_half integer, p_site_id uuid default null)
returns table (site_id uuid, site_code text, site_name text,
               certificate_count bigint, total_amount text)

public.sites_missing_certificate(
  p_year integer, p_month integer, p_half integer)
returns table (site_id uuid, site_code text, site_name text, has_draft boolean)
```

Consumed by Task 2 through PostgREST `rpc`.

- [ ] Step 1: Write `13_p6_dashboard.test.sql`. First statement `begin;`, then
  `select plan(9);` with, by `pg_proc`/`pg_indexes` queries (not `has_index`,
  whose 3-argument form is ambiguous):
  (a)–(c) each of the three functions exists exactly once in `public` with
  `provolatile = 's'` and `prosecdef = false`;
  (d) `certificate_period_sums`' `total_amount` output column has type `text`
  (R2) — read `pg_get_function_result()` and assert it matches `total_amount
  text`;
  (e) exactly one index on `public.certificates` whose `indexdef` contains
  `period_year, period_month, period_half`;
  (f) that index's `indexdef` contains `WHERE (deleted_at IS NULL)`;
  (g)–(i) `has_function_privilege('authenticated', …)` is true and
  `has_function_privilege('anon', …)` is false for each function.
  Run `bash supabase/tests/run_remote.sh supabase/tests/database/13_p6_dashboard.test.sql`.
  **Expected:** RED — all nine fail (`have 0, want 1`); `Result: FAIL`. If the
  run fails on the `tests` schema lock instead, apply R10 now: record the
  ruling and use the MCP `pg_proc`/`pg_indexes` queries as the RED/GREEN
  evidence for the rest of this task.
- [ ] Step 2: Create the migration with
  `supabase migration new p6_dashboard_aggregates`. Bodies:
  `certificate_status_counts` groups `public.certificates` by `status` where
  `deleted_at is null` and the three period columns match, plus
  `(p_site_id is null or site_id = p_site_id)`, ordered by `status`.
  `certificate_period_sums` selects from `public.sites s` LEFT JOIN
  `public.certificates c` on `c.site_id = s.id and c.deleted_at is null` and
  the three period columns, with `s.archived_at is null` and
  `(p_site_id is null or s.id = p_site_id)`, returning `count(c.id)` and
  `coalesce(sum(c.amount), 0)::text`, ordered by `s.code` (Q27).
  `sites_missing_certificate` selects active, non-archived sites having no live
  certificate for the period in a status other than `draft`, with `has_draft`
  true when a `draft` exists for that period (Q26). Then the index:
  `create index certificates_period_idx on public.certificates (period_year, period_month, period_half) where deleted_at is null;`
  End with the `revoke`/`grant` lines for all three.
  Apply with `supabase db push --remote --yes`.
  **Expected:** `Applying migration <timestamp>_p6_dashboard_aggregates.sql...`
  and `Finished supabase db push.`
- [ ] Step 3: Re-run the single pgTAP file, then the whole suite in the
  background (`bash supabase/tests/run_remote.sh > <scratch>/pgtap-p6.log 2>&1 &`,
  then read its tail — the whole suite exceeds the 120 s foreground timeout).
  **Expected:** `13_p6_dashboard ... ok (9 tests)` and
  `Files=14, Result: PASS`. Under R10, instead: the MCP queries show the three
  functions with `provolatile = 's'`, `prosecdef = false`, the `text` result
  column, and the partial index.
- [ ] Step 4: Prove the aggregates answer correctly and that RLS scopes them,
  using the read-only MCP: `select * from public.certificate_period_sums(2026, 11, 2)`
  and `select * from public.certificate_status_counts(2026, 11, 2)` against the
  seeded DEV data, and `explain` the sums query to confirm
  `certificates_period_idx` is considered.
  **Expected:** one row per active site including sites at `0`;
  `total_amount` rendered as a quoted string; the index named in the plan.
- [ ] Step 5: Run `supabase migration list --remote` and the Supabase MCP
  `get_advisors` for `security` and `performance`.
  **Expected:** the new migration listed as applied on both sides; no **new**
  advisor finding attributable to this change (the pre-existing
  leaked-password WARN stays).
- [ ] Step 6: Commit `feat(db): period aggregates for the dashboards`.

---

### Task 2: dashboard data layer

**Files:**
- Create `app/lib/features/dashboard/domain/entities/dashboard_totals.dart`
- Create `app/lib/features/dashboard/domain/repositories/dashboard_repository.dart`
- Create `app/lib/features/dashboard/data/services/dashboard_service.dart`
- Create `app/lib/features/dashboard/data/repositories/dashboard_repository_impl.dart`
- Create `app/test/features/dashboard/dashboard_totals_test.dart`
- Create `app/test/features/dashboard/dashboard_repository_test.dart`

**Interfaces:** produces

```dart
final class SitePeriodTotal {
  const SitePeriodTotal({required this.siteId, required this.siteCode,
      required this.siteName, required this.certificateCount,
      required this.totalAmount});
  final String siteId, siteCode, siteName;
  final int certificateCount;
  final String totalAmount;                       // never num, never double
  factory SitePeriodTotal.fromJson(Map<String, dynamic> json);
}

final class StatusCount {
  const StatusCount({required this.status, required this.count});
  final CertificateStatus status;
  final int count;
  factory StatusCount.fromJson(Map<String, dynamic> json);
}

final class MissingCertificate {
  const MissingCertificate({required this.siteId, required this.siteCode,
      required this.siteName, required this.hasDraft});
  final String siteId, siteCode, siteName;
  final bool hasDraft;
  factory MissingCertificate.fromJson(Map<String, dynamic> json);
}

abstract class DashboardRepository {
  Future<Result<List<StatusCount>>> statusCounts(PeriodRef period, {String? siteId});
  Future<Result<List<SitePeriodTotal>>> sitePeriodTotals(PeriodRef period, {String? siteId});
  Future<Result<List<MissingCertificate>>> sitesMissingCertificate(PeriodRef period);
}
```

and on `DashboardService`: `fetchStatusCounts`, `fetchSitePeriodTotals`
(both `{required int year, month, half, String? siteId}`) and
`fetchSitesMissingCertificate({required int year, month, half})`, each
returning `List<Map<String, dynamic>>` from `_client.rpc(...)`. The three
entities are plain immutable classes with hand-written `==`/`hashCode`, not
`freezed`: they are read-only projections of an aggregate, so a generated-file
pair each would buy nothing (ledger this as a ruling). Consumed by Tasks 4, 5
and 6.

- [ ] Step 1: Write `dashboard_totals_test.dart`: each `fromJson` maps the
  snake_case keys from the RPC; `SitePeriodTotal.fromJson` keeps
  `total_amount` as the `String` it arrives as **and throws a clear
  `FormatException` when it arrives as a number** (Review Focus 1);
  `certificate_count` accepts an `int` and a `num`;
  `StatusCount.fromJson` maps each of the five enum names to
  `CertificateStatus` and throws on an unknown one; `MissingCertificate`
  maps `has_draft` true and false; all three have value equality.
  Run `flutter test test/features/dashboard/dashboard_totals_test.dart`.
  **Expected:** RED — file/symbol does not exist (compile error).
- [ ] Step 2: Implement `dashboard_totals.dart`. Re-run.
  **Expected:** GREEN.
- [ ] Step 3: Write `dashboard_repository_test.dart` against a
  `MockDashboardService`: each repository method passes the period's three
  fields (and `siteId` where it takes one) to its service method and maps the
  rows to entities; a `PostgrestException(code: '42501')` becomes
  `Left(ForbiddenFailure())`; a `SocketException` becomes
  `Left(NetworkFailure())`; an empty row list becomes `Right(<empty>)`, never
  a failure (Review Focus 5).
  Run the file. **Expected:** RED — compile error.
- [ ] Step 4: Implement the abstract service, `SupabaseDashboardService`
  (`_client.rpc<List<dynamic>>('<name>', params: {...})` then
  `.cast<Map<String, dynamic>>()`), the domain repository and the impl, each
  method wrapped in the existing `_guard` pattern copied from
  `certificates_repository_impl.dart`. Re-run the file.
  **Expected:** GREEN.
- [ ] Step 5: `dart format` the touched files, then `flutter analyze` and
  `flutter test`.
  **Expected:** `No issues found!`; whole suite green (previous total + the
  new tests).
- [ ] Step 6: Commit `feat(app): dashboard aggregates data layer`.

---

### Task 3: CSV encoder and exporter

**Files:**
- Create `app/lib/core/csv/csv.dart`
- Create `app/lib/core/csv/csv_exporter.dart`
- Create `app/lib/core/csv/file_picker_csv_exporter.dart`
- Create `app/test/core/csv/csv_test.dart`

**Interfaces:** produces

```dart
/// RFC 4180, CRLF line endings, no BOM (the exporter adds it).
String encodeCsv(List<String> header, List<List<String>> rows);

abstract interface class CsvExporter {
  /// Writes [csv] as UTF-8 with a BOM. Returns false when the user cancelled.
  Future<bool> save({required String fileName, required String csv});
}

class FilePickerCsvExporter implements CsvExporter { ... }
```

Consumed by Tasks 5 (admin dashboard + records list).

- [ ] Step 1: Write `csv_test.dart`: a plain row round-trips unquoted; a field
  containing a comma is quoted; a field containing `"` is quoted with the
  quote doubled; a field containing LF or CRLF is quoted and keeps its
  newline; rows are joined with CRLF and the output ends with CRLF; a field
  starting with `=`, `+`, `@`, TAB or CR is prefixed with `'` (R7) while one
  starting with `-` is **not**; an Arabic field passes through unchanged; a
  row shorter or longer than the header throws `ArgumentError` (a silent
  column shift in a financial export is worse than a crash in a test);
  an empty `rows` list still emits the header line.
  Run `flutter test test/core/csv/csv_test.dart`.
  **Expected:** RED — symbol does not exist (compile error).
- [ ] Step 2: Implement `encodeCsv` and the `CsvExporter` interface. Re-run.
  **Expected:** GREEN.
- [ ] Step 3: Implement `FilePickerCsvExporter`: `utf8.encode('﻿$csv')`
  into `FilePicker.platform.saveFile(fileName: fileName, bytes: bytes)`,
  returning `path != null`. No test — it is a thin platform adapter and every
  caller injects the interface; note that in the file's doc comment.
- [ ] Step 4: `dart format`, `flutter analyze`, `flutter test`.
  **Expected:** `No issues found!`; whole suite green.
- [ ] Step 5: Commit `feat(app): RFC 4180 CSV encoder and file exporter`.

---

### Task 4: admin dashboard page

**Files:**
- Create `app/lib/features/dashboard/presentation/bloc/dashboard_cubit.dart`
- Create `app/lib/features/dashboard/presentation/pages/admin_dashboard_page.dart`
- Create `app/lib/features/dashboard/presentation/widgets/status_count_panel.dart`
- Create `app/lib/features/dashboard/presentation/widgets/site_totals_table.dart`
- Create `app/lib/features/dashboard/presentation/widgets/needs_attention_list.dart`
- Modify `app/lib/features/home/presentation/pages/admin_home_page.dart`
  (it becomes a two-line delegate to `AdminDashboardPage`, so
  `app_router.dart` keeps its current `/admin` builder)
- Modify `app/lib/app.dart`, `app/lib/main.dart` (provide `DashboardRepository`)
- Modify `app/lib/l10n/app_ar.arb`
- Create `app/test/features/dashboard/dashboard_cubit_test.dart`
- Create `app/test/features/dashboard/admin_dashboard_page_test.dart`
- Modify `app/test/app_test.dart` (the `App` constructor gains `dashboardRepo`)

**Interfaces:** produces

```dart
sealed class DashboardState {}
final class DashboardLoading extends DashboardState {}
final class DashboardError extends DashboardState { final AppFailure failure; }
final class DashboardLoaded extends DashboardState {
  final List<Site> sites;              // empty for the site dashboard
  final PeriodRef period;
  final String? siteId;
  final List<StatusCount> statusCounts;
  final List<SitePeriodTotal> totals;
  final List<MissingCertificate> missing;
  final List<Certificate> inReview;
  final List<Certificate> returned;
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._dashboard, this._sites, this._certs,
      {required DateTime Function() now, bool loadNeedsAttention = true,
       bool loadSites = true});
  Future<void> load();
  Future<void> setPeriod(PeriodRef period);
  Future<void> setSite(String? siteId);
}
```

Consumed by Tasks 5 and 6.

- [ ] Step 1: Write `dashboard_cubit_test.dart` with `bloc_test` over mocked
  repositories: `load()` emits Loading then Loaded with the current period
  from the injected `now` (`PeriodRef(2026, 11, 2)` for
  `DateTime(2026, 11, 20)`); the three aggregate calls and the two `listAll`
  calls all receive that period; `loadNeedsAttention: false` skips both
  `listAll` calls and leaves `inReview`/`returned` empty; `loadSites: false`
  skips `SitesRepository.list`; `setPeriod` and `setSite` re-query with the
  new filter and pass `siteId` to the two site-aware functions but **not** to
  `sitesMissingCertificate`; a `Left` from any call emits `DashboardError`
  once (not five times); a stale slow response does not overwrite a newer
  filter (the `_requestId` token pattern already used by
  `AdminCertificatesCubit`).
  Run the file. **Expected:** RED — cubit does not exist (compile error).
- [ ] Step 2: Implement the cubit. Re-run. **Expected:** GREEN.
- [ ] Step 3: Write `admin_dashboard_page_test.dart`: the page shows
  `l10n.dashboardTitle`; the status panel shows one tile per status with its
  Arabic label **and** its count, and renders `0` for a status absent from the
  RPC rows (Review Focus 5); the comparison table lists one row per site with
  its code, its certificate count and its `totalAmount` string verbatim (no
  reformatting, no arithmetic); `l10n.dashboardRawSumsNote` is on screen (R8);
  "تحتاج انتباه" lists the late sites with `l10n.dashboardNotSubmitted` when
  `hasDraft` and `l10n.dashboardNoCertificate` otherwise, then the `in_review`
  and `returned` certificates, and shows `l10n.dashboardNeedsAttentionEmpty`
  when all three are empty (Review Focus 6); tapping a needs-attention
  certificate pushes `/admin/review/<id>`; changing the period dropdown calls
  the cubit; the error state shows the mapped message with a working retry;
  at 360 px width there is no overflow and at 1200 px the content is
  constrained to `kAdminListMaxWidth` (Review Focus 7).
  Run the file. **Expected:** RED — page does not exist.
- [ ] Step 4: Add the l10n keys (`dashboardTitle`, `dashboardStatusPanelTitle`,
  `dashboardSiteTotalsTitle`, `dashboardNeedsAttentionTitle`,
  `dashboardNeedsAttentionEmpty`, `dashboardNoCertificate`,
  `dashboardNotSubmitted`, `dashboardCertificateCount`,
  `dashboardTotalAmount`, `dashboardRawSumsNote`, `dashboardLateTitle`,
  `dashboardInReviewTitle`, `dashboardReturnedTitle`) to `app_ar.arb` and run
  `flutter gen-l10n` **before** re-running the test. Implement the three
  widgets and `AdminDashboardPage` (the existing page shape: `BlocProvider` +
  switch over the sealed state + `LoadingView`/`ErrorView`, a `Wrap` of status
  tiles so it reflows at narrow widths, the comparison table inside a
  horizontally scrolling box, `ConstrainedBox(maxWidth: kAdminListMaxWidth)`
  centred, pull-to-refresh), reuse `CertificateStatusChip` and
  `AppStatusColors`, and point `AdminHomePage` at it. Add
  `RepositoryProvider<DashboardRepository>` to `app.dart` and
  `DashboardRepositoryImpl(SupabaseDashboardService(client))` to `main.dart`,
  and update `app_test.dart`. Re-run the file.
  **Expected:** GREEN.
- [ ] Step 5: `dart format`, `flutter analyze`, `flutter test`.
  **Expected:** `No issues found!`; whole suite green.
- [ ] Step 6: Commit `feat(app): admin dashboard with status counts, raw sums and needs-attention`.

---

### Task 5: CSV export of the dashboard table and the records list

**Files:**
- Modify `app/lib/features/dashboard/presentation/pages/admin_dashboard_page.dart`
- Modify `app/lib/features/certificates/presentation/pages/admin_records_page.dart`
- Create `app/lib/features/dashboard/domain/dashboard_csv.dart`
- Create `app/lib/features/certificates/domain/certificates_csv.dart`
- Modify `app/lib/l10n/app_ar.arb`
- Create `app/test/features/dashboard/dashboard_csv_test.dart`
- Create `app/test/features/certificates/domain/certificates_csv_test.dart`
- Modify `app/test/features/dashboard/admin_dashboard_page_test.dart`
- Modify `app/test/features/certificates/presentation/admin_records_page_test.dart`

**Interfaces:** produces two pure row builders, so the Arabic headers and the
column order are testable without a widget:

```dart
// dashboard_csv.dart
({List<String> header, List<List<String>> rows}) sitePeriodTotalsCsv(
    List<SitePeriodTotal> totals, PeriodRef period, AppLocalizations l10n);

// certificates_csv.dart
({List<String> header, List<List<String>> rows}) certificatesCsv(
    List<Certificate> records, List<Site> sites, AppLocalizations l10n);
```

Both pages take an injected `CsvExporter` defaulting to
`FilePickerCsvExporter()`. Consumes Task 3's `encodeCsv`.

- [ ] Step 1: Write `dashboard_csv_test.dart` and
  `certificates_csv_test.dart`: the header is the Arabic column names in a
  fixed order; `totalAmount` is written verbatim as its string (no
  reformatting, no thousands separator, no currency symbol); a certificate's
  site column is its **code**, resolved from the sites list, with a localized
  fallback when the site is unknown; the status column is the Arabic status
  label, not the enum name; the period column is `periodLabel(...)`; an empty
  input yields the header and no rows.
  Run both files. **Expected:** RED — compile error.
- [ ] Step 2: Implement both row builders. Re-run.
  **Expected:** GREEN.
- [ ] Step 3: Add to the two page tests: an export action
  (`l10n.exportCsv`, a 48 dp icon button in the app bar) passes the encoded
  CSV and a filename containing the period to the injected fake exporter; a
  `false` return shows `l10n.exportCsvCancelled`; a throw shows
  `l10n.exportCsvFailed`; neither leaves the button in a loading state
  (Review Focus 8); the records-list export carries exactly the rows the
  current filters produced, not an unfiltered query.
  Run both page tests. **Expected:** RED — no export action.
- [ ] Step 4: Add the l10n keys (`exportCsv`, `exportCsvDone`,
  `exportCsvCancelled`, `exportCsvFailed`, `csvColumnSite`, `csvColumnPeriod`,
  `csvColumnStatus`, `csvColumnAmount`, `csvColumnCount`, `csvColumnDate`,
  `csvColumnNotes`, `csvSiteUnknown`), run `flutter gen-l10n`, then wire the
  export action into both pages. Re-run both page tests.
  **Expected:** GREEN.
- [ ] Step 5: `dart format`, `flutter analyze`, `flutter test`.
  **Expected:** `No issues found!`; whole suite green.
- [ ] Step 6: Commit `feat(app): export the dashboard totals and the records list to CSV`.

---

### Task 6: site-user dashboard scoped by RLS

**Files:**
- Modify `app/lib/features/certificates/presentation/pages/site_dashboard_page.dart`
- Modify `app/lib/l10n/app_ar.arb`
- Modify `app/test/features/certificates/presentation/site_dashboard_page_test.dart`

**Interfaces:** consumes Task 4's `DashboardCubit` with
`loadNeedsAttention: false, loadSites: false`, beside the existing
`CertificateCubit` the page already uses for the current certificate.

- [ ] Step 1: Add to `site_dashboard_page_test.dart`: the page shows the
  current period's `certificate_count` and `total_amount` for the site that
  came back from `sitePeriodTotals` **without the page passing any
  `siteId`** (Review Focus 2 — RLS does the scoping, and the test asserts the
  repository was called with `siteId: null`); when the RPC returns no row the
  page shows `l10n.siteDashboardNoTotals` instead of a zero that looks like
  data; `l10n.dashboardRawSumsNote` is on screen here too (R8); a `Left`
  shows the mapped message without hiding the certificate card the page
  already renders.
  Run the file. **Expected:** RED — the page does not read totals.
- [ ] Step 2: Add the l10n keys (`siteDashboardTotalsTitle`,
  `siteDashboardNoTotals`), run `flutter gen-l10n`, then add a second
  `BlocProvider<DashboardCubit>` to the page and a totals card below the
  certificate card. Re-run.
  **Expected:** GREEN.
- [ ] Step 3: `dart format`, `flutter analyze`, `flutter test`.
  **Expected:** `No issues found!`; whole suite green.
- [ ] Step 4: Commit `feat(app): site dashboard shows its own period totals`.

---

### Task 7: full verification and P6 documentation

**Files:** modify `docs/PROGRESS.md`, `docs/SKILLS_LOG.md`,
`docs/OPEN_QUESTIONS.md`.

- [ ] Step 1: Run, and keep the real output of:
  `cd app && dart format --output=none --set-exit-if-changed lib test`;
  `cd app && flutter analyze`; `cd app && flutter test`;
  `bash supabase/tests/run_remote.sh` (backgrounded to a log);
  `cd app && flutter build web --dart-define-from-file=env/dev.json`;
  `cd app && flutter build apk --debug --dart-define-from-file=env/dev.json`;
  `node verify_p0.mjs`; Supabase MCP `get_advisors` (security + performance).
  **Expected:** format clean; analyze `No issues found!`; `flutter test` 0
  failures; `Files=14, Result: PASS` (or R10's substitution, with the blocker
  named); both builds exit 0; `verify_p0.mjs` exit 0; no new advisor finding.
- [ ] Step 2: Grep the whole diff for the G1 words that must not appear in any
  label or identifier — cumulative, running total, required, due, budget,
  target, forecast, مستحق, مطلوب, ميزانية, تراكمي — and confirm each hit is
  either absent or part of the disclaimer text.
  **Expected:** no derived financial figure anywhere (Global Constraint 2).
- [ ] Step 3: Write the P6 section of `docs/PROGRESS.md` in the mandated
  format (PHASE / SKILLS LOADED / BUILT / COMMANDS RUN / TESTS / SKILLS
  APPLIED / DEVIATIONS FROM PLAN / NEW OPEN QUESTIONS), append the per-task
  SKILLS APPLIED entries to `docs/SKILLS_LOG.md`, and confirm Q26 and Q27 are
  recorded with what P6 actually implemented.
- [ ] Step 4: Commit `docs(p6): dashboards, raw sums and CSV export report`.
- [ ] Step 5: Run the final whole-branch review per superpowers:executing-plans
  (review package from `git merge-base p4-site-user-flow HEAD`; the repository
  default branch is `master`, not `main`), re-grade the findings, fix
  Critical/Important in one TDD pass, ledger the rest.

---

## Self-review

**1. Spec coverage.** "counts per status" → Task 1 + Task 4 (status panel).
"sites missing the current period's certificate" → Task 1
(`sites_missing_certificate`) + Task 4 (تحتاج انتباه). "raw sums … per site
and period (computed in PostgreSQL)" → Task 1 (`certificate_period_sums`) +
Task 4 (comparison table). "Do NOT build … any derived financial figure" →
Global Constraint 2, R8's on-screen disclaimer, Task 7 Step 2's grep.
"Export of lists to CSV" → Tasks 3 and 5. "Site-user dashboard shows only
their site" → R1 + Task 6, asserted by `siteId: null`. `PROJECT_PLAN.md` §11's
"فلتر ثابت للموقع والفترة" → `DashboardCubit.setSite`/`setPeriod` + Task 4.
"مقارنة المواقع" → the comparison table, ordered by site code (Q27). Status
colours and the colour-plus-label rule → Global Constraint 8, reusing
`CertificateStatusChip`. Accessibility (48 dp, contrast, text scaling) →
Global Constraint 9 and the 360 px test. **Gap found and closed:** nothing
covered the audit log's export — confirmed out of scope above, since the spec
names only "lists" of the dashboard and records kind.

**2. Step scan.** Every step names either a test with its assertions, a
signature with its file, or a command with its expected output. No step says
"handle edge cases". The only code blocks are the three SQL signatures and
the Dart interfaces that later tasks consume — no function bodies.

**3. Type consistency.** `PeriodRef` is the existing class from
`certificate_periods.dart` throughout. `total_amount` / `totalAmount` is
`text` in SQL (Task 1), `String` in Dart (Task 2), rendered verbatim (Task 4)
and written verbatim (Task 5). `certificate_count` / `certificateCount` is
`bigint` → `int`. `CsvExporter.save` returns `Future<bool>` in Task 3 and is
consumed as a bool in Task 5. `DashboardCubit`'s three flags (`now`,
`loadNeedsAttention`, `loadSites`) are declared in Task 4 and used in Task 6.

**4. Review Focus.** Each of the eight lines has a test in the task that owns
the code: 1 → Task 2 Step 1 (`FormatException` on a numeric amount) and
Task 1 Step 1(d); 2 → Task 6 Step 1 (`siteId: null`) and R1; 3 → Task 3
Step 1; 4 → Task 1 Step 2's `deleted_at is null` / `archived_at is null`
predicates and Step 1(f); 5 → Task 2 Step 3 (empty is `Right`) and Task 4
Step 3 (zeros render); 6 → Task 4 Step 3 (empty message); 7 → Task 4 Step 3
(360 px and 1200 px); 8 → Task 5 Step 3 (cancelled vs threw).

**5. Proportion.** Seven tasks over a one-paragraph phase scope plus three
sections of `PROJECT_PLAN.md`. The plan is longer than the spec because the
spec is three sentences, but it contains no implementation bodies: the SQL
bodies are described by their predicates, and every Dart body is left to the
implementer.
