# P6 checkpoint — 29 November 2026

Written to hand this work to a different account. Nothing is lost and nothing is
half-written: the last task closed, was verified and was committed before this
document was written.

---

## ملخّص للمالك (بالعربي)

- إحنا في **المرحلة السادسة (P6)**، وجوّه P6 بننفّذ خطّة إضافية اتفقنا عليها
  يوم 28 نوفمبر: **صفحة إدخال الموقع بفورمين** (الاختبارات / التحصيلات) مع
  الإجماليات الي الموقع يعلنها والفرق الي يبان للأدمن.
- الخطّة دي فيها **11 تاسك**. خلصنا **1 → 6** وكلّها متعمَلها commit ومتحقَّق
  منها. الباقي **7 → 11**.
- بعد ما الخطّة دي تخلص، نكمّل تاسكات P6 الأصلية (الداش بورد والتقارير)، وبعدها
  **P7** = تحصين الأمان ومراجعة الأخطاء والتحقّق النهائي، وهي آخر مرحلة في
  الـMVP.
- كل إجاباتك الي قلتها امبارح مسجّلة بالحرف في `docs/OPEN_QUESTIONS.md` وملخّصة
  تحت في قسم "The owner's rulings". السؤال الوحيد الي لسه مفتوح هو **Q5: صورة
  الشهادة** (انت قلت "هبعتلك مرفق بصورة الشهادة").
- **سبب إني كنت بستناك توافق على التيرمنال:** ملف `.claude/settings.json` فيه
  سطر `"ask": ["Bash(supabase db push*)", "Bash(supabase link*)"]`، ودا الي
  بيجبر البرنامج يسألك قبل أي أمر `supabase db push`. الهارنس **مش بيسمحلي**
  أعدّل الملف دا بنفسي — دا مقصود، عشان التحكّم في الصلاحيات يفضل في يدك انت.
  التعديل دا لازم يبقى منك: امسح السطر دا من `permissions.ask` بنفسك، أو غيّر
  وضع الصلاحيات للسيشن من الـpicker. غير كدا الحساب الجديد هيستناك نفس
  الاستئذان.
- الحاجات الي لسه مستنية منك موجودة تحت في قسم **"What the owner still owes"**.

---

## Where exactly we stand

| | |
|---|---|
| Worktree | `D:\Default Project\gawda\.claude\worktrees\previous-session-p5-task-67ed95` |
| Branch | `p6-dashboards-reports` |
| HEAD | `ac9acc5 feat(cumulative): carry the declared collected total and the letter scan` |
| Main branch for PRs | `p4-site-user-flow` |
| Pushed to GitHub | **nothing from this work.** Only `p4-site-user-flow` was ever pushed, and the local branch is **39 commits ahead of `origin/p4-site-user-flow`**. The cumulative layer, P5 and P6 exist on this machine only. |
| Other checkouts | the main repo `D:\Default Project\gawda` has `p4-site-user-flow` checked out; a second worktree exists at `D:\Default Project\gawda\.claude\worktrees\trusting-jones-8bc9e0` on `claude/trusting-jones-8bc9e0` at `d88d96a`. **This worktree is not the only copy — do not clean up the others.** |
| Supabase | DEV project `kbjsonvnbbhvczttvzhv`, Postgres 17. All migrations through `20261129054945` are applied to DEV (verified: `certificates.declared_tests_total`, `site_collections.declared_collected_total` and `public.collection_attachments` all exist on the remote). |
| Dev server | a background shell runs `flutter run -d web-server --web-port 5173 --web-hostname 127.0.0.1 --dart-define-from-file=env/dev.json` at `http://127.0.0.1:5173`. It dies with this session; restart it if you want the web preview. |

### The plan being executed

`docs/superpowers/plans/2026-11-28-site-entry-two-forms.md` — 11 tasks, 59
checkboxes. **33 boxes are now ticked (Tasks 1–6); 26 remain (Tasks 7–11).**
The plan file itself is the progress record; `git log` is the proof.

| # | Task | Line | State |
|---|---|---|---|
| 1 | Two cumulative tests totals | 42 | done — `2663fa4` |
| 2 | The declared figures, their columns and their grants | 103 | done — `75c07ef` |
| 3 | The site user records a collection | 146 | done — `9c39171` |
| 4 | A home for the letter attachment | 190 | done — `f64fbb4` |
| 5 | The declared tests total through the certificate layer | 236 | done — `e20af94` |
| 6 | The declared collected total and the letter attachment through the cumulative layer | 283 | done — `ac9acc5` |
| 7 | **The variance** | 330 | **next** |
| 8 | The period picker | 380 | pending |
| 9 | The two forms | 425 | pending |
| 10 | The variance on the admin review page | 479 | pending |
| 11 | Verification | 518 | pending |

