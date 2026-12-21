# Habitizer (HabitTracking) App Audit Report

**Audit date:** 2026-12-20
**App version:** 4.3.2 (build 1)
**Bundle IDs:** `ca.yildirim.HabitTracking` (app), `ca.yildirim.HabitTracking.HabitWidgets` (widget)
**Minimum iOS:** 18.6 (app and widgets); project-level default is 26.2
**Toolchain:** Xcode 27.2 (27B52), Swift 5 mode
**Scope:** Current working tree of the repository, including uncommitted and untracked Swift files
**Type of audit:** Static code, architecture, reliability, privacy, performance, accessibility, and App Store readiness review. No app code was modified.

---

## 1. Executive Summary

The app is a well-intentioned, feature-rich SwiftUI + SwiftData habit tracker with a widget extension, Live Activities, Siri/Shortcuts, Focus timer, mood tracking, reports, on-device Apple Intelligence summaries, CloudKit private sync, and data export. The privacy posture is genuinely strong: no tracking, no third-party SDKs, no analytics, a privacy manifest, and an outbound-only App Store lookup.

However, the current tree is **not ready to ship as-is**. One user-facing placeholder string is visible in the Home screen, one shipped feature (update checking) is permanently disabled by a leftover guard, and the habit statistics/accounting model has several correctness bugs that will produce inflated totals, lost completions, or false completions. There is also a large amount of dead code (about 3,010 lines, or roughly 13.6% of the Swift codebase), including unused prototype screens and old model entities.

### Release verdict

| Gate                                      | Status                                                                |
| ----------------------------------------- | --------------------------------------------------------------------- |
| Compiles cleanly                          | Pass (Debug simulator build succeeded, no compiler warnings observed) |
| No visible placeholder/debug UI           | **Fail** (`fsadfasdfs` on Home weekly habits)                         |
| Core logging/statistics correct           | **Fail** (counter drift, cumulative duration bug)                     |
| Widget interactive logging updates widget | **Fail** (intent saves data but does not reload timeline)             |
| Update check works                        | **Fail** (guard disables it permanently)                              |
| Crash recovery for store failures         | **Fail** (`fatalError` on launch)                                     |
| Privacy manifest / no tracking            | Pass                                                                  |
| Automated tests                           | None found                                                            |
| Repository hygiene                        | Needs work (no `.gitignore`, tracked user state and `.mov`)           |

**Recommendation:** Fix all Critical and High findings before submission. The Medium findings around dead code, data seeding, notification budget, and performance should be addressed in the same release or immediately after.

### Findings at a glance

| Severity | Count |
| -------- | ----- |
| Critical | 1     |
| High     | 5     |
| Medium   | 8     |
| Low      | 7     |

---

## 2. Method and Verification

What was inspected:

- All Swift sources in `HabitTracking/` and `HabitWidgets/` (111 tracked Swift files; 22,105 lines tracked at audit time, plus untracked files).
- Xcode project settings, entitlements, `Info.plist` files, privacy manifests, asset catalog.
- SwiftData models, background tasks, notification scheduling, CloudKit/App Group store setup, widget data access, focus/Live Activity logic, and export code.
- Existing docs and support files in `docs/`, `index.html`, and `help.html` where relevant to App Store readiness.

What was executed:

