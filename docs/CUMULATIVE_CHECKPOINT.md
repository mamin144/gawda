# Cumulative layer checkpoint — 2026-11-25

Stopped mid-phase on request. Resume from here; nothing is lost.

## Where the cumulative financial layer stands

Spec: `docs/superpowers/specs/2026-11-25-cumulative-financial-layer-design.md`
Plan: `docs/superpowers/plans/2026-11-25-cumulative-financial-layer.md` (8 tasks).
Ledger: `.superpowers/sdd/2026-11-25-cumulative-financial-layer/progress.md` (git-ignored,
holds every `Ruling:` line and the per-task completion lines — read it first).
Branch: `p5-admin-review-audit`. Executor skill: `executing-plans` (inline).

| Task | State |
| --- | --- |
| 1 — `collection_buckets`, `site_collections`, `site_opening_balances`, audit triggers, pgTAP 14 | complete (`df32cb3..098040d`) |
| 2 — `site_cumulative_totals`, `quality_grand_total`, `site_collection_summary`, pgTAP 15 | complete (`098040d..2fdaef3`) |
| 3 — whole pgTAP suite green | complete (`e5766ca`) |
| 4 — app data layer (`features/cumulative/`) | **in flight, step 3 of 5** |
| 5 — admin cumulative dashboard `/admin/cumulative` | not started |
| 6 — opening balance + collections entry `/admin/cumulative/:siteId` | not started |
| 7 — site-user cumulative card on `/site` | not started |
| 8 — verification + docs | not started |

Task 4 BASE for `task-done`: `e5766cab415a9dc53bbebbca67f9c568ae8dc23d`.

## What the database already does

The three numbers the owner's sheet produces are computed in PostgreSQL, per site
and in total, and they are proven by 40 pgTAP assertions:

- `public.site_cumulative_totals(p_site_id default null)` → one row per visible
  non-archived site: `opening_settled`, `opening_unsettled`, `tests_since_cutoff`,
  `tests_pending`, `collected_since_cutoff`, `tests_total`, `collected_total`,
  `remaining`. All money as `text`, never `numeric` over the wire.
- `public.quality_grand_total()` → `site_count`, `tests_total`, `collected_total`,
  `remaining`, `tests_pending` over exactly the sites the caller may see.
- `public.site_collection_summary(p_site_id)` → one row per bucket, so a
  difference can be chased to the bucket that causes it.

Suite state, all green individually: `00`–`15`, 16 files
(`14_cumulative_tables` 20 tests, `15_cumulative_totals` 20 tests). The whole
suite has not been re-run end to end since the `03_certificates` allowlist fix
in `e5766ca`; re-running it is the first verification step of Task 8.

## Exact resume point (Task 4)

Written but **not yet verified**, committed as WIP in this checkpoint commit:

- `app/test/features/cumulative/data/cumulative_money_parsing_test.dart` and
  `app/test/features/cumulative/data/cumulative_repository_impl_test.dart`
  — 15 tests. These two files **are** the implementation contract: they pin every
  service method name, every entity field and the UTC dates. RED confirmed:
  `00:00 +0 -2: Some tests failed`, both failing at load.
- the five freezed entities under `domain/entities/` (`site_cumulative_total.dart`
  with `const SiteCumulativeTotal._();` and `bool get isOverpaid`,
  `quality_grand_total.dart`, `collection_bucket.dart` holding both
  `CollectionBucket` and `CollectionBucketTotal`, `site_collection.dart`,
  `site_opening_balance.dart`). **`.freezed.dart` parts are not generated yet.**
- `domain/repositories/cumulative_repository.dart` — the interface Tasks 5-7 consume.
- `data/services/cumulative_service.dart` — `CumulativeService` +
  `SupabaseCumulativeService`, the three RPCs plus the table reads and writes.
  Money columns are selected as `amount:amount::text` (the certificates-service
  cast), soft-deleted receipts filtered with `.isFilter('deleted_at', null)`.

**Not yet written — the one remaining file:**

`app/lib/features/cumulative/data/repositories/cumulative_repository_impl.dart`.
It must carry:

1. the top-level `String cumulativeMoneyFromJson(Object? value)` switch
   (`String` → as it arrived, `num` → `toStringAsFixed(2)`, anything else →
   `FormatException`). It lives in this file, not in a `data/models/` file,
   because the plan's Task 4 Files list names no models file and
   `cumulative_money_parsing_test.dart` imports it from here. **Ledger this as a
   `Ruling:` line when resuming.**
2. a UTC date helper — parse a PostgREST `date` as `'<yyyy-mm-dd>T00:00:00Z'`,
   because Dart's `DateTime ==` compares `isUtc` as well as the instant, and the
   tests expect `DateTime.utc(...)`.
3. the `_guard` + `mapExceptionToFailure` pattern copied from
   `app/lib/features/certificates/data/repositories/certificates_repository_impl.dart`
   (`PostgrestException(code: '42501')` already maps to `ForbiddenFailure`).
4. `grandTotal()` on an empty row list → `QualityGrandTotal(siteCount: 0, …'0')`.
5. `deleteCollection` returns `Result<void>` — a shape with no precedent in the
   certificates repository, so `_guard<void>` is new here.

Then, in order:

```bash
cd app && dart run build_runner build --delete-conflicting-outputs
cd app && dart format . && flutter analyze && flutter test test/features/cumulative/
git add app/lib/features/cumulative app/test/features/cumulative
git commit -m "feat(app): cumulative totals data layer"
```

Expected: 0 analyzer issues, all tests pass. Then Tasks 5-8, then the single
whole-branch review (`review-package PLAN_FILE 72f1713 HEAD`) with the plan's
five Review Focus lines verbatim.

## Still owed to the owner

- **Q28** (is المتبقي the signed difference `CF−CG`, or clamped at zero?),
  **Q29** (do certificates under review count, or only approved ones?) and
  **Q30** (how the 40 sites' `C`/`D`/`E` and cutoff dates get loaded — the admin
  screen of Task 6, or a P8 import?) are **not yet written into
  `docs/OPEN_QUESTIONS.md`**. Task 8 writes them; the layer runs on ruling R2
  (signed remainder) until the owner decides.
- The workbook's own `CE` column disagrees with `CF−CG` on six rows by
  **33,539.37** in total. The database reports the computed figure.
- P6 Tasks 2-7 (dashboards and reports) are paused behind this layer. P6 Task 1's
  committed period aggregates are compatible and stay.
- The git-ignored P5 SDD workspace directory is still on disk; its `rm -rf` was
  refused by the project's own deny rule. Harmless, delete by hand if it bothers.
- `source/` holds the owner-supplied workbook. `source/.gitignore` (committed
  here) keeps everything in it out of Git, as AGENTS.md requires.
