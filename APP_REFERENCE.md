# HabitTracking — App Reference

> Single source of truth for the HabitTracking iOS app. Keep this updated when features change, bugs are fixed, or the roadmap moves.

---

## 1. App Identity

| Field            | Value                                                   |
| ---------------- | ------------------------------------------------------- |
| Name             | HabitTracking                                           |
| Developer        | Cuneyt Yildirim                                         |
| Platform         | iOS (SwiftUI + SwiftData)                               |
| Min deployment   | iOS 18.5+ (project default 26.2; targets 18.6)          |
| Toolchain        | Xcode 27.2, Swift 5                                     |
| Bundle ID        | `ca.yildirim.HabitTracking`                             |
| Widget bundle ID | `ca.yildirim.HabitTracking.HabitWidgets`                |
| Current version  | 4.3.2 (build 1)                                         |
| Repo             | `/Users/cuneytyildirim/Devs/Applications/HabitTracking` |

**Tagline:** Comprehensive habit tracking platform with mood integration, intelligent scheduling, visual analytics, and seamless CloudKit synchronization.

---

## 2. Tabs & Navigation

| Tab     | Screen              | Purpose                                                                              |
| ------- | ------------------- | ------------------------------------------------------------------------------------ |
| Home    | `DailyHabitsScreen` | Today's check-offs, organized by This Week / To do / Completed / Not scheduled today |
| Habits  | `AllHabitScreen`    | Manage all habits (add/edit/delete/archive/pause/reorder/search/group/sort)          |
| Focus   | `FocusScreen`       | Pomodoro timer, cycles, breaks, Live Activity, stats                                 |
| Mood    | `MoodScreen`        | Daily mood entry, monthly calendar, trends                                           |
| Reports | `ReportScreen`      | Week/Month/Year analytics, heatmaps, charts, stat cards                              |

**Shell:** `MainTabView` with custom Liquid Notch glass tab bar + mini Focus timer dock.

---

## 3. Data Model (SwiftData + CloudKit)

Entities in `HabitTracking/Entities/` and `Models/`:

| Entity            | File                             | Notes                                                                                     |
| ----------------- | -------------------------------- | ----------------------------------------------------------------------------------------- |
| `Habit`           | `Models/Habit/Habit.swift`       | Core habit; six types, four frequencies, five statuses, streaks, completions, activations |
| `HabitCompletion` | `Entities/HabitCompletion.swift` | Check-in record; status completed/partial/skipped/missed; value, notes, mood              |
| `HabitActivation` | `Entities/HabitActivation.swift` | When a habit is started/activated on a date                                               |
| `Mood`            | `Models/Mood.swift`              | Daily mood; built-in + custom (EmojiItem); tags                                           |
| `EmojiItem`       | `Models/Mood.swift`              | Custom user-created moods (emoji, name, color, feeling)                                   |
| `HabitTag`        | `Entities/HabitTag.swift`        | Tag model (no UI yet)                                                                     |
| `HabitTemplate`   | `Entities/HabitTemplate.swift`   | Template model (no functional usage yet)                                                  |
| `UserProfile`     | `Entities/UserProfile.swift`     | Profile model (no functional usage yet)                                                   |
| `HabitReminder`   | `Entities/HabitReminder.swift`   | Commented out entirely                                                                    |
| `HabitMilestone`  | `Entities/HabitMilestone.swift`  | Commented out entirely                                                                    |
| `HabitSkipping`   | `Entities/HabitSkipping.swift`   | Commented out entirely                                                                    |

**Key enums:** `HabitCategory` (9), `HabitFrequency` (4), `HabitType` (6), `HabitStatus` (5), `CompletionStatus` (4), `MoodType` (20), `MoodCategory` (3), `WeekDay` (7), `TimePeriod` (3), `ActivationStatus` (2).

**Sync:** SwiftData `ModelContainer` with `cloudKitDatabase: .automatic` (private iCloud). Widget uses `cloudKitDatabase: .none` on the shared App Group store.

---

## 4. Core Logic Locations

| Concern                            | File                                                                              |
| ---------------------------------- | --------------------------------------------------------------------------------- |
| Habit model + scheduling + streaks | `Models/Habit/Habit.swift`                                                        |
| Completion actions (centralized)   | `Shared/HabitActions.swift`                                                       |
| Notifications (habit/mood/recap)   | `Observables/NotificationManager.swift`                                           |
| Focus/Pomodoro engine              | `Observables/FocusSession.swift`                                                  |
| Focus settings/history/sound       | `Observables/FocusSettings.swift`, `FocusHistory.swift`, `FocusSoundPlayer.swift` |
| Background fetch / streaks         | `Observables/BackgroundService.swift`                                             |
| App-wide navigation                | `Observables/AppRouter.swift`                                                     |
| Sample data seeding                | `Observables/DataSeeder.swift`                                                    |
| Data export (CSV/JSON)             | `Shared/DataExporter.swift`                                                       |
| Model container + store migration  | `Models/Extensions/ModelContainer+Ext.swift`                                      |
| Version update checker             | `Models/Extensions/AppVersionChecker.swift`                                       |
| Theme / color extensions           | `Models/Extensions/Color+Ext.swift`, `Clr.swift`                                  |
| Widget data store                  | `HabitWidgets/WidgetDataStore.swift`                                              |
| Widget UI                          | `HabitWidgets/TodayHabitsWidget.swift`                                            |
| Widget intents                     | `HabitWidgets/ToggleHabitIntent.swift`, `FocusControlIntents.swift`               |
| App intents                        | `Intents/HabitIntents.swift`, `Intents/FocusFilter.swift`                         |
| Shared store                       | `Shared/SharedStore.swift`                                                        |

