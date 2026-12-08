# Bug Audit — Tracking Doc

Generated from a parallel bug-hunt (4 agents) + parallel adversarial verification (4 agents).
Each item below was **verified by re-reading the code**. Verdicts: ✅ CONFIRMED · ⚠️ PARTIAL · ❌ FALSE POSITIVE.

**Date:** 2026-06-18
**Second pass:** 2026-06-18 — independent re-hunt (4 agents) + adversarial verification (10 skeptics). Corroborated the entire first pass and added the items tagged **`(2nd pass)`** below.
**Status legend:** `[ ]` todo · `[~]` in progress · `[x]` fixed

---

## 🔴 High Severity

### [x] H1 — Drag reorders the wrong profile ✅ CONFIRMED — FIXED
- **File:** `lib/features/add/presentation/pages/add_page.dart:282`
- **Bug:** `ReorderableDragStartListener(index: 0, ...)` is hardcoded for *every* card. Dragging any card reports `oldIndex: 0`, so the wrong profile is moved and persisted via `saveTrainingProfileOrder`.
- **Fix:** Threaded the real `index` from `itemBuilder` down through `_buildTrainingCardFromProfile` (now `required int index`) → `_buildTrainingCard` (`int? dragIndex`) into `ReorderableDragStartListener(index: dragIndex!)`. Removed the misleading comment. `flutter analyze` clean.

### [x] H2 — Silent account-deletion failure ✅ CONFIRMED — FIXED
- **File:** `lib/features/profile/presentation/widgets/account_deletion_final_dialog.dart:157`
- **Bug:** Delete button checked a **stale** `deletionState` snapshot captured at build (line ~14), which is always `error == null`. On failure the dialog popped as if it succeeded; error UI (lines 106–128) never showed. Violates NO-FALLBACK / fail-fast.
- **Fix:** Read fresh state in the guard: `ref.read(accountDeletionControllerProvider).error == null`. Controller sets `error` in state on failure (never throws), so the dialog now stays open and surfaces the error.

### [x] H3 — 40 kg fallback drives live training targets ⚠️ PARTIAL (headline FALSE POSITIVE) — FIXED
- **Files:**
  - `lib/features/train/presentation/pages/structured_training_session_page.dart` ~220-224, ~400-402, ~1172-1174
  - `lib/features/train/presentation/widgets/centralized_real_time_force_chart.dart` ~370-374
  - `lib/features/train/presentation/widgets/structured_training_hand_indicators.dart` ~279-283
