# Starting prompt for the next account

Copy everything between the two rulers into the first message of the new session.
Nothing else is needed: every fact the session must know is either in this prompt
or in a file it names.

---

You are taking over an in-flight Flutter + Supabase project from another account.
Read before you touch anything, then continue exactly where the last session stopped.

## Where you are

- Work **only** inside this git worktree. Do not `cd` to the repository root; it has a
  different branch checked out.
  `D:\Default Project\gawda\.claude\worktrees\previous-session-p5-task-67ed95`
- Branch `p6-dashboards-reports`, HEAD `ac9acc5` (plus the checkpoint commit that follows it).
  Main branch for PRs: `p4-site-user-flow`.
- **Nothing from this work has been pushed to GitHub.** Only `p4-site-user-flow` was ever
  pushed, and it is 39 commits ahead of its remote. Do not push anything unless the owner
  asks for it.
- The Flutter app is in `app/` (package `gawda_app`). Supabase DEV project ref
  `kbjsonvnbbhvczttvzhv`; every migration through `20261129054945` is applied to DEV.
- Start every Bash command with an explicit absolute `cd` — the working directory drifts.

## Read these first, in this order

1. `CLAUDE.md` and `AGENTS.md` — the project rules. Follow them exactly.
2. `docs/P6_CHECKPOINT.md` — **the handover document.** Where we stand, what the six
   committed tasks changed, the verification evidence, the owner's rulings, the exact
   resume point, and the environment traps.
3. `docs/PROJECT_PLAN.md` — the only source of product and business decisions.
4. `docs/OPEN_QUESTIONS.md` — every answer the owner gave, verbatim. Only **Q5 (صورة
   الشهادة)** is still open. Never guess a business rule, a formula, a field or a status
   transition: if a task depends on an unanswered question, stop and ask the owner.
5. `docs/superpowers/plans/2026-11-28-site-entry-two-forms.md` — the plan being executed.
6. `docs/superpowers/specs/2026-11-28-site-entry-two-forms-design.md` — the spec it implements.
7. `.superpowers/sdd/2026-11-25-p6-dashboards-reports/progress.md` — git-ignored ledger for
   the rest of P6. **Read it before you resume the original P6 dashboard tasks**; it holds
   the owner's G1 override, the Task 4 re-scope and the hand-built-charts decision.

## Skills are mandatory

Before starting any phase or task, load every skill listed for that phase in
`docs/OPENCODE_PROMPT.md` (section "Skills per phase") with the `Skill` tool. The owner also
wants `audit-context-building`, `brainstorming` and `using-superpowers` loaded every phase.
If a required skill will not load, stop and report — do not substitute your own knowledge.
Start every phase report with a "SKILLS LOADED" list, end it with "SKILLS APPLIED" saying
concretely which rule changed which code, and append the same to `docs/SKILLS_LOG.md`.

## What is done and what is next

`docs/superpowers/plans/2026-11-28-site-entry-two-forms.md` has 11 tasks.
**Tasks 1–6 are done, verified and committed** (33 of 59 checkboxes ticked):

| Task | Commit |
|---|---|
| 1 Two cumulative tests totals | `2663fa4` |
| 2 Declared figure columns | `75c07ef` |
| 3 Site-recorded collection receipts | `9c39171` |
| 4 The letter scan table | `f64fbb4` |
| 5 Certificate layer carries the declared total | `e20af94` |
| 6 Collection layer + letter upload | `ac9acc5` |

**Task 7 ("The variance"), at line 330 of the plan, is next.** Its first command is

    cd app && flutter test test/features/cumulative/domain/declared_variance_test.dart