---

## 5. Critical Bugs (fix before shipping)

| ID   | Severity | Issue                                                                       | Location                                                                                                                                        |
| ---- | -------- | --------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| C-01 | Critical | Placeholder text `fsadfasdfs` rendered above every weekly habit on Home     | `Screens/HabitScreenViews/WeeklyHabitRowView.swift:61`                                                                                          |
| H-01 | High     | Update checker permanently disabled (guard compares ID to itself)           | `Models/Extensions/AppVersionChecker.swift:28,35`                                                                                               |
| H-02 | High     | Completion counters drift / double-count; `completions` optional can be nil | `Models/Habit/Habit.swift:458-495`; `Shared/HabitActions.swift:36-77`; `HabitRowView.swift`; `WeeklyHabitRowView.swift`; `DayBandsScreen.swift` |
| H-03 | High     | Focus minutes accumulate across days → false duration completions           | `Shared/HabitActions.swift:80-87`; `HabitRowView.swift:287`                                                                                     |
| H-04 | High     | Widget toggle intent saves but never reloads widget timeline                | `HabitWidgets/ToggleHabitIntent.swift:27-35`                                                                                                    |
| H-05 | High     | `fatalError` on any store/CloudKit failure → launch crash loop              | `Models/Extensions/ModelContainer+Ext.swift:25-42`                                                                                              |

---

## 6. Medium / Low Issues

- ~3,010 lines of dead code (see Section 9)
- Sample data seeding active in release builds (`DataSeeder`)
- Notification budget can exceed iOS 64-pending limit (habit + focus combined)
- No automated tests or CI
- No `.gitignore`; `.DS_Store`, user state, and a 2.3 MB `.mov` tracked
- 42 `print` statements in release code; ~43 force unwraps
- Custom `Calendar.startOfDay` extension shadows Foundation (DST risk)
- No in-app "delete all data"; privacy policy URL hidden (`AppLinks.privacyPolicy` is nil)
- JSON export labeled "backup" but no import/restore
- Unused `remote-notification` background mode + push entitlement
- English-only UI; ~99 fixed font sizes (Dynamic Type uneven)
- Widget/app dual writers to one SQLite store (CloudKit sync consistency risk)
- Heavy work on `@MainActor` (background fetch, notification refresh)

---

## 7. Roadmap — Features to Add

### From `docs/FEATURE_NOTES.md`

**Phase 1 (next update):**

- Dead-code cleanup (delete `temp.swift`, `test.swift`, `PomodoroScreen.swift`, `MoodTracker.swift`, unused entity files)
- Premium paywall (StoreKit 2: $2.99/mo, $19.99/yr, $39.99 lifetime, 7-day trial; free: 5 habits + basic timer)

**Phase 2 (retention):**

- Tags UI — filter/group habits by tag (`HabitTag` model exists, no UI)
- Skip-a-day / vacation mode — pause without breaking streak (`HabitSkipping` commented out)
- Milestones & badges at 7/30/100/365 days (`HabitMilestone` commented out; reuse `CelebrationOverlay`)
- Notes & mood per check-in (fields exist but never filled in UI)
- Checklist & streak habit types actually implemented (currently behave like others)
- More widgets: streak, heatmap, Focus, mood (only Today exists)
- Smarter reminders: multiple times/day, location-based, snooze
- Year in review (shareable December recap)

**Phase 3 (standing out):**

- Apple Health integration (steps, workouts, sleep, mindful minutes, water auto-complete)
- Apple Watch app (check off habits, run Focus on wrist)
- On-device AI coach (Foundation Models — weekly review, habit suggestions)
- Share cards (`ImageRenderer` + `ShareLink`)
- Focus together via SharePlay (synced timers, no server)
- Photo background for Focus screen
- Habit stacking ("after coffee → stretch" chains)
- Screen Time link (FamilyControls / DeviceActivity)
- Spotlight & Siri suggestions
- Accessibility & localization (Turkish, Spanish, etc.)

### Additional recommendations

