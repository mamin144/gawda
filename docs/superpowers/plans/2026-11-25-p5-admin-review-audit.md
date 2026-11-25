# P5 — Admin review path, records list, audit log viewer

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans
> (chosen: inline, same session, SDD ledger at
> `<repo-root>/.superpowers/sdd/2026-11-25-p5-admin-review-audit/progress.md`).
> REQUIRED SUB-SKILL: superpowers:test-driven-development for every task.
> REQUIRED SUB-SKILL: superpowers:systematic-debugging for any failure.
> REQUIRED SUB-SKILL: superpowers:verification-before-completion before any
> completion claim. Skills per phase: `docs/OPENCODE_PROMPT.md` ("Skills per
> phase", row P5). Work one task at a time, commit per task, never claim a
> command passed without its real output.

## Goal

An admin can review what site users submit, act on it, find any certificate
again, and see who changed what.

Concretely, after P5 an admin signed into the web or Android app can:

1. open **المراجعة** (`/admin/review`) and see every certificate in
   `in_review`, oldest submission first;
2. open one certificate (`/admin/review/:id`), read its fields and preview its
   attachments through short-lived signed URLs;
3. **موافقة مبدئية** (`in_review` → `awaiting_signature`), **إرجاع بملاحظة**
   (`in_review` → `returned`, note required), and **إعادة فتح** an approved,
   locked certificate (`approved` → `returned`, reason required);
4. open **السجلات** (`/admin/records`) and find any certificate across all
   sites by search (site code/name) plus site, period and status filters;
5. open **سجل التدقيق** (`/admin/audit`) and read the append-only audit trail
   with the actor's name, the action, the entity, the reason and the changed
   fields.

## Spec

Binding sources, in this order:

- `docs/PROJECT_PLAN.md` §11 (admin side nav; review screen with attachment
  preview and the two buttons "موافقة مبدئية / إرجاع بملاحظة"; status colours:
  green = approved, yellow = needs review, red = late/returned, grey =
  archived), §12 row P5 ("مسار مراجعة Admin، قائمة السجلات والبحث، سجل
  التدقيق"), §3 (roles), §7 (statuses and transitions).
- `docs/OPENCODE_PROMPT.md` §P5: "Review queue, certificate detail with
  signed-URL preview of attachments, approve-for-signing, return with a
  required note, reopen a locked certificate with a required reason, records
  list with search and filters (site, period, status), audit log viewer."
- `AGENTS.md` (mandatory skills, safety, language, reporting).

Explicitly **out of scope** (P6): the "تحتاج انتباه" list, dashboards, KPIs,
exports, notifications.

## Architecture

Already in place and reused as-is — P5 adds **no RPC, no table, no policy**:

| Layer | What exists | Where |
| --- | --- | --- |
| Transitions | `public.approve_for_signing(p_id)`, `public.return_certificate(p_id, p_note)`, `public.reopen_certificate(p_id, p_reason)` — SECURITY INVOKER wrappers over `private.*` SECURITY DEFINER functions, admin-only, each writing `audit_logs` | `supabase/migrations/20261123083117_transitions.sql` |
| Guards | blank note → `return_note_required`; blank reason → `reopen_reason_required`; wrong status → `invalid_transition`; non-admin → `forbidden` | same file |
| Audit | `audit_logs(id, actor_id, action, entity, entity_id, before, after, reason, created_at)`, append-only trigger, `select` for admins only | `supabase/migrations/20261123082240_audit_logs.sql` |
| Read access | `private.has_site_access()` returns true for any active admin, so admins already read every certificate, attachment, site and profile under RLS | `supabase/migrations/20261123075750_profiles_sites.sql` |
| Storage | `signedUrl(storagePath)` already reaches the repository and the service (5-minute expiry) | `certificates_{service,repository_impl}.dart` |

New Flutter code follows the existing feature-first clean architecture:

```
features/certificates/
  domain/certificate_periods.dart        (PeriodRef, recentPeriods — pure)
  domain/repositories/certificates_repository.dart   (+3 actions, +listAll)
  data/services/certificates_service.dart            (+3 RPCs, +fetchAll)
  presentation/bloc/admin_certificates_cubit.dart    (queue + records list)
  presentation/bloc/admin_certificate_cubit.dart     (one certificate + actions)
  presentation/pages/review_queue_page.dart
  presentation/pages/admin_certificate_page.dart
  presentation/pages/admin_records_page.dart
  presentation/widgets/{certificate_status_chip,certificate_tile,attachment_preview}.dart
features/audit/
  domain/entities/audit_entry.dart
  domain/audit_diff.dart                 (changedFields — pure)
  domain/repositories/audit_repository.dart
  data/models/audit_log_row.dart         (freezed + json, actor embed)
  data/services/audit_service.dart
  data/repositories/audit_repository_impl.dart
  presentation/bloc/audit_cubit.dart
  presentation/pages/audit_log_page.dart
  presentation/audit_labels.dart
```

Routing: the three new admin routes live inside the existing `ShellRoute`
wrapping `AdminShell`, so the side nav stays visible.

## Tech Stack

Flutter 3.47.6 / Dart 3.13.5, `flutter_bloc` Cubit, `go_router` 18,
`supabase_flutter` 2.18, `freezed` 4 + `json_serializable`, `fpdart`
(`Result<T> = Either<AppFailure, T>`), `mocktail` + `bloc_test`, Material 3
with the existing theme extensions (`AppSpacing`, `AppRadii`,
`AppStatusColors`), Arabic-only localization from `lib/l10n/app_ar.arb`.
Database: Postgres 17 on Supabase DEV `kbjsonvnbbhvczttvzhv`, migrations via
the Supabase CLI, pgTAP through `bash supabase/tests/run_remote.sh`.
New dependency: `url_launcher` (see ruling R6).

## Global Constraints

1. **No business rule invented.** Every status transition goes through the
   existing RPCs. If something is undecided, it goes to
   `docs/OPEN_QUESTIONS.md` and is not implemented.
2. **Money is never a `double`.** `Certificate.amount` stays a `String`; no
   arithmetic in Dart.
3. **Arabic UI only through `app_ar.arb`.** No hardcoded user-facing string,
   no raw enum name on screen.
4. **English code, identifiers, comments and commit messages.**
5. **Status is never conveyed by colour alone** — every status colour carries
   its Arabic label (WCAG; `ui-ux-pro-max` priority 1 and 10).
6. **Touch targets ≥ 44×44** and ≥ 8 px apart (`ui-ux-pro-max` priority 2).
7. **Admin-only surfaces stay behind `resolveRedirect`**; no new client-side
   authorization logic and never `user_metadata`.
8. `flutter analyze` must print "No issues found!" and `flutter test` must be
   fully green at the end of every task.
9. Every commit message ends with
   `Co-Authored-By: Claude Opus 5 <noreply@anthropic.com>`.
10. Never run a destructive command against the remote database or storage.
11. Append a per-task entry to `docs/SKILLS_LOG.md` (SKILLS APPLIED).

## Rulings taken while planning

- **R1 — No new RPCs, policies or tables.** All three review transitions, the
  audit table and admin-wide read access already exist and are already tested
  (`05_transitions`, `04_audit`). P5 adds only two **indexes** on `audit_logs`
  (`(created_at desc, id desc)` for the viewer's ordering, `(actor_id)` for the
  actor join) and a pgTAP test that they exist. *Cost if wrong:* none to
  correctness; a missing index would only slow the viewer.
- **R2 — One detail route, `/admin/review/:id`,** opened from both the queue
  and the records list. `AdminShell._indexFor` matches by segment prefix, so
  the detail route registered under `/admin/review` keeps "المراجعة" selected
  from either entry point. *Cost if wrong:* the rail highlights Review while
  the user arrived from Records.
- **R3 — The review queue is `in_review` only, oldest submission first.**
  FIFO is the fair reading of a review queue; `awaiting_signature` and
  `approved` are reachable through Records. *Cost if wrong:* an admin looking
  for "what did I approve for signing" uses Records instead of the queue.
- **R4 — Filtering and paging are server-side; search resolves client-side to
  site ids.** Supabase caps PostgREST responses (`db-max-rows`), so a
  client-side filter over "everything" would silently truncate a financial
  records list. `listAll` therefore takes `siteIds`, `year`, `month`, `half`,
  `status`, `sort`, `limit` and `offset`, and both list pages page with a
  "تحميل المزيد" button. The search box matches site **code or name** against
  the already-loaded sites list (no round trip to resolve it) and sends the
  matching ids as a server filter, debounced 300 ms. *Cost if wrong:* search
  cannot match on notes or amount; recorded as a new open question.
- **R5 — The audit viewer is its own feature (`features/audit/`)** with the
  actor's name resolved by the PostgREST embed `actor:profiles(full_name)`
  (`audit_logs.actor_id` has exactly one FK to `profiles`, so the embed is
  unambiguous), ordered `created_at desc, id desc`, paged with `range()`.
  `before`/`after` are reduced to a changed-field list by a pure
  `changedFields()` helper. *Cost if wrong:* an embed failure would surface as
  a mapped failure on the page, not a crash.
- **R6 — Attachment preview: inline for images, `url_launcher` for everything
  else.** `signedUrl()` already exists end-to-end but nothing opens a URL and
  the app has no launcher dependency. Images (`image/jpeg`, `image/png`) render
  inline with `Image.network(signedUrl)`; every attachment also gets an
  "فتح الملف" action, which is the only option for `application/pdf`. The page
  takes an injected `UrlOpener = Future<bool> Function(Uri)` defaulting to
  `launchUrl(uri, mode: LaunchMode.externalApplication)`, so widget tests pass a
  fake and no platform channel is touched in tests. `canLaunchUrl` is not used,
  so no Android `<queries>` manifest entry is required. *Cost if wrong:* if
  `url_launcher` cannot be fetched, fall back to a selectable-URL dialog and
  ledger the deviation.
- **R7 — Period filter options are derived from the clock, not from data.**
  `recentPeriods(now, count: 24)` yields the last 24 half-month periods
  (newest first) so the dropdown is deterministic and needs no extra query.
  *Cost if wrong:* a certificate older than 12 months is reachable by site +
  status filters but not by the period dropdown; recorded as an open question.
- **R8 — Reopen is offered only on `approved`, approve/return only on
  `in_review`.** The buttons are hidden (not disabled) for other statuses, and
  the server guard remains the real gate. *Cost if wrong:* an admin sees no
  action on a certificate in `awaiting_signature`, which is correct for P5 —
  finalize is the site user's step.

## Review Focus

Input classes and failure modes the tests below do **not** exercise; the final
reviewer checks each deliberately:

1. A certificate opened from Records in `awaiting_signature` or `draft` — no
   action button may appear (R8).
2. `reopen` attempted on a non-`approved` certificate, and `approve`/`return`
   on a non-`in_review` one: the server must answer `invalid_transition` and
   the page must show the mapped Arabic message, not a crash.
3. A note or reason that is only whitespace: client-side validation must block
   it, and the server guard (`return_note_required`, `reopen_reason_required`)
   must still be mapped if it is reached.
4. Paging boundary: exactly `limit` rows returned (is "تحميل المزيد" still
   offered, and does the next page return empty without duplicating rows?).
5. A signed URL that expires while the detail page is open (5-minute TTL) —
   the retry path must re-sign rather than reuse a dead URL.
6. `audit_logs.before`/`after` null, equal, or holding keys absent from the
   other side: `changedFields` must not throw.
7. An admin acting on a certificate of a site they are not assigned to —
   allowed by `private.has_site_access`, must not be blocked client-side.
8. RTL layout of the filter row and the records tile at 360 px width (no
   overflow, no horizontal scroll), and at ≥ 1200 px (content constrained,
   not stretched).
9. `AdminShell` rail selection for `/admin/review/:id` (R2).

---

### Task 1: `audit_logs` indexes for the viewer

**Files:**
- Create `supabase/migrations/<timestamp>_audit_log_indexes.sql`
- Create `supabase/tests/database/12_p5_audit_viewer.test.sql`

**Interfaces:** produces the two indexes the audit viewer's ordering and actor
embed rely on. Consumed by Task 7 only at runtime (no code dependency).

- [ ] Step 1: Write `12_p5_audit_viewer.test.sql`. First statement must be
  `begin;` (the runner requires it), then `select plan(3);` with, by
  `pg_indexes`/`pg_constraint` queries (not `has_index`, whose 3-argument form
  is ambiguous):
  (a) exactly one index on `public.audit_logs` whose `indexdef` contains
  `created_at DESC`; (b) exactly one whose `indexdef` contains `(actor_id)`;
  (c) exactly one foreign key on `audit_logs.actor_id` (so the PostgREST embed
  `actor:profiles(full_name)` is unambiguous). End with `select finish();` and
  `rollback;`.
  Run `bash supabase/tests/run_remote.sh supabase/tests/database/12_p5_audit_viewer.test.sql`.
  **Expected:** RED — the first two assertions fail (`have 0, want 1`), the
  third passes; `Result: FAIL`.
- [ ] Step 2: Create the migration with
  `supabase migration new audit_log_indexes`, containing
  `create index if not exists audit_logs_created_at_idx on public.audit_logs (created_at desc, id desc);`
  and
  `create index if not exists audit_logs_actor_id_idx on public.audit_logs (actor_id);`
  Apply with `supabase db push`.
  **Expected:** `Applying migration <timestamp>_audit_log_indexes.sql...` and
  `Finished supabase db push.`
- [ ] Step 3: Re-run the single file, then the whole suite
  (`bash supabase/tests/run_remote.sh`).
  **Expected:** `12_p5_audit_viewer ... ok (3 tests)` and
  `Files=13, Result: PASS`.
- [ ] Step 4: Run `supabase migration list --remote` and the Supabase MCP
  `get_advisors` for `security` and `performance`.
  **Expected:** the new migration listed as applied on both sides; no **new**
  advisor finding attributable to this change (the pre-existing
  leaked-password WARN stays).
- [ ] Step 5: Commit `feat(db): index audit_logs for the admin audit viewer`.

---

### Task 2: map the two P5 business-rule codes

**Files:**
- Modify `app/lib/core/error/failure_mapper.dart` (`businessRuleCodes`)
- Modify `app/lib/core/error/failure_message.dart`
- Modify `app/lib/l10n/app_ar.arb`
- Modify `app/test/core/error/failure_mapper_test.dart`

**Interfaces:** produces `BusinessRuleFailure('return_note_required')` and
`BusinessRuleFailure('reopen_reason_required')` plus their Arabic messages.
Consumed by Tasks 3 and 5.

- [ ] Step 1: Add to `failure_mapper_test.dart` two cases asserting that a
  `PostgrestException(code: 'P0001', message: 'return_note_required')` maps to
  `BusinessRuleFailure` with that code, same for `reopen_reason_required`, and
  one case asserting `failureMessage` returns the Arabic strings
  `'يجب كتابة ملاحظة الإرجاع'` and `'يجب كتابة سبب إعادة الفتح'`.
  Run `flutter test test/core/error/failure_mapper_test.dart`.
  **Expected:** RED — the mapper returns `UnknownFailure` / the message falls
  through to `errorBusinessRule`.
- [ ] Step 2: Add both codes to `businessRuleCodes`, add
  `errorReturnNoteRequired` / `errorReopenReasonRequired` to `app_ar.arb`, and
  add the two arms to `failureMessage`'s switch before the generic
  `BusinessRuleFailure()` arm.
  Run the same test file.
  **Expected:** GREEN.
- [ ] Step 3: `flutter analyze` and `flutter test`.
  **Expected:** `No issues found!`; whole suite green (previous total + 3).
- [ ] Step 4: Commit `feat(app): map return_note_required and reopen_reason_required`.

---

### Task 3: certificates data layer for the admin review path

**Files:**
- Create `app/lib/features/certificates/domain/certificate_periods.dart`
- Modify `app/lib/features/certificates/domain/repositories/certificates_repository.dart`
- Modify `app/lib/features/certificates/data/services/certificates_service.dart`
- Modify `app/lib/features/certificates/data/repositories/certificates_repository_impl.dart`
- Create `app/test/features/certificates/domain/certificate_periods_test.dart`
- Modify `app/test/features/certificates/data/certificates_repository_test.dart`

**Interfaces:** produces

```dart
enum CertificateSort { newestByDate, oldestBySubmission }

final class PeriodRef { final int year, month, half; }         // value equality
List<PeriodRef> recentPeriods(DateTime now, {int count = 24}); // newest first

// CertificatesRepository
Future<Result<List<Certificate>>> listAll({
  List<String>? siteIds, int? year, int? month, int? half,
  CertificateStatus? status, CertificateSort sort = CertificateSort.newestByDate,
  int limit = 100, int offset = 0,
});
Future<Result<Certificate>> approveForSigning(String id);
Future<Result<Certificate>> returnWithNote(String id, String note);
Future<Result<Certificate>> reopen(String id, String reason);
```

and on `CertificatesService`: `fetchAll({...})`,
`approveCertificateForSigning(id)`, `returnCertificate(id, note)`,
`reopenCertificate(id, reason)`. Consumed by Tasks 4, 5 and 6.

- [ ] Step 1: Write `certificate_periods_test.dart`: `recentPeriods` on
  `DateTime(2026, 11, 20)` starts at `(2026, 11, 2)` then `(2026, 11, 1)`,
  `(2026, 10, 2)`, …; `count: 24` yields 24 entries; the last is
  `(2025, 12, 1)`; the January boundary rolls the year
  (`DateTime(2026, 1, 3)` → first `(2026, 1, 1)`, second `(2025, 12, 2)`);
  `PeriodRef` has value equality.
  Run `flutter test test/features/certificates/domain/certificate_periods_test.dart`.
  **Expected:** RED — file/symbol does not exist (compile error).
- [ ] Step 2: Implement `certificate_periods.dart` (pure, no `DateTime.now()`
  inside). Re-run.
  **Expected:** GREEN.
- [ ] Step 3: Add to `certificates_repository_test.dart`, against
  `MockCertificatesService`: `listAll` passes each filter through and maps rows
  to entities; `approveForSigning`, `returnWithNote`, `reopen` each call their
  service method with the right arguments and map the returned row; a
  `PostgrestException(code: 'P0001', message: 'return_note_required')` thrown by
  the service becomes `Left(BusinessRuleFailure('return_note_required'))`; a
  `forbidden` becomes `Left(ForbiddenFailure())`.
  Run the file. **Expected:** RED — methods do not exist (compile error).
- [ ] Step 4: Add the four methods to the abstract service, the Supabase
  implementation (`fetchAll` = `_certColumns` select + `inFilter('site_id', …)`
  / `eq` filters + `isFilter('deleted_at', null)` + the sort from
  `CertificateSort` + `.range(offset, offset + limit - 1)`; the three actions =
  `_client.rpc<Map<String, dynamic>>('<name>', params: {...})`), the domain
  repository and the impl (each wrapped in the existing `_guard`).
  Re-run the file. **Expected:** GREEN.
- [ ] Step 5: `flutter analyze` and `flutter test`.
  **Expected:** `No issues found!`; whole suite green.
- [ ] Step 6: Commit `feat(app): admin review actions and cross-site certificate query`.

---

### Task 4: review queue page, status chip, admin nav

**Files:**
- Modify `app/lib/features/certificates/presentation/certificate_labels.dart`
- Create `app/lib/features/certificates/presentation/widgets/certificate_status_chip.dart`
- Create `app/lib/features/certificates/presentation/widgets/certificate_tile.dart`
- Create `app/lib/features/certificates/presentation/bloc/admin_certificates_cubit.dart`
- Create `app/lib/features/certificates/presentation/pages/review_queue_page.dart`
- Modify `app/lib/features/admin/presentation/admin_shell.dart`
- Modify `app/lib/core/router/app_router.dart`
- Modify `app/lib/l10n/app_ar.arb`
- Create `app/test/features/certificates/presentation/admin_certificates_cubit_test.dart`
- Create `app/test/features/certificates/presentation/review_queue_page_test.dart`
- Modify the admin shell and router tests

**Interfaces:** produces

```dart
({Color container, Color on}) certificateStatusColors(ThemeData theme, CertificateStatus status);
// approved → approved, inReview/awaitingSignature → needsReview,
// returned → lateOrReturned, draft → archived   (PROJECT_PLAN §11)

class AdminCertificatesCubit extends Cubit<AdminCertificatesState> {
  AdminCertificatesCubit(this._certs, this._sites,
      {CertificateSort sort = CertificateSort.newestByDate,
       CertificateStatus? fixedStatus, int pageSize = 100});
  Future<void> load();
  Future<void> loadMore();
  void setSite(String? siteId);
  void setPeriod(PeriodRef? period);
  void setStatus(CertificateStatus? status);
  void setQuery(String query);   // debounced 300 ms, resolves to site ids
}
```

with `AdminCertificatesLoading | AdminCertificatesLoaded | AdminCertificatesError`,
`AdminCertificatesLoaded({sites, records, siteId, period, status, query, hasMore, loadingMore})`.
Consumed by Task 6 (same cubit, filters shown) and Task 5 (navigation target).

- [ ] Step 1: Write `admin_certificates_cubit_test.dart` with `bloc_test` over
  mocked repositories: `load()` emits Loading then Loaded with the sites and
  the first page; `fixedStatus: inReview` + `sort: oldestBySubmission` are passed
  to `listAll`; `hasMore` is true exactly when the page came back full;
  `loadMore()` appends without duplicating and flips `hasMore` false on a short
  page; `setSite`/`setPeriod`/`setStatus` re-query with that filter and reset
  the offset; `setQuery('A-1')` resolves to the matching site ids and passes
  them as `siteIds`; a query matching no site yields an empty list without a
  query; a `Left` from `listAll` emits `AdminCertificatesError`.
  Run the file. **Expected:** RED — cubit does not exist (compile error).
- [ ] Step 2: Implement the cubit. Re-run. **Expected:** GREEN.
- [ ] Step 3: Write `review_queue_page_test.dart`: the page shows the Arabic
  title `l10n.reviewQueueTitle`, one tile per returned certificate with its
  site code, period label, amount and status chip **label** (not colour alone);
  the empty state shows `l10n.reviewQueueEmpty`; an error state shows the
  mapped message and retries through `ErrorView`; tapping a tile pushes
  `/admin/review/<id>`.
  Run the file. **Expected:** RED — page does not exist.
- [ ] Step 4: Add the l10n keys (`navReview`, `navRecords`, `navAudit`,
  `reviewQueueTitle`, `reviewQueueEmpty`, `loadMore`), implement
  `certificateStatusColors`, `CertificateStatusChip`, `CertificateTile` and
  `ReviewQueuePage` (same shape as `UsersPage`: `BlocProvider` + switch over the
  state + `LoadingView`/`ErrorView`/`EmptyView`, `ListView.separated`,
  `ConstrainedBox(maxWidth: 900)` centred on wide screens, pull-to-refresh).
  Re-run the file. **Expected:** GREEN.
- [ ] Step 5: Register `/admin/review` (and its `:id` child, left as a
  placeholder until Task 5) in the `ShellRoute`, add the three
  destinations to `AdminShell._destinations` with their labels, and update the
  shell and router tests for the new destination count and for
  `_indexFor('/admin/review/abc') == <review index>`.
  Run `flutter test test/features/admin test/core/router`.
  **Expected:** GREEN.
- [ ] Step 6: `flutter analyze` and `flutter test`.
  **Expected:** `No issues found!`; whole suite green.
- [ ] Step 7: Commit `feat(app): admin review queue with status chips and nav`.

---

### Task 5: certificate detail with attachment preview and the three actions

**Files:**
- Modify `app/pubspec.yaml` (add `url_launcher`)
- Create `app/lib/features/certificates/presentation/bloc/admin_certificate_cubit.dart`
- Create `app/lib/features/certificates/presentation/pages/admin_certificate_page.dart`
- Create `app/lib/features/certificates/presentation/widgets/attachment_preview.dart`
- Modify `app/lib/core/router/app_router.dart`, `app/lib/l10n/app_ar.arb`
- Create `app/test/features/certificates/presentation/admin_certificate_cubit_test.dart`
- Create `app/test/features/certificates/presentation/admin_certificate_page_test.dart`

**Interfaces:** produces

```dart
typedef UrlOpener = Future<bool> Function(Uri url);

class AdminCertificateCubit extends Cubit<AdminCertificateState> {
  Future<void> open(String id);               // certificate + attachments + site
  Future<bool> approveForSigning();
  Future<bool> returnWithNote(String note);
  Future<bool> reopen(String reason);
  Future<String?> signedUrlFor(Attachment a); // always re-signed, never cached
}
```

Consumes Task 3's repository methods and Task 2's failure messages.

- [ ] Step 1: Write `admin_certificate_cubit_test.dart`: `open()` loads the
  certificate, its attachments and its site and emits Loaded; each action calls
  the matching repository method and reloads on success returning `true`; a
  `Left` keeps the certificate on screen, sets `actionError` and returns
  `false`; `signedUrlFor` calls `signedUrl(storagePath)` **every** time it is
  asked (no caching — the URL lives 5 minutes).
  Run the file. **Expected:** RED — compile error.
- [ ] Step 2: Implement the cubit. Re-run. **Expected:** GREEN.
- [ ] Step 3: Write `admin_certificate_page_test.dart`: for `in_review`, the
  page shows "موافقة مبدئية" and "إرجاع بملاحظة" and **not** "إعادة فتح"; for
  `approved` only "إعادة فتح"; for `awaiting_signature` and `draft`, none
  (Review Focus 1); the return dialog refuses an empty or whitespace-only note
  with `l10n.fieldRequired` and calls the cubit with a trimmed note; same for
  the reopen reason; an `image/jpeg` attachment renders an `Image` and an
  `application/pdf` one renders the "فتح الملف" action only; tapping that
  action calls the injected `UrlOpener` with the signed URL; a failed action
  shows the mapped Arabic message in a `SnackBar`.
  Run the file. **Expected:** RED — page does not exist.
- [ ] Step 4: `flutter pub add url_launcher` (if the fetch fails, apply R6's
  fallback and ledger it), add the l10n keys (`actionApproveForSigning`,
  `actionReturn`, `actionReopen`, `returnDialogTitle`, `returnNoteLabel`,
  `reopenDialogTitle`, `reopenReasonLabel`, `attachmentsTitle`,
  `attachmentOpen`, `attachmentPreviewFailed`, `certificateApproved`,
  `certificateReturned`, `certificateReopened`), then implement
  `AttachmentPreview` and `AdminCertificatePage` and wire the `:id` route to it.
  Re-run the file. **Expected:** GREEN.
- [ ] Step 5: `flutter analyze` and `flutter test`.
  **Expected:** `No issues found!`; whole suite green.
- [ ] Step 6: Commit `feat(app): admin certificate detail with preview, approve, return and reopen`.

---

### Task 6: admin records list with search and filters

**Files:**
- Create `app/lib/features/certificates/presentation/pages/admin_records_page.dart`
- Create `app/lib/features/certificates/presentation/widgets/certificate_filter_bar.dart`
- Modify `app/lib/core/router/app_router.dart`, `app/lib/l10n/app_ar.arb`
- Create `app/test/features/certificates/presentation/admin_records_page_test.dart`

**Interfaces:** consumes Task 4's `AdminCertificatesCubit` (no `fixedStatus`,
`sort: newestByDate`) and `recentPeriods` from Task 3.

- [ ] Step 1: Write `admin_records_page_test.dart`: the page lists
  certificates from every site with their site code; typing in the search field
  filters by site code and by site name; choosing a site, a period and a status
  from the three dropdowns calls `listAll` with those filters (verified through
  the mocked repository); "مسح عوامل التصفية" clears all four; the empty state
  distinguishes "no records" from "no match"; "تحميل المزيد" appears only while
  `hasMore`; at 360 px width there is no overflow.
  Run the file. **Expected:** RED — page does not exist.
- [ ] Step 2: Add the l10n keys (`recordsSearchHint`, `recordsEmpty`,
  `recordsEmptySearch`, `filterSite`, `filterPeriod`, `filterStatus`,
  `filterAll`, `filtersClear`, `adminRecordsTitle`), implement
  `CertificateFilterBar` (a `Wrap` of three `DropdownButtonFormField`s so it
  reflows at narrow widths) and `AdminRecordsPage`, and register
  `/admin/records`. Re-run. **Expected:** GREEN.
- [ ] Step 3: `flutter analyze` and `flutter test`.
  **Expected:** `No issues found!`; whole suite green.
- [ ] Step 4: Commit `feat(app): admin records list with search and filters`.

---

### Task 7: audit log viewer

**Files:**
- Create the whole `app/lib/features/audit/` tree listed in Architecture
- Modify `app/lib/app.dart`, `app/lib/main.dart` (provide `AuditRepository`)
- Modify `app/lib/core/router/app_router.dart`, `app/lib/l10n/app_ar.arb`
- Create `app/test/features/audit/{audit_diff_test,audit_log_row_test,audit_repository_test,audit_cubit_test,audit_log_page_test}.dart`
- Modify `app/test/app_test.dart` (the `App` constructor gains `auditRepo`)

**Interfaces:** produces

```dart
final class AuditEntry {               // freezed entity
  int id; String action; String entity; String? entityId;
  String? actorId; String? actorName; String? reason;
  DateTime createdAt; Map<String, dynamic>? before, after;
}
List<({String field, String? before, String? after})>
    changedFields(Map<String, dynamic>? before, Map<String, dynamic>? after);

abstract class AuditRepository {
  Future<Result<List<AuditEntry>>> list({String? entity, String? entityId, int limit = 50, int offset = 0});
}
```

- [ ] Step 1: Write `audit_diff_test.dart`: both null → empty; equal maps →
  empty; a changed value → one entry with both sides as strings; a key only in
  `after` → entry with `before == null`; a key only in `before` → entry with
  `after == null`; nested/JSON values are stringified, not traversed; the
  result is sorted by field name (Review Focus 6).
  Run it. **Expected:** RED — compile error.
- [ ] Step 2: Implement `audit_diff.dart`. Re-run. **Expected:** GREEN.
- [ ] Step 3: Write `audit_log_row_test.dart` (the `actor:profiles(full_name)`
  embed maps to `actorName`; a null actor, a null embed and a missing
  `entity_id` all map without throwing; `toDomain()` round-trips) and
  `audit_repository_test.dart` (the service is called with the entity filter and
  the range; a thrown `PostgrestException(code: '42501')` becomes
  `ForbiddenFailure`). Run both. **Expected:** RED — compile error.
- [ ] Step 4: Implement the entity, the freezed/json row model, the abstract
  and Supabase services and the repository impl, then
  `dart run build_runner build --delete-conflicting-outputs`. Re-run both.
  **Expected:** GREEN.
- [ ] Step 5: Write `audit_cubit_test.dart` (`load()` emits Loading then Loaded;
  `hasMore` from a full page; `loadMore()` appends; `setEntity('certificate')`
  re-queries with that filter; a `Left` emits Error) and
  `audit_log_page_test.dart` (each row shows the Arabic action label, the entity
  label, the actor name — or a localized fallback when null — the formatted
  timestamp and the reason when present; an unknown action string falls back to
  the raw value rather than throwing; expanding a row lists its changed fields;
  the entity filter chips re-query; "تحميل المزيد" appears only while
  `hasMore`). Run both. **Expected:** RED.
- [ ] Step 6: Add the l10n keys (`auditTitle`, `auditEmpty`, `auditActorUnknown`,
  `auditChangedFields`, `auditReason`, `auditAction*`, `auditEntity*`),
  implement `audit_labels.dart`, `AuditCubit` and `AuditLogPage`, register
  `/admin/audit`, provide `AuditRepository` in `app.dart` and construct
  `AuditRepositoryImpl(SupabaseAuditService(client))` in `main.dart`, and update
  `app_test.dart` plus the shell/router tests. Re-run.
  **Expected:** GREEN.
- [ ] Step 7: `flutter analyze` and `flutter test`.
  **Expected:** `No issues found!`; whole suite green.
- [ ] Step 8: Commit `feat(app): admin audit log viewer`.

---

### Task 8: full verification and P5 documentation

**Files:** modify `docs/PROGRESS.md`, `docs/SKILLS_LOG.md`,
`docs/OPEN_QUESTIONS.md`.

- [ ] Step 1: Run, and keep the real output of:
  `cd app && flutter analyze`; `cd app && flutter test`;
  `bash supabase/tests/run_remote.sh`; the Deno Edge Function tests as recorded
  for P3/P4 in `docs/PROGRESS.md`;
  `cd app && flutter build web --dart-define-from-file=env/dev.json`;
  `cd app && flutter build apk --debug --dart-define-from-file=env/dev.json`;
  `node verify_p0.mjs`; Supabase MCP `get_advisors` (security + performance).
  **Expected:** analyze `No issues found!`; `flutter test` 0 failures;
  `Files=13, Result: PASS`; Deno 0 failures; both builds exit 0;
  `verify_p0.mjs` exit 0; no new advisor finding.
- [ ] Step 2: Write the P5 section of `docs/PROGRESS.md` in the mandated
  format (PHASE / SKILLS LOADED / BUILT / COMMANDS RUN / TESTS / SKILLS APPLIED
  / DEVIATIONS FROM PLAN / NEW OPEN QUESTIONS), append the per-task SKILLS
  APPLIED entries to `docs/SKILLS_LOG.md`, and add the open questions raised by
  R4 and R7 (search scope, periods older than 12 months) to
  `docs/OPEN_QUESTIONS.md`.
- [ ] Step 3: Commit `docs(p5): admin review path, records and audit viewer report`.
- [ ] Step 4: Run the final whole-branch review per
  superpowers:executing-plans (review package from
  `git merge-base main HEAD`), re-grade the findings, fix Critical/Important in
  one TDD pass, ledger the rest.