- **Correction (verified by tracing the entry path):** The headline claim — *"a user with no max-pull history trains against a fabricated 32 kg target"* — is a **FALSE POSITIVE**. `StructuredTrainingSessionPage` is reachable from exactly one place (`training_page.dart:309`, via `_initializeTrainingAndShowTare`), which only runs on the `ValidationSuccess` branch of `_handleStartTraining`. That handler calls `validateMaxPullDataForMode(...)` and, for the no-data case, shows the blocking **`MaxPullRequiredDialog`** ("Max Pull Required → Measure Now"). So a user with no data is gated out, not trained against 40 kg.
- **Real (narrower) bug:** The in-session `.when(loading: => 40kg, error: => 40kg)` branches still fabricated 40 kg for users who **do** have data, on (a) the first-frame load flash and (b) a *transient* fetch error mid-session. Note the inconsistency: the entry gate treats a fetch error as *block* (`failure => false`), while the session treated it as *fabricate 40 kg*. NO-FALLBACK violation, but lower severity than "High / new users."
- **Fix applied:** Changed the 5 `.when` blocks to return `null` on `loading`/`error` instead of `getDefaultStatistics()`. `calculateTargetZone`/`calculateTargetPower` already return null for null stats, and every caller already guards null (`targetZone == null` / `targetKg != null`) — so no fabricated target, no crash, and the load-flash is gone. Removed the now-dead `max_pull_data_service.dart` imports from all three files. `flutter analyze` clean. (`getDefaultStatistics()` itself left in place — still referenced by the provider's `userId == null` branch; out of scope for this bug.)

### [x] H4 — Double-tap Save writes duplicate sessions ✅ CONFIRMED — FIXED
- **Files:** `lib/features/train/presentation/pages/training_session_save_page.dart:313` and `lib/features/train/presentation/pages/max_pull_session_save_page.dart:283`
- **Bug:** Neither `_handleSave` has an in-flight guard. `UnifiedBottomBar.saveOrDiscard`'s `_SaveButton` (`unified_bottom_bar.dart:308-309`) is a bare `InkWell` with no debounce/disabled state. Each save generates a fresh `Uuid().v4()`, so a double-tap during the async insert writes two complete sessions (local + remote).
- **Root cause:** concurrent re-entry of an async submit handler with no single-flight guard. Dart is single-threaded, so a *synchronous* guard set before the first `await` is airtight — the second tap's callback runs as a later event and is rejected.
- **Fix applied:**
  - Both `_handleSave` methods now reject re-entry synchronously before the first await (`if (_isSaving) return; setState(() => _isSaving = true);`) and reset the flag in a `finally` (guarded by `mounted`, so the success path that pops/unmounts is skipped while an error keeps the page and re-enables the button).
  - `UnifiedBottomBar.saveOrDiscard` gained an `isSaving` param: `_SaveButton` disables `onTap` + shows a spinner (reusing the `CalibrationActionButton` pattern), and the discard button is disabled too so it can't race the in-flight save.
  - Defense-in-depth: `MaxPullSessionController.saveMaxPullSession` returns early `if (state.isSaving)` (reuses the existing `isSaving` field, mirroring `training_profile_controller`).
  - `flutter analyze` clean. No codegen/schema change. **H5** (missing `db.writeTransaction`) and data-layer idempotency intentionally left as separate items.

### [x] H5 — Structured save is not transactional ✅ CONFIRMED — FIXED
- **File:** `lib/features/train/data/datasources/training_session_save_local_datasource.dart:55-143` (`persistSession`). *(Logic moved here from `training_session_save_page.dart:436-504` by commit `cb4c99e`; the original audit path is stale.)*
- **Bug:** Session INSERT, N breakdown INSERTs in a loop, and the `training_breakdown_local` DELETE were separate `db.execute` calls — **no `db.writeTransaction`**. A mid-loop failure left an orphaned session row with incomplete breakdowns, and the temp-table cleanup never ran; PowerSync then synced the inconsistent state.
- **Fix applied:** Wrapped all three steps in a single `db.writeTransaction((tx) async {...})` using `tx.execute`, mirroring the existing delete path (`training_session_delete_provider.dart:17-29`). Now all-or-nothing: a failure rolls back the session, breakdowns, and the temp DELETE together. Success-confirmation `debugPrint`s moved after the transaction commits. No SQL/param/signature change; error still propagates as `Left(DatabaseFailure)`. Max-pull save (single INSERT) and `discardSession` (single DELETE) are already atomic — unchanged.

### [x] H6 — Cross-user reads not scoped to user ✅ CONFIRMED (exploitability depends on RLS) — FIXED
- **Files:**
  - `lib/features/train/data/datasources/max_pull_session_remote_datasource.dart:61-65` (`getMaxPullSession`)
  - `lib/features/training_devices/data/datasources/training_device_remote_datasource.dart:89-93` (`getTrainingDevice`)
- **Bug:** Both filter only `.eq('id', ...)` with no `.eq('user_id', ...)`, unlike all sibling queries which ARE scoped. (Note: `deleteMaxPullSession` / `updateMaxPullSession` share the same gap.) Relies entirely on Supabase RLS.
- **Fix:** Add `.eq('user_id', userId)` for defense-in-depth.
- **Fix applied:** `getMaxPullSession`, `updateMaxPullSession`, `deleteMaxPullSession`, `getTrainingDevice` and `deleteTrainingDevice` now also filter on the signed-in user's id, read from `auth.currentUser` inside each datasource (`_requireUserId()`, which throws `AuthFailure` when signed out, before the generic catch). No signature change.

### [x] H7 — BLE scan listener leaks on every restart ✅ CONFIRMED `(2nd pass)` — FIXED
- **File:** `lib/features/device/data/services/ble_scanner.dart:32`
- **Bug:** `FlutterBluePlus.onScanResults.listen(...)` is never assigned to a `StreamSubscription` (the class has no such field). `stopScan()` resets `_isScanning = false` without cancelling, so each subsequent `scanForDevices()` passes the line-18 guard and registers **another** uncancelled listener on the broadcast stream. `dispose()` cancels nothing. The `isClosed`/`_isScanning` checks only suppress emissions — they don't stop the per-result loop from running on every leaked listener for the object's lifetime.
- **Root cause (verified by history + lifetime trace):** Unstored subscription = no lifecycle ownership. `BleScanner` is created once behind a `@Riverpod(keepAlive: true)` datasource (`device_providers.dart:14`, `ble_remote_datasource.dart:29`), so the singleton — and every leaked listener — lives for the whole app session; the leak never resets until a full app relaunch. The `scanResults`→`onScanResults` switch (commit `bd0b95a`) and all prior versions used the same bare-`.listen` pattern, so this was **never** a botched fix — it's original. The presentation-layer `_scanSubscription` in `ble_device_scan_manager.dart` is a **different** stream (the scanner's output) at a different layer and was already correctly managed — easy to mistake for "handled," but it does not touch the inner leak.
- **Fix applied:** Added a `StreamSubscription<List<ScanResult>>? _scanResultsSub` field and made setup/teardown symmetric: `scanForDevices` cancels any prior sub before re-listening and stores the new one (also cancels in its `catch`); `stopScan()` cancels + nulls it in a `finally` (idempotent — this is the path the 5 s scan-timeout timer always hits, so every scan self-cleans); `dispose()` cancels it before closing the controller. Enforces the invariant "at most one active `onScanResults` listener," and incidentally fixes a latent staleness bug (each leaked listener held its own `discoveredDevices` closure map). One file, no API/signature/codegen/schema change. `flutter analyze` clean.

---

## 🟠 Medium Severity

### [x] M1 — Max-pull save discards in-memory session before error check ✅ CONFIRMED — FIXED
- **File:** `lib/features/train/presentation/pages/max_pull_session_save_page.dart` (`_handleSave`, ~361-433). *(Audit line refs 348-386 were stale — the save flow had shifted to ~401-441.)*
- **Bug:** Two coupled defects. (1) `clearUnsavedSession()` ran **before** the `sessionState.error` check, so a failed save wiped the in-memory session anyway. (2) The navigation block popped the page **unconditionally** after the `try`, so the page left even on failure — fixing only the clear order wouldn't help. The comment/warning claiming data "is still preserved in training state" was false (it was cleared two lines earlier). PowerSync covers *network* failure (the save writes to the local PowerSync DB and syncs later), so the real trigger is a **local SQLite write failure** (constraint/disk/lock) — lower-probability but still real data loss.
- **Fix applied:** Restructured `_handleSave` to mirror the sibling `training_session_save_page.dart`'s proven pattern. After `await saveMaxPullSession(...)`, read `error` from controller state: on failure → keep the unsaved session, **stay on the page**, surface the real message via `showError('Failed to save session: $saveError')`, and `return` (the `finally`'s `mounted`-guarded `setState` re-enables the Save button, so a re-tap retries; Discard still cancels). Only on success is `clearUnsavedSession()` called and navigation run. Also: a null `currentSession` now shows an error + stays instead of silently navigating; dropped the now-redundant inner `try/catch` (controller sets `error` state, never throws — matches the sibling). `flutter analyze` clean; no schema/API/codegen change.

