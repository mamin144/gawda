# Cumulative layer checkpoint - 2026-11-26

Stopped on request, after the whole-branch review's fix pass. Every verification
command has been run and passed; nothing is lost. Resume from "What is left".

Spec: `docs/superpowers/specs/2026-11-25-cumulative-financial-layer-design.md`
Plan: `docs/superpowers/plans/2026-11-25-cumulative-financial-layer.md` (8 tasks)
Ledger: `.superpowers/sdd/2026-11-25-cumulative-financial-layer/progress.md`
(git-ignored; holds every `Ruling:` line, the per-task completion lines and the
deferred minors -- read it first on resume)
Branch: `p5-admin-review-audit`, head `75a6a79`. Executor skill: `executing-plans` (inline).

## This is NOT P6

P6 (dashboards and reports) is still paused: only its Task 1, the aggregate
migration `20261125174359_p6_dashboard_aggregates.sql`, is committed. P6 Tasks
2-7 have not been executed. The cumulative layer was built first because it is
the owner's priority #1.

## Tasks 1-8: all complete

| Task | State |
| --- | --- |
| 1 - `collection_buckets`, `site_collections`, `site_opening_balances`, audit triggers, pgTAP 14 | complete |
| 2 - `site_cumulative_totals`, `quality_grand_total`, `site_collection_summary`, pgTAP 15 | complete |
| 3 - whole pgTAP suite green | complete |
| 4 - app data layer (`app/lib/features/cumulative/`) | complete (`79c3e59`) |
| 5 - admin cumulative dashboard `/admin/cumulative` | complete (`96e5997`) |
| 6 - opening balance + collections entry `/admin/cumulative/:siteId` | complete (`ed5cf8e`) |
| 7 - site-user cumulative card on `/site` | complete (`ab45559`) |
| 8 - verification + docs + whole-branch review | complete (`ddfd292`), fixes in `de257c1`, `75a6a79` |

## The final review's four findings: all fixed, each RED -> GREEN

| # | Finding | Fix | Proof |
| --- | --- | --- | --- |
| F1 | the admin drill-down URL was built from a freezed entity's `toString()`, so `/admin/cumulative/<row>` never matched the `:siteId` route and the entry screens were unreachable | `onSiteTap: (row) => context.go('/admin/cumulative/${row.siteId}')` in `cumulative_dashboard_page.dart:66` | new router-level widget test `tapping a site card navigates to that site id` (plus a `wrapLocalizedRouter` test helper) |
| F2 | every opening-balance save was refused with `42501`: PostgREST assigns the conflict column in its `do update set` list, so the upsert needs UPDATE on `site_id`, which the column grants left out | migration `20261126090000_opening_balance_upsert_grant.sql` | `supabase/tests/database/16_p6_review_fixes.test.sql` tests 1-3, which run the exact generated statement |
| F3 | the audit trigger skipped **every** soft delete of a receipt, not just the RPC's, so a soft delete written any other way was never audited | migration `20261126090500_audit_soft_delete_flag.sql`: the RPC sets the transaction-local flag `app.soft_delete_audited`, the trigger stands aside only for that | file 16 tests 4-7 (service_role soft delete audited once; RPC path still exactly one `delete_site_collection` and no `update_site_collection`) |
| F4 | the `settled_within_works` check constraint reached the owner as the generic server error | named-constraint arm for `23514` in `failure_mapper.dart`, `errorSettledExceedsWorks` in `app_ar.arb`, and `opening_balance_form.dart` refuses the combination locally in integer minor units (`domain/money_minor_units.dart`, no `double`) | three tests in `failure_mapper_test.dart`, `failure_message_test.dart`, `site_finance_page_test.dart` |

Fixing F2 exposed a latent second defect in the same trigger: `42703 record "old"
has no field "deleted_at"`, because the guard tested `old.deleted_at` in one flat
expression and plpgsql evaluates the whole expression even when the table-name
test in front of it is false -- so **any** update of `site_opening_balances`
aborted inside the trigger. It had never fired because `authenticated` could not
update that table at all. Fixed by nesting the test in migration
`20261126091500_audit_opening_balance_update_fix.sql` (not by editing the already
applied `...090500`, which would leave the database and the file disagreeing).

All three migrations are applied to the DEV project (`supabase db push --remote`).

## Verification run before stopping

| Command | Result |
| --- | --- |
| `cd app && flutter analyze` | `No issues found!` (51.2s) |
| `cd app && flutter test` | `00:41 +445: All tests passed!` |
| `dart format lib test` | 179 files, 1 changed |
| `bash supabase/tests/run_remote.sh supabase/tests/database/16_p6_review_fixes.test.sql` | `ok (7 tests)`, `Files=1, Result: PASS` |
| `bash supabase/tests/run_remote.sh` (all 17 files) | `Files=17, Result: PASS` -- every file ok, 507 assertions, the new `16_p6_review_fixes` among them. Log: `.superpowers/sdd/2026-11-25-cumulative-financial-layer/pgtap-final.txt`. The suite exceeds the 120s Bash timeout, so background it when re-running. |