Its design doc is `docs/superpowers/specs/2026-11-28-site-entry-two-forms-design.md`.

**One inaccuracy in the plan, found while executing Task 5:** the plan names
`app/test/features/certificates/data/certificates_repository_impl_test.dart`.
That file does not exist. The real one is
`app/test/features/certificates/data/certificates_repository_test.dart`.

---

## What the six committed tasks actually changed

- **`2663fa4` — report tests totals with and without certificates under review.**
  `site_cumulative_totals` and `quality_grand_total` each gained
  `tests_total_inclusive` and `remaining_inclusive`, computed from the pending
  amount both views already had. The official columns keep their old meaning
  (approved work only). Changing a view's return type forces a
  drop-and-recreate, so the whole revoke/grant block was re-issued and a pgTAP
  assertion now guards it.
- **`75c07ef` — record the figures a site declares beside the computed totals.**
  `certificates.declared_tests_total` and
  `site_collections.declared_collected_total`: both `numeric(18,2)`, both
  nullable, both refusing a negative value. A pgTAP file pins that
  `site_cumulative_totals`, `quality_grand_total` and `site_collection_summary`
  report identical figures with absurd declared values written over the rows
  they read — **no total reads a declared figure.** Adding a column to a
  column-scoped grant means re-issuing the whole list, so both tables' insert
  and update grants were restated.
- **`9c39171` — let a site record its own collection receipts.** A site user may
  insert exactly one kind of row: a `finance_authority` receipt, for a site it
  has access to, with a positive amount. Other buckets stay with the admin, and
  a negative amount is a returned receipt, which stays with the admin too.
  Deliberately no update and no delete path for a site user. Test 14 used to pin
  "a site user cannot record a collection at all"; it now pins "a site user
  cannot record a surplus".
- **`f64fbb4` — store the letter scan behind each collection receipt.** Its own
  table, `public.collection_attachments`, rather than a nullable column on
  `public.attachments` (which belongs to a certificate in its foreign key, its
  kind enum, its path check and its policies). The file goes into the existing
  private `certificates` bucket under the same five-segment path
  `site_id/YYYY/M/{1|2}/name`, so **there is no Storage migration.** Select and
  insert only, for a caller with access to the parent receipt's site.
- **`e20af94` — carry the declared cumulative tests total.** The column reaches
  Dart: the column list casts it to text, `CertificateRow` maps it through a
  nullable converter, the entity carries an exact decimal string. `createDraft`
  and `updateDraft` take it as an optional parameter and add the key only when
  non-null; `saveDraft`, `_saveNow` and `scheduleAutoSave` thread it down.
- **`ac9acc5` — carry the declared collected total and the letter scan.** Ten
  paths: the cumulative service gained
  `fetchCollectionAttachments` / `insertCollectionAttachment` / `uploadFile` /
  `signedUrl`; the repository gained `collectionAttachments`,
  `uploadCollectionAttachment` and `collectionAttachmentUrl`, plus
  `_mapUploadError` (there is no `StorageException` branch in
  `failure_mapper.dart`, so a Storage failure has to be mapped by the caller);
  new `collection_files.dart` delegates to the certificates path helper so the
  five-segment rule lives in one place in Dart as it does in Postgres; new
  `CollectionAttachment` entity. **The bytes reach the bucket before the row
  reaches the table** — a failed upload leaves no row behind.

### Database objects added by these six commits

| File | What |
|---|---|
| `supabase/migrations/20261128*_*.sql` … `20261129054945_collection_attachments.sql` | the two declared columns, the site-insert policy on `site_collections`, the inclusive totals, and `public.collection_attachments` + `private.collection_attachment_path_matches` |
| `supabase/tests/database/18_declared_figures.test.sql` | `plan(16)` — no total reads a declared figure |
| `supabase/tests/database/19_site_collections_site_insert.test.sql` | `plan(11)` — what a site may and may not record |
| `supabase/tests/database/20_collection_attachments.test.sql` | `plan(15)` — the letter table, its paths, its duplicate rule, its refusals |

**Next free pgTAP number is 21.**

---

## Verification as it stands

Run at the end of Task 6, in this worktree:

```
flutter analyze   ->  No issues found! (ran in 5.9s)
flutter test      ->  00:38 +493: All tests passed!
```

