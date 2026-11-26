# Cumulative layer checkpoint - 2026-11-26

Stopped on request, after the whole-branch review's fix pass. Nothing is lost;
resume from "What is left" below.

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
| `bash supabase/tests/run_remote.sh` (all 17 files) | **interrupted by the stop**: files `00`-`11` all ok (436 assertions) and the rest unrun. Re-run this first on resume; the log is at `.superpowers/sdd/2026-11-25-cumulative-financial-layer/pgtap-final.txt` and the suite exceeds the 120s Bash timeout, so background it. |

## What is left

1. **Re-run the whole pgTAP suite** and expect `Files=17, Result: PASS`. That is
   the only unfinished verification.
2. `task-done` for Task 8, then delete the plan's git-ignored workspace, then
   `finishing-a-development-branch` for `p5-admin-review-audit`.
3. Report in the AGENTS.md format: SKILLS LOADED / built / commands and results /
   tests added / deviations / new open questions, plus the exhaustive "Rulings I
   made" list (32 `Ruling:` lines in the ledger, each with its cost if wrong) and
   the "Deferred minors" list (6 lines, all in the ledger).
4. Then P6 Tasks 2-7, from `docs/superpowers/plans/2026-11-25-p6-dashboards-reports.md`.

## Still owed by the owner (blocking nothing yet, but the figures depend on them)

- **Q28**: the authoritative definition of المتبقي -- column `CE` as written, or
  `CF - CG` recomputed. Ruled provisionally as R2 (`CF - CG`); the sheet's own
  two columns disagree by 33,539.37 across the workbook.
- **Q29 / Q30**: see `docs/OPEN_QUESTIONS.md`.
- **Q2**: the budget dates and the carry-over between the two budgets.
