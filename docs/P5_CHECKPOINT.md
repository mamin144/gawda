# P5 checkpoint — 2026-11-25

Stopped mid-phase on purpose (usage limit). Resume from here; nothing is lost.

## Where P5 stands

Plan: `docs/superpowers/plans/2026-11-25-p5-admin-review-audit.md` (8 tasks).
Ledger: `.superpowers/sdd/2026-11-25-p5-admin-review-audit/progress.md` (git-ignored,
holds every `Ruling:` line and the per-task completion lines — read it first).
Branch: `p5-admin-review-audit`. Executor skill: `executing-plans` (inline).

| Task | State |
| --- | --- |
| 1 — audit_logs index + pgTAP | complete (`372f0bf`) |
| 2 — map return_note_required / reopen_reason_required | complete (`7dc7cb7`) |
| 3 — admin review actions + cross-site query | complete (`7273a6e`) |
| 4 — review queue, status chips, admin nav | complete (`986587f`) |
| 5 — certificate detail (preview, approve, return, reopen) | **in flight, step 2 of 6** |
| 6 — records list with search and filters | not started |
| 7 — audit log viewer (`features/audit/`) + DI | not started |
| 8 — verification + docs | not started |

Task 5 BASE for `task-done`: `986587f18845cbeed9ebf8d46a4a07ebe0db80a0`.

## Exact resume point (Task 5)

Written but **not yet verified**, committed as WIP in this checkpoint commit:

- `app/test/features/certificates/presentation/admin_certificate_cubit_test.dart`
  — 12 tests, the spec for the cubit (step 1, RED confirmed: `open` undefined).
- `app/lib/features/certificates/presentation/bloc/admin_certificate_cubit.dart`
  — the step-2 implementation. **Never run.**

First command on resume (nothing else before it):

```
cd app && flutter test test/features/certificates/presentation/admin_certificate_cubit_test.dart
```

Expected: GREEN (12 tests). If red, debug the cubit, not the test — the test is the spec.

Watch-outs in that implementation, if it is red:
- `_act` emits `actionInFlight: true` before awaiting; the failure test expects the
  final state to equal a `copyWith(actionError: …)` of the pre-action state, so
  `actionInFlight` must be back to `false` on that path.
- the success test wants `certs.getById` called exactly twice (open + reload) and
  `sites.list()` is not re-called by `_reload`.

## Then, still in Task 5

- Step 3 (RED): `app/test/features/certificates/presentation/admin_certificate_page_test.dart`
  — `in_review` shows "موافقة مبدئية" + "إرجاع بملاحظة" and no "إعادة فتح"; `approved`
  shows only "إعادة فتح"; `awaiting_signature` and `draft` show none (Review Focus 1);
  the return dialog refuses an empty/whitespace note with `l10n.fieldRequired` and
  calls the cubit with a trimmed note; same for the reopen reason; `image/jpeg`
  renders an `Image`, `application/pdf` renders only "فتح الملف"; tapping it calls
  the injected `UrlOpener` with the signed URL; a failed action shows the mapped
  Arabic message in a `SnackBar`.
- Step 4 (GREEN): `flutter pub add url_launcher`; add l10n keys
  `actionApproveForSigning, actionReturn, actionReopen, returnDialogTitle,
  returnNoteLabel, reopenDialogTitle, reopenReasonLabel, attachmentsTitle,
  attachmentOpen, attachmentPreviewFailed, certificateApproved, certificateReturned,
  certificateReopened` to `app/lib/l10n/app_ar.arb` + `flutter gen-l10n`; write
  `attachment_preview.dart` and `admin_certificate_page.dart`; replace the
  `/admin/review/:id` → `const SizedBox.shrink()` placeholder in
  `app/lib/core/router/app_router.dart` with `AdminCertificatePage`.
- Step 5: `flutter analyze` → `No issues found!`, then the whole `flutter test` suite.
- Step 6: commit `feat(app): admin certificate detail with preview, approve, return and reopen`,
  append the Task 5 ledger entry, then
  `bash .claude/skills/executing-plans/scripts/task-done docs/superpowers/plans/2026-11-25-p5-admin-review-audit.md 5 986587f18845cbeed9ebf8d46a4a07ebe0db80a0 -- bash -c "cd app && flutter test"`.

## Then tasks 6, 7, 8 (no check-ins — owner granted full autonomy)

Task 7 adds an `auditRepo` parameter to `App`, which breaks `app/test/app_test.dart`
(`App(repo:, sitesRepo:, usersRepo:, certsRepo:)`) — fix it in the same task.

Task 8 must run and report the real output of: `flutter analyze`, `flutter test`,
`bash supabase/tests/run_remote.sh` (backgrounded — the full suite exceeds the
120 s Bash timeout; full suite is `Files=13, Result: PASS`), the Deno Edge Function
tests, `flutter build web --dart-define-from-file=env/dev.json`,
`flutter build apk --debug --dart-define-from-file=env/dev.json`, `node verify_p0.mjs`,
and the Supabase MCP `get_advisors`; append per-task entries to `docs/SKILLS_LOG.md`;
write the P5 report into `docs/PROGRESS.md`; add R4 (search scope) and R7 (periods
older than 12 months) to `docs/OPEN_QUESTIONS.md`.

After Task 8: the one whole-branch review from `executing-plans` (package from
`git merge-base main HEAD`), re-grade findings, fix Critical/Important in one TDD
pass, ledger the rest, then collect every `Ruling:` and `minor (deferred)` line from
the ledger into the final message and delete the workspace directory.

## Environment notes that cost time to rediscover

- Every Bash command must start with an explicit absolute `cd` — the working
  directory flips between the worktree root and `app/` between calls.
- `supabase db push` needs `--remote --yes`.
- Large heredocs fail (`unexpected EOF`); use `Write` for big files.
- `flutter gen-l10n` prints a benign l10n.yaml notice; `flutter test` may prepend
  `flutter pub get` output. Both harmless.