### [x] M2 — Device snapshot columns dropped when caching remote sessions ✅ CONFIRMED — FIXED
- **File:** `lib/features/train/data/datasources/max_pull_session_local_datasource.dart:93-118`
- **Bug:** `createMaxPullSessionWithId` (used by `_upsertMaxPullSessionLocally` to cache remote rows) omits `device_name`, `device_size_mm`, `device_color_hex` — unlike `createMaxPullSession` (line ~50). Cached sessions read back NULL → home charts show "Unknown Device"/default color.
- **Root cause (verified via git history):** Both INSERT functions started identical (`f0eca18`); device-snapshot columns were retrofitted (`2296759`) onto `createMaxPullSession` only, never its twin `createMaxPullSessionWithId`. Pure feature-drift oversight — the remote row already carries the fields and `fromRow` reads them back.
- **Fix applied:** Added `device_name, device_size_mm, device_color_hex` to `createMaxPullSessionWithId`'s column list, three matching `?` placeholders, and the three params (`session.deviceName`, `deviceSizeMm` with the same 1-decimal precision as `createMaxPullSession:62`, `deviceColorHex`). The `id`/`created_at`/`updated_at` preservation (the intentional difference vs the new-session path) is unchanged. No schema/model/codegen/API change. `flutter analyze` clean.

### [x] M3 — Fabricated default body metrics ✅ CONFIRMED (NO-FALLBACK violation) — FIXED
- **File:** `lib/features/climbing_metrics/data/models/climbing_metrics_model.dart`
- **Bug:** `weight_kg ?? 70.0`, `height_cm ?? 170.0`. Null column silently substitutes placeholder body metrics that feed training calculations. This is the data-layer root of the stray-70 kg data that M13 fixed at the presentation layer.
- **Fix applied:** `fromRow` now reads `weight_kg`/`height_cm` and throws a descriptive `Exception` when either is null (matching the existing `safeGet` throw style) instead of substituting 70/170. A genuine load failure is caught upstream by the repository and surfaced via M13's retry panel — never masked. (Still open, separate: `created_at`/`updated_at ?? DateTime.now()`; `user_profile_model.dart:84-89`.)

### [x] M4 — Unguarded OTA status parse crashes on short packet ✅ CONFIRMED — FIXED
- **File:** `lib/features/device/domain/services/ota_ble_service.dart:113-120` (+ `ota_status_entity.dart:60-63`)
- **Bug:** Listener only checks `data.isNotEmpty`, then calls `OtaStatusEntity.fromBytes(data)` which throws `ArgumentError` if `length < 10`. The `.listen(...)` has no `onError` → unhandled async exception mid-OTA. (Same in `ota_ble_datasource.dart:41-48`.)
- **Fix:** Length-guard before parsing, or add `onError` and skip malformed packets.

### [x] M5 — OTA fire-and-forget swallows transfer errors ✅ CONFIRMED (impact mislabeled) — FIXED
- **File:** `lib/features/device/domain/services/ota_ble_service.dart:172-203`
- **Bug:** `_continueOtaTransferAsync(...)` called **without `await`**; its outer `catch (e) {}` is **empty**. Transfer/timeout/write failures are silently swallowed and never reach `statusStream`. (Correction: there is no `isOtaInProgress` field — the real symptom is the UI never learns the transfer failed.)
- **Fix:** Surface the error via `statusStream` / an error sink; don't swallow.

### [x] M6 — OTA pre-check error swallowed by catch ✅ CONFIRMED — FIXED
- **File:** `lib/features/device/domain/services/ota_ble_service.dart:316-330` (`_waitForStatus`)
- **Bug:** The early `getCurrentStatus()` throw on `currentStatus.isError` (323-327) is inside a `try` whose untyped `catch (e)` (328) swallows it. A pre-existing device error is ignored and the call blocks until timeout instead of failing fast.
- **Fix:** Re-throw `OtaBleException` (or check error status outside the catch).