## What is left

1. `task-done` for Task 8, then delete the plan's git-ignored workspace, then
   `finishing-a-development-branch` for `p5-admin-review-audit`.
2. Report in the AGENTS.md format: SKILLS LOADED / built / commands and results /
   tests added / deviations / new open questions, plus the exhaustive "Rulings I
   made" list (32 `Ruling:` lines in the ledger, each with its cost if wrong) and
   the "Deferred minors" list (6 lines, all in the ledger).
3. Then P6 Tasks 2-7, from `docs/superpowers/plans/2026-11-25-p6-dashboards-reports.md`.

## Still owed by the owner (blocking nothing yet, but the figures depend on them)

- **Q28**: the authoritative definition of المتبقي -- column `CE` as written, or
  `CF - CG` recomputed. Ruled provisionally as R2 (`CF - CG`); the sheet's own
  two columns disagree by 33,539.37 across the workbook.
- **Q29 / Q30**: see `docs/OPEN_QUESTIONS.md`.
- **Q2**: the budget dates and the carry-over between the two budgets.

---

# Checkpoint 2 -- 28 November 2026 (sheet review + site entry design)

This section supersedes the "What is left" list above. Nothing in the app
changed since `dcd88eb`: no product code, no migration, no dependency. The work
of this stretch is three documents.

## Where the branch stands

- Branch `p6-dashboards-reports`, HEAD `dcd88eb`, worktree
  `.claude/worktrees/previous-session-p5-task-67ed95`.
- Working tree before this commit: `docs/OPEN_QUESTIONS.md` modified,
  `docs/SHEET_REVIEW_2025.md` and
  `docs/superpowers/specs/2026-11-28-site-entry-two-forms-design.md` new.
- The web dev server runs in the background on `http://127.0.0.1:5173`
  (`flutter run -d web-server`, launch entry added in `dcd88eb`).

## 1. The sheet review -- `docs/SHEET_REVIEW_2025.md` (new)

The owner gave explicit permission to read their workbook
(`SAYKOO.xlsx 19-2-2025 (1).xlsx`, sheet `2025`) to answer two questions: does
the design match the sheet, and does the sheet contain errors.

How it was read: the Excel MCP only accepts paths under
`C:\Users\PC-01\Documents\Office-MCP`, so a working copy was made there, read,
and **deleted after the review**. No deny rule in `.claude/settings.json` and no
MCP allowlist was weakened. Neither the original nor the copy ever entered Git,
and no cell values are reproduced outside `docs/SHEET_REVIEW_2025.md`.

Answer to question 1 -- the design matches, on three points:

| Sheet | App |
| --- | --- |
| three columns per month from `G3`: `1:15`, `16:end`, monthly total | `PeriodRef {year, month, half}` and the period picker |
| `CG` "اجمالي المحصل", `CG45 = 119,980,544.50` | `collected_total` in `site_cumulative_totals` |
| `CH` "المحصل طبقا لجواابات الموقع" and `CI` "الفرق (الاداره - الجوابات)" | the declared figure and its variance, approach (ج) |

`CH` is empty or zero on every row, so `CI` merely echoes `CG`. The feature the
owner approved automates two columns the sheet reserved on paper and never
filled in. That is the strongest evidence the design is not an invention.

Answer to question 2 -- 17 numbered defects, each with its cell, in three tiers:
six that change the numbers (row-45 monthly totals stop at `BB45` so `BX45` is
short 5,634,024; `CG` inconsistent about `CD`; the 33,539.37 `CE` gap; the
`CH16 = -81,981.16` negative collection; `CI43` and `CI44` blank; the stray
`CF2`), six naming and date defects (`15:30` instead of `16:30` in 14 column
headers, `31:15` in `BA3` and `BD3`, four typos, inconsistent half ordering, `A2`
contradicting `C3`, the header split over rows 3 and 4), and five numbering or
leftover items (column `A` skips 38 and repeats 39; `CJ` an unlabelled scratch
column; `CB` and `CC` empty; floating-point dust; the declared used range far
past the real content).

The long-open `CE` discrepancy is now explained to the cent: six rows where `CE`
was hand-typed `0` instead of a negative (rows 5, 8, 9, 26, 27, 28) contribute
+20,875.70, and row 33 subtracts `CD33 = 54,415.07` a second time -- together
exactly -33,539.37.