Not re-run, and owed to Task 11:

- the full remote pgTAP suite. Task 11 expects `Files=21, Result: PASS`. The
  last full-suite result on record is `Files=13, Result: PASS` (25 November).
  Note the blocker recorded in `docs/PROGRESS.md`: an orphaned DEV backend
  (pid 397436, `idle in transaction` since 13:25:19) holds the lock on
  `create schema if not exists tests`, DEV has
  `idle_in_transaction_session_timeout = 0`, `pg_terminate_backend` is refused
  by the permission layer and the MCP is read-only — **only the owner can
  terminate it.** Try the suite first; it may have cleared on its own.
- `flutter build apk --debug` — last run at commit `de257c1`.
- `flutter build web`.

---

## The owner's rulings (all recorded verbatim in `docs/OPEN_QUESTIONS.md`)

These are business decisions. **Never re-derive them, never guess around them.**

1. **Two cumulative tests totals** (Q29) — one inclusive of certificates still
   under review, one approved-only. Both are shown. **The declared-figure
   comparison uses the inclusive one** — that part is *my* call, labelled in
   `OPEN_QUESTIONS.md` as "هذا قراري ويُراجع إن اعترض المالك".
2. **Collected = the opening `CG` figure at the cutoff + collections recorded in
   the app** (Q31). The general surplus (الفائض العام) is **not modelled at all**
   — no surplus bucket, no surplus arithmetic.
3. **Remaining = إجمالي الاختبارات − المحصل**, signed, no `greatest(...,0)`
   (Q28), and **no minimum claim** (Q3).
4. **Budget is a label only** — أولى / ثانية / ثالثة. No dates, no computed
   carry-over, values exactly as in the sheet, never read from an external file
   (Q2). This is what removed the dependency on the missing `15-10.xlsx`.
5. Sheet `2025` is the source of truth; `الجودة 2024` is a historical image (Q1).
6. Site-numbering anomalies in the sheet are **real separate sites** (Q7).
7. The collection isolation/confirmation mechanism is **a later phase, after the
   app is finished** (Q32). For now a site's collection counts immediately and
   the gap shows on the admin review page.
8. **An attachment is mandatory before submitting** (Q22).
9. **Deleting anything requires the owner's permission** (Q21: "علشان يحذف حاجه
   لازم ياخد برميشن منى"). This reverses what P4 shipped and supersedes Q13 —
   Task 9 must withdraw the site-user delete affordances.
10. Global SHA-256 duplicate prevention stands (Q14).
11. Periods older than 12 months are derived from existing data (Q25).
12. **A site user sees totals only; the admin sees per-receipt detail** (Q6).
13. Due days **18** (first half, same month) and **3** (second half, next month)
    are **information only, never a block** (Q26) — and out of scope for this plan.
14. Ordering and search are **by site name** (Q27 / Q24).
15. An archived site stays readable; no new certificate on it (Q23).
16. Round to the piastre, integer arithmetic, in PostgreSQL (Q8).
17. iOS later (Q9). Western digits `0-9` (Q10).
18. Row 45 of sheet `2025` (a total row) is the only real defect; the app
    computes its own sums (Q4).
19. **Q30 (opening balances) is a decision left to me:** enter them manually from
    the admin screen, site by site, for whoever the owner needs now; bulk-load
    the rest in the import phase P8. The four sites with no opening balance
    (rows 18, 42, 43, 44 of sheet `2025`) start at zero.

**`docs/SHEET_REVIEW_2025.md` §3 holds four "defects" I retracted.** They are
not sheet errors. Never present them to the owner as such.

### What the owner still owes

- **Q5 — the certificate image.** The only open question. The owner said
  "هبعتلك مرفق بصورة الشهادة".
- Four actions on the DEV Supabase project, which only the owner can do:
  set the `INVITE_REDIRECT_URL` secret (without it `admin-create-user` returns
  `500 config_missing`); enable Leaked Password Protection; decide whether DEV
  needs real SMTP; rotate the three weak seed-user passwords.
- Possibly: terminate the orphaned DEV backend pid 397436 (see Verification).
- **Remove `Bash(supabase db push*)` from `permissions.ask` in
  `.claude/settings.json`, or change the session's permission mode**, if they do
  not want to be asked before a migration push. I cannot edit that file — the
  harness refuses it, by design.

---

## After this plan: the rest of P6, then P7