- Import/restore from JSON (versioned) — export exists, no restore
- Per-day focus/duration progress instead of cumulative lifetime counter
- Centralized check-in mutation service (single source of truth for completions)
- Shared notification budget allocator (< 64 pending)
- Recoverable store fallback instead of `fatalError` (local-only container option)
- Unit tests + CI for streaks, completions, reports, export, notification budget, widget intents
- Localization via string catalogs
- Dynamic Type audit
- "Delete all data" in Settings
- Trim unused background modes / push entitlement

---

## 8. Dead Code Inventory (delete before release)

| File                                            | Lines | Status                                              |
| ----------------------------------------------- | ----- | --------------------------------------------------- |
| `Screens/ReportScreenView/temp.swift`           | 955   | Entirely commented-out old ReportView               |
| `Screens/HabitScreenViews/test.swift`           | 674   | Prototype timer designs; no external references     |
| `Screens/HabitScreenViews/PomodoroScreen.swift` | 770   | Old Pomodoro screen; only its preview references it |
| `Observables/MoodTracker.swift`                 | 213   | No references                                       |
| `ReportScreenView/MonthDayColumn.swift`         | 40    | Unused                                              |
| `ReportScreenView/MonthHabitColumn.swift`       | 48    | Unused                                              |
| `ReportScreenView/YearCalendarGridView.swift`   | 100   | Unused                                              |
| `Entities/HabitReminder.swift`                  | 35    | Commented out                                       |
| `Entities/HabitMilestone.swift`                 | 41    | Commented out                                       |
| `Entities/HabitSkipping.swift`                  | 32    | Commented out                                       |
| `Entities/UserProfile.swift`                    | 30    | In schema, no usage                                 |
| `Entities/HabitTemplate.swift`                  | 47    | In schema, no functional usage                      |
| `Entities/HabitTag.swift`                       | 25    | In schema, no functional usage                      |

**Total: ~3,010 lines (~13.6% of Swift codebase)**

Additional dead code inside live files: `cachedCompletionStats`, `updateCachedStats()`, `habitsReport` view in `ReportScreen.swift`; legacy fields `Habit.entries`, `isShared`, `sharedHabitId`, `teamId`, `isQuantifiable`, `isDueToday(weekday:dayOfMonth:)`.

---

## 9. Build & Test

### Build (simulator, no code signing)

```bash
xcodebuild -project HabitTracking.xcodeproj -scheme HabitTracking \
  -sdk iphonesimulator -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

### Known build state (per audit)

- 0 errors, 0 warnings on clean Debug simulator build
- Widget version must match app version (`MARKETING_VERSION` on both targets) or App Store Connect rejects upload

### Testing

- **No test target exists.** No unit, UI, snapshot, or integration tests.
- **No CI configured.**
- Preview-based development with SwiftData preview contexts + sample data seeding.

### Debug flags (UserDefaults)

| Key                      | Purpose                                         |
| ------------------------ | ----------------------------------------------- |
| `showOnboarding`         | Force onboarding even when habits exist (DEBUG) |
| `debugSeedMoods N`       | Fill last N days with sample moods (DEBUG)      |
| `debugLogMood`           | Log today's mood at launch (DEBUG)              |
| `openSettings`           | Open Settings at launch (DEBUG)                 |
| `startTab N`             | Launch straight into tab N (DEBUG)              |
| `hasLoadedSampleData_v4` | Sample data seeded flag                         |

---

## 10. Privacy & App Store

- No tracking SDKs, no analytics, no advertising/payment SDKs
- `NSPrivacyTracking = false`
- Privacy manifests present for app + widget (UserDefaults reasons: `CA92.1`, `1C8F.1`)
- CloudKit = private iCloud database (no developer backend)
- On-device Apple Intelligence mood summary (Foundation Models, iOS 26+)
- `ITSAppUsesNonExemptEncryption = false`
- **Missing:** privacy policy URL (`AppLinks.privacyPolicy` is nil) — publish before submission
- **Missing:** in-app "delete all data" affordance
- Unused `remote-notification` background mode + `aps-environment` entitlement — trim before review
- `audio` background mode used for imported focus music — explain in App Review notes
- App Store ID duplicated in `AppVersionChecker.swift` and `SettingsScreen.swift`

---

## 11. Accessibility

- Custom `HabitProgressButton` exposes label/value/adjustable action (~`button.swift:163-165`)
- ~85 explicit accessibility labels/values
- Reduce-motion handling in custom tabs, celebration, progress controls
- VoiceOver labels on widgets and controls
- **Risk:** ~99 fixed `.font(.system(size:))` calls can defeat Dynamic Type
- No localization resources; English-only
- Rotating report labels use fragile `title.count * 7 + 22` sizing

---

## 12. How to Use This File

- Update when a bug is fixed (move from Section 5/6 to a "Fixed" log)
- Update when a roadmap feature ships (move from Section 7 to a "Shipped" log)
- Update when dead code is removed (update Section 8)
- Keep version/build in sync with Xcode project
