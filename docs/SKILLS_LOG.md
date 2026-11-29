# Skills Log - Site Financial Quality Tracking System

## P0: Environment Bootstrap - Verified Skills

| Skill Name | Source Repo | Install Path | Verified | One Quoted Rule |
|---|---|---|---|---|
| using-superpowers | Obra/superpowers | .agents/skills/using-superpowers | yes | "Invoke relevant or requested skills BEFORE any response or action — including clarifying questions, exploring the codebase, or checking files." |
| brainstorming | Obra/superpowers | .agents/skills/brainstorming | yes | "Use BEFORE any creative work - creating features, building components, adding functionality, modifying behavior, or planning anything new" |
| writing-plans | Obra/superpowers | .agents/skills/writing-plans | yes | "Every plan MUST start with this header: `# [Feature Name] Implementation Plan`, followed by Goal, Architecture, Tech Stack, and Spec sections" |
| executing-plans | Obra/superpowers | .agents/skills/executing-plans | yes | "Use when executing an implementation plan in the current session as the implementer yourself" |
| test-driven-development | Obra/superpowers | .agents/skills/test-driven-development | yes | "Use when implementing any feature or bugfix, before writing implementation code" |
| systematic-debugging | Obra/superpowers | .agents/skills/systematic-debugging | yes | "Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes" |
| verification-before-completion | Obra/superpowers | .agents/skills/verification-before-completion | yes | "Use when about to claim work is complete, fixed, or passing, before committing or creating PRs" |
| flutter-apply-architecture-best-practices | flutter/agent-plugins | .agents/skills/flutter-apply-architecture-best-practices | yes | "Architects a Flutter application using the recommended layered approach (UI, Logic, Data)" |
| flutter-build-responsive-layout | flutter/agent-plugins | .agents/skills/flutter-build-responsive-layout | yes | "Use `LayoutBuilder`, `MediaQuery`, or `Expanded/Flexible` to create a layout that adapts to different screen sizes" |
| flutter-add-widget-test | flutter/agent-plugins | .agents/skills/flutter-add-widget-test | yes | "Implement a component-level test using `WidgetTester` to verify UI rendering and user interactions" |
| flutter-setup-declarative-routing | flutter/agent-plugins | .agents/skills/flutter-setup-declarative-routing | yes | "Configure `MaterialApp.router` using a package like `go_router` for advanced URL-based navigation" |
| flutter-implement-json-serialization | flutter/agent-plugins | .agents/skills/flutter-implement-json-serialization | yes | "Create model classes with `fromJson` and `toJson` methods using `dart:convert`" |
| dart-run-static-analysis | dart-lang/skills | .agents/skills/dart-run-static-analysis | yes | "Execute `dart analyze` to identify warnings and errors, and use `dart fix --apply` to automatically resolve mechanical lint issues" |
| dart-use-pattern-matching | dart-lang/skills | .agents/skills/dart-use-pattern-matching | yes | "Applies Dart 3 pattern matching, switch expressions, and destructuring idiomatically to validate data schemas" |
| supabase | supabase/agent-skills | .agents/skills/supabase | yes | "Use when doing ANY task involving Supabase. Triggers: Supabase products (Database, Auth, Edge Functions, Realtime, Storage)" |
| supabase-postgres-best-practices | supabase/agent-skills | .agents/skills/supabase-postgres-best-practices | yes | "Enable RLS on every table in any exposed schema. This is critical in Supabase because tables in exposed schemas can be reachable through the Data API" |
| ui-ux-pro-max | nextlevelbuilder/ui-ux-pro-max-skill | .agents/skills/ui-ux-pro-max | yes | "UI/UX design intelligence for web, mobile, and desktop. Use when designing, building, reviewing, or fixing interfaces" |
| subagent-driven-development | Obra/superpowers | .agents/skills/subagent-driven-development | yes | "Use when executing implementation plans with independent tasks in the current session" |
| dart-add-unit-test | dart-lang/skills | .agents/skills/dart-add-unit-test | yes | "Write and organize unit tests for functions, methods, and classes using `package:test`" |
| dart-fix-runtime-errors | dart-lang/skills | .agents/skills/dart-fix-runtime-errors | yes | "Uses get_runtime_errors and lsp to fetch an active stack trace, locate the failing line, apply a fix, and verify resolution" |
| sharp-edges | trailofbits/skills | .agents/skills/sharp-edges | yes | "Identifies error-prone APIs, dangerous configurations, and footgun designs that enable security mistakes. Use when reviewing API designs, configuration schemas, cryptographic library ergonomics" |
| insecure-defaults | trailofbits/skills (plugin `plugins/insecure-defaults`, vendored) | .agents/skills/insecure-defaults | yes | "Detect insecure default configuration in a codebase - fallback secrets, seeded default credentials, fail-open switches, weak crypto, permissive access, and debug leakage" |
| audit-context-building | trailofbits/skills | .agents/skills/audit-context-building | yes | "Enables ultra-granular, line-by-line code analysis to build deep architectural context before vulnerability or bug finding" |

## Mapped / Renamed Skills (not exact match)

| Expected Name | Actual Skill | Reason | Mapping Note |
|---|---|---|---|
| declarative-routing | flutter-setup-declarative-routing | Close match; `flutter-setup-declarative-routing` configures go_router which is the planned routing solution | Exact name difference, functionality matches |
| json-serialization | flutter-implement-json-serialization | Close match; `flutter-implement-json-serialization` maps JSON keys to classes manually with `dart:convert` (`fromJson`/`toJson`) | Exact name difference; note it does NOT cover `freezed`/`json_serializable` codegen |
| flutter-responsive-layout | flutter-build-responsive-layout | `flutter-responsive-layout` does not exist upstream. `npx skills add flutter/agent-plugins --list` (re-run 22 Nov 2026) shows only two layout skills: `flutter-build-responsive-layout` (adaptive layouts with `LayoutBuilder`/`MediaQuery`) and `flutter-fix-layout-issues` (overflow/unbounded-constraint fixes) | Single skill kept; there is no duplicate. Earlier reports listing both names were wrong |

## Skills With No Available Install (documented gap, not a mapping)

| Expected Name | Status | Evidence |
|---|---|---|
| flutter-bloc | NOT INSTALLED - no BLoC skill exists upstream | `npx skills add flutter/agent-plugins --list` returns 25 skills, none BLoC/Cubit related. `flutter-apply-architecture-best-practices` (the closest candidate) contains 0 matches for `bloc` or `cubit`. No substitute is claimed. Owner approved the `flutter_bloc` package without a skill as a documented exception on 22 Nov 2026 (closed in `docs/OPEN_QUESTIONS.md`); in P2 check `flutter_bloc` APIs with Context7. |
| static-analysis (optional) | NOT INSTALLED | Optional per `docs/OPENCODE_PROMPT.md` 1.4 ("use only if Semgrep is installable for free"). Only needed in P7; decide there. |

## Superpowers delivery note

The prompt (1.4 / 1.6) says superpowers is delivered as an OpenCode plugin. It is installed here as the 8 project skills under `.agents/skills/` (source `obra/superpowers`, recorded in `skills-lock.json`); `opencode plugin list` shows only `opencode-dcp`, so the superpowers *plugin* is not installed. The skills load with the `skill` tool, which is what the phases require.

## Skills Log Summary

- **Total skills installed**: 23 (23 required, 0 extras)
- **All required P0 skills verified**: Yes (23/23 loadable via the `skill` tool; `flutter-bloc` has no upstream skill and is logged as an explicit gap above)
- **MCP servers**: Configured and connected (supabase read-only, dart local, context7 remote)
- **Git repo**: Initialized with first commit
- **docs/ layout**: Required files in place (`PROJECT_PLAN.md`, `OPENCODE_PROMPT.md`, `OPEN_QUESTIONS.md`, `PROGRESS.md`, `SKILLS_LOG.md`); `AGENTS.md` lives at the repo root (required by `verify_p0.mjs`)
- **.gitignore**: Correctly ignores `.env*`, `/app/env/`, `*.xlsx`, `*.xlsm`, build outputs

## Key Security Rules Logged

- Never use `user_metadata` for authorization (from supabase skill)
- Enable RLS on every table (from supabase-postgres-best-practices)
- Invoke skills before any response/action (from using-superpowers)
- Verify before claiming completion (from verification-before-completion)

## P0 Verification Evidence (22 November 2026)

### Toolchain gate
`python` and `python3` are both required by the approved UI/UX tooling. After installing Python 3.13.17 to `D:\Tools\Python313`, `python --version` worked but `python3` did not, because CPython's Windows installer ships only `python.exe` and `py.exe`. The owner approved a hard link (not a copy):

```powershell
New-Item -ItemType HardLink -Path "D:\Tools\Python313\python3.exe" -Target "D:\Tools\Python313\python.exe"
```

Result: `LinkType: HardLink`, `Length: 105696`, and `fsutil hardlink list` shows exactly 2 links (`python3.exe`, `python.exe`) to the same file data.

Verified with `PATH` rebuilt from the registry (equivalent to a fresh terminal):

| Command | Output | Exit |
|---|---|---|
| `where python` | `D:\Tools\Python313\python.exe` then `...\WindowsApps\python.exe` | 0 |
| `where python3` | `D:\Tools\Python313\python3.exe` then `...\WindowsApps\python3.exe` | 0 |
| `python --version` | `Python 3.13.17` | 0 |
| `python3 --version` | `Python 3.13.17` | 0 |

Both resolve first to `D:\Tools\Python313\` and report `Python 3.13.17`. The Microsoft Store App Execution Alias stubs are shadowed.

### Evidence pass
| Check | Result |
|---|---|
| `opencode mcp list` | context7 `connected`, dart `connected`, supabase `connected` (an unrelated stale global `shadcn` entry fails on a missing path and is out of scope) |
| `opencode plugin list` | `opencode-dcp 3.2.1` from `@tarquinen/opencode-dcp@latest` |
| `supabase --version` | `3.2.0` |
| `node verify_p0.mjs` | `Missing required: 0` (23/23 skills); 8/8 required files; no stray files; no forbidden tracked files; secret scan clean; `plugins (V2 array): OK`; `permissions (V2 array): OK 11 rules`; `deny shell actions: all 4 OK`; `deny secret/file reads: all 4 OK` |
| `git status --short` | clean |
| `git log --oneline -3` | `8ce6580`, `58a9528`, `d7a3f1b` |

### Checker updated for OpenCode V2 (verifier-only fix, owner-authorized)

`verify_p0.mjs` previously printed `plugin entries: none` and `permission block: NO` because its old lines 83-84 searched for the retired V1 keys `"plugin"` and `"permission"`. The live config correctly uses the V2 keys `"plugins"` and `"permissions"` (Desktop CLI `2.1.4`).

The verifier was fixed to validate V2 and to **strengthen** the security assertion rather than relax it:

- `plugins (V2 array)` — requires a non-empty `"plugins"` array and prints its contents.
- `permissions (V2 array)` — requires a non-empty `"permissions"` array and prints the rule count.
- `deny shell actions` — asserts each of `rm -rf *`, `git push --force*`, `supabase db reset*`, `supabase projects delete*` still carries `"effect": "deny"`.
- `deny secret/file reads` — asserts each of `*.env`, `*.env.*`, `*.xlsx`, `*.xlsm` still carries `"effect": "deny"`.

Final run (fresh terminal, Python on PATH) printed `plugins (V2 array): OK "@tarquinen/opencode-dcp@latest"`, `permissions (V2 array): OK 11 rules`, `deny shell actions: all 4 OK`, `deny secret/file reads: all 4 OK`, with no `MISSING`, `ERROR`, `WARNING`, `plugin entries: none`, or `permission block: NO`. `opencode.json` was not modified.

## P0 Remediation — 22 November 2026

### Skills Loaded

`using-superpowers`, `brainstorming`, `writing-plans`, `executing-plans`, `subagent-driven-development`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`, `flutter-implement-json-serialization`, `flutter-build-responsive-layout`, `flutter-add-widget-test`, `dart-run-static-analysis`, `dart-use-pattern-matching`, `dart-add-unit-test`, `dart-fix-runtime-errors`, `supabase`, `supabase-postgres-best-practices`, `ui-ux-pro-max`, `insecure-defaults`, `sharp-edges`, `audit-context-building`.

### Skills Applied