The P6 ledger is `.superpowers/sdd/2026-11-25-p6-dashboards-reports/progress.md`
(git-ignored — **read it first**). Its rulings, which the P6 plan file does not
yet reflect:

- **Gate G1 was overridden by the owner on 28 November.** The dashboard must show
  total tests, total collected, total remaining, the same three per site, plus
  charts. G1 now binds only *invented* figures — required-from-sites, budget,
  carry-over.
- **Task 4 was re-scoped and promoted ahead of Tasks 2 and 3:** `/admin` stops
  being a welcome placeholder and becomes the cumulative dashboard. The period
  aggregates of Tasks 1–3 serve the review flow, not the headline numbers.
- **Charts are hand-built Flutter widgets. No chart package** — `fl_chart` and
  its peers are LTR-first. A collection-rate ring is a `CustomPainter` arc; the
  per-site comparison is a row of scaled bars.
- **The `/admin/cumulative` nav destination is removed**; the per-site drill-down
  moves from `/admin/cumulative/:siteId` to `/admin/finance/:siteId`;
  `features/home/presentation/pages/admin_home_page.dart` is deleted rather than
  left as a wrapper.
- Chart maths compares money as integer minor units. `amountToMinorUnits`
  rejects a leading minus and the remaining figure is signed, so a signed
  variant was added under test first.
- P6 Task 1 (migration `20261125174359_p6_dashboard_aggregates.sql`) is
  committed and green (`13_p6_dashboard.test.sql → Files=1, Result: PASS`).
  **P6 Tasks 2, 3, 5, 6, 7 have not been executed.**

So the remaining order is:

1. Tasks 7–11 of `2026-11-28-site-entry-two-forms.md`.
2. Amend `docs/superpowers/plans/2026-11-25-p6-dashboards-reports.md` for the
   re-scoped Task 4, the charts scope, the two-totals dashboard, the
   due-day-18/3 "متأخر" information rule and name-based ordering/search.
3. P6 Tasks 2, 3, 5, 6, 7.
4. Whole-branch review, one fix pass, the `finishing-a-development-branch`
   skill, and the P6 phase report — starting "SKILLS LOADED", ending
   "SKILLS APPLIED", appended to `docs/SKILLS_LOG.md`.
5. **P7 — تحصين الأمان ومراجعة الأخطاء والتحقق النهائي.** Not started.
   `docs/PROGRESS.md` still says "P6-P7: Pending / Status: Not started" for
   everything but what is listed above.

---

## Exact resume point (Task 7, "The variance")

Create `app/lib/features/cumulative/domain/declared_variance.dart` and
`app/test/features/cumulative/domain/declared_variance_test.dart`. The plan has
the full step list at line 330; in short:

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

Test first. `NoDeclaredFigure` for `null` and `''`; `Matches` for `'1000'` vs
`'1000.00'` and `'0'` vs `'0.00'`; `Differs(2500)` for `'1025.00'` vs
`'1000.00'` and `Differs(-2500)` for `'975.00'` vs `'1000.00'`; `Unreadable` for
`'1,000.00'`, `'١٢٣٤'`, `'abc'`, `'10.005'`, and when the computed side itself
is unparsable. Integer arithmetic only, through `amountToSignedMinorUnits` in
`app/lib/features/cumulative/domain/money_minor_units.dart`. No `double`, no
`num.parse`. Both `FormatException`s caught → `Unreadable`.

First command:

```
cd app && flutter test test/features/cumulative/domain/declared_variance_test.dart
```

Expected: FAIL, the file does not exist. Commit body:
`feat(cumulative): compare a declared figure against the computed one`.

**The variance is information. It never fails a validator and never blocks a
save.**

---

## Environment notes that cost time to rediscover

- **The Bash working directory drifts.** Start every single command with an
  explicit absolute `cd`.
- **`supabase db push` defaults to the local Docker stack, which is not
  running.** The working invocation is
  `supabase db push --remote --include-all --yes`. Without `--remote` you get
  `ECONNREFUSED 127.0.0.1:54322`; without `--yes`,
  `HostedMutationConsentRequiredError`. This is also the command
  `.claude/settings.json` forces an `ask` prompt for.
- New migrations are created with `supabase migration new <name>` — never an
  invented filename. They must sort after `20261126091500`.
- **pgTAP:** `bash supabase/tests/run_remote.sh [files...]`. The full suite
  exceeds the 120s Bash timeout — **background it.** The runner globs
  `supabase/tests/database/` and refuses any file whose first non-comment
  statement is not exactly `begin;`. File shape: `begin;` then
  `\set tests_in_transaction true`, `\ir _helpers.sql`, `select plan(N);`, …,
  `select * from finish(); rollback;`.