```bash
xcodebuild -project HabitTracking.xcodeproj -scheme HabitTracking \
  -sdk iphonesimulator -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

Result: **BUILD SUCCEEDED** (Xcode 27.2, simulator SDK 27.2, deployment target 18.6). No compiler warnings were captured by a warning-filtered rebuild.

No dynamic run, UI automation, device test, App Store Connect validation, or privacy nutrition label validation was possible in this audit.

---

## 3. Findings

### Critical

#### C-01 — Placeholder text is rendered in the Home screen

**Location:** `HabitTracking/Screens/HabitScreenViews/WeeklyHabitRowView.swift:61`

```swift
VStack(alignment: .leading, spacing: 4) {
    Text("fsadfasdfs")
    Text(habit.name)
        .font(.headline)
```

`WeeklyHabitRowView` is used directly by `DailyHabitsScreen`, once for iPhone
(`DailyHabitsScreen.swift:181`) and once for iPad (`DailyHabitsScreen.swift:405`). Every weekly habit row therefore displays the literal string `fsadfasdfs` above the habit name. This is a release-blocking user-visible defect.

**Recommendation:** Remove the placeholder line immediately. Add a UI test or snapshot check that asserts no debug or placeholder strings appear in the Home weekly section.

---

### High

#### H-01 — Update check is permanently disabled by a placeholder guard

**Locations:** `HabitTracking/Models/Extensions/AppVersionChecker.swift:28,35`

```swift
private let appStoreID = "6757522855"
...
guard !isChecking, appStoreID != "6757522855" else { return }
```

The guard compares `appStoreID` against the same literal that is already configured, so `checkForUpdates()` always returns before making a request. `isUpdateAvailable` can never become true, and `ForceUpdateBanner` in `MainTabView.swift:105` is unreachable. The hardcoded ID is also duplicated in `SettingsScreen.swift:38`.

**Recommendation:** Either remove the placeholder guard or replace it with a real configuration check (for example, requiring a non-empty ID loaded from one shared constant or `Info.plist`). If update checking is intentional, add request throttling and verify the App Store lookup response. Use one shared `AppStore.id` constant instead of two copies.

#### H-02 — Completion counters drift and can double-count

**Locations:** `HabitTracking/Models/Habit/Habit.swift:458-495`, `HabitTracking/Shared/HabitActions.swift:36-77`, and the direct mutation sites in `HabitRowView.swift`, `WeeklyHabitRowView.swift`, and `DayBandsScreen.swift`

`completeToday(...)` removes any existing completion for the target day and then always increments `totalAttempts`, and increments `totalCompletions` when the new status is completed:

```swift
completions?.removeAll { calendar.isDate($0.date, inSameDayAs: targetDayStart) }
...
if status == .completed {
    totalCompletions += 1
    lastCompletedDate = targetDate
}
totalAttempts += 1
```

Consequences:

- Re-completing or back-filling the same day inflates `totalCompletions` and `totalAttempts`.
- Counted habits increment `totalAttempts` in `quickLog` only when creating the first completion, while `HabitRowView`/`DayBandsScreen` adjust counters manually with different rules. The paths have already diverged.
- `completionRate` is derived from these counters, so reported rates can exceed 100% or be meaningless.
- `completions` is optional (`[HabitCompletion]?`). `completeToday` removes and appends through optional chaining without first creating the array, so if the relationship is ever `nil`, the completion is silently discarded. `skipToday` explicitly repairs `nil`, but `completeToday` does not.

**Recommendation:** Centralize all check-in mutations in one domain service (or in `Habit`), make the mutation idempotent per day, and derive counters from actual completion records rather than persisting event counters. At minimum, compute `totalCompletions`/`totalAttempts` as computed properties or reconcile them after every write. Initialize `completions` before appending. Add unit tests for create, update, complete, undo, backfill, and duplicate-day operations.

#### H-03 — Focus minutes accumulate across all days and cause false duration completions

**Location:** `HabitTracking/Shared/HabitActions.swift:80-87`

```swift
static func addFocusMinutes(_ minutes: Int, to habit: Habit, on date: Date = Date()) {
    guard minutes > 0 else { return }
    habit.completedTime = (habit.completedTime ?? 0) + minutes
    if habit.type == .duration, (habit.completedTime ?? 0) >= habit.targetValue, !isDone(habit, on: date) {
        habit.completeToday(date: date)
    }
    habit.updatedAt = Date()
}
```

`completedTime` is never reset per day or per completion. Once a user has accumulated the target over any number of days, a single later focus session (for example, one minute) satisfies `completedTime >= targetValue` and immediately completes the duration habit for the new day at the full target. `HabitRowView`'s duration timer follows the same cumulative model (`HabitRowView.swift:287`), and only manual reset sets it to zero.

**Recommendation:** Treat focus progress as per-day data. Track today's logged minutes separately from lifetime totals, or compute today's progress from today's completion/focus records. Add tests for a timed habit completed on day 1 and partially logged on day 2.

#### H-04 — Widget interactive logging does not refresh the widget

**Location:** `HabitWidgets/ToggleHabitIntent.swift:27-35`

```swift
@MainActor
func perform() async throws -> some IntentResult {
    guard let container = WidgetDataStore.container else { return .result() }
    let context = ModelContext(container)
    if let habit = HabitActions.habit(withID: habitID, in: context) {
        HabitActions.quickLog(habit)
        try context.save()
    }
    return .result()
}
```

The intent imports `WidgetKit` but never calls `WidgetCenter.shared.reloadAllTimelines()` (or a kind-specific reload). After tapping the check button in the widget, the shared store changes, but the widget's visible state normally remains stale until the next timeline refresh (the provider only asks for a refresh after midnight, or until the main app triggers a reload). Users will see the checkmark or count fail to update after an interactive tap.

**Recommendation:** Reload the widget timeline after saving, ideally with `WidgetCenter.shared.reloadTimelines(ofKind: "TodayHabitsWidget")`. Keep the intent's work small and handle save errors rather than silently ignoring them.

#### H-05 — Launch crash loop on any store/CloudKit failure

**Location:** `HabitTracking/Models/Extensions/ModelContainer+Ext.swift:25-42`

```swift
do {
    return try SharedStore.makeContainer(cloudKit: true)
} catch {
    ...
    fatalError(errorMessage)
}
```

Any schema mismatch, corrupted SQLite file, CloudKit/account error, or App Group entitlement problem causes an unconditional crash at launch. The error message itself instructs users to delete and reinstall the app, which is devastating for a local-data and CloudKit-synced product and can create a crash loop that blocks access permanently.

**Recommendation:** Replace `fatalError` with a recoverable fallback path: try a local-only container, offer a repair/recovery screen, preserve a copy of the failed store for diagnostics, and avoid destroying user data. At minimum, attempt an in-memory or local non-CloudKit container before presenting an actionable error state.

---

### Medium

#### M-01 — Production builds can seed random sample data

**Location:** `HabitTracking/Observables/DataSeeder.swift:22-49, 91-147`; called from `HabitTrackingApp.swift:65`

`loadSampleDataIfNeeded` is active in release builds (the former debug guards are commented out). It creates sample habits and random completions/moods when the `hasLoadedSampleData_v4` flag is missing and the store has zero habits. The onboarding path normally calls `skipSampleData()`, but edge cases exist: an existing user who deletes all habits and has the flag missing after an update, or a restored device where `hasCompletedOnboarding` is already true and the database is empty. Those users can receive fabricated history.

**Recommendation:** Wrap sample seeding in `#if DEBUG` or gate it behind an explicit opt-in preview/demo mode. Never seed random records into a production user store. If the app intentionally offers demo data, make it a clearly labeled feature with a reset path.

#### M-02 — Notification budget can exceed the 64-pending limit

**Locations:** `HabitTracking/Observables/NotificationManager.swift:32-34, 127-153`; `HabitTracking/Observables/FocusSession.swift:74-76, 388-436`

`NotificationManager` budgets up to 60 pending notifications and states that this leaves room for the Pomodoro timer. `FocusSession` separately schedules up to 10 phase notifications plus 24 interval reminders (34 total). Both sets are pending at the same time while a focus session runs alongside habit reminders, so the combined total can reach 94, above iOS's per-app pending notification limit. Late reminders or focus notifications can be dropped without an obvious error.

**Recommendation:** Define one shared notification budget allocator. Reserve explicit slots for focus phase/interval notifications and keep the total strictly below 64. Reload/reschedule after focus starts or ends and after habit changes.

#### M-03 — Dead code, unused prototypes, and unused entities

Approximately **3,010 lines** are dead or unused at audit time. Details are in Section 4. This is more than a cosmetic issue:

- It hides the live implementation, making code review and bug fixing slower.
- It bloats the binary and compile times.
- It includes misleading old logic that has already diverged from the new logic (notably completion toggling and report generation).
- It contains `fatalError` preview code and the `fsadfasdfs` placeholder path if old views are ever re-enabled.

**Recommendation:** Delete dead files and entities rather than leaving them commented. If a prototype must be retained, move it out of the app target. Remove obsolete commented-out blocks and old schema comments.

#### M-04 — Report rendering recomputes expensive models repeatedly

**Location:** `HabitTracking/Screens/ReportScreen.swift:22-62, 140-192, 213-296`

`ReportScreen` constructs `WeekReport`, `MonthReport`, `MoodDaysReport`, `YearReport`, and `MoodYearReport` once in `headerStory` and again in `content`. `cachedCompletionStats` is updated only on period/habit-count changes, and the old `habitsReport` view plus `updateCachedStats` are unused dead paths. Report models iterate all habits and completions, so this can become visibly expensive with years of data.

Also:

- `WeeklyHabitRowView` creates new `DateFormatter` objects per row render (`WeeklyHabitRowView.swift:125-134`).
- Calendar report views create `DateFormatter` instances in computed properties or per body evaluation (`WeekCalendarView.swift:29,33,184`, `MonthCalendarView.swift:29`, `YearCalendarView` alternatives).
- Focus/duration rows create one-second timers per row (`HabitRowView.swift:391`), which multiplies work on long lists.

**Recommendation:** Compute each period report once and pass it to both header and content, or cache by data/range key. Use shared static `DateFormatter`/`Date.FormatStyle` values. Prefer a single timeline clock or `TimelineView` over one `Timer` per row.

#### M-05 — Main-actor database work in background/notification paths

**Locations:** `HabitTracking/Observables/BackgroundService.swift:27-70`; `HabitTracking/Observables/NotificationManager.swift:83-154`

`BackgroundFetchService` and `NotificationManager` are `@MainActor` and fetch/update SwiftData directly on the main actor. The datasets are small today, but streak recomputation walks up to 3,650 days per habit and notification refresh scans all habits and moods. Running this on the main thread risks launch/foreground hitches on large user histories.

**Recommendation:** Perform fetch/scan work in a background `ModelContext` (or detached task with a dedicated context), then apply only needed changes on the main actor. Keep the UI-facing state updates small.

#### M-06 — No in-app "delete all data" path and privacy policy link is hidden

**Locations:** `HabitTracking/Screens/Settings/SettingsScreen.swift:41-42, 114-152`; `HabitTracking/Observables/DataSeeder.swift:159-192`

`DataSeeder.clearAllData(context:)` exists but is not exposed in Settings. Users can only remove data habit by habit (or delete the app), which is poor privacy UX for an app that stores mood notes and iCloud-synced history. Separately, `AppLinks.privacyPolicy` is `nil`, so the "Privacy policy" row is hidden even though privacy docs exist in `docs/`.

**Recommendation:** Add a clearly confirmed "Delete all data" action (with CloudKit deletion expectations explained), and publish/link the privacy policy URL before submission. Verify the privacy policy and App Store privacy answers match the actual on-device/CloudKit behavior.

#### M-07 — The "Full backup (JSON)" export is not a restorable backup

**Locations:** `HabitTracking/Shared/DataExporter.swift:15-19, 73-80`; `HabitTracking/Screens/Settings/SettingsScreen.swift:114-126`

The JSON export is labeled "Full backup (JSON)", but there is no import/restore path. It also omits some persisted fields (for example, `totalAttempts`, `createdAt`/`updatedAt` variations, and some schema data). Users may rely on it as a backup and later discover they cannot restore it.

**Recommendation:** Rename it to "Full data export (JSON)" unless a restore feature is implemented. If it is meant as a backup, add versioned import/restore and round-trip tests. Also delete temporary export files after sharing or document their short-lived location.

#### M-08 — No automated tests or CI

No unit, UI, snapshot, or integration test target was found. Core logic with known failure modes (completion toggling, streak freezes, report date ranges, JSON/CSV export, notification budget, widget intents) is untested.

**Recommendation:** Add a test target and CI job that runs `xcodebuild test` on a simulator. Prioritize unit tests for:

- `Habit.calculateStreak` including rest days, streak freezes, and backfilled completions.
- `Habit.completeToday`/`HabitActions.quickLog`/`markDone` idempotency and counters.
- `HabitActions.addFocusMinutes` per-day behavior.
- `ReportRange`, `MonthReport`, `YearReport`, and mood insights boundaries.
- CSV escaping and JSON export shape.
- Notification scheduling budget and idempotency.
- Widget intent save + reload behavior.

---

### Low

#### L-01 — No `.gitignore`; user state and a 2.3 MB screen recording are tracked

The repository tracks `.DS_Store`, `.xcuserstate`, `.xcexplist`, `.xcbkptlist`, and `docs/Screen Recording 2026-12-17 at 11.06.54 PM.mov` (about 2.3 MB). This leaks local machine paths/preferences and bloats clones.

**Recommendation:** Add a standard Swift/Xcode `.gitignore` (`DerivedData/`, `xcuserdata/`, `*.xcuserstate`, `.DS_Store`, `*.mov` if not intended) and remove already tracked files from the index.

#### L-02 — 42 `print` statements remain in release code

Examples: `BackgroundService.swift`, `NotificationManager`-adjacent code, `DataSeeder.swift`, `FocusSoundPlayer.swift`, `HabitTrackingApp.swift`, `SharedStore.swift`, `TokenSynth`-related code, and UI save handlers. These are not secrets, but they are noisy and can expose user habit names in console logs on debug builds. The 40 emoji-prefixed logs are inconsistent with production logging.

**Recommendation:** Replace with `os.Logger` gated by subsystem/category, or wrap debug-only logs in `#if DEBUG`. Never log user note text or habit names at default log levels in release.

#### L-03 — Force unwraps for date arithmetic and edge-case APIs

There are about 43 force-unwrap/`try!` occurrences. Most are date arithmetic that is very unlikely to fail, but the app also overrides `Calendar.startOfDay(for:)` in `HabitTracking/Models/Habit/Habit.swift:974-978` using `date(bySettingHour:...)` and force-unwrapping the result. That can return `nil` in time zones where midnight is skipped by a DST transition, and the extension shadows Foundation's built-in `startOfDay(for:)`. Other force unwraps include calendar interval construction in `ReportStats.swift` and `ReportScreenView` files.

**Recommendation:** Remove the custom `Calendar.startOfDay` extension and use Foundation's implementation. Replace force unwraps with safe fallbacks or preconditioned domain helpers, especially around date/calendar math, and add DST-boundary tests in at least one midnight-transition time zone.

#### L-04 — Duplicate configuration and inconsistent naming

- App Store ID is duplicated in `AppVersionChecker.swift:28` and `SettingsScreen.swift:38`.
- Project-level deployment target is 26.2 while both targets are 18.6 (`project.pbxproj`). New targets/aggregates may inherit an unexpectedly high minimum; keep project and target settings aligned.
- File names `temp.swift`, `test.swift`, and `button.swift` (lowercase) do not describe their contents. `ReportScreen.swift` has a header comment naming `ReportView.swift`.
- Old APIs such as `Habit.isDueToday(weekday:dayOfMonth:)` ignore their arguments and delegate to today's date, which is misleading.
- `Habit.entries` and sharing fields (`isShared`, `sharedHabitId`, `teamId`, `isQuantifiable`) are legacy/unused.

**Recommendation:** Consolidate configuration, delete legacy fields/APIs, rename files to match types, and align deployment targets.

#### L-05 — Sample data contains duplicates

`Habit.sampleHabits` contains two `"Drink Water"` entries (`Habit.swift:708` and `Habit.swift:800`) and several overlapping fitness/meditation examples. If sample data is ever enabled, users get duplicate-looking habits.

**Recommendation:** Remove duplicates and keep sample data in a debug/demo-only fixture.

#### L-06 — Background modes and push entitlement appear broader than used

**Locations:** `HabitTracking/Info.plist:24-29`, `HabitTracking/HabitTracking.entitlements`

The app declares `UIBackgroundModes` with `audio`, `remote-notification`, and `fetch`, and includes an `aps-environment` entitlement. Audio is used for focus ambient sound, and `fetch` is used for background refresh, but no remote push registration/usage was found for `remote-notification`. Unused background capabilities and push entitlements can trigger App Review questions and unnecessary capability configuration.

**Recommendation:** Remove `remote-notification` and the push entitlement unless a real push feature exists. Keep `audio` only if background playback of user-imported focus music is an intentional product feature, and document it in App Review notes.

#### L-07 — English-only UI and fixed-size typography

No `.strings`/`.xcstrings` localization resources were found. There are about 99 fixed `.font(.system(size: ...))` uses, and several hardcoded English strings in views, widgets, and App Intents. Accessibility work is otherwise a strength (about 85 explicit accessibility labels/values and reduce-motion handling in the custom tabs/celebration and progress controls), but Dynamic Type coverage is uneven.

**Recommendation:** If international markets are planned, move user-facing strings to string catalogs and add localization. Audit fixed font sizes against Dynamic Type categories and test with large accessibility text sizes; keep the existing reduce-motion and VoiceOver behavior.

---

## 4. Dead Code Inventory

### Files confirmed unused or entirely commented out

| File                                                                | Lines     | Status                                                                                                                                                 |
| ------------------------------------------------------------------- | --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `HabitTracking/Screens/ReportScreenView/temp.swift`                 | 955       | Entirely commented-out old `ReportView`; still compiled                                                                                                |
| `HabitTracking/Screens/HabitScreenViews/test.swift`                 | 674       | Prototype timer designs (`AuroraRingTimer`, `FocusDialTimer`, `RetroMechanicalTimer`, `MinimalArcTimer`, `PomodoroEngine`); no references outside file |
| `HabitTracking/Screens/HabitScreenViews/PomodoroScreen.swift`       | 770       | Old Pomodoro screen; no references outside its preview                                                                                                 |
| `HabitTracking/Observables/MoodTracker.swift`                       | 213       | No references outside file                                                                                                                             |
| `HabitTracking/Screens/ReportScreenView/MonthDayColumn.swift`       | 40        | No references outside file                                                                                                                             |
| `HabitTracking/Screens/ReportScreenView/MonthHabitColumn.swift`     | 48        | No references outside file                                                                                                                             |
| `HabitTracking/Screens/ReportScreenView/YearCalendarGridView.swift` | 100       | No references outside file                                                                                                                             |
| `HabitTracking/Entities/HabitReminder.swift`                        | 35        | Not in schema, no usage                                                                                                                                |
| `HabitTracking/Entities/HabitMilestone.swift`                       | 41        | Not in schema, no usage                                                                                                                                |
| `HabitTracking/Entities/HabitSkipping.swift`                        | 32        | Not in schema, no usage                                                                                                                                |
| `HabitTracking/Entities/UserProfile.swift`                          | 30        | Not in schema, no usage                                                                                                                                |
| `HabitTracking/Entities/HabitTemplate.swift`                        | 47        | In schema, no functional usage found                                                                                                                   |
| `HabitTracking/Entities/HabitTag.swift`                             | 25        | In schema, no functional usage found                                                                                                                   |
| **Total**                                                           | **3,010** |                                                                                                                                                        |

### Additional dead code inside live files

- `HabitTracking/Screens/ReportScreen.swift:22-62, 213-296`: `cachedCompletionStats`, `updateCachedStats()`, and the entire `habitsReport` view are not referenced by `body`.
- Commented-out schema entries and old model blocks in `DataSeeder.swift`, `Mood.swift`, and `Habit.swift`.
- Unused legacy fields: `Habit.entries`, `Habit.isShared`, `Habit.sharedHabitId`, `Habit.teamId`, `Habit.isQuantifiable`, `Habit.isDueToday(weekday:dayOfMonth:)`.
- `DataSeeder.clearAllData(context:)` is unused by UI, and `DataSeeder.resetSampleDataFlag()` is debug-only. If "delete all data" is added, wire this up; otherwise remove it.
- `Habit.sampleHabits` is large production-only sample content despite onboarding aiming to skip it.

**Impact estimate:** Removing the 3,010 dead file lines alone reduces the Swift source by about 13.6% and eliminates several duplicate/obsolete implementations that could confuse future fixes.

---

## 5. Architecture and Correctness Observations

### Strengths

- Clear separation of the shared SwiftData store into `SharedStore`, with a single app container and a widget-only container.
- Centralized `HabitActions` exists and is used by widgets, notification actions, and Siri intents.
- Privacy-by-design: no tracking SDKs, no network calls except the App Store version lookup, private CloudKit database, on-device Apple Intelligence summary with a local prompt.
- Privacy manifests exist for both app and widget with explicit UserDefaults reasons (`CA92.1`, `1C8F.1`), and the app declares no tracking or tracking domains.
- CSV export mitigates spreadsheet formula injection (`DataExporter.swift:62-69`).
- Thoughtful accessibility: custom progress button exposes adjustable actions, reduced-motion paths, VoiceOver labels on widgets and controls.
- Strong feature integration: widgets, Live Activities, Siri/Shortcuts, Control Center focus controls, background refresh, notifications, and export are all represented in the codebase.
- Store migration copies the legacy SQLite store (+ `-shm`/`-wal`) into the App Group and cleans partial copies on failure.

### Risks

1. **Single source of truth is missing for check-in mutations.** Completion toggling is implemented independently in `Habit.completeToday`, `HabitActions.quickLog`, `HabitRowView`, `WeeklyHabitRowView`, and `DayBandsScreen`. The implementations already disagree about counters, `lastCompletedDate`, and undo behavior. This is the root cause of H-02/H-03 and will continue producing bugs.
2. **Denormalized statistics.** `currentStreak`, `longestStreak`, `totalCompletions`, `totalAttempts`, and `completedTime` are stored alongside `completions`. Every write path must maintain them by hand. Prefer deriving from completion records where practical and keeping only cached values that are recomputed consistently.
3. **Widget/app dual writers to one SQLite store.** The app opens the shared store with CloudKit and the widget writes to the same file with `cloudKitDatabase: .none`. This works only as long as SQLite locking and SwiftData change detection behave as expected; CloudKit sync may not observe widget-originated changes consistently. Consider having the widget write through a dedicated App Group-backed mechanism or test this path carefully on device/CloudKit.
4. **Concurrency is mostly main-actor.** Services and background tasks are `@MainActor`; this is simple and safe but not scalable for large histories. Moving heavy fetches to background contexts is a worthwhile refactor.
5. **Error handling is often silent.** `try?` around saves/fetches in export, seeding, widget intents, and UI mutation paths can hide corruption or validation failures. Use logged errors and user-visible recovery for critical writes.
6. **App Intents and notification actions bypass UI validation.** That is expected, but they need the same domain-level invariants and tests as UI actions.

---

## 6. Privacy and Security Assessment

### Positive findings

- **No tracking:** `NSPrivacyTracking` is false, no tracking domains, no analytics/third-party SDKs.
- **No advertising or payment SDKs** were found.
- **CloudKit is private:** `ModelConfiguration.CloudKitDatabase.automatic` with the user's private iCloud database; the developer does not operate a backend.
- **On-device AI:** `MoodAISummaryCard` uses Apple's on-device `FoundationModels` session and is gated on iOS 26 availability; mood entries and notes are not sent to a developer server.
- **Invoice-safe export:** CSV formula injection is mitigated. JSON export is user-initiated via the system share sheet.
- **No hardcoded secrets:** No API keys, tokens, passwords, or bearer credentials were found.
- **Privacy manifests present** for both the app and widget targets.
- **No arbitrary URL loading:** Outbound network usage is limited to the App Store lookup URL constructed from the configured App Store ID, and review/share deep links.

### Gaps and recommendations

- Privacy policy URL is not configured in-app (`SettingsScreen.swift:42`), so the link is hidden. Publish and link it before submission.
- No "delete all data" affordance, despite storing sensitive mood notes. Add one and document CloudKit behavior.
- Export temp files remain in the temporary directory after sharing; clean them up when the share sheet closes.
- Imported focus music is copied to `Application Support/FocusMusic` without validating file type or enforcing size limits. Validate audio files and consider whether these files should be excluded from iCloud/iTunes backup depending on product intent.
- Background modes include unused `remote-notification` and push entitlement; trim capabilities to reduce review friction and attack surface.
- Console logging includes some user-facing identifiers (habit names in a few messages, error descriptions). Move to `os.Logger` with privacy annotations and suppress debug logging in release.
- Verify the App Store privacy nutrition labels and `docs/` privacy documents match the shipped app (on-device storage, private CloudKit sync, user-initiated export, no developer collection).

---

## 7. Accessibility and Localization

**Strengths**

- Custom `HabitProgressButton` supplies label, value, and adjustable action semantics (`HabitScreenViews/button.swift:163-165`), plus reduced-motion handling.
- Celebration overlay, Focus controls, tab bar, widget controls, and reminder steps include explicit accessibility labels/hints in many places.
- Widgets use system containers and dynamic type-friendly fonts.

**Risks**

- About 99 `.font(.system(size: ...))` calls can defeat Dynamic Type. Audit all custom-size text, especially daily/band rows, report headers, and dials, and use relative styles or `@ScaledMetric`.
- No localization resources; all UI, widget, notification, and App Intent strings are English literals. This is a reach issue rather than a bug, but plan for string catalogs if localization is on the roadmap.
- Dense custom layouts (report tab rail, heatmaps, weekly rows) should be tested with VoiceOver and large accessibility sizes. Some chart/heatmap content may rely on color alone; keep labels/values exposed.
- The `ReportTabRail` rotates labels and computes height from `title.count * 7 + 22`, which is fragile across localization and Dynamic Type (`ReportScreen.swift:347-350`). Prefer layout-driven sizing.

---

## 8. App Store Submission Readiness Checklist

| Item                                | Status            | Notes                                                                                        |
| ----------------------------------- | ----------------- | -------------------------------------------------------------------------------------------- |
| App icon (including 1024 marketing) | Present           | App icon set has all sizes including `ios-marketing` 1024.                                   |
| Launch screen                       | Present           | `INFOPLIST_KEY_UILaunchScreen_Generation = YES`.                                             |
| Privacy manifest                    | Present           | App + widget; UserDefaults reasons listed.                                                   |
| No tracking declaration             | Present           | `NSPrivacyTracking=false`, no tracking domains.                                              |
| Version/build configured            | Present           | 4.3.2 (1).                                                                                   |
| CloudKit/App Group entitlements     | Present           | Container and group IDs match across targets.                                                |
| Live Activities                     | Enabled           | `NSSupportsLiveActivities=true`, activity attributes/Live Activity widget present.           |
| Export compliance                   | Declared          | `ITSAppUsesNonExemptEncryption=false`.                                                       |
| Privacy policy URL                  | **Action needed** | `AppLinks.privacyPolicy` is nil.                                                             |
| Unused background/push capabilities | **Action needed** | Review `remote-notification` and `aps-environment`.                                          |
| Placeholder/debug UI                | **Blocker**       | `fsadfasdfs` visible in Home.                                                                |
| Tests / CI                          | **Missing**       | Add before relying on regression safety.                                                     |
| Data deletion                       | **Action needed** | No in-app delete-all.                                                                        |
| Localization                        | Optional          | English-only currently; plan string catalog if needed.                                       |
| App Review notes                    | Should explain    | Focus background audio, Apple Intelligence on-device summary, widget/Live Activity behavior. |

---

## 9. Prioritized Remediation Plan

### Before submission (blocking)

1. Remove `Text("fsadfasdfs")` from `WeeklyHabitRowView.swift:61` (C-01).
2. Fix `AppVersionChecker` guard so update checks can run, and centralize the App Store ID (H-01).
3. Centralize check-in mutations and fix counters plus `nil completions` handling (H-02).
4. Make focus/duration progress per day and add tests (H-03).
5. Reload the widget timeline in `ToggleHabitIntent` (H-04).
6. Replace the `fatalError` container path with recovery/fallback behavior (H-05).

### Same release / immediate follow-up

1. Remove dead files and unused legacy fields; delete commented-out blocks (M-03).
2. Remove/DEBUG-gate production sample-data seeding (M-01).
3. Implement a shared notification budget below 64 (M-02).
4. Cache report computations and shared formatters; avoid per-row timers where possible (M-04).
5. Add "Delete all data" and a real privacy policy URL (M-06).
6. Rename the JSON export or add restore support (M-07).
7. Add unit tests + CI for core logic (M-08).
8. Add `.gitignore`, untrack user state and the `.mov` file (L-01).

### Backlog / polish

1. Move heavy background/notification work off the main actor (M-05).
2. Replace `print` with `os.Logger` and reduce release logging (L-02).
3. Remove custom `Calendar.startOfDay` extension and reduce force unwraps (L-03).
4. Clean duplicate IDs, deployment target mismatch, naming, and legacy APIs (L-04/L-05).
5. Trim unused background modes/push entitlement (L-06).
6. Add Dynamic Type audit and localization plan (L-07).

---

## 10. Summary of Evidence Locations

| Topic                       | Key files                                                                                                                                                                                                                                                                                                      |
| --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| User-visible placeholder    | `HabitTracking/Screens/HabitScreenViews/WeeklyHabitRowView.swift:61`                                                                                                                                                                                                                                           |
| Home screen usage           | `HabitTracking/Screens/DailyHabitsScreen.swift:181,405`                                                                                                                                                                                                                                                        |
| Update checker              | `HabitTracking/Models/Extensions/AppVersionChecker.swift:28-59`                                                                                                                                                                                                                                                |
| Settings app/store links    | `HabitTracking/Screens/Settings/SettingsScreen.swift:37-43,128-152`                                                                                                                                                                                                                                            |
| Completion accounting       | `HabitTracking/Models/Habit/Habit.swift:458-495`; `HabitTracking/Shared/HabitActions.swift:36-87`; `HabitTracking/Screens/HabitScreenViews/HabitRowView.swift:230-380`; `HabitTracking/Screens/HabitScreenViews/WeeklyHabitRowView.swift:137-176`; `HabitTracking/Screens/Habits/DayBandsScreen.swift:128-148` |
| Widget refresh              | `HabitWidgets/ToggleHabitIntent.swift:12-36`; `HabitWidgets/TodayHabitsWidget.swift:19-37`                                                                                                                                                                                                                     |
| Store creation / crash path | `HabitTracking/Models/Extensions/ModelContainer+Ext.swift:10-43`; `HabitTracking/Shared/SharedStore.swift:55-98`                                                                                                                                                                                               |
| Sample seeding              | `HabitTracking/Observables/DataSeeder.swift:22-49,91-147`; `HabitTracking/HabitTrackingApp.swift:44-100`                                                                                                                                                                                                       |
| Notifications               | `HabitTracking/Observables/NotificationManager.swift:18-154,233-277`; `HabitTracking/Observables/FocusSession.swift:73-76,388-436`                                                                                                                                                                             |
| Reports/performance         | `HabitTracking/Screens/ReportScreen.swift:22-62,140-296`; `HabitTracking/Screens/ReportScreenView/ReportStats.swift`                                                                                                                                                                                           |
| Dead code                   | `temp.swift`, `test.swift`, `PomodoroScreen.swift`, `MoodTracker.swift`, `MonthDayColumn.swift`, `MonthHabitColumn.swift`, `YearCalendarGridView.swift`, unused entity files                                                                                                                                   |
| Privacy configuration       | `HabitTracking/PrivacyInfo.xcprivacy`, `HabitWidgets/PrivacyInfo.xcprivacy`, `HabitTracking/Info.plist`, `HabitTracking/HabitTracking.entitlements`, `HabitWidgets/HabitWidgets.entitlements`                                                                                                                  |
| Export                      | `HabitTracking/Shared/DataExporter.swift`                                                                                                                                                                                                                                                                      |
| Accessibility examples      | `HabitTracking/Screens/HabitScreenViews/button.swift:163-165`; widget accessibility labels in `HabitWidgets/TodayHabitsWidget.swift`                                                                                                                                                                           |

---

## 11. Re-audit addendum (2026-12-20)

### 11.1 Scope and method

A second static pass was made over the current working tree after the original audit, to (a) re-verify every finding in §3 and (b) inspect the code added since the audit baseline. No app code was modified and no build was run in this pass; the §2 build result predates the current uncommitted edits.

The working tree has drifted since the baseline: 10 modified and 6 untracked Swift files (plus documentation/web changes), including the new day-bands Habits tab and the new report views (`DayBandsScreen.swift`, `WeekReportView.swift`, `MonthReportView.swift`, `MoodDaysReportView.swift`, `ReportStats.swift`, `YearReportView.swift`), which are covered by this pass.

### 11.2 Verification of the original findings

All 21 original findings are **still open**. "Re-verified" means confirmed in code this pass; "carried" means the file is unchanged (per git) or shows no evidence of change, and was not re-verified line by line.

| ID   | Finding                                       | Status             | Re-verified location                                                                                         |
| ---- | --------------------------------------------- | ------------------ | ------------------------------------------------------------------------------------------------------------ |
| C-01 | Placeholder text on Home weekly rows          | Open — re-verified | `WeeklyHabitRowView.swift:61`                                                                                |
| H-01 | Update check permanently disabled             | Open — re-verified | `AppVersionChecker.swift:28,35` (guard compares the ID against itself)                                        |
| H-02 | Completion counters drift / double-count      | Open — re-verified | `Habit.swift:458-495` (append at 484 without nil-init; counters 486-491), `HabitActions.swift:36-71`          |
| H-03 | Cumulative focus minutes                      | Open — re-verified | `HabitActions.swift:80-87` (`completedTime` never reset per day)                                              |
| H-04 | Widget not reloaded after intent logging      | Open — re-verified | `ToggleHabitIntent.swift:27-35` (no `WidgetCenter` reload call)                                               |
| H-05 | `fatalError` on store failure at launch       | Open — re-verified | `ModelContainer+Ext.swift:25-42` (`fatalError` at 41)                                                         |
| M-01 | Sample data seeding active in release         | Open — re-verified | `DataSeeder.swift:22-49` (debug guard commented out at line 23)                                               |
| M-02 | Notification budget can exceed 64             | Open — re-verified | `NotificationManager.swift:32-33` (budget 60); `FocusSession.swift` unchanged per git                         |
| M-03 | Dead code (~3,010 lines)                      | Open — re-verified | `temp.swift`, `test.swift`, `PomodoroScreen.swift`, `MoodTracker.swift`, `HabitReminder.swift` still present; remainder per §4 |
| M-04 | Report recomputation / per-render cost        | Open — carried     | `ReportScreen.swift` modified since audit; structure per §3, line numbers may have shifted                    |
| M-05 | Main-actor database work                      | Open — carried     | `BackgroundService.swift`, `NotificationManager.swift` (unchanged per git)                                    |
| M-06 | No delete-all; privacy link hidden            | Open — re-verified | `SettingsScreen.swift:42` (`privacyPolicy = nil`); `DataSeeder.clearAllData` still unwired                    |
| M-07 | JSON export not restorable                    | Open — carried     | `DataExporter.swift` (unchanged per git)                                                                      |
| M-08 | No tests or CI                                | Open — re-verified | No test target in `HabitTracking.xcodeproj`; no shared schemes                                                |
| L-01 | No `.gitignore`; tracked user state           | Open — re-verified | No `.gitignore`; `.DS_Store`, `xcuserstate`, and the `.mov` still tracked                                     |
| L-02 | `print` statements in release code            | Open — carried     | e.g. `AppVersionChecker.swift:54`                                                                             |
| L-03 | Force unwraps; custom `Calendar.startOfDay`   | Open — re-verified | `Habit.swift:974-978` (force-unwrapped `date(bySettingHour:)`)                                                |
| L-04 | Duplicate config / naming / legacy APIs       | Open — carried     | App Store ID duplicated (`AppVersionChecker.swift:28`, `SettingsScreen.swift:38`)                             |
| L-05 | Duplicate sample habits                       | Open — re-verified | `Habit.swift:708,800` (two "Drink Water")                                                                     |
| L-06 | Unused background mode / push entitlement     | Open — re-verified | `Info.plist:27` (`remote-notification` still declared)                                                        |
| L-07 | English-only UI; fixed font sizes             | Open — carried     | No localization resources found                                                                               |

### 11.3 New findings

#### H-NEW-1 — Weekly/Monthly/Custom habits can never appear in the app, yet reminders and the widget treat them as due daily

**Locations:** `HabitTracking/Screens/HabitScreenViews/AddHabitView.swift:110-116` (frequency picker), `HabitTracking/Models/Habit/Habit.swift:96-97,148-167`, `HabitTracking/Observables/NotificationManager.swift:161-172`, `HabitWidgets/WidgetDataStore.swift:87-98`

The frequency picker offers Weekly, Monthly, and Custom, but no UI anywhere in the app writes `customFrequencyDays` or `monthlyDay` (repo-wide search: only `Habit.init` nils them and the duplicate path in `HabitStats.swift:183-184` copies them). Consequently `isScheduledForDate` (`Habit.swift:148-167`) returns `false` for every day, so these habits are silently absent from the day-bands Habits tab (`DayBandsScreen.swift:30-33`) and from Home (`DailyHabitsScreen.swift:44-53`). Meanwhile `NotificationManager.isDue` and `WidgetDataStore.isDueToday` deliberately fall back to "due every day" for exactly these habits. Net effect: a user who picks "Weekly" gets a habit that fires a daily reminder and shows in the widget every day, but never appears in the app's day lists; logging "Done" from the notification writes completions for a habit with no visible schedule. 16 of the seeded `sampleHabits` are `.weekly` with no days picked, so sample-data users hit this at scale.

**Recommendation:** Add weekday/day-of-month pickers to `AddHabitView` (and the habit detail screen) that write `customFrequencyDays`/`monthlyDay`, or reject non-daily frequencies without a schedule at save time. Make the notification/widget fallback consistent with `isScheduledForDate` so a schedule-less habit is never silently treated as daily.

#### M-NEW-1 — Month report week titles are wrong when viewing a past month

**Location:** `HabitTracking/Screens/ReportScreenView/MonthReportView.swift:145-150`

`weekTitle` returns "This week" for index 0 and "Last week" for index 1 unconditionally (line 147 fires even when the line-146 today-check fails). Weeks are newest-first, so when the user pages back to a previous month, the newest week of that past month is still labeled "This week" and the next "Last week".

**Recommendation:** Use "This/Last week" only when the week actually contains today (or the prior calendar week); otherwise fall through to "Week of …".

#### M-NEW-2 — Expensive per-render recomputation in the new screens

**Locations:** `HabitTracking/Screens/AllHabitScreen.swift:40`, `HabitTracking/Screens/Habits/HabitStats.swift:59-83,125-134`, `HabitTracking/Screens/ReportScreenView/MonthReportView.swift:153-156`

`AllHabitScreen.body` rebuilds a `Dictionary(uniqueKeysWithValues:)` of `HabitSnapshot`s on every body evaluation; each snapshot walks the habit's full completion history plus a 30-day completion-rate loop. `searchText`/`filter` are `@State` in the same view, so every keystroke or filter tap re-runs all of it. `MonthReportView.weekSection` recomputes `ReportStats.stats` for every habit × every week on each render.

**Recommendation:** Memoize snapshots keyed by data version (or compute lazily per visible row) and compute week stats once per report instead of per render.

#### M-NEW-3 — Day bands and Home diverge on scheduling and status rules

**Locations:** `DailyHabitsScreen.swift:41,44-53`, `DayBandsScreen.swift:30-33`, `WidgetDataStore.swift:50-54`, `HabitStats.swift:85`, `Habit.swift:89,131`

Home shows a weekly habit if it is scheduled on any day of the selected week, while the day-bands screen shows it only on its exact scheduled day — the same habit can appear on Home on days it is absent from the Habits tab. Status filtering also diverges: Home and the widget fetch only `.active`, while DayBandsScreen/AllHabitScreen/reports use `isActiveStatus` (active and disactive); `Habit.init` even defaults new objects to `.disactive`. Production creation paths currently force `.active`, so the status gap is latent, but the scheduling divergence is visible today.

**Recommendation:** Introduce one shared due-today query helper and one status predicate used by Home, day bands, widget, and notifications.

#### L-NEW-1 — Week report hero badge is mislabeled

**Location:** `HabitTracking/Screens/ReportScreenView/WeekReportView.swift:191-195,198-202,228`

The hero card's big number is the week's done-count ("N of M days"), but the badge reads "Longest streak" whenever `currentStreak > 0`; the actual streak only appears in the small note, and `longestStreak` is never used.

**Recommendation:** Relabel the badge (e.g. "Current streak") or surface the real streak value next to it.

#### L-NEW-2 — Week report uses inconsistent due denominators

**Locations:** `HabitTracking/Screens/ReportScreenView/ReportStats.swift:93-94,99-109,139`, `WeekReportView.swift:45-48`

`dueAllRange` counts scheduled days across the whole range including future days, and the title appends "so far" to it, so mid-week a fully compliant user sees "3 of 7 done so far". Meanwhile `dayTotals` counts today as due (`ReportStats.swift:139`) while per-habit `due` excludes today until done (`ReportStats.swift:99-109`), so bars and cards on the same screen disagree.

**Recommendation:** Use an elapsed-days denominator for the "so far" headline and make `dayTotals` agree with per-habit `due` semantics.

#### L-NEW-3 — Day bands screen recomputes everything every minute

**Location:** `HabitTracking/Screens/Habits/DayBandsScreen.swift:30-46,58-79`

`TimelineView(.everyMinute)` re-renders the whole ScrollView each minute; each tick re-runs the `todaysHabits` filter+sort per band (invoked 4× via `bandsToShow`/`habits(in:)`) and re-executes `BandRow.isDrink`'s lowercased/split string parsing per numeric row.

**Recommendation:** Hoist `todaysHabits` above the `TimelineView` (it changes only on data change) and precompute drink detection once per habit.

### 11.4 Updated findings at a glance

| Severity | Original (§3) | New (§11.3) | Total |
| -------- | ------------- | ----------- | ----- |
| Critical | 1             | 0           | 1     |
| High     | 5             | 1           | 6     |
| Medium   | 8             | 3           | 11    |
| Low      | 7             | 3           | 10    |
| **Total** | **21**       | **7**       | **28** |

### 11.5 Updated remediation priorities

**Before submission (blocking):**

1. C-01 placeholder removal.
2. H-01 update-check guard fix + centralized App Store ID.
3. H-02 centralized, idempotent check-in mutations + counter reconciliation.
4. H-03 per-day focus/duration progress.
5. H-04 widget timeline reload after intent logging.
6. H-05 recoverable store-creation fallback.
7. **H-NEW-1** weekly/monthly/custom scheduling: add day pickers (or reject schedule-less habits) and unify due rules across app, reminders, and widget.

**Same release / immediate follow-up:** M-03, M-01, M-02, M-04, M-06, M-07, M-08, L-01 (per §9) plus **M-NEW-1, M-NEW-2, M-NEW-3**. M-05 (main-actor work) moves from the §9 backlog to this tier: §1 classifies Medium performance findings as same-release, and M-05 interacts directly with the M-02 notification-budget fix.

**Backlog / polish:** L-02, L-03, L-04, L-05, L-06, L-07 (per §9) plus **L-NEW-1, L-NEW-2, L-NEW-3**.

### 11.6 Areas checked with no new findings

- **Crash risks in new/modified files:** no `try!`, `fatalError`, or unguarded indexing found; force unwraps in the new report files are calendar operations on valid dates and are covered by L-03. `.max { ... }!` uses are guarded by preceding `isEmpty` checks.
- **SwiftData write paths:** the `try? save()` convention follows §5 risk 5; day-bands counter arithmetic falls under H-02, which names `DayBandsScreen.swift` explicitly.
- **Accessibility:** the new files are generally strong (combined VoiceOver elements, labeled step buttons, custom "Type an amount" action, chart accessibility labels); no regressions beyond L-07.
- **App Store review:** FoundationModels usage is properly availability-gated and on-device; privacy manifests present for both targets; widget deep links are handled by `AppRouter`.

---

_This report is generated from static inspection and a simulator build. Dynamic device/CloudKit testing and App Store Connect validation should be completed before release._