- `writing-plans`: recorded the narrowly scoped P0 remediation plan before modifying project records.
- `systematic-debugging`: traced the Supabase CLI verification failure to its blocked local telemetry write rather than treating it as a project failure.
- `verification-before-completion`: verified the installed Supabase package (`3.2.0`), available skill directories, Git state, and C: free space from live command output; did not claim P0 complete.
- `supabase`, `supabase-postgres-best-practices`, `insecure-defaults`, and `sharp-edges`: retained the private, read-only project-scoped MCP posture and did not introduce credentials, permissive access, or schema changes.
- `ui-ux-pro-max`: retained `python3` as a prerequisite for P2 rather than bypassing its required helper.
- `flutter-apply-architecture-best-practices`: recorded the owner-approved `flutter_bloc` package decision without falsely claiming a nonexistent BLoC skill is installed.
- `sharp-edges`: migrated the OpenCode configuration to V2 so secure restrictions use active `permissions` rules instead of obsolete V1 fields that could be silently ignored.
- All remaining loaded skills: no product or database code exists yet, so their implementation-specific rules were not applied in P0.

## P0 Final Verification — flutter doctor (22 November 2026)

Run from a fresh terminal (PATH rebuilt from the registry, so `D:\Tools\Python313` is active): `flutter doctor -v`, exit code 0.

| Check | Result | Detail |
|---|---|---|
| Flutter | OK | 3.47.6 stable at `C:\flutter`, Dart 3.13.5, DevTools 2.60.0 |
| Windows Version | OK | Windows 11 / 26H2 |
| Android toolchain | OK | SDK 37.0.0, platform `android-37.0`, build-tools `37.0.0`, emulator 37.2.12.0, JDK 17.0.20.1+1-LTS, all licenses accepted |
| Chrome (web) | OK | `C:\Program Files\Google\Chrome\Application\chrome.exe` |
| Visual Studio | FAIL | Not installed — Windows desktop only |
| Connected device | OK | Windows (desktop), Chrome (web), Edge (web) |
| Network resources | OK | All available |

**Blocker verdict:** no blocker for Android builds; no blocker for Web builds. The only failing category is Visual Studio, which is required exclusively for Windows desktop apps and is not a project target (Android + Web). It was reported and intentionally not remediated, per the owner's "do not fix it yet" instruction.

### Final P0 evidence in the same pass

- `node verify_p0.mjs` exit 0, 1552 lines, `Missing required: 0`, all 23 required skills `OK`, all 8 required files `OK`, `Stray files in wrong place: none`, `Tracked files that must NOT be tracked: none`, secret scan clean (`sb_secret_` none, JWT none, publishable key none).
- Supabase MCP checks: `url present: yes`, `read_only=true: yes`, `project_ref present: yes`, `forbidden groups: none`, `plugins (V2 array): OK "@tarquinen/opencode-dcp@latest"`, `permissions (V2 array): OK 11 rules`, `deny shell actions: all 4 OK`, `deny secret/file reads: all 4 OK`.
- `git status --short` -> clean. `git log --oneline -4` -> `1a35f76`, `b8705ec`, `8ce6580`, `58a9528`.
- No `MISSING`, `ERROR`, `WARNING`, `plugin entries: none`, or `permission block: NO` line exists in the output.

## Executor switch to Claude Code (22 November 2026)

OpenCode is retired; Claude Code executes the project. Skills stay sourced in `.agents/skills/` (`skills-lock.json`) and are copied to `.claude/skills/` so the Claude Code `Skill` tool discovers them. `node verify_p0.mjs` reports all 23 required skills `OK` and `.claude/skills identical to .agents/skills: yes (222 files)`. After installing or updating a skill in `.agents/skills/`, re-copy it to `.claude/skills/` and re-run the verifier.

## P1 Database and Security: SKILLS LOADED (22 November 2026)

Loaded with the Claude Code `Skill` tool at the start of P1: `supabase`, `supabase-postgres-best-practices`, `writing-plans`, `test-driven-development`, `insecure-defaults`, `sharp-edges`, `verification-before-completion` (all 7 required by `docs/OPENCODE_PROMPT.md`).

Applied so far, in the plan only (no code yet):
- `writing-plans`: required header, Global Constraints, Review Focus (5 items, each with a test in its owning task), Interfaces per task, self-review.
- `supabase`: SECURITY DEFINER helpers in non-exposed `private` schema with `search_path = ''`; `TO authenticated` + ownership predicates; `(select auth.uid())`; explicit grants; `migration new` for filenames; advisors before completion; changelog check as Task 0 step 1.
- `supabase-postgres-best-practices`: indexes on FK/filter columns, `numeric(18,2)`, generated period columns.
- `test-driven-development`: every task starts with a failing pgTAP/Deno test.
- `sharp-edges` / `insecure-defaults`: storage path parser never raises (deny on malformed), no known seed passwords, service-only RPCs, idempotent finalize.

### P1 Task 0: Supabase changelog check (22 November 2026)

`supabase` skill rule "check the changelog first": fetched `https://supabase.com/changelog.md`. Breaking-change entries relevant to RLS, Storage, Data API grants, pgTAP or Edge Functions:
- 2026-04-28 Data APIs: new `public` tables are not exposed to the Data API by default (enforced on all projects since 2026-10-30). Every P1 table needs explicit `grant`s to `authenticated` (and RLS).
- 2026-07-22 Database: the version clause of `create extension` is ignored. Do not pin extension versions (`pgtap` is created without one).
- 2026-11-04 CLI v3: local by default, asks before hosted changes, so remote commands need `--remote` and an explicit confirmation.
- 2025-03-18 Auth/Storage: no DDL on the `auth`, `storage`, `realtime` schemas. Test helpers only insert rows into `auth.users`; own objects live in `public`, `private`, `tests`.
- 2026-10-12 TLS (CBC ciphers removed for Auth, Data APIs, Storage, Edge Functions): no action for this project.
- pgTAP, RLS-specific, Edge Functions-specific: none found.

Applied in Task 0: `test-driven-development` (smoke test written before the `enable_pgtap` migration; RED was not observed at the pgTAP level: the one `supabase test db --remote` attempt stopped at the CLI v3 agent consent gate before any test ran, and that command needs Docker anyway), `supabase` (`migration new` for the filename; verification uses `bash supabase/tests/run_remote.sh`, the R10 psql fallback because there is no Docker), `insecure-defaults` / `sharp-edges` (helpers file refuses to create objects unless included inside a test transaction).