- A pgTAP fixture acting as a site user must **not** supply `id` in an INSERT —
  column-scoped grants exclude it, and you get `42501`.
- **RLS `WITH CHECK` is evaluated before table `CHECK` constraints here**, so
  `42501` masks `23514`.
- **Dense Dart/SQL edits:** the inline `python - <<'PY' … PY` heredoc is not
  reliable (Dart single quotes and Arabic text break it). The pattern that works
  is: write the Python script to the scratchpad with the `Write` tool, then
  `cd <app> && python "<absolute scratchpad path>"`. A script that asserts
  partway through has already written the files it finished — read the real text
  with `sed -n` and re-run only the failed replacements.
- Never start a Bash command with a bare `cat > file` and no input.
- `dart format lib test` — not `dart format .`. `page_width: 100`.
- `dart run build_runner build` — `--delete-conflicting-outputs` is no longer an
  option (warning only); the bare command works. Generated files are tracked.
- `flutter test <dir>` compiles the whole directory together, so one new file's
  missing import makes unrelated siblings report "loading … failed".
- **mocktail:** `verifyInOrder` marks the calls it matched as `[VERIFIED]`, so a
  later standalone `verify()` of the same call finds nothing left. Capture inside
  the ordered pass and read `List<VerificationResult>[i].captured`.
  `registerFallbackValue` is the house idiom for `any()` of non-primitive types.
- The house `_guard` idiom with an error hook is a **default parameter**, not a
  nullable optional:
  `AppFailure Function(Object error) mapError = mapExceptionToFailure`.
- `lib/core/error/result.dart` is exactly three statements; a file that needs the
  `AppFailure` *type name* must import `app_failure.dart` explicitly.
- Commit technique that works here:
  `printf '%s\n' 'line' 'line' … | git commit -F - -q`, with an
  apostrophe-free English body.
- A benign `flutter gen-l10n` notice appears on every build; ignore it.

## Resume point (29 November 2026, night): P6 is complete; next is the merge decision, then P7

P6 Tasks 2, 3, 4B, 5, 6 and 7 are committed (7789570, b6dc816, d589ef5, 6d1b081, 63903f0 + the report). flutter test +598, analyze clean, pgTAP Files=23 PASS (580), web build passes. The phase report and deferred minors are in docs/SKILLS_LOG.md. Open: the APK build (no Android SDK; reminder 30 Nov 10:20), the owner's merge choice for p6-dashboards-reports into p4-site-user-flow (a test merge is clean), Q33, Q5, and P7.

### Earlier note: the two-forms plan is done; next is the P6 plan

The two-forms plan is complete except the APK build (Task 11 step 3: no Android SDK on this account; owner reminder set for 30 November 10:20). pgTAP: Files=22, PASS, 568 assertions after 76d791e. The report is in docs/SKILLS_LOG.md. Next: amend docs/superpowers/plans/2026-11-25-p6-dashboards-reports.md (step 2 of the remaining order below), get the owner to approve it, then P6 Tasks 2, 3, 5, 6, 7.

### Earlier note: Task 11, with one database step open

Tasks 7–10 are committed: `3c3d030` (variance), `db3fe57` (period picker), `ae0b275` (two
forms), `6b3ebbb` (admin variance row); 55 of 59 plan boxes ticked; `flutter test` `+546`.
Task 11 (verification) remains: the pgTAP suite and the APK build. `flutter build web` passed on 29 November; `flutter build apk --debug` fails here with `No Android SDK found` (no SDK on this Windows account — the owner installs Android Studio or the command-line SDK, or the APK is built on the old profile). **Update, 29 November 17:40:** the Supabase CLI v3.4.0 is at
`D:\Default Project\gawda\tools\supabase-cli-3.4.0\supabase.exe` (official release,
SHA-256 checked), the owner logged in, the repo is linked, and
`20261129153012_record_site_collection.sql` is **applied to DEV** (`db push --remote
--include-all --yes`, exit 0; no password needed — CLI v3 initialises a login role).
Test 21 has **not run yet**: `supabase test db --remote` needs Docker (absent), and
`run_remote.sh` needs the password line in `%APPDATA%\postgresql\pgpass.conf` (absent).
CLI v3 notes: close stdin (`< /dev/null`) or `migration new` waits for SQL on it; hosted
commands need `--yes` in agent runs.

## Task 9 left one database step open (29 November 2026)

