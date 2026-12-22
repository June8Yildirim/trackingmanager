# Habitizer

A calm habit tracker for iPhone and iPad: daily check-ins, a Pomodoro focus
timer, mood tracking and reports. Everything stays on the device and in the
user's own private iCloud: no accounts, no servers, no ads, no tracking.

| | |
| --- | --- |
| App name | Habitizer (Xcode project: `HabitTracking`) |
| Version | 4.3.2 (app and widget extension must match) |
| Platform | iOS / iPadOS 18.6+ |
| Stack | SwiftUI, SwiftData + CloudKit, WidgetKit, ActivityKit, App Intents |
| Toolchain | Xcode 27.2, Swift 5 (`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` in the app target) |
| Bundle ID | `ca.yildirim.HabitTracking` (widget: `ca.yildirim.HabitTracking.HabitWidgets`) |

## Features

- **Home (today):** check off today's habits, past days, This week / To do /
  Completed sections, streaks with a weekly streak freeze, confetti and
  fireworks when everything is done.
- **Habits tab:** today in Morning / Afternoon / Evening / Anytime bands; logging
  that fits the habit (circles, glasses or icons, segmented bar, +1/+5/+10);
  tag filters; **All habits** for managing, sorting, grouping and reordering;
  a detail page per habit.
- **Check-in notes and mood:** a note and how it felt (1–5) on any day's
  check-in.
- **Skip days / vacation mode:** skip one day or a date range without breaking
  streaks; skipped days aren't due in reports and get no reminders.
- **Tags:** label habits (Work, Health…), then filter and group by tag.
- **Schedules:** daily, chosen weekdays, or a day of the month.
- **Focus timer:** dial, presets, Pomodoro cycles, break screen with a
  breathing guide, imported background music, reminder chimes, Live Activity
  with Pause/End on the Lock Screen and Dynamic Island.
- **Moods:** daily mood with tags and notes, custom moods, mood calendar.
- **Reports:** Habits and Mood for week, month and year, plus an on-device
  Apple Intelligence mood summary.
- **Widgets:** Today's Habits, Mood Weather, Habit Streak, This Week, Focus.
- **Siri, Shortcuts, Control Center** and a Focus-mode filter.
- **Settings:** corner theme switch, reminders, focus settings, CSV/JSON export.

The user-facing guide is in [`docs/wiki/`](docs/wiki/Home.md) and as a web page
in [`help.html`](help.html).

## Getting started

```sh
git clone <repo>
open HabitTracking.xcodeproj
```

1. In **Signing & Capabilities**, choose your team for both targets
   (`HabitTracking` and `HabitWidgetsExtension`).
2. The app needs the **App Group** `group.ca.yildirim.HabitTracking` and the
   **iCloud container** `iCloud.ca.yildirim.HabitTracking`. If you use a
   different team, change both identifiers in the entitlements and in
   `Shared/SharedStore.swift`.
3. Run the **HabitTracking** scheme. It builds the widget extension too.

Command-line build:

```sh
xcodebuild -project HabitTracking.xcodeproj -scheme HabitTracking \
  -destination 'generic/platform=iOS Simulator' build
```

## Project layout

```
HabitTracking/                 the app
  HabitTrackingApp.swift       entry point, onboarding, launch-time setup
  Models/                      Habit, Mood, enums, schedules, extensions
  Entities/                    HabitCompletion, HabitActivation, …
  Observables/                 FocusSession, NotificationManager, router, settings
  Screens/                     Home, Habits (day bands, All habits, details),
                               Focus, Mood, Reports, Settings, Onboarding,
                               LiquidTabBar (custom tab bar), Celebration
  Shared/                      cross-cutting code
    HabitActions.swift         the single write path for check-ins (also in the widget)
    SharedStore.swift          SwiftData store in the App Group, CloudKit (also in the widget)
    DataExporter.swift         CSV / JSON export
    AdDemo.swift, CheckInSelfTest.swift   debug-only tools
  Intents/                     App Intents, Siri phrases, Focus filter
HabitWidgets/                  five widgets, Focus Live Activity,
                               Control Center control
docs/                          roadmap, privacy, audit, wiki, marketing
index.html, privacy-policy.html, help.html   public web pages
```