### [x] M7 — `PostgrestException` not mapped in central error handler ✅ CONFIRMED — FIXED (removed)
- **File:** `lib/core/services/error_handler.dart:140-160`
- **Bug:** `handleAsync` catches `SocketException`/`TimeoutException`/`AuthException` + generic, but not `PostgrestException`. Any Supabase DB error routed through it collapses to "An unexpected error occurred." (Only bites paths that don't map it themselves.)
- **Fix:** Add an `on PostgrestException` clause preserving code/message.
- **Fix applied (2026-12-08):** `handleAsync` had zero callers, so it was deleted (with `_mapSupabaseAuthError` and the `dart:io`/`dart:async`/supabase imports only it used) rather than patched.

### [x] M8 — Client clobbers DB-managed timestamps ✅ CONFIRMED — FIXED
- **File:** `lib/features/profile/data/datasources/profile_remote_datasource.dart:22,67`
- **Bug:** `profile.toJson()` emits `created_at`/`updated_at` (required model fields) and sends them on both INSERT and UPDATE, overwriting DB-managed values with client-computed (possibly skewed/local) timestamps that `ORDER BY` relies on.
- **Fix:** Strip `created_at`/`updated_at` from the remote payload; let the DB own them.
- **Fix applied (2026-12-08):** Column defaults/triggers aren't in the repo, so stripping on INSERT could break onboarding. Instead the INSERT sends both as UTC instants (local `toIso8601String()` had no `Z` and was read as UTC), and the UPDATE drops `created_at` and stamps `updated_at` in UTC. Client-only; old builds unaffected.

### [x] M9 — Calibration status stream has no `onError` ✅ CONFIRMED `(2nd pass)` — FIXED
- **File:** `lib/features/device/data/services/ble_calibration_service.dart:103-109`
- **Bug:** `characteristic.lastValueStream.listen(...)` omits `onError`. The surrounding `try/catch` only guards synchronous setup (`setNotifyValue` + listener registration), not async stream errors delivered later. A BLE stream error (e.g. device disconnect mid-calibration) becomes an unhandled async exception in the zone. (Same shape as M4; sibling to the training-data stream in the Downgraded section.)
- **Fix applied:** Threaded an optional `onError` callback through the subscription chain — `subscribeToCalibrationStatus` (service + `ble_testing_datasource.dart`) now accepts `{void Function(Object error)? onError}` and passes it to `.listen(onError:)`. Both call sites in `calibration_controller.dart` (initial subscribe + retry re-subscribe) pass a new `_onStatusStreamError` handler that stops the progress timer and sets `isConnected: false` + an error message, so a mid-calibration disconnect surfaces in the UI instead of crashing the zone. Also replaced the retry path's `// Silently handle error` catch with the same handler. `flutter analyze` clean; no codegen/schema change.

### [x] M10 — `getConnectedDevices` returns `[]` on error ✅ CONFIRMED `(2nd pass)` — FIXED
- **File:** `lib/features/device/data/datasources/ble_remote_datasource.dart:122-124`
- **Bug:** `catch (e) { return []; }` swallows platform/BLE exceptions (Bluetooth off, permission revoked) and reports them as the legitimate "none connected" state. The repository (`device_repository_impl.dart:137-147`) wraps this in `Either<Failure, …>` — that error channel is bypassed, so callers can't distinguish error from empty. NO-FALLBACK violation.
- **Fix applied:** Removed the `try { … } catch (e) { return []; }` wrapper, keeping the body unchanged. BLE/platform exceptions now propagate to the repository's existing `try/catch → Left(DeviceFailure('Failed to get connected devices…', 'get_connected_error'))` (`device_repository_impl.dart:142-145`), so "lookup failed" is distinguishable from "no devices connected." No caller change. `flutter analyze` clean.

### [x] M11 — CRC32 mismatch mislabeled as format error ✅ CONFIRMED `(2nd pass)` — FIXED
- **File:** `lib/features/device/data/datasources/ota_ble_datasource.dart:181-190`
- **Bug:** The genuine `throw DeviceFailure('…checksum mismatch…', 'firmware_checksum_mismatch')` (lines 181-184) sits **inside** the `try`, and the bare `catch (e)` (line 186) re-throws everything as `DeviceFailure('Invalid CRC32 checksum format…', 'firmware_invalid_checksum')`. A real corrupted-firmware mismatch is masked as a metadata-format error; the `firmware_checksum_mismatch` code is unreachable.
- **Fix:** Move the mismatch check outside the `try`, or scope the catch to `on FormatException` (the `int.parse` only) / `rethrow` when `e is DeviceFailure`.

### [x] M12 — Climbing-grade CSV failure silently returns placeholder scales ✅ CONFIRMED `(2nd pass)` — FIXED (root-caused)
- **File:** `lib/features/profile/data/datasources/climbing_grade_datasource.dart:38-50`
- **Bug:** On any asset-load/parse failure the catch returned a hand-built map containing only `"I don't know" → ["I don't know"]`, dropping every real scale (V-Scale, Font, YDS, French, …) with no log or rethrow. The legitimate "I don't know" option is injected later by the domain service — this catch-block version was a degraded substitute. NO-FALLBACK violation; downstream finger-strength lookups treat it as the lowest grade (VB 20% / 5.6 35%), silently pinning the user's training targets to the floor.
- **Fix applied (eliminated, not patched):** The grade data is tiny, static, hand-maintained reference data (climbing-grade standards never change at runtime) — there was no reason to ship it as a CSV asset and parse it on every cold start. Baked both grade CSVs into a top-level Dart `final` map (`climbing_grade_data.dart`, `kClimbingGrades`) generated directly from the CSVs; `ClimbingGradeDataSourceImpl.loadClimbingGrades()` now returns that const. **There is no longer a load/parse step that can fail**, so the fallback `catch`, the `rootBundle`/`dart:convert` imports, the parsers, and the cache are all gone. "I don't know" is intentionally NOT in the data (it is UI-only, injected by `ClimbingGradeManagementService`), removing the prior filter/re-insert round-trip. (Top-level `final` not `const` because `ClimbingType` is a Freezed union that overrides `==`, which Dart forbids as a const map key.)
- **Same class, same fix:** the **finger-strength ratio CSVs** (`bouldering_finger_strength_ratios.csv` / `sport_climbing_finger_strength_ratios.csv`) had the identical pattern in `finger_strength_lookup_service.dart:48-51,85-88` (swallow-to-`{}` on load failure). Baked into `climbing_finger_strength_data.dart` (`const kBoulderingFingerStrength` / `kSportClimbingFingerStrength`, String keys → genuinely `const`); the loaders now return those, no `rootBundle`. Removed the dead `FingerStrengthData` class. All 4 CSVs deleted from `docs/` and `pubspec.yaml`. `flutter analyze` clean; no codegen/schema change.
- **Follow-up — `"I don't know"` aligned to the easiest grade (done):** the hardcoded `20.0` (bouldering) / `35.0` (sport) returns were stale — they were the *one-handed* column, not the `realistic_benchmark` the rest of the lookup uses, so "I don't know" yielded a *lower* target than picking the lowest selectable grade (VB = 30 / 5.6 = 33). Replaced both literals with a `_lowestBenchmark(data)` helper that derives the minimum from the baked map itself, so "I don't know" now equals the easiest real grade and can never drift from the tables again. `flutter analyze` clean.

### [x] M13 — Save pages fabricate 70 kg body weight and persist it ⚠️ CONFIRMED (cause re-characterised) — FIXED
- **Files:** `lib/features/train/presentation/pages/max_pull_session_save_page.dart`; `lib/features/train/presentation/pages/training_session_save_page.dart`; `lib/features/train/presentation/services/max_pull_metrics_adjustment_service.dart`
- **Bug:** Three sites fabricated `70.0` (literal default) for the user's bodyweight, which is then **persisted** into the climbing-metrics snapshot JSON (`training_snapshot_service.dart:50`) and synced. NO-FALLBACK violation, same class as the 40 kg default (H3).
- **Correction (verified by tracing the load path):** The original "metrics absent" framing is **misleading**. Onboarding is mandatory (`onboarding_wrapper.dart`) and always creates a `required double weightKg` row, so a genuinely-missing weight cannot occur. Also, `getClimbingMetrics` **awaits** the read and sets state before returning (`climbing_metrics_controller.dart:28-56`), so there was **no timing race** — the `Future.delayed(100 ms)` in both pages was redundant dead code. `state.metrics == null` after the await means the load **genuinely failed** (offline on an un-synced/new device, or a DB/server error) — a real error that was swallowed and masked as 70 kg.
- **Fix applied:** Removed all three `70.0` fabrications (both save pages' `_loadUserClimbingMetrics` no-metrics + catch branches, and `max_pull_metrics_adjustment_service.adjustWeight`'s `?? 70.0`). Removed the redundant 100 ms delay. On a real load failure both save screens now show a blocking **"Couldn't load your bodyweight"** + **Retry** panel instead of the form, `_handleSave` is gated by `_currentWeight == null`, and `adjustWeight` now takes a non-null `currentWeight`. Silent metrics-update catches are now surfaced (snackbar + `debugPrint`). Snapshot `weightKg` stays non-null, so the analytics `array[0] as double` cast (`training_session_analytics_entity.dart:217`) stays safe. `flutter analyze` clean; no codegen/schema change.
- **Also fixed — onboarding 70 kg seed (root of the bad data):** The real source of stray 70 kg values was the onboarding picker: `_showHeightWeightPicker` seeded `updateWeight(70.0)`/`updateHeight(170.0)` into state the moment the picker opened (`onboarding_step_one_widget.dart`), and `HeightWeightPickerModal` committed on every scroll tick — so a user who tapped the field and dismissed it shipped 70 kg as their real bodyweight. Now: opening the picker seeds nothing; the modal tracks per-wheel "touched" and **commits only when the user deliberately confirms** (the "continue" button is disabled, showing "scroll to set", until both wheels are touched). Form validation already requires height + weight (`validation_service.dart:116-119`), so an unset value keeps the onboarding Complete button blocked with "Please enter your weight". Removed the now-dead `?? AppDefaults.weightKg`/`heightCm` at `onboarding_page.dart` (replaced with `!` — validation guarantees non-null) and its unused import. *(Resolves the "Optional: delete the dead fallbacks" note in the False-Positives section.)*
- **Out of scope (follow-up):** The analytics non-null `array[0]` cast (`training_session_analytics_entity.dart:217`) is a latent edge the fabrication was masking — safe under this fix (snapshot `weightKg` never null) but worth hardening if weight ever becomes nullable.
- **Audit follow-up (post-review fixes):**
  - **Dead warning snackbar — fixed.** The "best-effort metrics update" `try/catch` added to both save pages' `_handleSave` could never fire: `updateClimbingMetrics` records failures in its `error` state via `result.fold` and never rethrows. Replaced the catch with an `error`-state check after the await (the same pattern `adjustWeight` uses), so the "Couldn't update your profile metrics" warning now actually surfaces.
  - **M3 data-layer fabrication — fixed** (see M3): `climbing_metrics_model.fromRow` now throws on null weight/height instead of `?? 70.0 / 170.0`, closing the upstream source.
  - **Dead code removed.** `physical_stats_widget.dart` (zero references) deleted; it was the sole consumer of `AppDefaults.weightKg`/`heightCm`, which are now removed from `defaults.dart` (replaced with a NO-FALLBACK note).
- **DESIGN DECISION — picker "scroll to set" friction is intentional (NOT a bug):** On a fresh open the wheels park at 170/70 only as a neutral starting scroll position; Confirm stays disabled until each wheel is moved (`_heightTouched`/`_weightTouched`), and values commit only on explicit Confirm. Requiring a scroll to enable Confirm is the NO-FALLBACK guarantee — "fixing" that friction by auto-enabling Confirm would treat the displayed 170/70 as a chosen value, reintroducing the exact fabrication this change removes. Documented at the class level in `height_weight_picker_modal.dart` so it is not re-flagged. Verified working on the Android emulator.
- **Confirmed inert (intentionally NOT changed):** `statistics_content_widget.dart:358` `heightCm ?? 170.0` fills a required field of a *temporary* snapshot entity passed to `calculateExpectedStrengthWithGrade`, which never reads height (verified — no height refs in the calculator service). Not persisted, not displayed, not calculated — no behavioral effect.

---

## 🟡 Low Severity

### [x] L1 — Imperial validation bounds reject legit max kg/cm ⚠️ CONFIRMED (cited file was dead) — FIXED
- **File:** `lib/features/profile/domain/services/validation_service.dart:104-131` (the live path). *(The audit's original cite — `lib/core/utils/unit_converter.dart:49,57` — was **dead code**: zero imports anywhere, a full duplicate of `UnitConversionService`. Its `isValidWeight`/`getMaxWeight`/etc. were never called.)*
- **Bug:** `validateHeight`/`validateWeight` (called from `onboarding_controller`) receive the value **always in canonical cm/kg** — `isMetric` only changes the displayed message. Yet the imperial branch used **tighter, unit-mismatched bounds**: height 121.92–243.84 cm vs metric 100–250 cm; weight 13.6–136.1 kg ("30–300 lbs") vs metric 30–300 kg. So a legit 250 cm / 150 kg value valid in metric was rejected after toggling to imperial.
- **Fix applied:** Since the value is always canonical, both validators now check the **same canonical bounds regardless of `isMetric`**, sourced from `AppDefaults` (single source of truth: 100–250 cm, **20–300 kg**); only the error-message string switches units (imperial messages: `3'3" - 8'2"`, `44-661 lbs`). Removes the toggle inconsistency at the root. Deleted the dead `unit_converter.dart` entirely.
- **Consolidation (cleanup pass):** The 20-vs-30 kg discrepancy was *dead-code vs live-code* — the live `ValidationService` enforced 30 kg while the unreachable `FormValidators`/`UnitConversionService` paths said 20 kg. Standardized on **20 kg** (loosening only ever accepts more, so no existing profile conflicts) and purged the duplication: deleted `FormValidators.validateWeight/validateHeight` (+ its duplicate kg/cm constants), `UnitConversionService.{isValidWeight,isValidHeight,getMin/Max Weight/Height,getWeightRange,getHeightRange,getWeightUnit,getHeightUnit,formatWeight,formatHeight}`, and the orphaned `AppDefaults` imperial-validation + display-precision constants. `ValidationService` is now the sole weight/height validator; `UnitConversionService` keeps only pure conversion primitives. `flutter analyze` clean; no codegen/schema change.

### [x] L2 — `5' 12"` imperial-height rounding ⚠️ CONFIRMED (cited locations were dead; real live bug found) — FIXED
- **Live file:** `lib/features/profile/presentation/controllers/onboarding_controller.dart:46-51` (`getHeightWeightDisplay`, rendered in onboarding via `onboarding_step_one_widget.dart:210`). *(This is the actual user-visible carry-over bug — the audit didn't list it.)* Both originally-cited locations were **dead code**: `climbing_metrics_entity.dart`'s `heightImperialDisplay`/`heightInches`/`heightFtWhole`/`heightFt`/`weightLbs` getters had **zero consumers**, and `unit_conversion_service.cmToFeetAndInches` was reachable only via `formatHeight`/`getHeightRange`, which are themselves uncalled.
- **Bug:** `floor`(feet) + `round`(inches) with no carry: `inches = ((height % 30.48) / 2.54).round()` can round to 12 (e.g. 182 cm → 11.65" → 12), displaying `5' 12"` instead of `6' 0"`.
- **Fix applied:** Round **total inches first, then split** (carry-safe): `total = (height/2.54).round(); feet = total ~/ 12; inches = total % 12;`. Applied to the live `getHeightWeightDisplay` and to the shared `unit_conversion_service.cmToFeetAndInches` (single source of truth, kept correct). Deleted the dead, bug-carrying imperial getters from `climbing_metrics_entity.dart` (`weightLbs`/`heightFt`/`heightFtWhole`/`heightInches`/`heightImperialDisplay`). `flutter analyze` clean; no codegen/schema change.

### [x] L3 — OTP backspace can delete two digits ✅ (from hunt) — OBSOLETE
- **File:** `lib/features/auth/presentation/widgets/otp_field.dart:145-162`
- **Bug:** Two uncoordinated backspace paths (key-event `onBackspace` + `onChanged` clear) both fire; one backspace on a non-first filled field wipes current + previous digit.
- **Fix:** Coordinate the two paths so a single backspace deletes one digit.
- **Status (2026-12-08):** `otp_field.dart` is gone; the code screen is now one `TextField` in `otp_input_widget.dart` (dc7f71d), so there is a single input path.

### [x] L4 — Navigation default state mismatch ⚠️ CONFIRMED but cosmetic — FIXED
- **File:** `lib/features/navigation/domain/entities/navigation_state.dart:18-21`
- **Bug:** `currentTab` defaults to `AppTab.home` (index 1) but `currentIndex` defaults to `0` (Add). No current consumer of `currentTabIndex`, so dormant — but would land an index-driven `PageView` on the wrong tab.
- **Fix:** `@Default(0)` → `AppTab.home.index`, or remove the redundant `currentIndex`.
- **Fix applied (2026-12-08):** Removed `currentIndex` and the unused `currentTabIndex` provider; `currentTab` is the single source.

### [x] L5 — Grade-picker modal crashes on empty map / empty grade list ✅ CONFIRMED `(verdict corrected 2nd pass)` — FIXED
- **File:** `lib/features/profile/presentation/widgets/modals/climbing_grade_picker_modal.dart:43,45,56`
- **Correction:** An earlier note marked this unreproducible — that review checked the **wrong file** (`climbing_grade_picker_widget.dart`, which *is* guarded). The bug lives in the **modal**:
  - `:43` `availableGrades.keys.first` → `StateError` on empty map. **Reachable:** grade-load failure leaves `climbingGrades` null → `state.climbingGrades?[type] ?? {}` yields `{}` → the modal is shown unconditionally with an empty map (`onboarding_step_one_widget.dart:487/560`).
  - `:45`/`:56` unguarded `_selectedGrade!` / `?.first` → crash on an **empty grade list** (a CSV header with no data rows produces a scale → `[]`); usually throws at `:45`.
- **Causal link with M12 (verified):** Today M12's swallow *masked* this — it guaranteed a non-empty map reached the modal, so the empty-*map* crash couldn't fire. The moment M12 fails fast, `climbingGrades` stays null → modal opens on `{}` → hard crash. So they had to be addressed together.
- **Sub-claim (c) is a FALSE POSITIVE:** both the modal (`:185`) and the widget (`:215`) embed the scale *name* in the scroll-controller key, so two equal-count scales do **not** collide. No display/save desync from that key.
- **Fix applied (three layers):**
  1. **Root:** M12's native-data fix means `loadClimbingGrades()` can no longer fail or produce an empty/malformed map, so both crash paths (empty map, empty grade list) are now **unreachable** by construction.
  2. **Stale-state bug fixed:** `_showBoulderingPicker`/`_showSportClimbingPicker` captured `state` *before* awaiting `loadClimbingGrades()`, then read the stale Freezed snapshot (`climbingGrades` still null) → `availableGrades` was always `{}` whenever the in-method load ran. Now re-reads fresh `ref.read(onboardingControllerProvider)` after the await.
  3. **Defense-in-depth:** `initState` (`:43-57`) no longer throws on empty data — `_selectedScale`/`_selectedGrade` fall back to `null` (build() already renders "Select scale first"), guarding all `.first`/`indexOf`/`!` sites.
- `flutter analyze` clean; no codegen/schema change.

### [x] L6 — `reconnectToFormaDevice` swallows error detail ⚠️ DOWNGRADED `(2nd pass)` — FIXED
- **File:** `lib/features/device/data/services/ble_connection_service.dart:138-140`
- **Bug:** `catch (e) { /* silently fail */ }` discards all reconnect/discovery errors (return type `void`, no log/propagation). **Not** a silent-success bug, though: the sole caller (`ble_training_mode_service.dart:15-23`) re-checks `isConnected` and throws an explicit "No Forma device connected" — so behavior fails fast correctly. Only the underlying cause (e.g. service-discovery failure on a connected device) is lost.
- **Fix applied:** Replaced the empty catch with `throw Exception('Failed to reconnect to Forma device: …')`. The "no Forma device found" path is unaffected (it never threw — the loop just returns, and the caller still hits its explicit "No Forma device connected" guard), while a `_discoverAllCharacteristics()` failure on a *found* device now propagates its real cause instead of leaving the device "connected" with no characteristics and surfacing later as a misleading "characteristic not found." `flutter analyze` clean.

### [x] L7 — OTA forwarding subscription leaks across re-inits ✅ CONFIRMED `(2nd pass)` — FIXED
- **File:** `lib/features/device/data/datasources/ota_ble_datasource.dart:41-48`
- **Bug:** `_otaService!.statusStream.listen(...)` is not stored to a field (the class has none for it), so `dispose()` (`:143`) cancels nothing. Each `initializeOtaService` call disposes the old service/controller but leaves the prior forwarding subscription dangling — one leak per re-init. (Goes dormant since the source is disposed, but still a resource leak.)
- **Fix:** Store the subscription and cancel it in `dispose()` / before re-listening.

### [x] L8 — Max-pull save silently drops device snapshot on lookup failure ✅ CONFIRMED `(2nd pass)` — FIXED
- **File:** `lib/features/train/presentation/controllers/max_pull_session_controller.dart:71-88`
- **Bug:** Three empty branches — `fold` left (fetch failure, `:71-74`), inner `catch` (device not found, `:81-83`), outer `catch` (`:86-88`) — all "continue without snapshot," saving the session with `deviceId` set but `deviceName`/`deviceSizeMm`/`deviceColorHex` null and no error to the user. (Verifier notes this is arguably a fail-fast/NO-FALLBACK violation, not merely Low. Pairs with M2, which loses the same fields on the cache path.)
- **Fix:** Surface the lookup failure instead of saving a session with a missing device snapshot.
- **Status (2026-12-08):** Already fixed in code: `saveMaxPullSession` sets `error` and returns without saving when the device can't be loaded or found.

### [ ] L9 — Training-profile load substitutes default profiles on error ⚠️ DOWNGRADED `(2nd pass)`
- **File:** `lib/features/add/presentation/controllers/training_profile_controller.dart:42-48`
- **Bug:** On load failure the catch sets `profiles: TrainingProfileEntity.defaultProfiles` **and** an `error` string together (a contradictory state that masks the failure). Severity is Low, not High: `defaultProfiles` are the three **static navigation tiles** (Playground / Benchmarks / Training), not user data — the user can only reorder them, and the repo already falls back to them. So no real user data is fabricated; it's a policy-consistency smell.
- **Fix:** On error, surface a clean error state rather than substituting + flagging simultaneously.

---

## 🧹 Systemic — NO-FALLBACK policy violations (cluster)
Repositories returning default/empty data on remote errors, making "network failed" indistinguishable from "no data." Fix by propagating `Left(Failure)`.

### [x] S1 — Profile repo re-routes onboarded users on transient error — FIXED
- **File:** `lib/features/profile/data/repositories/profile_repository_impl.dart:84-97, 142-152` (+ `profile_local_datasource.dart:156-158`)
- `getProfile` returns `profile_not_found` and `checkOnboardingComplete` returns `false` on swallowed errors → can push an existing user back through onboarding.
- **`(2nd pass)` same pattern:** `lib/features/climbing_metrics/data/repositories/climbing_metrics_repository_impl.dart:53-66` — any non-`climbing_metrics_not_found` remote error (incl. transient network) is swallowed and returned as `climbing_metrics_not_found`, masquerading an outage as "no data" and risking a re-run of profile setup / duplicate inserts.
- **Fix applied (2026-12-08):** Only `profile_not_found` / `climbing_metrics_not_found` (PGRST116) now mean "no data"; every other remote failure is returned as `Left`. The local onboarding check throws instead of returning `false`; `ProfileController.checkOnboardingComplete` throws the failure; `OnboardingWrapper` shows the message with a Retry button and no longer defaults to onboarding.

### [x] S2 — Session/profile/device repos return empty list on remote error — FIXED (home widget/add tile order left as is, see L9)
- **Files:** `max_pull_session_repository_impl.dart` (~95,130,165,238,280,317); `training_profile_repository_impl.dart:63-66`; `training_device_repository_impl.dart:63-66`; `home_widget_repository_impl.dart:25-28`; `add/.../training_profile_repository_impl.dart:25-28`
- Remote failure → `Right([])` / default lists, reporting errors as "no data."
- **Fix applied (2026-12-08):** Max pull queries return the failure unless the user already has sessions stored locally (then the local copy is synced and "none in this range" is true). Training profiles and devices return the failure. The device controller keeps the built-in standard device and sets `customDevicesError`, shown as a warning on the save/setup pages and a banner on the device page. Save/setup pages no longer swap a profile's missing device for the first one; the choice is left to the user. Home-widget and Add-tile order stay on defaults: they are fixed layout, not user data.

### [x] S3 — Timezone / mixed-format timestamp comparison in charts ⚠️ PARTIAL — FIXED
- **Files:** `device_usage_chart_remote_datasource.dart:23-24`, `session_rating_chart_remote_datasource.dart:25-26`
- Local `DateTime.now().toIso8601String()` (no `Z`) compared as strings against stored `created_at`. **Bonus bug found:** the two local insert paths store timestamps in different string formats (`datetime()` space-separated vs `toIso8601String()` with `T`), making string comparison unsound. (`max_pull_chart` takes dates as params, not `now()`; `session_rating` is range-only with no `DATE()` bucketing.)
- **Fix:** Normalize to UTC on write and query; unify insert timestamp format.
- **Status (2026-12-08):** Already fixed in code: both datasources filter with `StoredTime.formatUtcInstant`, and the local query compares via `datetime(created_at)` (see CLAUDE.md, Stored Times).

---

## ❌ False Positives (do not fix — recorded for completeness)

- **Onboarding crash + fabricated profile** (`onboarding_page.dart:63-66`) — REFUTED. Continue button gated by `isFormValid` requiring birthDate/gender/height/weight non-null. `birthDate!` can't crash; the `?? Gender.male()` etc. are **dead code**. *(Optional: delete the dead fallbacks for policy hygiene.)*
- **Stuck OTP resend spinner** (`otp_input_widget.dart:416-441`) — REFUTED. Widget only renders when `currentStep == otpVerification`, set only after `email` is assigned; `email` is nulled only in `signOut` which unmounts the widget. Null branch unreachable.
- **Date-picker commits default birthdate without user choice** (`date_picker_modal.dart:30-32,99-112`) — REFUTED `(2nd pass)`. The continue button only `Navigator.pop`s and never re-fires `onDateChanged`, but the caller (`onboarding_step_one_widget.dart:361-367`) *intentionally* commits the "25 years ago" default via `updateBirthDate(...)` **before** opening the modal; `onDateChanged` only overrides it on scroll. By design — no silent/incorrect commit.

---

## ⚠️ Downgraded (verify impact before investing)

- **Grace-period timer not self-cancelled** (`training_animation_service.dart:146`) — PARTIAL. Real asymmetry vs other timers, but every reset path calls `cancelAllTimers()`/`cancelGracePeriod()` and re-entry is flag-guarded, so no orphan can fire after recovery. Defensive cleanup only.
- **BLE training subscription leak** (`ble_training_mode_service.dart`) — CONFIRMED but bounded. **FIXED 2026-12-08:** `disableTrainingDataNotifications` now cancels the listener before its connection checks, which threw first after a disconnect. `dispose()` has zero callers and disconnect never cancels the subscription, but the re-enable path self-cancels one prior subscription → *one* persistent leak, not unbounded growth. Still worth wiring `dispose()`/cancel into `cleanup()`.