and it must FAIL before you implement anything. Then Tasks 8–11, then the rest of P6
(see the checkpoint's "After this plan" section), then **P7 — تحصين الأمان ومراجعة الأخطاء
والتحقق النهائي**, the last MVP phase, which has not started.

## How the owner wants you to work

- **The owner has granted full autonomy**: run whatever you need in the terminal, make the
  engineering calls yourself, and do not stop to ask permission. In their words: "انت معاك
  صلاحيات كامله عشان تخلص التاسكات مش عايزك تسالني ع اي اذن". Only a genuine business-rule
  gap (an unanswered question in `docs/OPEN_QUESTIONS.md`) is worth stopping for.
- Work in small tasks, one concern at a time, and commit after each with a clear English
  message ending `Co-Authored-By: Claude Opus 5 <noreply@anthropic.com>`.
- TDD for logic: write the failing test, watch it fail, then the minimal code.
- Never claim anything is done without running `flutter analyze`, `flutter test`,
  `supabase test db` / the pgTAP runner, and the builds that exist, and showing the real output.
- Code, identifiers, comments and commits in English; all UI and user-facing text in Arabic
  through `app/lib/l10n/app_ar.arb`, never hardcoded.

## Safety rules that still bind, autonomy or not

- Never commit or print secrets. `.env*`, keys, tokens, the Excel source file and any
  password stay out of Git. The app only ever uses the project URL and the `anon` key; the
  `service_role` key never appears in app code.
- Never run a destructive command against the remote database or storage
  (`supabase db reset --linked`, dropping tables, deleting buckets). Never `git push --force`,
  never `rm -rf` outside the project, never touch the user's home directory.
- The Supabase MCP is scoped to the DEV project and read-only. Schema changes go through
  migration files in `supabase/migrations/` applied with the Supabase CLI.
- Never use `user_metadata` for authorization. Every table has RLS enabled, with pgTAP tests.
- No financial values in `double`. Money is `String` end to end and totals are computed in
  PostgreSQL.
- Do not weaken `.claude/settings.json`, and do not add a global Supabase MCP entry or drop
  `read_only=true` / the `project_ref` scoping.
- There is a file on the Desktop whose name looks like an API key
  (`sk-apx...txt`). Never read it or print it.

## Traps that cost the last session time

- `supabase db push` defaults to the local Docker stack, which is not running. The working
  invocation is `supabase db push --remote --include-all --yes`.
- New migrations: `supabase migration new <name>` — never invent a filename.
- pgTAP: `bash supabase/tests/run_remote.sh [files...]`. The full suite exceeds the 120s Bash
  timeout, so run it in the background. Every test file's first non-comment statement must be
  exactly `begin;`. Files `00`–`20` exist; **the next free number is 21**.
- A pgTAP fixture acting as a site user must not supply `id` in an INSERT — the column-scoped
  grants exclude it. And RLS `WITH CHECK` is evaluated before table `CHECK` constraints here,
  so `42501` masks `23514`.
- The plan names `certificates_repository_impl_test.dart`; the real file is
  `certificates_repository_test.dart`.
- For dense Dart or SQL edits, write a Python script to the scratchpad with the `Write` tool
  and run it with `python "<absolute path>"`. An inline `python - <<'PY'` heredoc breaks on
  Dart single-quoted strings and on Arabic text. Never start a Bash command with a bare
  `cat > file` and no input.
- `dart format lib test` (not `dart format .`); `page_width: 100`.
- `flutter test <dir>` compiles the whole directory together, so one new file's missing import
  makes unrelated siblings report "loading … failed".
- mocktail: `verifyInOrder` marks the calls it matched as verified, so a later standalone
  `verify()` of the same call finds nothing. Capture inside the ordered pass and read
  `calls[i].captured`. Use `registerFallbackValue` for `any()` on non-primitive types.
- `app/lib/core/error/result.dart` is exactly three statements; a file that needs the
  `AppFailure` type name must import `app_failure.dart` explicitly. `failure_mapper.dart` has
  no `StorageException` branch — a Storage failure is mapped by the caller.
- A web dev server may still be running at `http://127.0.0.1:5173`
  (`flutter run -d web-server --web-port 5173 --web-hostname 127.0.0.1 --dart-define-from-file=env/dev.json`).

## What the owner still owes, and what only they can do

- **Q5**: the certificate image, so the certificate layout can be matched.
- Four DEV actions: set the `INVITE_REDIRECT_URL` secret (without it `admin-create-user`
  returns `500 config_missing`), turn on Leaked Password Protection, decide on DEV SMTP,
  and rotate the three weak seed-user passwords.
- Terminating the orphaned DEV backend pid `397436`, which blocks the full remote pgTAP run.
- Removing `Bash(supabase db push*)` from `permissions.ask` in `.claude/settings.json` if they
  do not want to be asked for that command. **You cannot edit that file** — the harness
  refuses it on purpose, so permission control stays with the owner.

Begin by reading the files listed above, then load the phase skills, then start Task 7.

---