Tasks 7, 8 and 9 are committed (`3c3d030`, `db3fe57`, `ae0b275`). Task 9's app side is
complete and verified (`flutter analyze` clean, `flutter test` `+535`), but **the migration
that creates `public.record_site_collection` is not created and not applied.** Until it
lands, recording a letter from the collections tab fails against DEV.

Why the function exists: `collection_attachments.collection_id` must name an existing
receipt, so "upload the letter, then insert the receipt only on success" (Review Focus 5)
cannot be done in two client calls; a letter refused after the receipt went in (a duplicate
scan, a dropped connection) would leave a counted receipt with no letter, and a site user
cannot delete. The owner chose one security-invoker function that inserts both rows in one
transaction. Its pgTAP test is committed as
`supabase/tests/database/21_record_site_collection.test.sql` (`plan(13)`; the next free
number is now **22**).

Why it is not applied: this Windows account has no Supabase CLI, `supabase/.temp` is
missing (the project is not linked here), and the pgpass file `run_remote.sh` reads is not
set up. `flutter` is at `/c/flutter/bin` and is not on Git Bash's PATH; prefix commands with
`export PATH="/c/flutter/bin:$PATH"`. `psql` 17 is at `/c/Program Files/PostgreSQL/17/bin`.

To finish:
1. The owner installs the Supabase CLI for this account, runs `supabase login`, then
   `supabase link --project-ref kbjsonvnbbhvczttvzhv`, and puts the DB password in
   `%APPDATA%\postgresql\pgpass.conf`. Only the owner handles the password.
2. `supabase migration new record_site_collection`, paste the SQL below into the new file.
3. `supabase db push --remote --include-all --yes`.
4. `bash supabase/tests/run_remote.sh supabase/tests/database/21_record_site_collection.test.sql`
   — expected: 13 ok — then the whole suite in the background.
5. Commit the migration on its own: `feat(db): record a site's letter and receipt together`.

```sql
-- A site records a receipt together with its letter, all or nothing.
--
-- collection_attachments.collection_id must name an existing receipt, so a
-- client cannot write the letter's row before the receipt's. Written as two
-- calls, a letter refused after the receipt went in (a byte-identical scan,
-- which the global sha256 index rejects, or a dropped connection) would leave
-- a receipt that counts in collected_total with no letter behind it, and a
-- site user has no delete path to remove it. The owner ruled the letter
-- mandatory (Q22) and deletion theirs alone (Q21).
--
-- So both rows are written by one function call, which is one statement and
-- one transaction: either both stay or neither does. The file itself is
-- uploaded to Storage by the client before this call, so a failed upload
-- records nothing at all.
--
-- security invoker: every existing grant and policy still decides, exactly as
-- if the client had inserted the two rows itself (site access, positive
-- amount, finance_authority only, the letter path matching the receipt date).
-- The bucket is fixed here, so the caller never names it.
--
-- The receipt comes back with its money cast to text, as every money figure
-- leaves the database.

create function public.record_site_collection(
  p_site_id uuid,
  p_collected_on date,
  p_amount numeric,
  p_reference text,
  p_declared_collected_total numeric,
  p_storage_path text,
  p_file_name text,
  p_mime text,
  p_size_bytes integer,
  p_sha256 text
)
returns table (
  id uuid,
  site_id uuid,
  bucket text,
  amount text,
  collected_on date,
  reference text,
  notes text,
  declared_collected_total text
)
language plpgsql
volatile
security invoker
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_collection public.site_collections;
begin
  insert into public.site_collections
    (site_id, bucket, amount, collected_on, reference, declared_collected_total)
  values
    (p_site_id, 'finance_authority', p_amount, p_collected_on, p_reference,
     p_declared_collected_total)
  returning * into v_collection;

  insert into public.collection_attachments
    (collection_id, storage_path, file_name, mime, size_bytes, sha256)
  values
    (v_collection.id, p_storage_path, p_file_name, p_mime, p_size_bytes, p_sha256);

  return query select
    v_collection.id,
    v_collection.site_id,
    v_collection.bucket,
    v_collection.amount::text,
    v_collection.collected_on,
    v_collection.reference,
    v_collection.notes,
    v_collection.declared_collected_total::text;
end;
$$;

revoke execute on function public.record_site_collection(
  uuid, date, numeric, text, numeric, text, text, text, integer, text
) from public, anon;

grant execute on function public.record_site_collection(
  uuid, date, numeric, text, numeric, text, text, text, integer, text
) to authenticated;
```