Four items from the earlier defect list were **checked and retracted** (section 3
of the review): `CF = C + (BX - F)` is consistent, `BX = F` on rows 5-14 is
correct for sites with no new-budget work, rows with zero `C/D/E/F` but money in
`BX/CF/CG` are sites that started after the cutoff, and `D45 + E45 + F45 = C45`
is exact. They must not be reported to the owner as errors.

## 2. The design doc -- `docs/superpowers/specs/2026-11-28-site-entry-two-forms-design.md`

Written for the entry page the owner asked for: one page, two tabbed forms,
**الاختبارات** (period picker + amount + declared cumulative + certificate scan)
and **التحصيلات** (letter date + amount + declared cumulative + letter scan).
Approach (ج), chosen by the owner: the site types its own total, the system keeps
computing its own, and the admin review page shows the difference.

Three corrections were made to it this stretch:

1. The workbook evidence above added under the (ج) approach.
2. "My calls" item 2 corrected: an earlier draft suggested moving a
   site-recorded letter to the `under_review` bucket until the owner confirms
   it. Wrong -- `collection_buckets` gives both `finance_authority` and
   `under_review` `counts_as_collected = true`, so the bucket is not a gate.
   Raised as Q32.
3. The closing section replaced. The earlier draft said Q29 does not block this
   change; that was wrong and is now marked **blocking**, because the computed
   tests total is the very number the site-declared total is compared against.

The builder check produced seven questions. Five were already answered by the
code and are now written into the doc: the canonical day is safe under
`certificate_period_half(date)`; `private.has_site_access` already tests
`is_active`; the Storage path `site_id/year/month/half/name` fits
`private.path_site_id` unchanged; `audit_logs.action` is free text so no enum
migration; a new pgTAP file needs no registration because `run_remote.sh` globs
`database/*.test.sql` (it only needs a leading `begin;`). One minor point was
settled as my call: the `sha256` uniqueness on `collection_attachments` is global
(a partial unique index over live rows), matching `attachments`.

## 3. New open questions -- `docs/OPEN_QUESTIONS.md`

- **Q31**: is `CD` (فائض عام) collected or not? The sheet includes it in `CG` on
  rows 6, 10, 12, 13, 16 and excludes it on rows 28, 33, which is why the
  documented `CG = D+E+BY+BZ+CA` reproduces neither total. No proposal offered --
  it is a financial rule and will not be guessed.
- **Q32**: does a site-recorded collection count toward the official
  إجمالي المحصل immediately? Proposal: yes, with the variance shown to the admin.
- **Q29** annotated as now blocking the entry page.

## The gate

The brainstorming HARD-GATE stands. Nothing may be built -- no product code, no
scaffolding, no migration, no implementation skill -- until the owner approves
`docs/superpowers/specs/2026-11-28-site-entry-two-forms-design.md` and answers
Q29. After approval the next step is `writing-plans` and no other skill.

## Resume here

1. Deliver the combined report to the owner: the design matches the sheet (three
   pieces of evidence), the 17 defects by tier, and the questions only they can
   answer -- Q29 (blocking), Q31, Q32, Q28, Q25, Q22, Q30.
2. On approval: `writing-plans`, then build test-first -- two migrations (the
   site-scoped `site_collections` insert policy, and `collection_attachments`,
   both with pgTAP RLS tests), the two `declared_*_total` columns and their grant
   changes, the period picker replacing the `ListTile` + `showDatePicker` at
   `app/lib/features/certificates/presentation/certificate_entry_page.dart:374`,
   the two tabbed forms, `declared_variance.dart`, and the variance row on
   `admin_certificate_page.dart`. All strings through `lib/l10n/app_ar.arb`.
3. Verify with `dart format lib test`, `flutter analyze`, `flutter test`, and
   `bash supabase/tests/run_remote.sh` (background it -- it exceeds 120s).
4. Then the rest of P6: amend
   `docs/superpowers/plans/2026-11-25-p6-dashboards-reports.md` for the re-scoped
   Task 4 and the charts scope, then Tasks 2, 3, 5, 6, 7 (Task 2 brief at
   `.superpowers/sdd/2026-11-25-p6-dashboards-reports/task-2-brief.md`, unread),
   then a whole-branch review, one fix pass,
   `finishing-a-development-branch`, and the P6 phase report (SKILLS LOADED /
   SKILLS APPLIED, appended to `docs/SKILLS_LOG.md`).

Bookkeeping: the "32 `Ruling:` lines" count in the section above refers to the
P5 ledger file, not to this checkpoint (this file carries 2). `flutter build apk
--debug` has not been re-run since `de257c1`; there is no widget test guarding
the `shrinkWrap` patch in the site totals table; pushing `p4-site-user-flow` (39
commits ahead) is still withheld as an outward-facing action the owner has not
asked for.