Commit 2b3406f (controller, ruling R10): `supabase/tests/run_remote.sh` runs each `supabase/tests/database/*.test.sql` with the local psql 17 client against the linked pooler URL (no password in the URL; the password comes from the owner's pgpass, never from the repo or the command line). A file passes only when its TAP plan count equals its `ok` count with no `not ok` and no psql error. Fix round 1 hardened it: files whose first SQL statement is not `begin;` are refused and counted as FAIL (every remote run rolls back), and error detection is anchored to psql error lines (`^(psql:[^ ]* )?(ERROR|FATAL):`) so a test description containing "ERROR:" cannot cause a false FAIL.

### P1 Task 2: profiles, sites, user_sites, authorization helpers (23 November 2026)

SKILLS LOADED: `supabase-postgres-best-practices`, `supabase`, `test-driven-development`.
SKILLS APPLIED:
- `supabase`: security definer helpers live in the non-exposed `private` schema with `set search_path = ''` and an explicit `(select auth.uid())` check; `revoke execute from public, anon`; every policy is `to authenticated`; UPDATE policies have USING and WITH CHECK; no `user_metadata`; explicit grants to `authenticated` (new public tables are not auto-exposed) and nothing for `anon`; `migration new` for the filename.
- `supabase-postgres-best-practices`: `(select ...)` wrapping of `auth.uid()` and of the argument-free helpers in policies; index on `user_sites.site_id` (the PK covers `user_id`); least-privilege column-level UPDATE grants.
- `test-driven-development`: `02_profiles_sites.test.sql` written and run RED (fails on `relation "public.profiles" does not exist`) before the migration was applied.

### P1 Task 3: certificates (23 November 2026)

SKILLS LOADED: `supabase-postgres-best-practices`, `supabase`, `test-driven-development`, `verification-before-completion`.
SKILLS APPLIED:
- `supabase`: guard trigger function in the non-exposed `private` schema, `security invoker`, `set search_path = ''`, execute revoked from `public, anon, authenticated`; `alter default privileges for role postgres in schema private revoke execute on functions from public` before any new private function (R14); every policy is `to authenticated`; the UPDATE policy has USING and WITH CHECK; `revoke all ... from public, anon, authenticated` (the DEV default ACL hands `anon`/`authenticated` TRUNCATE/REFERENCES/TRIGGER/MAINTAIN on new public tables) then explicit grants; nothing for `anon`; `migration new` for the filename.
- `supabase-postgres-best-practices`: `numeric(18,2)` with a `check (amount >= 0)`; stored generated period columns; partial unique index (`where deleted_at is null`) whose leading `site_id` column covers the FK; index on `status`; `(select private.is_admin())` wrapping in the trigger; least-privilege column-level INSERT/UPDATE grants (status, site_id, created_by and soft-delete columns are not client-writable).
- `test-driven-development`: `03_certificates.test.sql` (48 tests) written and run RED against DEV (fails on `relation "public.certificates" does not exist`) before the migration was written; GREEN is run by the controller after `supabase db push` (R1, R11).
- `verification-before-completion`: no GREEN claim made; only the RED run and read-only checks were executed by the implementer.
- Fix round 1 (R14 revised): the per-schema default-ACL revoke does nothing (Postgres per-schema defaults can only add to the global defaults). The test now uses a catch-all guard instead: every function in `private` is checked for anon/authenticated execute, and only the three RLS helpers may be executed by authenticated (`supabase` rule: revoke `EXECUTE` from roles that should not call private functions). The guard also checks that the expected functions exist, so it cannot pass vacuously (`test-driven-development`: name the break). Suite: 4 files PASS (2/18/46/48).

### P1 Task 4: append-only audit log (23 November 2026)

SKILLS LOADED: `supabase-postgres-best-practices`, `supabase`, `test-driven-development`, `verification-before-completion`.
SKILLS APPLIED:
- `supabase`: `private.write_audit` (both overloads) is security definer in the non-exposed `private` schema with `set search_path = ''`, and execute is revoked from `public, anon, authenticated, service_role` per function (the per-schema default-ACL revoke is a no-op, so every function gets its own revoke); the 6-arg overload takes the actor from `(select auth.uid())`; the trigger function is `security invoker` with its own revoke; the SELECT policy is `to authenticated` with `(select private.is_admin())`; no INSERT/UPDATE/DELETE policies; `revoke all ... from public, anon, authenticated, service_role` then `grant select` to `authenticated, service_role` only; `migration new` for the filename.
- `supabase-postgres-best-practices`: `bigint generated always as identity` primary key; composite index on `(entity, entity_id)` matching the lookup pattern; `jsonb` for before/after snapshots; least privilege (no API role holds INSERT/UPDATE/DELETE/TRUNCATE); append-only enforced by a row-level BEFORE UPDATE OR DELETE trigger plus a statement-level BEFORE TRUNCATE trigger, so it holds for the table owner too.
- `test-driven-development`: `04_audit.test.sql` (34 tests) written and run RED against DEV (fails on `relation "public.audit_logs" does not exist`) before the migration was written; the site-user 0-row check is a plain `count(*)` with a precondition that rows exist, so it cannot pass vacuously.
- `verification-before-completion`: no GREEN claim made; GREEN (after `supabase db push`) is the controller's (R1, R11).

### P1 Task 5: status-transition RPCs (23 November 2026)

SKILLS LOADED: `supabase-postgres-best-practices`, `supabase`, `test-driven-development`.
SKILLS APPLIED:
- `supabase`: the five transition functions are security definer in the non-exposed `private` schema with `set search_path = ''`, fully qualified names and an explicit caller check (`(select private.is_admin())` / `(select private.has_site_access(site_id))`, both built on `auth.uid()`) because definer functions bypass RLS and the edit guard; the Data API surface is a `security invoker` wrapper in `public` with the same signature; execute is revoked per function from `public, anon, service_role` (the per-schema default-ACL revoke is a no-op and Supabase grants new `public` functions to anon/service_role) and granted to `authenticated` only; audit rows go through `private.write_audit` with `(select auth.uid())` as actor; `migration new` for the filename.
- `supabase-postgres-best-practices`: each function locks its row with `select ... for update` before checking status, so concurrent transitions serialize on the row and cannot both pass the from-status check; the lock is held only for one short statement sequence (lock-short-transactions); least privilege (no anon/service_role execute, private functions unreachable over the API); soft delete keeps the row and relies on the existing partial unique index (`where deleted_at is null`) so the period is freed.
- `test-driven-development`: `05_transitions.test.sql` (58 tests) written and run RED against DEV (fails on `function "private.submit_certificate(uuid)" does not exist`) before the migration was written; every negative test has a positive counterpart proving the fixture is real (site2's own user submits `c_site2`; s1 submits `c_draft2` after the admin/inactive/profile-less calls were rejected; a live `d_draft` blocks its period before the delete). `03_certificates.test.sql` test 6 allowlist extended with exactly the five private transition functions (plan unchanged). GREEN is run by the controller after `supabase db push`.

### P1 Task 6: attachments (23 November 2026)

SKILLS LOADED: `supabase-postgres-best-practices`, `supabase`, `test-driven-development`.
SKILLS APPLIED:
- `supabase`: `private.attachment_path_matches` lives in the non-exposed `private` schema as `security invoker` (no definer needed: it reads the parent certificate under the caller's RLS) with `set search_path = ''` and fully qualified names; execute revoked per function from `public, anon, service_role` (R14) and granted to `authenticated` only; both policies are `to authenticated`; the INSERT policy checks `uploaded_by = (select auth.uid())`; no UPDATE/DELETE policies; `revoke all ... from public, anon, authenticated, service_role` then explicit grants (table-level SELECT and column-level INSERT for `authenticated`, SELECT for `service_role`); nothing for `anon`; `migration new` for the filename.
- `supabase-postgres-best-practices`: partial unique index `attachments_active_sha256 (sha256) where deleted_at is null` for active-only dedup; index on the `certificate_id` FK (used by the RLS join); CHECK constraints for mime, size (1..2097152) and the sha256 format; `(select auth.uid())` / `(select private.is_admin())` wrapping in the policy; least-privilege column-level INSERT grant (uploaded_by, uploaded_at and the soft-delete columns are not client-writable).
- `test-driven-development`: `06_attachments.test.sql` (47 tests) written and run RED against DEV (fails on `relation "public.attachments" does not exist`) before the migration was written; every denial has a positive counterpart (s1 inserts `signed` on `c_await` before the admin is denied; s2 sees its own attachment before s1 is shown not to; 2097152 bytes accepted next to 2097153 rejected; the soft-deleted sha is accepted only after a precondition shows it is soft-deleted). `03_certificates.test.sql` test 6 allowlist extended with `private.attachment_path_matches(text,uuid)` (plan unchanged). GREEN is run by the controller after `supabase db push`.

### P1 Task 7: private certificates storage bucket (23 November 2026)

SKILLS LOADED: `supabase`, `supabase-postgres-best-practices`, `test-driven-development`.
SKILLS APPLIED:
- `supabase`: the bucket is private (`public = false`) with the 2097152-byte limit and the three mime types set on the bucket itself; both storage policies are `to authenticated` with a site-ownership predicate (not authentication alone, the BOLA/IDOR rule); no UPDATE policy, so upsert is impossible ("storage upsert requires INSERT + SELECT + UPDATE"), and no DELETE policy; `private.path_site_id` lives in the non-exposed `private` schema as `security invoker` with `set search_path = ''`; execute revoked per function from `public, anon, service_role` and granted to `authenticated` only; storage grants, RLS settings and other buckets untouched (no DDL on the storage schema beyond the policies); `migration new` for the filename.
- `supabase-postgres-best-practices`: RLS policies call a pure, `immutable` parser with no table access, and the site check is the existing `has_site_access` helper; malformed input is denied (null) instead of raising, with the uuid cast guarded by a strict regex inside CASE; the policies test `path_site_id(name) is not null` first because `has_site_access(null)` is true for admins (fail closed).
- `test-driven-development`: `07_storage.test.sql` (51 tests) written and run RED against DEV (fails on `objects_bucketId_fkey`: the `certificates` bucket does not exist) before the migration was written; every denial has a positive counterpart (s1 uploads and reads its own path before cross-site, malformed and other-bucket uploads are denied; s2 sees its own object before it is shown not to see s1's; the admin sees any site's object before the malformed-path object is shown hidden). The delete test pins what DEV does: `storage.protect_delete` (statement-level BEFORE DELETE trigger) raises 42501, and with `storage.allow_delete_query` set RLS alone deletes 0 rows; the session role then confirms the object still exists. `03_certificates.test.sql` test 6 allowlist extended with `private.path_site_id(text)` (plan unchanged). GREEN is run by the controller after `supabase db push`.

### P1 Task 8: finalize-certificate Edge Function and service RPCs (23 November 2026)

SKILLS LOADED: `supabase`, `supabase-postgres-best-practices`, `test-driven-development`, `sharp-edges`, `insecure-defaults`.
SKILLS APPLIED:
- `supabase`: `finalize_with_signed_copy` and `record_initial_file_deleted` are security definer with `set search_path = ''` and fully qualified names; they live in `public` because the Edge Function reaches them over the Data API. Execute is revoked per function from `public, anon, authenticated` (aclexplode test for PUBLIC) and granted to `service_role` only. `auth.uid()` is null for the service client, so the actor is an explicit `p_actor` checked against `profiles`/`user_sites` (an active `site_user` mapped to the site; `has_site_access` is not reused because it is true for admins). The `service_role`/secret key is used only inside the Edge Function. The function reads `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEYS` and `SUPABASE_SECRET_KEYS` (docs page "Environment variables"), with no fallback to the legacy keys. The caller's JWT is validated with `auth.getUser(jwt)`, never with `user_metadata`. supabase-js is pinned to an exact version (`2.119.0`, over 7 days old) in a per-function `deno.json`, and `deno.lock` is committed (npm-security guide). `migration new` gave the filename.
- `supabase-postgres-best-practices`: the certificate is locked with `select ... for update` before any check. `record_initial_file_deleted` takes the same lock order (certificate, then attachment), so a concurrent finalize and record cannot deadlock. The signed-copy check is one `exists` join on `storage.objects (bucket_id, name)`. Soft delete only: the attachment row is kept and only the storage object is hard-deleted.
- `test-driven-development`: `08_finalize.test.sql` (45 tests) was run RED against DEV (fails on `function "public.finalize_with_signed_copy(uuid,uuid)" does not exist`) before the migration; GREEN is the controller's after `supabase db push`. `handler_test.ts` was run RED (`Cannot find module .../handler.ts` and `.../_shared/auth.ts`) before the handler, then GREEN (17 passed). Fake clients record a call log, so the remove-then-record order and "no record after a failed remove" are asserted on real calls. Every denial has a positive counterpart: s2 finalizes its own `c_site2`; round 2 fails with only the old copy and passes with a new one.
- `sharp-edges`: fail closed on every empty/null edge. A missing `p_actor` → forbidden; a missing `approve_for_signing` audit row → `signed_copy_missing` (not "any signed copy qualifies"); an empty or whitespace bearer → 401; a non-uuid id → 400 before any RPC. RPC errors map through an allowlist of the four stable codes; anything else becomes a generic 500 `internal_error` with no database message.
- `insecure-defaults`: no secret has a fallback value. A missing or unparseable key env var gives 500 `server_misconfigured` instead of running with a default. Keys and the JWT are never logged. No CORS headers and no wildcard origin (mobile-only caller).

### P1 Task 9: admin-create-user Edge Function (23 November 2026)

SKILLS LOADED: `supabase`, `supabase-postgres-best-practices`, `test-driven-development`, `insecure-defaults`, `sharp-edges`.
SKILLS APPLIED:
- `supabase`: `public.audit_user_created` is security definer with `set search_path = ''` and fully qualified names; execute revoked from `public, anon, authenticated` (aclexplode test for PUBLIC) and granted to `service_role` only. `auth.uid()` is null for the service client, so the actor is an explicit `p_actor` checked against `profiles` (active admin). The caller is authorized only from its `profiles` row, read with the caller's user-scoped client so RLS applies (an inactive user cannot see its own row → 403); `user_metadata` is never read, and the invite passes only `redirectTo` (no `data`), so role/site data never land in user_metadata. supabase-js API confirmed against the pinned 2.119.0 typings and `search_docs`: `auth.admin.inviteUserByEmail(email, { redirectTo })`, `auth.admin.deleteUser(id)`, `AuthError.code` (`email_exists` / `user_already_exists` → 409). The secret key stays inside the Edge Function; supabase-js pinned to the same exact version with a committed `deno.lock`. `migration new` gave the filename.
- `supabase-postgres-best-practices`: least privilege on the new RPC; the audit payload's `site_ids` is one ordered `jsonb_agg` over the `user_sites` primary key (no extra index needed); the compensation deletes in FK order (user_sites → profiles → auth user) because `profiles.id` is `on delete restrict`.
- `test-driven-development`: `09_admin_create_user.test.sql` (14 tests) run RED against DEV (`function "public.audit_user_created(uuid,uuid)" does not exist`) before the migration; GREEN is the controller's after `supabase db push`. `handler_test.ts` and `_shared/env_test.ts` run RED (`Cannot find module .../handler.ts` / `.../env.ts`), then GREEN (27 and 19 passed). Fakes keep a call log so the compensation order (user_sites, profile, then deleteUser) and "no write before validation" are asserted on real calls; every denial has a 201 counterpart.
- `sharp-edges`: fail closed on empty/null edges: an empty `INVITE_REDIRECT_URL` is treated as missing (500 `config_missing`, checked before the invite, no fallback); `site_ids: null` or non-array → 400; duplicate ids compared after lowercasing; admin with site ids → 400; null `p_actor` → forbidden. Compensation removes the profile only if this call inserted it, so a re-invite of an existing user cannot delete that user's profile.
- `insecure-defaults`: no secret or URL has a default value (missing keys → 500 `server_misconfigured`, missing redirect → 500 `config_missing`). Errors from Auth/PostgREST never reach the response (generic `internal_error` / `create_failed`). Compensation failures log only the user id and step name, never the email, keys or JWT. No CORS headers.

### P1 Task 10: fake seed data (23 November 2026)

SKILLS LOADED: `supabase`, `supabase-postgres-best-practices`, `test-driven-development`, `insecure-defaults`, `sharp-edges`.
SKILLS APPLIED:
- `supabase`: the seed lives in `supabase/seed.sql` and is applied only through `supabase db push --include-seed --remote --yes` (wired by `[db.seed] sql_paths` in `config.toml`), never as ad-hoc SQL against the project; the fake accounts are written into `auth.users` **and** `auth.identities` (one `provider = 'email'` identity each) so the real sign-in path works instead of a table that merely looks populated; no `service_role` key appears anywhere in the repository, and no destructive statement was run. `--dry-run --include-seed` was used first and reported exactly `"seeds":["supabase/seed.sql"]` with no pending migrations.
- `supabase-postgres-best-practices`: fixed UUIDs (`5eed0000-...`) make the seed deterministic, so it can be verified and re-run safely; every insert ends in `on conflict ... do nothing`; the generated period columns (`period_year`, `period_month`, `period_half`) are never written — the database derives them — and the amounts are `numeric(18,2)` literals, never floats; the five certificates sit in five different half-month periods so the partial unique index `certificates_one_per_period` is exercised without being violated.
- `test-driven-development`: `supabase/tests/seed_verify.sql` (read-only) was written and executed **before** the seed: RED, `ERROR: seed check: expected 3 fake auth users, found 0`. After `db push --include-seed` the same file was re-run: GREEN, `NOTICE: seed check: all assertions passed` plus the evidence table (3 users / 3 profiles / 2 sites / 2 assignments / 5 certificates / 0 attachments). The full pgTAP suite was then re-run to prove the seed breaks nothing: `Files=10, Result: PASS` (367 assertions).
- `insecure-defaults`: no fake account has a usable shared password — each hash is `extensions.crypt(gen_random_uuid()::text, extensions.gen_salt('bf', 10))`, so nothing is recoverable, and the verifier actively tries seven common passwords against every stored hash and fails the check if any matches; the data is unmistakably fake (`@example.test`, names ending in `(seed)`, notes starting with "Fake"), so it cannot be confused with real financial records.
- `sharp-edges`: `db push` skips the seed when the database is already up to date (`"seeds":[]`), so the CLI run alone does not prove idempotency; the file was therefore executed twice directly with `psql` and an md5 over users, identities and certificates was compared before and after — identical, exit 0. The status-dependent columns (`submitted_at`, `locked_at`, `return_note`) mirror exactly what the transition RPCs set, so a seeded `returned` row is not a state the RPCs could never produce.

### P1 Task 11: advisors, deployment and evidence (23 November 2026)

SKILLS LOADED: `supabase`, `supabase-postgres-best-practices`, `verification-before-completion`, `insecure-defaults`.
SKILLS APPLIED:
- `verification-before-completion`: every statement in the phase report is backed by a command run in this session and its real output — `supabase functions list` (both `ACTIVE`, `verify_jwt: true`), `supabase db advisors --remote --type all --level info` and MCP `get_advisors` (same 8 findings), MCP `list_tables` (6 tables, `rls_enabled: true`, seed row counts), `Files=10, Result: PASS`, `17/25/2 passed | 0 failed`, the seed verifier NOTICE, and the RLS probe (site1 5/1/1, site2 0/1/1, admin 5/2/3). No phase was declared approved: approval is the owner's.
- `supabase`: deployed with `--use-api` because Docker is unavailable, naming both functions explicitly instead of "deploy all" and without `--prune`, so nothing can be deleted; `verify_jwt` was left at the platform default (`true`) because both functions are called by signed-in users; the platform-provided `SUPABASE_URL` / `SUPABASE_PUBLISHABLE_KEYS` / `SUPABASE_SECRET_KEYS` are present (listed only as digests), so no legacy key fallback is needed.
- `supabase-postgres-best-practices`: advisors re-read after seeding; 0 security ERROR/CRITICAL. The 5 unindexed-FK and 2 unused-index items stay INFO and are accepted: those foreign keys (`created_by`, `deleted_by`, `uploaded_by`, `actor_id`) are never used as filter predicates, and the two indexes serve planned screens rather than the current empty tables. No index was added for a hypothetical query.
- `insecure-defaults`: two gaps were found and are reported to the owner instead of being papered over — the project-level `auth_leaked_password_protection` WARN (enable HaveIBeenPwned checking in the dashboard) and the missing `INVITE_REDIRECT_URL` function secret, which makes `admin-create-user` answer `500 config_missing` by design rather than falling back to a default URL. The RLS probe also confirms the seed grants no cross-site visibility (site2 sees 0 of site1's 5 certificates).
## P2: App Foundation (23 November 2026)

Phase skills loaded at start (per docs/OPENCODE_PROMPT.md "Skills per phase" + mandatory set): `using-superpowers`, `brainstorming`, `audit-context-building`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `writing-plans`, `executing-plans`, `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing` (table name `flutter-declarative-routing`), `flutter-implement-json-serialization` (table name `flutter-json-serialization`), `dart-run-static-analysis`, `dart-use-pattern-matching`, `ui-ux-pro-max`, `flutter-build-responsive-layout` (table name `flutter-responsive-layout`), `supabase`. `flutter-bloc` remains the owner-approved documented exception (no such skill exists upstream); `flutter_bloc` is used with the architecture skill's layering.

### P2 Task 0: design system document

SKILLS LOADED: `ui-ux-pro-max`, `brainstorming`, `writing-plans`.
SKILLS APPLIED:
- `ui-ux-pro-max`: ran `--design-system` twice; both outputs (Enterprise Gateway/OLED, then Glassmorphism/Fira Code) were rejected as off-topic per the Query Contract and NOT persisted; the doc labels the style direction as fallback and adopts only verified targeted matches: `minimalism-and-swiss-style` with `rtl_level: full` (`--domain style --rtl=full`), the "Arabic Elegant" pairing (`--domain typography`), IBM Plex Sans Arabic (`--domain google-fonts`), the light Banking/Traditional Finance palette (`--domain color`), form error rules (`--domain ux`), and `Theme.of(context)`/darkTheme/no-hardcoded-colors (`--stack flutter`).
- `brainstorming`: understanding summary + decision log (D1-D7) written into `docs/DESIGN_SYSTEM.md`; business-fixed rules (status colors, 48dp targets, Western digits default) taken from PROJECT_PLAN.md, not invented.
- `writing-plans`: phase plan saved to `docs/superpowers/plans/2026-11-23-p2-app-foundation.md` with Global Constraints, Review Focus (5 failure modes pinned to tasks), interfaces and self-review.

### P2 Task 1: scaffold, strict analysis, env config, arabic font

SKILLS LOADED: `flutter-setup-declarative-routing`, `dart-run-static-analysis`, `supabase`, `test-driven-development`, `verification-before-completion`.
SKILLS APPLIED:
- `flutter-setup-declarative-routing`: scaffold step exactly as the skill prescribes (`flutter create`, platforms android+web only); `go_router` added now, router configured in Task 7.
- `dart-run-static-analysis`: `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml`, enables `strict-casts`/`strict-inference`/`strict-raw-types`, excludes `**/*.g.dart`, `**/*.freezed.dart`, `lib/l10n/gen/**`; formatter `page_width: 100`, `trailing_commas: preserve`. `flutter analyze` run after the task: No issues found.
- `supabase`: publishable key fetched with read-only MCP `get_publishable_keys`; `Supabase.initialize` parameter names verified against the 2.18.3 API docs (`url` + `publishableKey`; `anonKey` deprecated). `AppConfig.parse` rejects `sb_secret_` keys and service_role JWTs so a secret can never reach the client; only `app/env/dev.example.json` is committed (`git check-ignore` proves `dev.json` ignored, example not ignored).
- `test-driven-development`: `app_config_test.dart` (8 tests) written first and run RED (`'ConfigException' isn't a type`), then minimal implementation, GREEN 8/8.
- `flutter-build-responsive-layout`: removed the generated `"orientation": "portrait-primary"` lock from `web/manifest.json` (skill: never lock orientation).
- Deviation (minor, recorded): `AppConfig.fromEnvironment` is a validating factory reading `const String.fromEnvironment`, not a const constructor (validation cannot run in const context).

### P2 Task 2: sealed AppFailure and exception mapper

SKILLS LOADED: `dart-use-pattern-matching`, `test-driven-development`, `supabase`.
SKILLS APPLIED:
- `dart-use-pattern-matching`: mapper is a switch expression with object patterns (`AuthException(code: 'invalid_credentials')`, `AuthException(:final code, :final message)`); the sealed hierarchy is matched exhaustively without a default arm in a compile-time test; unknown AuthException codes are preserved in `ServerFailure`, never silently dropped.
- `test-driven-development`: 8 mapper tests run RED (missing files) before implementation; GREEN 16/16 total.
- `supabase`: exception constructors verified from the resolved pub-cache sources (`AuthException(message, {statusCode, code})`, `PostgrestException({required message, code, details, hint})`) instead of guessed.
- Platform correctness: `dart:io` `SocketException` detection lives in a conditional-import helper (`network_error_stub.dart` / `network_error_io.dart`) so the same code compiles for Web and Android.

### P2 Task 3: material 3 theme extensions and arabic rtl localization

SKILLS LOADED: `ui-ux-pro-max`, `dart-run-static-analysis`, `test-driven-development`, `systematic-debugging`.
SKILLS APPLIED:
- `ui-ux-pro-max`: every token in `AppTheme`/`AppSpacing`/`AppRadii`/`AppStatusColors` comes from DESIGN_SYSTEM.md (verified palette hex, 4/8/12/16/24/32/48 spacing, 8/12/16 radii, status pairs); 48dp minimum button size enforced in all three button themes; Arabic body height 1.5, letter-spacing 0, no text below 12; light AND dark themes provided (`--stack flutter` rule).
- `test-driven-development`: theme + l10n tests written first, run RED (both files fail to load), then implementation; GREEN 26/26.
- `systematic-debugging`: two failures diagnosed from real output before fixing — `gen-l10n` refused without `flutter: generate: true` (added flag), and `ThemeData.fontFamily` is not a getter (test corrected to assert `textTheme.bodyLarge!.fontFamily`); unused-import warning removed; final `flutter analyze` No issues found.
- All user-facing strings live in `lib/l10n/app_ar.arb`; RTL proven by widget test (`Directionality.of == rtl` under `Locale('ar')`).

### P2 Task 4: shared loading, empty and error widgets

SKILLS LOADED: `ui-ux-pro-max`, `flutter-build-responsive-layout`, `test-driven-development`.
SKILLS APPLIED:
- `test-driven-development`: 5 widget tests written first, run RED (missing widget files), then minimal implementation; GREEN 31/31 total.
- `ui-ux-pro-max`: error retry is a real >=48dp button (tested), loading announces via `Semantics(liveRegion: true)`, empty/error states are first-class widgets; icon sizes use the `AppSpacing.xxxl` token instead of a literal 48.
- Test-only helper `test/helpers/localized_app.dart` keeps localization/theme setup out of production code (writing-good-tests rule).

### P2 Task 5: auth data and domain layers

SKILLS LOADED: `flutter-apply-architecture-best-practices`, `flutter-implement-json-serialization`, `dart-use-pattern-matching`, `supabase`, `test-driven-development`, `systematic-debugging`.
SKILLS APPLIED:
- `flutter-apply-architecture-best-practices`: strict layering — `AuthService`/`ProfileService` (stateless API wrappers) -> `AuthRepositoryImpl` (single source of truth, returns domain `AppUser`) -> cubits; no Supabase type crosses into `domain/`.
- `flutter-implement-json-serialization` + `dart-use-pattern-matching`: `ProfileRow.fromJson` generated by json_serializable with exact column names (`full_name`, `is_active`); role mapping is a switch expression that fast-fails (`FormatException`) on unknown roles instead of silently defaulting; missing required keys throw (tested).
- `supabase`: profile read is `select('id, full_name, role, is_active').eq('id', userId).single()` under RLS; role never comes from `user_metadata`; a missing/inaccessible profile row on restore signs the user out (fail closed), while a network error keeps the persisted session (tested both).
- `test-driven-development`: 5 model tests + 12 repository tests run RED before implementation; GREEN 48/48 total. mocktail mocks only the two service seams; repository logic is real.
- `systematic-debugging`: freezed compile error (`_ProfileRow` missing `toDomain`) diagnosed from the real error text — freezed's generated class `implements` the interface, so the mapping moved to an extension; `prefer_initializing_formals` fixed with positional constructor params.

### P2 Task 6: session and login blocs with arabic login page

SKILLS LOADED: `flutter-apply-architecture-best-practices`, `dart-use-pattern-matching`, `ui-ux-pro-max`, `test-driven-development`, `systematic-debugging`.
SKILLS APPLIED:
- `flutter-apply-architecture-best-practices`: views are lean — `LoginPage` only renders `LoginState` and forwards events; all logic in cubits; `SessionCubit` owns session restore + event subscription and cancels it in `close()`.
- `dart-use-pattern-matching`: sealed `SessionState` matched exhaustively in `restore()`; failure-to-Arabic mapping in the page is an exhaustive switch over the sealed `AppFailure` (no default arm).
- `ui-ux-pro-max`: visible floating labels (never placeholder-only), inline Arabic error under each invalid field, failure banner uses `errorContainer/onErrorContainer` tokens, submit disabled + spinner while pending (tested), form constrained to the new `AppSpacing.formMaxWidth` (640) token.
- `test-driven-development`: 7 session + 5 login-cubit + 4 page widget tests written first and run RED; GREEN 64/64 total.
- `systematic-debugging`: 27 analyzer errors traced to ONE missing `flutter_bloc` import; three test-expectation mismatches fixed against real bloc semantics (equal states are deduplicated; trim+submitting is a single emit) after reading the actual Expected/Actual diff — production code was not bent to fit wrong tests.

### P2 Task 7: role-guarded go_router and role home placeholders

SKILLS LOADED: `flutter-setup-declarative-routing`, `flutter-apply-architecture-best-practices`, `test-driven-development`, `systematic-debugging`.
SKILLS APPLIED:
- `flutter-setup-declarative-routing`: `GoRouter` with `StatefulShellRoute`-ready structure, `initialLocation: /splash`, `refreshListenable` via `GoRouterRefreshStream` adapting the cubit stream to `ChangeNotifier`, `errorBuilder` omitted in favor of the redirect; `usePathUrlStrategy()` lives in `main.dart` so web URLs are clean (no `#`).
- `flutter-apply-architecture-best-practices`: views are lean; `AdminHomePage`/`SiteHomePage` only read `SessionCubit` state and render the welcome text; no navigation shell yet (YAGNI — P3/P4).
- `test-driven-development`: `resolveRedirect` (14 table-driven cases) and 3 router widget tests written first, run RED; GREEN 81/81 total.
- `systematic-debugging`: redirect rows for "site user at /admin" and "admin at /site" added to the Review Focus set and pinned to tests (Review Focus #3).

### P2 Task 8: app wiring, platform runs, verification, phase report

SKILLS LOADED: `verification-before-completion`, `dart-run-static-analysis`, `supabase`, `systematic-debugging`.
SKILLS APPLIED:
- `verification-before-completion`: every claim below backed by a command run in this session — `flutter analyze` (No issues found!), `flutter test` (84 passed), `flutter build web` (exit 0), `flutter build apk --debug` (exit 0), APK installed + launched on emulator-5554, screenshot saved, `node verify_p0.mjs` (exit 0, publishable scan `none`), `git status` clean after commits, secret scan shows only the intentional validation guard and migration SQL (no `sb_secret_`/JWT in app code).
- `supabase`: `Supabase.initialize(url:, publishableKey:)` uses only the publishable key from the gitignored `app/env/dev.json`; `ConfigErrorApp` fails fast with an Arabic message when config is missing/unsafe; the publishable key was scrubbed from the committed plan doc.
- `systematic-debugging`: Gradle/Kotlin incremental-cache registration race on the first APK build diagnosed from the real error text ("Storage ... is already registered"); worked around by disabling the daemon and Kotlin incremental caching in `app/android/gradle.properties` (documented in PROGRESS.md). Emulator did not appear in `flutter devices` after the first launch attempt; re-checked with `adb devices` (emulator-5554 online) and installed via explicit `-s emulator-5554`.
- Deviation (minor): browser-based login error flow could not be exercised through the browser tool because Flutter web renders to canvas and exposes only a minimal semantics tree; the same flow is covered by `login_page_test.dart` ("invalid credentials show the Arabic error banner", passing).

SKILLS LOADED: `flutter-apply-architecture-best-practices`, `dart-use-pattern-matching`, `ui-ux-pro-max`, `test-driven-development`, `systematic-debugging`.
SKILLS APPLIED:
- `flutter-apply-architecture-best-practices`: views are lean — `LoginPage` only renders `LoginState` and forwards events; all logic in cubits; `SessionCubit` owns session restore + event subscription and cancels it in `close()`.
- `dart-use-pattern-matching`: sealed `SessionState` matched exhaustively in `restore()`; failure-to-Arabic mapping in the page is an exhaustive switch over the sealed `AppFailure` (no default arm).
- `ui-ux-pro-max`: visible floating labels (never placeholder-only), inline Arabic error under each invalid field, failure banner uses `errorContainer/onErrorContainer` tokens, submit disabled + spinner while pending (tested), form constrained to the new `AppSpacing.formMaxWidth` (640) token.
- `test-driven-development`: 7 session + 5 login-cubit + 4 page widget tests written first and run RED; GREEN 64/64 total.
- `systematic-debugging`: 27 analyzer errors traced to ONE missing `flutter_bloc` import; three test-expectation mismatches fixed against real bloc semantics (equal states are deduplicated; trim+submitting is a single emit) after reading the actual Expected/Actual diff — production code was not bent to fit wrong tests.


### P3 Task 5: admin shell + routing

SKILLS LOADED: `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`, `ui-ux-pro-max`, `test-driven-development`.
SKILLS APPLIED:
- `flutter-apply-architecture-best-practices`: lean shell view, repos provided in `app.dart`, route guards in `app_router.dart`.
- `flutter-setup-declarative-routing`: `/admin/sites`, `/admin/users` added under the admin shell; role redirects preserved.
- `test-driven-development`: router tests written first; GREEN.

### P3 Task 6: sites management screen

SKILLS LOADED: `flutter-apply-architecture-best-practices`, `test-driven-development`, `systematic-debugging`, `ui-ux-pro-max`.
SKILLS APPLIED:
- `flutter-apply-architecture-best-practices`: `SitesCubit` mirrors the sites data layer; dialogs return `AppFailure?`; page owns no Scaffold.
- `test-driven-development`: 4 test files written first, run RED, then GREEN.
- `systematic-debugging`: `RadioGroup<T>` adopted (Flutter 3.32+ API) for role selection; FAB tooltip sized >= 48dp.

### P3 Task 7: users management screen

SKILLS LOADED: `flutter-apply-architecture-best-practices`, `test-driven-development`, `systematic-debugging`, `ui-ux-pro-max`.
SKILLS APPLIED:
- `flutter-apply-architecture-best-practices`: `UsersCubit` consumes `UsersRepository` + `SitesRepository`; `UsersState` mirrors `SitesState` with `activeSites`; page owns no Scaffold; dialogs return `AppFailure?`.
- `test-driven-development`: 4 test files written first, run RED (missing cubit/dialogs/l10n), then GREEN (34 tests).
- `systematic-debugging`: role+active controls disabled on the signed-in admin's own row (Q15); promotion clears `user_sites` before `update` (parked P1 guard); `SiteMultiSelect` submits a sorted list; reused `invalidEmail` key instead of adding a duplicate.
- `ui-ux-pro-max`: status chips always carry a text label (color never alone); 48dp FAB; empty/search states.

### P3 Task 8: verification, deploy and phase report

SKILLS LOADED: `verification-before-completion`, `supabase`, `dart-run-static-analysis`, `systematic-debugging`.
SKILLS APPLIED:
- `verification-before-completion`: every claim backed by a command — `flutter analyze` (No issues found!), `flutter test` (215 passed), deno (admin-create-user 31, finalize-certificate 17, _shared 2), `run_remote.sh` (Files=11, PASS), `flutter build web --release` (exit 0), `flutter build apk --debug` (exit 0), MCP `get_advisors` (1 security WARN accepted, 7 performance INFO accepted), `node verify_p0.mjs` (exit 0).
- `supabase`: `admin-create-user` redeployed (version 2, ACTIVE, verify_jwt true) via `--yes`; advisors unchanged from P1.
- `systematic-debugging`: applied parked minors — dropped `user_exists` from `businessRuleCodes`; `updateProfile` now uses `.select('id').single()` so zero-row updates surface as PGRST116; removed stray shell-command text from this file.

### P4: P3 fix wave + site-user certificate flow (24 November 2026)

SKILLS LOADED: `using-superpowers`, `brainstorming`, `audit-context-building`, `writing-plans`, `executing-plans`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `supabase`, `supabase-postgres-best-practices`, `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-add-widget-test`, `flutter-implement-json-serialization`, `dart-use-pattern-matching`, `dart-run-static-analysis`, `ui-ux-pro-max`.
SKILLS APPLIED:
- `audit-context-building`: mapped the P3/P4 data flow (RPC guards, storage path rules, cubit state) before the plan; unenforced assumptions became plan tasks.
- `writing-plans` / `executing-plans`: one plan, six tasks, ledger with rulings, one fresh whole-branch review at the end.
- `test-driven-development`: every fix started with a failing test (pgTAP `11_p3_fixes_p4`, cubit and page tests), RED then GREEN.
- `supabase-postgres-best-practices`: `remove_attachment` as SECURITY DEFINER RPC with fixed `search_path`, status guard and soft delete; RLS unchanged.
- `systematic-debugging`: reload loop traced to post-frame reloads in dashboard/records; fixed at the source (shell loads once).
- `dart-use-pattern-matching`: switch expressions for state rendering and status/kind/period labels.
- `flutter-add-widget-test`: `ensureVisible` before tapping below-the-fold buttons.
- `ui-ux-pro-max`: confirm dialogs for destructive actions (red delete button), "saved" snackbar, upload progress indicator, inline field validation through a `Form` key, bottom nav limited to 3 items (quick-reference fallback; database search returned off-topic results), status shown as text not color alone.
- `verification-before-completion`: analyze / test / pgTAP / deno / web build run fresh before the report.
- Final-review fix pass (same phase): `executing-plans` (re-graded findings; C1 and I1–I4 fixed in one pass, M1–M7 deferred, declined-to-judge items ruled), `test-driven-development` (each fix RED→GREEN; mutation checks on the round rule, form reset and pull-to-refresh), `supabase-postgres-best-practices` (`remove_attachment` narrowed to `kind = 'initial'` in a new migration, pushed with `db push --remote`), `verification-before-completion` (two rulings found false on re-check, `submit` has no attachment guard and archived sites are not blocked, so both were rewritten and raised as Q22/Q23 instead of guessed), `ui-ux-pro-max` (pull-to-refresh, tap-to-open rows, a labelled "new certificate" icon button with tooltip).

### P5: admin review path, records list and audit log viewer (25 November 2026)

SKILLS LOADED: phase set per `docs/OPENCODE_PROMPT.md` row P5 ("P4 list"): `using-superpowers`, `brainstorming`, `audit-context-building`, `writing-plans`, `executing-plans`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `supabase`, `supabase-postgres-best-practices`, `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-add-widget-test`, `flutter-implement-json-serialization`, `dart-use-pattern-matching`, `dart-run-static-analysis`, `ui-ux-pro-max`. The four sub-skills the plan makes mandatory (`executing-plans`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`) were required on every task; every ruling is recorded in the SDD ledger at `.superpowers/sdd/2026-11-25-p5-admin-review-audit/progress.md`.
SKILLS APPLIED (per task):
- Task 1 (audit-log indexes): `supabase-postgres-best-practices` — one index for the viewer's `created_at desc, id desc` ordering and one for the `actor_id` join, both `if not exists`, no data/policy/function change. `test-driven-development` — pgTAP `12_p5_audit_viewer` written first (RED), then the migration (GREEN, 3 tests). `supabase` — `db push --remote --yes` (the project has no local stack), `migration list --remote`, MCP `get_advisors` re-run after DDL. `verification-before-completion` — full suite `Files=13, Result: PASS`.
- Task 2 (return/reopen failure codes): `test-driven-development` — the two codes RED in `failure_message_test.dart`, then mapped; `dart-use-pattern-matching` — extended `businessRuleCodes` + `failureMessage` instead of special-casing; `dart-run-static-analysis`.
- Task 3 (cross-site query + review actions): `flutter-apply-architecture-best-practices` — the service takes domain `CertificateStatus`/`CertificateSort` rather than primitives, keeping the repository a thin pass-through; `test-driven-development` — `listAll` and the three transition RPCs tested against the repository and service first.
- Task 4 (review queue + nav): `test-driven-development` — cubit then page, RED→GREEN; `flutter-add-widget-test` — status chips, empty state, tile tap to `/admin/review/:id`, `AdminShell` rail selection for the detail route; `flutter-build-responsive-layout` — queue inside the shell's max width, no overflow at 360 px; `ui-ux-pro-max` — status shown as text with color, tap-to-open rows, empty state with a title. `verification-before-completion` before the commit.
- Task 5 (certificate detail): `test-driven-development`; `flutter-add-widget-test` — approve/return/reopen dialogs (note and reason required, whitespace-only rejected, value trimmed) and the `BlocListener` error snackbar; `ui-ux-pro-max` — confirmation dialogs for state changes, success snackbars where the action is awaited, and an injected `UrlOpener` seam so widget tests never touch a platform channel; `executing-plans` — resumed from the `4fa3024` checkpoint per `docs/P5_CHECKPOINT.md`.
- Task 6 (records list): `test-driven-development` — search resolving to site ids after the 300 ms debounce, and `clearFilters()` pinned to a single query; `flutter-build-responsive-layout` — filter bar wraps at narrow widths; `ui-ux-pro-max` — search hint, one "مسح عوامل التصفية" action, "تحميل المزيد" paging, distinct empty vs empty-search states.
- Task 7 (audit log viewer): `flutter-implement-json-serialization` — freezed row model with the `actor:profiles(full_name)` embed and a typed `AuditActorRow`; `dart-use-pattern-matching` — entity/action labels as switch expressions with a raw-string fallback for unknown server values; `test-driven-development` — the pure `changedFields()` diff first, then row mapping, repository, cubit and page (5 files); `ui-ux-pro-max` — entity `ChoiceChip` filters, "تحميل المزيد" footer, changed-field table readable at 360 px; `verification-before-completion`.
- Task 8 (verification + documentation): `verification-before-completion` — `flutter analyze` `No issues found!`, `flutter test` `+375`, pgTAP `Files=13, PASS`, deno 17/31/2 with 0 failures, web build exit 0, APK build exit 0, `node verify_p0.mjs` exit 0, MCP advisors with no new finding; `systematic-debugging` — the APK failure traced to `file_picker` 8.0.0 compiling its module against android-34 while its own dependency `flutter_plugin_android_lifecycle` 2.0.35 requires 36 (a P4 regression, not P5 code), fixed with the `^10.3.10` bump after ruling out 11.x (removes `FilePicker.platform`, makes the class `final`); `supabase` — advisors re-checked after the Task 1 migration.
- Post-plan bug fix (`certificates.amount` parsed as a JSON number): `systematic-debugging` — Phase 1 forbade guessing at the screens, so the evidence came first: MCP `query_logs` over the owner's session (every request 200, no 4xx/5xx), MCP `execute_sql` for `jsonb_typeof(to_jsonb(amount))` (`number`) and for the list of `numeric` columns in `public` (only `certificates.amount`), then the generated `certificate_row.g.dart` line `json['amount'] as String`; the working screens (`sites`, `profiles`) have no money column, which is the differential Phase 2 asks for. `test-driven-development` — `certificate_row_test.dart` was written against a payload shaped exactly as PostgREST sends it and watched fail (`00:00 +1 -5`, TypeError on the `num` cases) before the converter existed; the RPC-path regression test in `certificates_repository_test.dart` was proven RED by replacing the converter's `num` branch with a throw (`+0 -1`) and GREEN after restoring it. `supabase` — the `amount:amount::text` cast was verified empirically against PostgREST rather than from memory: a bad cast type is rejected with 400 `42704` before the permission check, a malformed select with 400 `PGRST100`, so the cast reaching 401 `42501` on a table the publishable key cannot read proves the expression parses and resolves; the alias form keeps the response key `amount`. `verification-before-completion` — `flutter analyze` `No issues found!` and `flutter test` `00:53 +382: All tests passed!` run and read before the claim. Rule that overrode instinct: AGENTS.md forbids money in a `double`, so the fix turns the number into text instead of parsing it into one, and totals stay in PostgreSQL.
- Final whole-branch review fix pass (same phase): `executing-plans` — findings re-graded by effect before the gate (two the reviewer filed Minor became Important: raw English column names in an Arabic-only UI, and a term the plan never uses), all six fixed in ONE pass, minors ledgered instead of fixed, and every "Declined to judge" line turned into a recorded ruling rather than left open. `test-driven-development` — each fix began with a test watched failing: `'a stale page does not replace a newer filter result'`, `'a failed extra page keeps the entries and reports the failure'`, the four `PagingFooter` widget tests, `'a successful action survives a failed attachment refresh'`, `'an attachment the device cannot open reports it'`, `'an opener that throws reports it instead of failing silently'`, `'expanding a row lists its changed fields'` (flipped to the Arabic label), `'the Arabic copy keeps the plan term for a certificate'`; one pre-existing test whose `getById … called(2)` pinned the behaviour being removed was rewritten and the change ruled in the ledger. `flutter-apply-architecture-best-practices` — the three duplicated list footers became one `core/widgets/paging_footer.dart` instead of three parallel edits. `dart-use-pattern-matching` — `auditFieldLabel` follows the existing entity/action switch-with-raw-fallback pattern, and `_act` now switches on the RPC's `Either` instead of re-reading. `ui-ux-pro-max` — a failed extra page reports itself under the rows that are still on screen with a retry, never by replacing the list; an attachment the device cannot open says so instead of doing nothing. `verification-before-completion` — `flutter analyze` `No issues found!` and `flutter test` `+394` run and read before this claim; the pgTAP suite is reported unverified (orphaned backend holding the `tests` schema lock) rather than assumed passing. Rule that overrode instinct: AGENTS.md puts every user-facing string in Arabic through localization, which is why a reviewer's "Minor: raw field names" was fixed rather than deferred.

### Cumulative financial quality layer (26 November 2026)

SKILLS LOADED: `using-superpowers`, `brainstorming`, `audit-context-building`, `writing-plans`, `executing-plans`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `supabase`, `supabase-postgres-best-practices`, `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-add-widget-test`, `flutter-implement-json-serialization`, `flutter-setup-declarative-routing`, `dart-use-pattern-matching`, `dart-run-static-analysis`, `ui-ux-pro-max`. Spec: `docs/superpowers/specs/2026-11-25-cumulative-financial-layer-design.md`; plan: `docs/superpowers/plans/2026-11-25-cumulative-financial-layer.md`; ledger (21 rulings): `.superpowers/sdd/2026-11-25-cumulative-financial-layer/progress.md`.

SKILLS APPLIED (per task):
- Task 1 (tables, RLS, receipt soft delete): `supabase-postgres-best-practices` — `numeric(18,2)` for every money column, `check (amount <> 0)` so a receipt cannot be a no-op, a database-level `check (settled_first + settled_second <= works_to_cutoff)` instead of app validation, `site_opening_balances` keyed by `site_id` (one row per site, no duplicate-row class to reconcile), and the soft delete as a `SECURITY DEFINER` RPC with a fixed `search_path` rather than a client `update`. `test-driven-development` — pgTAP `14_cumulative_tables` written and watched fail before the migration. Rule that overrode instinct: the audit trigger returns early on the soft-delete transition so `private.delete_site_collection` writes that audit row itself, instead of two rows describing one act.
- Task 2 (`quality_site_totals`, `quality_grand_total`): AGENTS.md "totals are computed in PostgreSQL" and "no money in a `double`" — both functions return every figure as `text`, so no amount is ever a floating-point number anywhere in the stack. `supabase-postgres-best-practices` — RLS-scoped `security invoker` functions that take **no** site argument, so the caller cannot ask for a site the policies would not give them; the cutoff is exclusive and documented in the SQL. `test-driven-development` — `15_cumulative_totals` first (RED), including the sheet's own numbers as the oracle.
- Task 3 (whole suite against DEV): `verification-before-completion` — the suite run against the real DEV project, not assumed from the two new files passing.
- Task 4 (app data layer): `flutter-implement-json-serialization` — freezed row models whose money fields are `String`, with the RPC payload shaped exactly as PostgREST returns it. `flutter-apply-architecture-best-practices` — repository interface in `domain/`, Supabase service behind it, no widget touching the client. `dart-use-pattern-matching` — failure mapping as switch expressions over the business-rule codes.
- Task 5 (admin cumulative dashboard): `flutter-build-responsive-layout` — the totals table scrolls horizontally inside the shell's max width and does not overflow at 360 px. `ui-ux-pro-max` — the three figures per site read as a table with grouped digits forced to LTR (`MoneyText`), loading and error states with retry, an explicit empty state. `flutter-add-widget-test` — figures, labels, the no-filter read and the error-then-retry path.
- Task 6 (opening balance and collections entry): `test-driven-development` — form validation and the RPC call pinned before the UI; `ui-ux-pro-max` — bucket chosen from the reference table rather than typed, a confirm step before a receipt is deleted, saved/failed feedback through snackbars.
- Task 7 (site-user cumulative card): the card reuses `CumulativeDashboardCubit` and passes **no** site filter, so RLS alone decides which site answers — an app-side filter could disagree with the policy. Every visible site gets its own block, because a site user mapped to two sites would otherwise read one site's figures as if they were all of them. `flutter-add-widget-test` — five tests including the negative-remainder "فائض" marker and the forbidden-then-retry path; the two existing harnesses that render `/site` were taught to provide the repository rather than guarding the card with a provider lookup.
- Task 8 (verification and documentation): `verification-before-completion` — `dart format lib test` 0 changed, `flutter analyze` `No issues found!`, `flutter test` `+441 All tests passed!`, `flutter build apk --debug` exit 0, pgTAP suite and MCP advisors re-run and read before any claim. `supabase` — security advisors show only the pre-existing `auth_leaked_password_protection` WARN (an owner action already listed in `docs/OPEN_QUESTIONS.md`), and performance advisors only INFO-level lints: four never-used indexes and seven unindexed foreign keys, three of which are the new `created_by`/`deleted_by` audit columns on `site_collections` and `site_opening_balances`. They are never joined on and the tables hold tens of rows, so no index was added for them — a covering index on a write-only audit column costs every insert and buys nothing until someone queries by it.

- Skill installed during this phase (acquisition protocol, `docs/OPENCODE_PROMPT.md` §1.3): `finishing-a-development-branch` | source `obra/superpowers` @ `22f0b463` | path `.agents/skills/finishing-a-development-branch/SKILL.md`, copied to `.claude/skills/` | verified: read, not loadable by the `Skill` tool this session (Claude Code reads its skill list once at session start), recorded in `skills-lock.json`. Rule quoted from it: "Integration is your human partner's decision. Present the menu and wait." — which is why the branch was not merged or pushed without the owner saying which.

- Final whole-branch review fix pass (same phase, 26 November 2026): `executing-plans` — the four findings were re-graded by effect before the gate, all Critical/Important fixed in ONE pass, the six minors ledgered instead of fixed, and every disagreement with a ledger ruling turned into a recorded ruling rather than left open (one of them, the drill-down left "to P6", was upheld against me and became F1). `test-driven-development` — each fix began with a test watched failing: `'tapping a site card navigates to that site id'` (RED "means none were found but one was expected"), three tests for the settled-within-works message (RED `00:03 +39 -3`), and `supabase/tests/database/16_p6_review_fixes.test.sql` whose 7 assertions ran the exact statement PostgREST generates and failed with `42501` carrying Postgres's own HINT naming the missing grant. `supabase-postgres-best-practices` — the `42501` was fixed by granting only `update (site_id)`, argued safe in the migration's own comment (the update policy demands `is_admin()` in both `using` and `with check`, the FK to `public.sites` still holds, the audit trigger records before/after); the audit trigger's blanket silence on soft deletes became conditional on a transaction-local `set_config('app.soft_delete_audited', …, true)` the RPC sets, so a soft delete written any other way is audited as `update_site_collection` instead of vanishing. `systematic-debugging` — fixing the grant exposed a latent `42703 record "old" has no field "deleted_at"`: plpgsql evaluates a whole SQL expression even when the table-name conjunct in front of it is false, so EVERY update of `site_opening_balances` aborted inside the trigger; it had never fired because `authenticated` could not update that table at all. Fixed by nesting the test in a third migration rather than editing an already-applied one, because the DEV project records applied migrations by name. AGENTS.md "no money in a `double`" overrode instinct a second time: the client-side settled-exceeds-works guard compares integer minor units (`domain/money_minor_units.dart`), never a parsed `double`. `verification-before-completion` — `flutter analyze` `No issues found!`, `flutter test` `00:44 +445: All tests passed!`, `bash supabase/tests/run_remote.sh` `Files=17, Result: PASS` (507 assertions), `dart format lib test` 179 files / 1 changed, all run and read before this claim. **`flutter build apk --debug` was NOT re-run after this fix pass** (the owner declined it), so the Task 8 line above records the APK build of the tree before `de257c1`; the four fix commits are unproven on a real Android build.

New open questions raised, not guessed: Q28 (signed vs clamped المتبقي), Q29 (do in-review certificates count), Q30 (how the 40 sites' `C`/`D`/`E` and cutoff dates get loaded). Still owed by the owner from the workbook analysis: the authoritative definition of المتبقي (`CE` vs `CF−CG`) and the 33,539.37 difference between them.

### P6 Task 4A: the cumulative dashboard becomes the admin root, drawn (28 November 2026)

SKILLS LOADED: `using-superpowers`, `audit-context-building`, `brainstorming`, `executing-plans`, `test-driven-development`, `flutter-add-widget-test`, `flutter-setup-declarative-routing`, `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `dart-use-pattern-matching`, `dart-run-static-analysis`, `ui-ux-pro-max`, `supabase`, `supabase-postgres-best-practices`, `verification-before-completion`. Ledger: `.superpowers/sdd/2026-11-25-p6-dashboards-reports/progress.md`.

SKILLS APPLIED:
- `flutter-setup-declarative-routing` — go_router matches in declaration order, so the per-site drill-down is the sibling route `/admin/finance/:siteId` rather than a `:siteId` child of `/admin`, which would have swallowed `/admin/sites`. `/admin` itself is now the cumulative dashboard and `admin_home_page.dart` was deleted, because the owner lands on the three figures, not on a welcome screen behind them.
- `ui-ux-pro-max` — no chart package was added: fl_chart and its peers are LTR-first, and an Arabic dashboard that mirrors wrongly is worse than one drawn by hand. Both charts are hand-built, the ring arc grows right-to-left under `Directionality`, and neither chart carries meaning by colour or length alone: the percent, both amounts and their labels are text, the legend marker is filled or outlined as well as coloured, and each bar announces all three of its figures through `Semantics`.
- `test-driven-development` — the page-level test `draws the three totals as well as listing them` was proven honest by a controlled RED on the production file: with the two chart widgets stripped out, exactly that one test failed (`00:01 +6 -1`) while the other six passed, which also proved the rewritten `/admin` + `/admin/finance/:siteId` navigation test. `amountToSignedMinorUnits` was added test-first after `amountToMinorUnits` was shown unable to read a leading minus.
- AGENTS.md "no money in a `double`" overrode instinct again: the chart maths compares integer minor units and the percentages are integer-only and display-only; every amount drawn or listed is still the exact decimal text PostgreSQL produced.
- Degradation is deliberate throughout: a figure the database could not have produced never takes a chart down — the ring falls back to an em dash, the bar draws nothing, and the row sinks to the bottom of the ranking but is never dropped from the list.
- `flutter-add-widget-test` — 13 new widget tests across the ring and the chart, plus the dashboard page test rescoped: the two grand totals the ring legend legitimately repeats are now matched inside `GrandTotalHeader`, and the site card is reached with `ensureVisible` because the charts push it below the 600 px test fold.
- `dart-run-static-analysis` / `verification-before-completion` — `dart format lib test` 183 files / 0 changed, `flutter analyze` `No issues found! (ran in 7.7s)`, `flutter test` `00:53 +470: All tests passed!`, all run and read before this claim. The APK build is NOT re-run in this task and stays unproven since `de257c1`.

### Two-forms plan, Task 7: the declared variance (29 November 2026)

SKILLS LOADED: `using-superpowers`, `audit-context-building`, `brainstorming`, `executing-plans`, `test-driven-development`, `dart-add-unit-test`, `dart-use-pattern-matching`, `dart-run-static-analysis`, `systematic-debugging`, `verification-before-completion`, `flutter-apply-architecture-best-practices`, `flutter-add-widget-test`, `flutter-build-responsive-layout`, `flutter-implement-json-serialization`, `flutter-setup-declarative-routing`, `ui-ux-pro-max`, `supabase`, `supabase-postgres-best-practices`. `flutter-bloc` (P2 list) is not installed, as in every phase log since P4; Task 7 touches no bloc code.

SKILLS APPLIED:
- `test-driven-development` — the code and test were found uncommitted from the previous session with no RED on record, so RED was reproduced before any claim: with `declared_variance.dart` moved aside the test failed to load ("Error when reading … declared_variance.dart", the plan's Expected), and with it restored `00:00 +8: All tests passed!`. A mutant that catches `StateError` instead of `FormatException` failed the Unreadable tests, so Review Focus 1 is guarded by a test that can fail, not only by a test that compiles.
- `dart-use-pattern-matching` — `DeclaredVariance` is a `sealed` hierarchy so the Task 9/10 views must switch over all four outcomes exhaustively; `Differs` carries value equality so tests and widgets compare outcomes, not fields.
- `dart-add-unit-test` — one `group`, one behaviour per `test`, file mirrors `lib/`.
- AGENTS.md "no money in a `double`" — integer piastres through `amountToSignedMinorUnits`, no `num.parse`.
- `verification-before-completion` — `dart format lib test` 189 files / 0 changed, `flutter analyze` `No issues found! (ran in 9.6s)`, `flutter test` `00:18 +501: All tests passed!`, run and read before this entry. No migration in this task, so pgTAP and builds were not re-run.

### Two-forms plan, Task 8: the period picker (29 November 2026)

SKILLS LOADED: same set as Task 7 above, same session.

SKILLS APPLIED:
- `test-driven-development` — `period_picker_test.dart` written first and watched fail on the plan's Expected (file does not exist), then `+6` GREEN. The first GREEN attempt failed 3 tests because a closed `DropdownButton` builds only its selected item; that was a defect in the test's assumption, so the test was corrected to read `DropdownButton.items` and to open the menu before checking labels, and the production code was not bent to fit. A mutant that drops the prepend of an old stored period failed with Flutter's own "There should be exactly one item with [DropdownButton]'s value" assertion, so Review Focus 3 is guarded by a test that can fail.
- `flutter-add-widget-test` — `wrapLocalized` harness (Arabic RTL, real theme), tap-open-tap selection, `takeException()` asserted null for the old-period case.
- `dart-use-pattern-matching` — month names as a switch expression with a fail-loud arm for an impossible month, never a silent fallback.
- `flutter-build-responsive-layout` / `ui-ux-pro-max` — the filter-bar precedent kept: `isExpanded: true` so long Arabic labels ellipsize instead of overflowing, a visible label (`فترة الشهادة`) rather than a placeholder-only field.
- AGENTS.md "UI strings through localization" — every label, month name and the field label are arb keys; `periodLabel` left untouched for the admin screens as the plan requires.
- `verification-before-completion` — `dart format lib test` 191 files / 0 changed, `flutter analyze` `No issues found! (ran in 8.6s)`, `flutter test` `00:14 +507: All tests passed!`, run and read before this entry.

### Two-forms plan, Task 9: the two forms (29 November 2026)

SKILLS LOADED: same set as Task 7 above, same session.

SKILLS APPLIED:
- `systematic-debugging` / `audit-context-building` (follow the calls) — before building the collections form, the plan's "upload first, insert only on success" (Review Focus 5) was traced into the schema: `collection_attachments.collection_id` is `not null references public.site_collections`, the site's insert grant excludes `id`, and the global `sha256` unique index can refuse the letter after the receipt is in. Two client calls cannot satisfy the plan, so it was stopped and put to the owner, who chose a database function.
- `supabase` / `supabase-postgres-best-practices` — `public.record_site_collection` is `security invoker` with `set search_path = ''`, so every existing grant and policy still decides; `execute` revoked from `public, anon`, granted to `authenticated`; `#variable_conflict use_column` because its `returns table` columns share names with the tables it writes; money returned `::text`. pgTAP `21_record_site_collection` (13 assertions) covers invoker-ness, anon refusal, the fixed bucket, the declared figure, the duplicate scan and a bad path each leaving **no receipt behind**, another site, and a negative amount. **Not yet run: the migration is not created or applied** (no Supabase CLI or project link on this account — see `docs/P6_CHECKPOINT.md`).
- `test-driven-development` — every piece RED first: repository (`recordSiteCollection` undefined), cubit (file missing), collections form (file missing), tests tab (`computedTestsTotals` undefined), shell (`kTestsTabKey` undefined), `refreshTotals` (undefined). Three failures on the way were test defects, fixed in the tests and not by bending code: the auto-save created the draft before the explicit save (so `updateDraft` was stubbed and the auto-save's create asserted), the taller form left the signed-copy button unbuilt (`scrollUntilVisible` on the list's scrollable), and the shell harness lacked the dashboard's `grandTotal` stub.
- `flutter-add-widget-test` — the picker is an injected `LetterPicker` seam, so no platform channel runs in tests; the withdrawn delete/remove tests were rewritten to assert the withdrawal in every status rather than deleted.
- `flutter-apply-architecture-best-practices` — the certificates feature does not read the cumulative cubit: the shell passes a `siteId → inclusive total` map into `CertificateEntryBody`.
- `dart-use-pattern-matching` — the variance warning is an exhaustive switch over the sealed `DeclaredVariance`; load results are matched as a record of two `Either`s.
- AGENTS.md "no money in a `double`" — the difference shown in the warning is rebuilt from integer piastres.
- `verification-before-completion` — `dart format lib test` 198 files / 0 changed, `flutter analyze` `No issues found! (ran in 7.8s)`, `flutter test` `00:13 +535: All tests passed!`. pgTAP and builds not run (see above).

Rulings made in Task 9 (owner said "do the best"):
- The letter and its receipt are written by one database function, not two client calls — the only way no receipt counts without its letter. Owner approved. Cost if wrong: one extra migration.
- The collections form offers a site picker when the user can see more than one site (`sites` / `selectSite` beyond the plan's interface), as the certificate form does. Cost if wrong: an unused dropdown for single-site users, who never see it.
- An unreadable declared figure is saved as empty, with a warning saying so (`declaredVarianceUnreadable`, wording mine), because the plan says it must not block a save and `numeric` cannot store it. Cost if wrong: a site retypes a figure.
- A duplicate from either form reads `attachmentDuplicate` through `entryFailureMessage`, since a file hash is the only unique value a site can collide with there.
- `SiteCollectionCubit.refreshTotals()` rereads the figures quietly when a certificate changes status, so the inclusive total does not go stale after a submit.
- Q33 raised, not guessed: a draft is not in the inclusive total, so its own amount shows as a gap until it is submitted.

### Two-forms plan, Task 10: the variance on the admin review page (29 November 2026)

SKILLS LOADED: same set as Task 7 above, same session.

SKILLS APPLIED:
- `test-driven-development` — cubit and page tests RED first, failing exactly as the plan expected ("Too many positional arguments: 2 allowed, but 3 found"), then `+32` GREEN. Two refactors went first and stayed green before any new behaviour: the Task 9 key rename and `minorUnitsToAmount` moved into `money_minor_units.dart`, the latter with its own tests including a round trip through `amountToSignedMinorUnits`.
- `dart-use-pattern-matching` — the row's verdict is one exhaustive switch over the sealed `DeclaredVariance` returning a `(text, attention)` record; the loaded totals are bound with `if (state.siteTotals case final totals?)`.
- `flutter-add-widget-test` — the row is asserted to sit above the approve action by layout position, and the RLS-hidden case asserts `takeException()` is null with both actions still offered.
- `ui-ux-pro-max` — the gap is never carried by colour alone: the verdict is text with a sign (`+25.00` / `-25.00`) and an icon; grouped digits forced LTR through `MoneyText`.
- AGENTS.md "no money in a `double`" — the signed gap is rebuilt from integer piastres.
- `verification-before-completion` — `dart format lib test` 198 files / 0 changed, `flutter analyze` `No issues found!`, `flutter test` `00:13 +546: All tests passed!`.

Rulings made in Task 10:
- `declaredVarianceUnreadable` is the plan's admin key, so my Task 9 site-side hint was renamed `declaredFigureUnreadableHint`. Cost if wrong: none; both strings are still there.
- The totals are kept through approve/return/reopen rather than re-read. Approval does not move the inclusive total; a return does, but the page is about that certificate and the admin reopens it fresh. Cost if wrong: a stale figure on a page the admin has just acted on.

### Two-forms plan, Task 11 so far: builds (29 November 2026)

- `verification-before-completion` — Step 2 (Dart set) is ticked on the Task 10 run: `dart format lib test` 0 changed, `flutter analyze` `No issues found!`, `flutter test` `+546`. Step 3: `flutter build web` → `√ Built build\web` (exit 0, `main.dart.js` 4,057,538 bytes). `flutter build apk --debug` → **failed, exit 1: `No Android SDK found`**; there is no Android SDK anywhere on this Windows account, so the APK has not been built since `de257c1` and the two-forms work is unproven on Android. Step 3 stays unticked. Step 1 (pgTAP) waits on the `record_site_collection` migration. Read the build's own exit code, not the wrapper's: the background shell reported 0 while flutter returned 1.

### Two-forms plan: report (29 November 2026)

SKILLS LOADED: `using-superpowers`, `audit-context-building`, `brainstorming`, `executing-plans`, `test-driven-development`, `dart-add-unit-test`, `dart-use-pattern-matching`, `dart-run-static-analysis`, `systematic-debugging`, `verification-before-completion`, `flutter-apply-architecture-best-practices`, `flutter-add-widget-test`, `flutter-build-responsive-layout`, `flutter-implement-json-serialization`, `flutter-setup-declarative-routing`, `ui-ux-pro-max`, `supabase`, `supabase-postgres-best-practices`. `flutter-bloc` (P2 list) is not installed, as in every phase log since P4.

What was built (plan `docs/superpowers/plans/2026-11-28-site-entry-two-forms.md`, Tasks 7–11, on top of Tasks 1–6 from 28 November):
- Task 7 `3c3d030` — `declaredVariance`: a sealed comparison of a declared figure against the computed one in integer piastres.
- Task 8 `db3fe57` — `PeriodPicker`: half-month periods instead of a date, widened for an old stored period.
- Task 9 `ae0b275` + `203d6ff` — one entry page with الاختبارات and التحصيلات tabs; declared totals beside the system figure with an inline, never-blocking warning; the site user's delete and remove buttons withdrawn; a letter and its receipt recorded all or nothing through `public.record_site_collection` (migration `20261129153012`, applied to DEV).
- Task 10 `6b3ebbb` — the declared/computed/gap card on the admin review page, above the sign action.
- Task 11 `76d791e` — verification; the private-function allowlist in `03_certificates` updated for the letter path check that `f64fbb4` added.

Commands run and results (29 November):
- `dart format lib test` → 198 files, 0 changed.
- `flutter analyze` → `No issues found!`
- `flutter test` → `00:13 +546: All tests passed!` (501 before Task 7; 45 added by Tasks 7–10).
- `bash supabase/tests/run_remote.sh` → `Files=22, Result: PASS`, 568 assertions. The first run failed one assertion (`03_certificates` test 6, the allowlist), fixed in `76d791e`, then the whole suite was rerun.
- `flutter build web` → `√ Built build\web`.
- `flutter build apk --debug` → **not built**: `No Android SDK found` on this Windows account. Task 11 step 3 stays open; a reminder is set for the owner for 30 November 10:20.

Tests added: `declared_variance_test` (8), `period_picker_test` (6), `money_minor_units_test` +3, `cumulative_repository_impl_test` +4, `site_collection_cubit_test` (8), `site_collection_entry_body_test` (7), `site_shell_test` (3), `certificate_entry_page_test` +7 (3 withdrawn-affordance tests rewritten), `admin_certificate_cubit_test` +3, `admin_certificate_page_test` +5; pgTAP `21_record_site_collection` (13).

Deviations from the plan, each a ruling recorded above: the database function `record_site_collection` (owner approved; the plan's two-call order could not guarantee a letter); the collections form's site picker; an unreadable declared figure saved as empty with a warning; `entryFailureMessage` for duplicate scans; `refreshTotals` after a certificate changes status; the Task 9 hint renamed so `declaredVarianceUnreadable` keeps the plan's admin meaning; the totals kept through admin actions. The plan expected 21 pgTAP files; there are 22 because of test 21.

New open question: Q33 (a draft's own amount shows as a gap in the declared tests comparison until it is submitted).

Environment set up this session: Flutter at `C:\flutter\bin` (not on Git Bash's PATH); Supabase CLI 3.4.0 at `D:\Default Project\gawda\tools\supabase-cli-3.4.0` (official release, SHA-256 checked), logged in and linked; the owner's pgpass line in place for `run_remote.sh`; git commits made with `-c user.name=m.amin -c user.email=mimoamin70@gmail.com` because this account has no git identity.

SKILLS APPLIED: see the per-task entries above (Tasks 7, 8, 9, 10, 11 builds). Across the plan, the rules that changed the code most: `test-driven-development` (every piece RED first; three test-assumption failures fixed in the tests, never by bending code), `audit-context-building` (following `collection_id` into the schema is what surfaced the two-call defect), `supabase-postgres-best-practices` (security-invoker function, fixed `search_path`, explicit execute grants), `verification-before-completion` (the APK and the first pgTAP run reported as failed, not glossed).

### P6 (amended plan), Task 2: lateness by due day and the period data layer (29 November 2026)

SKILLS LOADED: the P6 set (P4 list + `supabase-postgres-best-practices`), same session as the two-forms plan; `writing-plans` for the amendment.

SKILLS APPLIED:
- `writing-plans` — the P6 plan amended in place (`ac11c7c`) rather than rewritten: a dated section that says which original parts the owner's rulings withdraw, how each remaining task now reads with exact SQL and Dart signatures, and five marked calls (C1 Cairo dates, C2 current `submitted_at`, C3 nothing late before its due day, C4 default period, C5 export set).
- `supabase-postgres-best-practices` — `period_due_date` is `immutable`, `period_lateness` `stable`, both `security invoker` with `search_path = ''` and execute revoked from `public, anon`; `certificate_period_sums` re-created with `create or replace` (same signature, grants kept) ordered by name (Q27); lateness uses two lateral joins instead of a `group by` over every certificate column.
- `test-driven-development` — pgTAP `22_p6_period_lateness` (12) RED on "function public.period_due_date does not exist", GREEN after the push, with the Cairo boundary pinned (23:30 UTC on the 18th is late); `13_p6_dashboard` re-run to prove the re-ordering broke nothing. Dart entities (8) and repository (6) RED on missing files, then GREEN.
- `flutter-implement-json-serialization` / `dart-use-pattern-matching` — `fromJson` with switch expressions; money must arrive as `String` and throws on a number (the original Review Focus 1); unknown status or lateness throws.
- `verification-before-completion` — `dart format` 2 changed, `flutter analyze` `No issues found!`, `flutter test` `00:18 +560: All tests passed!`, pgTAP 22 + 13 `PASS` against DEV.

### P6 (amended plan), Task 3: CSV encoder and exporter (29 November 2026)

SKILLS APPLIED:
- `test-driven-development` — `csv_test` (9) RED on the missing file, then GREEN.
- `insecure-defaults` / `sharp-edges` thinking carried in from R7, re-ruled: G1's override puts the signed remaining figure into exports, so `-` is now escaped **unless the whole field is a plain number** — `-120.00` stays a number, `-2+3+cmd|x` becomes text. Ruling: R7 amended. Cost if wrong: a site name that is literally a negative number would be left unescaped, which is harmless.
- `flutter-apply-architecture-best-practices` — the platform write sits behind `CsvExporter`, so pages are tested with a fake; the interface and `FilePickerCsvExporter` share one file instead of the plan's two (ruling: ten lines did not earn a file).
- `verification-before-completion` — `dart format` 1 changed, `flutter analyze` `No issues found!`, `flutter test` `00:18 +569: All tests passed!`.

### P6 (amended plan), Task 4B: the period section of the admin dashboard (29 November 2026)

SKILLS APPLIED:
- `test-driven-development` — due-day helper (5) and cubit (6) RED on missing files, then GREEN; section widget (5) RED, then GREEN. One analyzer lint (`prefer_initializing_formals`) fixed before the commit.
- `flutter-apply-architecture-best-practices` — `CumulativeDashboardPage` gained an optional `footer` and only the router passes `PeriodSection()`, so the dashboard's own tests and the app-level tests did not have to learn the period repositories; `PeriodSection` owns its `DashboardCubit`.
- `dart-use-pattern-matching` — the lateness subtitle and the state are exhaustive switches over sealed types and the `Lateness` enum.
- `ui-ux-pro-max` — every status tile carries its Arabic label beside its colour and shows an explicit zero; tiles are ≥ 48 dp; a `Wrap` reflows the filters and tiles at 360 px (tested, no overflow); late sites, in-review and returned certificates each say why they need attention, and the empty list says so in words.
- `flutter-add-widget-test` — navigation to `/admin/review/<id>` tested through a real `GoRouter`, not a callback.
- AGENTS.md "never guess a business rule" — the due-day rule is mirrored in Dart only to pick the default period; the database still decides lateness. Ruling: two copies of the rule, pinned to the same four cases by pgTAP 22 and `period_due_test`. Cost if wrong: the section could open on a period one step off; lateness itself stays correct.
- `verification-before-completion` — `dart format` 1 changed, `flutter analyze` `No issues found!`, `flutter test` `00:16 +585: All tests passed!`. Not checked in the running app: that needs a real DEV sign-in.

### P6 (amended plan), Task 5: CSV exports (29 November 2026)

SKILLS APPLIED:
- `test-driven-development` — row builders (3), `CsvExportButton` (3) and one export test per page (2), each RED first. One failure on the way was my own edit (a `\r\n` written into the Dart source as real line breaks), fixed in the tests.
- `flutter-apply-architecture-best-practices` — headers and column order live in pure builders (`cumulativeTotalsCsv`, `certificatesCsv`), testable without a widget; both pages take an injected `CsvExporter`; one shared `CsvExportButton` instead of two copies; the fake exporter moved to `test/helpers/`.
- `ui-ux-pro-max` — the outcome is always said in words (saved / cancelled / mapped failure) and never leaves a spinner; a cancel is neutral, not an error.
- AGENTS.md "money is never a double" — every figure is exported verbatim as the text PostgreSQL produced, including the signed remaining figure.
- Rulings: the records export writes the rows currently listed (the admin's filters are what they export), not every page; a certificate whose site the caller cannot see keeps its row with the id in place of a name. Cost if wrong: an admin wanting everything must page to the end first.
- `verification-before-completion` — `dart format` 1 changed, `flutter analyze` `No issues found!`, `flutter test` `00:15 +593: All tests passed!`.

### P6 (amended plan), Task 6: the site dashboard says when the site is late (29 November 2026)

SKILLS APPLIED:
- `test-driven-development` — `site_lateness_notice_test` (5) RED on the missing widget, then GREEN; the three harnesses that render the site dashboard (`site_pages_test`, `site_shell_test`, `app_router_test`) were given a `DashboardRepository` stub rather than the widget being made to tolerate a missing provider.
- `supabase` — the notice passes no site argument: RLS on `period_lateness` returns only the user's own sites (pgTAP 22 pins it).
- `ui-ux-pro-max` — information, not an error: a tertiary-container card with an icon and words, the site name only when the user has more than one site, and nothing at all when the read fails or the site is on time.
- `verification-before-completion` — `dart format` 0 changed, `flutter analyze` `No issues found!`, `flutter test` `00:16 +598: All tests passed!`.

### P6 — Dashboards and reports: phase report (29 November 2026)

SKILLS LOADED: `using-superpowers`, `audit-context-building`, `brainstorming`, `writing-plans`, `executing-plans`, `test-driven-development`, `dart-add-unit-test`, `dart-use-pattern-matching`, `dart-run-static-analysis`, `systematic-debugging`, `verification-before-completion`, `finishing-a-development-branch`, `flutter-apply-architecture-best-practices`, `flutter-add-widget-test`, `flutter-build-responsive-layout`, `flutter-implement-json-serialization`, `flutter-setup-declarative-routing`, `ui-ux-pro-max`, `supabase`, `supabase-postgres-best-practices`. `flutter-bloc` (P2 list) not installed, as in every phase since P4.

What was built in P6 (plan `docs/superpowers/plans/2026-11-25-p6-dashboards-reports.md`, amended `ac11c7c`):
- Task 1 (earlier, 25 Nov): period aggregates in SQL and the period index.
- Task 4A (earlier, 28 Nov): `/admin` became the cumulative dashboard with hand-built charts.
- Task 2 `7789570`: `period_due_date`, `period_lateness` (Q26 due days, Cairo dates), period sums in name order (Q27); the dashboard data layer.
- Task 3 `b6dc816`: RFC 4180 CSV encoder with formula-injection guard; UTF-8-BOM exporter.
- Task 4B `d589ef5`: the period section at the foot of the admin dashboard — status tiles, per-site period sums, "تحتاج انتباه" (late, in review, returned).
- Task 5 `6d1b081`: CSV export of the cumulative site table and the records list.
- Task 6 `63903f0`: the site dashboard's lateness notice.

Commands and results (29 November, on `63903f0`):
- `dart format lib test` → 221 files, 0 changed. `flutter analyze` → `No issues found!`. `flutter test` → `00:16 +598: All tests passed!` (546 before P6's remaining tasks; 52 added).
- `bash supabase/tests/run_remote.sh` → `Files=23, Result: PASS`, 580 assertions (pgTAP 22 added, 12).
- `flutter build web --no-web-resources-cdn` (with the DEV URL and publishable key) → `√ Built build\web`; served through the Cloudflare quick tunnel, public link answering 200.
- `flutter build apk --debug` → not run: no Android SDK on this account (owner reminded 30 Nov 10:20).

Final review: **self-review (no subagent dispatched — the session does not start sub-agents unless the owner asks)**, against the original plan's eight Review Focus items, each traced to a test (money as text: `dashboard_totals_test`; isolation: pgTAP 22/13; CSV quoting and injection: `csv_test`; deleted/archived: pgTAP 13/22; empty period zeros: `period_section_test` + pgTAP 13; empty attention list: `period_section_test`; 360 px: `period_section_test`; cancel vs failure: `csv_export_button_test`). No Critical or Important finding. A self-review by the author is weaker than a fresh reviewer; the owner decides whether it is enough before merge.

Deferred minors:
- The CSV sorts site names with Dart's code-unit compare, while SQL sorts with the database collation; Arabic names could order slightly differently in the CSV than on screen.
- The default period uses the device's date, while lateness uses Cairo time; a device far from Egypt near midnight could open one period off (lateness itself stays correct).
- The records CSV exports the rows currently loaded (100 per page), not every page.

Rulings made in P6 (in order): the amendment's C1–C5 (Cairo dates; current `submitted_at`; nothing late before its due day; default period = the latest that fell due; export set = cumulative table + records); R7 amended so a leading `-` is escaped unless the field is a plain number; exporter interface and implementation in one file; the due-day rule mirrored in Dart only to pick the default period; the period section passed as an optional `footer` by the router; lateness never filtered by site; the records export writes the listed rows.

New open questions: none (Q33 from the two-forms plan stays with the owner).