## How it works

- **Storage:** one SwiftData store in the App Group container, shared with the
  widget, synced through the user's **private** CloudKit database. All model
  properties are optional or have defaults, so the CloudKit schema stays
  compatible.
- **Check-ins go through one place:** `HabitActions` (`setValue`,
  `toggleDone`, `increment`, `setSkipped`, `skipRange`, `setContext`,
  `addFocusMinutes`). It keeps one record per habit per day, merges old
  duplicates, and recomputes the counters and streak from the records after
  every write. Don't edit `habit.completions` directly.
- **Schedules:** `Habit.isScheduledForDate` is the one rule used by the app,
  reminders and the widget. Weekly habits without days show every day;
  monthly habits fall on the month's last day when it's shorter.
- **Timed habits** store minutes per day in that day's check-in.
- **Focus history** is a local JSON file (`FocusHistory.json`), not SwiftData,
  so it doesn't sync.
- **Notifications** stay under iOS's 64-pending limit: the Focus timer
  reserves its slots (`FocusSession.reservedNotificationSlots`) and habit
  reminders use the rest.
- **Launch never crashes on a store error:** CloudKit store → local store →
  temporary store with a notice (`StoreHealth`).
- **Network:** only Apple's App Store lookup for updates, at most once a day.

## Debug launch arguments

Debug builds only (Edit Scheme → Arguments):

| Argument | Does |
| --- | --- |
| `-startTab N` | Opens a tab (0 Home, 1 Habits, 2 Mood, 3 Reports, 4 Focus) |
| `-showOnboarding YES` | Shows the welcome tour even when habits exist |
| `-openLink habittracking://reports` | Opens a widget link at launch |
| `-openSettings YES` | Opens Settings at launch |
| `-reportSection Mood -reportPeriod Month` | Opens a report |
| `-debugSeedMoods 60` | Fills the last 60 days with sample moods |
| `-debugCheckInSelfTest YES` | Runs the check-in rules on a throwaway store; results in the console and `Documents/selftest.txt` |
| `-adDemo celebrate` / `focus` / `bands` / `weather` / `forgive` / `autolog` | Plays an ad scene on clean sample data (see `docs/marketing/`) |
| `-demoThemeSwitch YES`, `-demoCelebration one` / `all` | Animation demos |
| `-app.appearance light` / `dark` | Forces the theme |

Sample habits are only seeded in debug builds.

## Documentation

| File | What's in it |
| --- | --- |
| [`docs/FEATURE_NOTES.md`](docs/FEATURE_NOTES.md) | Roadmap by priority, decisions, what's built, build health |
| [`docs/APP_AUDIT_REPORT.md`](docs/APP_AUDIT_REPORT.md) | Code audit and remaining findings |
| [`docs/POSSIBLE_NEW_FEATURES.md`](docs/POSSIBLE_NEW_FEATURES.md) | Feature catalog (F-01 to F-57) |
| [`docs/PRIVACY_IOS.md`](docs/PRIVACY_IOS.md) | App Store privacy answers, manifests, permissions, App Review notes |
| [`docs/wiki/`](docs/wiki/Home.md) | User guide |
| [`docs/marketing/AD_SCRIPTS.md`](docs/marketing/AD_SCRIPTS.md) | Social video ad scripts; finished videos in `docs/marketing/videos/` |
| [`APP_REFERENCE.md`](APP_REFERENCE.md) | Detailed app reference |

## Releasing

- Bump `MARKETING_VERSION` on **both** targets together; App Store Connect
  rejects a widget whose version differs from the app's.
- Host the privacy policy and set its URL in App Store Connect and in
  `AppLinks.privacyPolicy` (`Screens/Settings/SettingsScreen.swift`) so it
  appears in Settings.
- App Store privacy answer: **Data Not Collected** (see `docs/PRIVACY_IOS.md`).
- Be ready to explain the `audio` background mode to App Review: it keeps
  imported focus music playing with the screen locked.

## Privacy

No accounts, analytics, ads or third-party SDKs. Data lives on the device and
in the user's private iCloud. See [`privacy-policy.html`](privacy-policy.html).

© 2026 Cuneyt Yildirim
