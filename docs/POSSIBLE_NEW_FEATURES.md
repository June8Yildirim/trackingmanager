# Possible New Features: Update and Opportunity Map

**Created:** 2026-12-20
**App:** Habitizer (HabitTracking) 4.3.2
**Companion documents:** `docs/FEATURE_NOTES.md` (current roadmap and decisions), `docs/APP_AUDIT_REPORT.md` (audit and release blockers)

---

## 1. Purpose

This document refreshes the possible feature roadmap after the 2026-12-20 app audit. It keeps the strongest ideas from `docs/FEATURE_NOTES.md`, adds new opportunities suggested by the current codebase, and marks the features that are worth doing before or alongside them.

It is a planning document only. No app code is changed by this file.

### Guiding constraints

- **Local-first and private by default.** Habits, moods, notes, and focus history stay on device or in the user's private CloudKit database. No tracking, no ads, no developer backend unless a feature explicitly requires one.
- **No cloud AI by default.** Prefer Apple's on-device `FoundationModels` for summaries and coaching. If a server-backed AI feature is ever considered, it requires a separate privacy review, explicit consent, and updated App Store privacy disclosures.
- **Do not build on broken foundations.** Fix the Critical and High findings in `docs/APP_AUDIT_REPORT.md` first: visible placeholder text, completion/counter drift, cumulative focus minutes, widget reload, update checker, and launch crash recovery.
- **One tab bar, one Settings screen.** The custom Liquid Notch tab bar has five tabs; new primary destinations should not be added as a sixth tab. Put secondary destinations inside existing tabs or Settings.
- **Native frameworks first.** SwiftUI, SwiftData, WidgetKit, ActivityKit, App Intents, HealthKit, Foundation Models, and StoreKit 2. Avoid adding third-party SDKs that conflict with the privacy posture.
- **Every new feature needs a test plan.** Core tracking and scheduling changes must include unit tests; widgets, Live Activities, intents, and Apple ecosystem integrations need simulator/device verification steps.

---

## 2. Recommended Sequencing

| Stage                             | Focus                                            | Candidate features                                                                                                          |
| --------------------------------- | ------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------- |
| **0. Stabilize**                  | Ship the audit fixes and regression tests        | No new user-facing scope; delete dead code; fix data accounting, widget refresh, crash recovery, update check               |
| **1. High-value quality-of-life** | Low-risk improvements using existing data fields | Check-in notes and mood, skip/vacation mode, tags, multiple reminders and snooze, import/restore, delete-all data           |
| **2. Retention and insight**      | Make daily use and weekly reflection better      | Badges/milestones, checklist and streak habit types, adaptive schedules, more widgets, year in review, share cards          |
| **3. Platform depth**             | Native iOS differentiation                       | Apple Health auto-completion, Apple Watch app, on-device AI coach, Spotlight suggestions, SharePlay focus, photo background |
| **4. Networked features**         | Only after real demand and privacy groundwork    | Optional CloudKit sharing or accounts, weekly challenges, groups and leaderboards                                           |

---

## 3. Top 12 Recommended Next Features

| Rank | Feature                                                    | Why now                                                                                          | Effort       | Depends on                                  |
| ---- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------ | ------------ | ------------------------------------------- |
| 1    | Check-in notes and mood                                    | `HabitCompletion.notes` and `.mood` already exist but are unused; feeds reports and habit detail | Small        | Audit H-02                                  |
| 2    | Skip a day / vacation mode                                 | `CompletionStatus.skipped` exists; solves paused-habit streak loss                               | Small–Medium | Streak rules and tests                      |
| 3    | Multiple reminders, snooze, and better actions             | Current scheduler is one reminder per habit; users need flexibility                              | Medium       | Notification budget fix (M-02)              |
| 4    | Backup import/restore, delete-all-data, privacy link       | Completes the existing export story and privacy controls                                         | Medium       | Audit M-06/M-07                             |
| 5    | Tags and smarter filtering                                 | `HabitTag` is dead code; complements the Habits tab's existing filter/sort/group                 | Small–Medium | Audit M-03                                  |
| 6    | Adaptive schedules (every N days/weeks, last day of month) | Current model only supports daily, weekly, monthly, custom weekdays                              | Medium       | Scheduling and streak tests                 |
| 7    | More widgets (streak, mood, Focus)                         | Today widget is the only widget; WidgetKit is already wired for multiple families                | Medium       | Widget refresh fix (H-04)                   |
| 8    | Apple Health auto-completion                               | High-value automation for steps, workouts, sleep, mindful minutes, water                         | Medium       | HealthKit entitlement, privacy update       |
| 9    | On-device AI weekly coach                                  | Builds on existing `MoodAISummaryCard` and Foundation Models                                     | Medium       | iOS 26 availability handling, prompt safety |
| 10   | Share cards and year in review                             | Organic growth without a server; uses existing report data                                       | Small–Medium | Report calculation cleanup (M-04)           |
| 11   | Apple Watch app and complications                          | Natural extension for check-offs and focus timer                                                 | Large        | Widget/store sharing architecture           |
| 12   | Habit stacking and routines                                | "After coffee, stretch" chains; strong retention mechanic                                        | Medium       | Scheduling model extension                  |

---

## 4. Feature Catalog

Status values: **Idea** = not planned in detail, **Candidate** = strong next step, **Deferred** = useful but needs prerequisites, **Existing proposal** = carried forward from `docs/FEATURE_NOTES.md`.

### 4.1 Core tracking and scheduling

| ID   | Feature                                      | Status            | What it would do                                                                                        | Notes and implementation considerations                                                                                                                                                                                           |
| ---- | -------------------------------------------- | ----------------- | ------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| F-01 | Check-in notes and mood                      | Candidate         | Let the user attach a short note and/or mood to an individual check-in                                  | `HabitCompletion.notes` and `.mood` already exist. Surface in habit detail ("Recent notes"), completion editing, and habit-mood reports. Keep input optional and low-friction.                                                    |
| F-02 | Skip a day / vacation mode                   | Candidate         | Mark a range of days as intentionally skipped so streaks are not broken                                 | `CompletionStatus.skipped` exists. Define whether skipped days count toward weekly/monthly targets and how they appear in heatmaps and reports. Add tests for streak freezes interacting with skips.                              |
| F-03 | Check-in history editing                     | Candidate         | Calendar or list view for adding, editing, or removing a past day's check-in                            | Useful for travel and backfilling. Route every write through one domain service so counters and streaks stay correct (see audit H-02).                                                                                            |
| F-04 | Adaptive schedules                           | Candidate         | Every N days, every N weeks, "last day of month", weekdays/weekends only, start-date-relative schedules | Current `HabitFrequency` is daily/weekly/monthly/custom weekdays. Extend the model deliberately and migrate existing `customFrequencyDays` values. Avoid ticking unsupported frequencies silently as daily.                       |
| F-05 | Checklist habit type                         | Existing proposal | A habit made of sub-steps (e.g., "Morning routine": bed, stretch, plan, brush teeth)                    | `HabitType.checklist` exists but behaves like other types. Needs a child-step model or completion sub-values, progress display, widget summary, and report semantics. Consider SwiftData schema migration/CloudKit compatibility. |
| F-06 | Streak habit type                            | Existing proposal | A habit that explicitly tracks consecutive-day targets with milestone emphasis                          | `HabitType.streak` exists. Clarify how it differs from a boolean habit with streak tracking; avoid duplicating existing streak logic.                                                                                             |
| F-07 | Habit stacking / routines                    | Deferred          | Chain habits: "After X, do Y", or grouped morning/evening routines                                      | Strong retention feature. Could start as a simple routine grouping and ordered list before adding trigger automation. Needs clear scheduling and notification rules.                                                              |
| F-08 | Pause with preserved streak                  | Candidate         | Pause a habit for a chosen period without breaking the streak                                           | Extends F-02. Current product decision says paused days count as missed; revisit that decision only with explicit copy and report behavior.                                                                                       |
| F-09 | Bulk habit actions                           | Idea              | Select multiple habits to pause, archive, tag, or delete                                                | Useful as users accumulate habits. Reuse `HabitManagement` actions from the Habits tab.                                                                                                                                           |
| F-10 | Duplicate and template creation from a habit | Idea              | Save a user's habit as a reusable template or duplicate an existing habit                               | `HabitTemplate` exists but is unused; current starter templates are static. A local custom template store adds value without a server.                                                                                            |
| F-57 | Tags and tag filters                         | Candidate         | Label habits with tags (Morning, Work, Health) and filter or group Home, Habits, and reports by tag     | `HabitTag` exists but is unused dead code. Decide between user-created and starter tags, show tags on habit cards/details, and define whether tag analytics appear in reports.                                                    |

### 4.2 Reminders and notifications

| ID   | Feature                              | Status    | What it would do                                                                   | Notes and implementation considerations                                                                                                                                |
| ---- | ------------------------------------ | --------- | ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| F-11 | Multiple reminders per habit         | Candidate | Choose several reminder times per day (e.g., morning and evening water)            | Extend reminder storage from one `reminderTime` to a small list or separate model. Must be covered by a unified notification budget below iOS's 64-notification limit. |
| F-12 | Snooze and skip notification actions | Candidate | Notification actions: "Done", "Snooze 10 min", "Skip today", "Remind tomorrow"     | "Mark as Done" exists for quick-log habits. Add actions consistently for boolean, counted, and duration habits; route through `HabitActions`.                          |
| F-13 | Quiet hours and reminder summary     | Idea      | Suppress or batch reminders in a chosen time window                                | User-level setting in `Settings > Reminders`. Ensure mood and weekly recap reminders respect the window.                                                               |
| F-14 | Location or context reminders        | Deferred  | "Remind me at the gym / when I leave home"                                         | Requires Core Location and likely "Always"/region monitoring; higher privacy and battery cost. Consider only with strong user demand.                                  |
| F-15 | Reminder delivery diagnostics        | Idea      | Show why a reminder did not fire (permission denied, focus mode, budget exhausted) | Settings already shows a permission-denied row. A small diagnostics panel would reduce support questions without exposing sensitive data.                              |

### 4.3 Widgets, Live Activities, Siri, and Shortcuts

| ID   | Feature                                    | Status            | What it would do                                                                        | Notes and implementation considerations                                                                                                              |
| ---- | ------------------------------------------ | ----------------- | --------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| F-16 | Streak and mood widgets                    | Candidate         | Small/medium widgets showing current best streak, week completion, or today's mood      | Add separate widget kinds or families. Reuse `TodaySnapshot` data loading and reload all timelines after writes.                                     |
| F-17 | Focus timer widget / Lock Screen accessory | Candidate         | Show current focus round and quick Pause/Resume/End controls                            | Live Activity exists. Add Lock Screen accessory widgets and Control Center controls where the system allows. Avoid duplicating timer state.          |
| F-18 | More App Intents and Shortcuts actions     | Candidate         | Skip today, add a note, update a count, query streak, start Focus with duration/habit   | Existing intents cover log habit, log mood, progress, and focus. Add English and Turkish string resources if localization follows.                   |
| F-19 | Spotlight integration                      | Deferred          | Index habits so they appear in Spotlight and Siri suggestions                           | Use Core Spotlight and App Intents donations. Do not index mood notes or private journal text.                                                       |
| F-20 | Live Activity session intention            | Existing proposal | One-line "What are you working on?" shown on the Lock Screen and saved to `FocusRecord` | Builds on the Focus design notes. Needs a text field before starting and Clarity on whether the intention syncs (focus history is local JSON today). |
| F-21 | Interactive widget "done today" summary    | Idea              | Medium widget showing today's moods, habits left, and next reminder                     | Keep widgets read-mostly; all writes must go through intents and reload timelines reliably.                                                          |

### 4.4 Insights, reports, and export

| ID   | Feature                                   | Status            | What it would do                                                                     | Notes and implementation considerations                                                                                                                                          |
| ---- | ----------------------------------------- | ----------------- | ------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| F-22 | Share report cards                        | Existing proposal | Render a polished weekly/monthly card with `ImageRenderer` and share via `ShareLink` | No server required. Use existing report models after fixing duplicate computation. Include an accessible text alternative and optional privacy-safe template with no mood notes. |
| F-23 | Year in Review                            | Existing proposal | December recap: totals, longest streak, best month, mood trend, top habit            | Reuse reports and share-card rendering. Make it available on demand, not only in December.                                                                                       |
| F-24 | Custom date-range reports and comparisons | Idea              | Pick any start/end date and compare with the previous period                         | Requires a reusable `ReportRange` for arbitrary ranges and tests around week/month boundaries.                                                                                   |
| F-25 | Report export as PDF or image             | Idea              | Save or share a full report as PDF/PNG                                               | Complements CSV/JSON and share cards. Use native rendering; do not add a PDF SDK if SwiftUI/ImageRenderer covers it.                                                             |
| F-26 | Deeper habit-mood correlations            | Candidate         | Surface which habits, tags, or time bands align with better mood days                | `MoodInsights` already calculates some tag and habit impacts. Improve explainability ("based on N days") and avoid causal claims.                                                |
| F-27 | Restore from JSON backup                  | Candidate         | Import the existing JSON export and reconcile/merge or replace data                  | Makes "backup" truthful. Needs a versioned schema, validation, conflict rules, and a clear preview before destructive replacement.                                               |
| F-28 | CSV import                                | Deferred          | Import historical check-ins from a spreadsheet                                       | Helpful for migrating from other apps, but requires flexible column mapping and duplicate handling. Lower priority than JSON restore.                                            |
| F-29 | Scheduled automatic local backup          | Idea              | Periodically write an export to Files/iCloud Drive with user permission              | Must remain user-controlled and privacy-transparent. Not a substitute for CloudKit sync.                                                                                         |

### 4.5 Motivation and social

| ID   | Feature                            | Status            | What it would do                                                                | Notes and implementation considerations                                                                                                                                 |
| ---- | ---------------------------------- | ----------------- | ------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| F-30 | Milestones and badges              | Candidate         | Celebrate 7/30/100/365-day streaks and other milestones                         | `HabitMilestone` is currently commented out. Reuse `CelebrationOverlay`, store earned badges locally, and make them accessible to VoiceOver.                            |
| F-31 | Weekly recap card and notification | Candidate         | A richer Sunday recap with streak, best habit, mood, and a shareable summary    | The weekly recap notification already exists. Enhance its content and link to a recap screen.                                                                           |
| F-32 | Optional challenges                | Deferred          | 7-day or 21-day challenges (e.g., "Drink water every day") built from templates | Could reuse starter habits and milestone logic. Avoid guilt-based streak pressure.                                                                                      |
| F-33 | SharePlay focus together           | Existing proposal | Friends start a synchronized focus timer over FaceTime or Messages              | Uses `GroupActivities` and `FocusTogetherActivity`; no server required. Needs clear session state sync and end conditions.                                              |
| F-34 | Friends, groups, and leaderboards  | Deferred          | Compare weekly totals with friends or groups                                    | Requires accounts/CloudKit sharing, moderation, blocking/reporting, account deletion, and updated privacy disclosures. Do not start until there is demonstrated demand. |
| F-35 | Accountability partner (local)     | Deferred          | Share a read-only weekly summary link or exported card with a partner           | Can be a server-free first step before full social features. User-initiated sharing only.                                                                               |

### 4.6 Apple ecosystem integrations

| ID   | Feature                      | Status            | What it would do                                                                              | Notes and implementation considerations                                                                                                                                                                     |
| ---- | ---------------------------- | ----------------- | --------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| F-36 | Apple Health auto-completion | Candidate         | Complete habits from steps, workouts, sleep, mindful minutes, or water logs                   | Read-only HealthKit access by default; write mindful minutes only if explicitly chosen. Needs HealthKit entitlement, purpose strings, privacy label update, and a clear mapping UI (e.g., "Steps ≥ 8,000"). |
| F-37 | Apple Watch app              | Deferred          | Check off habits and control Focus from the wrist, with complications and Smart Stack widgets | Large effort. Share model/store code carefully; do not create a second source of truth. Start with a simple "Today" watch list and complication.                                                            |
| F-38 | Focus filter integration     | Existing proposal | Map system Focus modes to app behavior (e.g., start a focus session)                          | A Focus filter already exists in the app. Extend it only if it stays discoverable and understandable; document limitations (apps cannot turn system Focus on).                                              |
| F-39 | Shortcuts automation recipes | Idea              | Prebuilt shortcuts: "When I arrive at the gym, log workout"                                   | Provide via App Intents documentation/Intents UI rather than adding location permissions inside the app by default.                                                                                         |
| F-40 | iPad enhancements            | Idea              | Split view for habits/detail, keyboard shortcuts, and a better large-screen report layout     | Current iPad support exists in places. Revisit after core layout fixes; do not fork the data model per size class.                                                                                          |

### 4.7 AI, personalization, and automation

| ID   | Feature                        | Status    | What it would do                                                                            | Notes and implementation considerations                                                                                                                              |
| ---- | ------------------------------ | --------- | ------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| F-41 | On-device weekly coach         | Candidate | A weekly review that highlights patterns and suggests one small next step                   | Extend `MoodAISummaryCard` patterns: gated on iOS 26 availability, on-device only, short factual prompt, no diagnosis or invented events. Cache by data hash.        |
| F-42 | Habit plan generator           | Deferred  | Turn a goal ("sleep better") into 2–3 suggested starter habits with schedules and reminders | Use foundation models on device or a deterministic template system first. Always require user confirmation before creating habits; never auto-commit generated data. |
| F-43 | Smart rescheduling suggestions | Deferred  | Suggest moving a habit to a time or day that matches past completion patterns               | Needs enough local data and clear explanations. Must not silently change schedules or streaks.                                                                       |
| F-44 | Guided reflection prompts      | Idea      | Optional journaling prompts tied to habit check-ins or low-mood days                        | Keep prompts neutral and skippable. Store notes locally/private iCloud; never send to a server.                                                                      |
| F-45 | Natural-language check-ins     | Deferred  | "I drank 5 glasses and felt tired" parsed into completion and mood                          | High complexity and ambiguity risk. Only after check-in notes and structured logging are stable; keep an explicit confirmation step.                                 |

### 4.8 Privacy, data, and trust

| ID   | Feature                                  | Status                 | What it would do                                                                                                                               | Notes and implementation considerations                                                                                                                            |
| ---- | ---------------------------------------- | ---------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| F-46 | Delete all data                          | Candidate              | A confirmed destructive action in Settings that clears habits, completions, moods, focus history, custom moods, and preferences as appropriate | `DataSeeder.clearAllData` exists but is unused and incomplete (focus history, files, App Group data). Define CloudKit deletion behavior clearly and test sync.     |
| F-47 | Face ID / passcode app lock              | Idea                   | Optional biometric lock for the app or mood/notes screens                                                                                      | Useful for privacy. Use LocalAuthentication; handle fallback and lock timing. Do not lock widget data in a way that breaks core functionality without explanation. |
| F-48 | Privacy-respecting widget content option | Idea                   | Hide mood details or notes on the Lock Screen by default                                                                                       | Widgets and Live Activities can show mood/habit names. Offer a "Hide sensitive details" setting for shared devices/lock screens.                                   |
| F-49 | Sync status and troubleshooting          | Candidate              | Show iCloud account/sync status, last successful save, and a safe diagnostic export                                                            | Do not log personal notes. Helps support CloudKit/migration issues and pairs with the launch crash recovery fix.                                                   |
| F-50 | Automatic temp export cleanup            | Low-effort improvement | Remove temporary export files after sharing completes                                                                                          | Reduces stray copies of private notes/mood data in the app's temporary directory.                                                                                  |
| F-51 | Privacy policy and transparency page     | Candidate              | Publish the privacy policy and link it from Settings and the App Store listing                                                                 | `AppLinks.privacyPolicy` is currently `nil`. Keep the policy aligned with on-device AI, CloudKit sync, HealthKit, and any future sharing features.                 |

### 4.9 Accessibility, localization, and customization

| ID   | Feature                         | Status            | What it would do                                                                                            | Notes and implementation considerations                                                                                                                                                          |
| ---- | ------------------------------- | ----------------- | ----------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| F-52 | Dynamic Type and VoiceOver pass | Candidate         | Audit custom-size fonts, charts, heatmaps, and dense report rows; add chart summaries and accessible labels | About 99 fixed `.system(size:)` calls exist. Use relative text styles or `@ScaledMetric`; test at accessibility sizes.                                                                           |
| F-53 | Localization                    | Candidate         | Turkish, Spanish, and other languages using String Catalogs                                                 | All strings are currently English literals in views, widgets, notifications, and App Intents. Start with UI + App Intents + widget strings; localize date/number formatting through system APIs. |
| F-54 | Color-blind-safe patterns       | Idea              | Pair mood/habit colors with shapes, icons, or patterns                                                      | Mood uses a warm-to-cool color scale; charts and heatmaps should remain distinguishable without color.                                                                                           |
| F-55 | Focus photo background          | Existing proposal | Use a picked or captured photo behind the Focus dial, dimmed and blurred for readability                    | Use `PhotosPicker` (no permission prompt) or camera with usage description; save compressed JPEG in Application Support; support remove and focus/break/both scope.                              |
| F-56 | Custom accent/theme options     | Deferred          | Let users choose an accent color beyond light/dark/system                                                   | The app currently derives tint from today's mood and theme. Avoid conflicting with mood-color semantics; if added, keep contrast requirements.                                                   |

---

## 5. Mapping to Existing `FEATURE_NOTES.md` Proposals

| Existing idea                      | This document ID(s)        | Recommendation                                                                                                              |
| ---------------------------------- | -------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| Photo background for Focus         | F-55                       | Keep as a medium option; not a prerequisite for retention                                                                   |
| Share cards                        | F-22, F-31                 | Do after report data is cached and tested                                                                                   |
| Focus together (SharePlay)         | F-33                       | Keep as a differentiator; no server required                                                                                |
| "Flow" stats redesign              | F-17 (with report cleanup) | Pair with Focus widget/Live Activity polish                                                                                 |
| Live Activity redesign + intention | F-20                       | Good small feature if it does not complicate start flow                                                                     |
| Groups, compare, race              | F-34                       | Defer; requires accounts, server, moderation, deletion                                                                      |
| Dead-code cleanup                  | Audit C-01/M-03            | Do first; remove ~3,010 lines of unused code                                                                                |
| Premium paywall                    | Not scoped here            | Decide monetization after retention features and store-readiness fixes; do not paywall core data export or privacy controls |
| Tags                               | F-57                       | Strong candidate; `HabitTag` is currently unused dead code                                                                  |
| Skip a day / vacation mode         | F-02, F-08                 | Strong candidate; fix streak semantics first                                                                                |
| Milestones and badges              | F-30                       | Strong candidate; reuse celebration system                                                                                  |
| Notes and mood per check-in        | F-01                       | Top candidate; data fields already exist                                                                                    |
| Checklist and streak habit types   | F-05, F-06                 | Candidate; needs schema and migration plan                                                                                  |
| More widgets                       | F-16, F-17, F-21           | Candidate after widget intent reload fix                                                                                    |
| Smarter reminders                  | F-11, F-12, F-13, F-14     | Split into small increments; start with multiple times + snooze                                                             |
| Year in review                     | F-23                       | Candidate; pair with share cards                                                                                            |
| Apple Health                       | F-36                       | Candidate after privacy/entitlement review                                                                                  |
| Apple Watch                        | F-37                       | Large; defer until shared-store architecture is proven                                                                      |
| On-device AI coach                 | F-41                       | Candidate; extend existing Foundation Models usage                                                                          |
| Habit stacking                     | F-07                       | Medium; start as simple routines                                                                                            |
| Screen Time link                   | Not scoped here            | Defer; requires Family Controls entitlement approval and careful privacy review                                             |
| Spotlight & Siri suggestions       | F-18, F-19                 | Add intents first; index habits only, never mood notes                                                                      |
| Accessibility & localization       | F-52, F-53, F-54           | Treat as quality gates, not optional polish                                                                                 |

---

## 6. Detailed Briefs for the Best Near-Term Bets

### 6.1 Check-in notes and mood (F-01)

**Problem:** The app records only whether/when a habit was done. Users cannot capture context ("slept badly", "ran with a friend") or how they felt, even though the data model already has `HabitCompletion.notes` and `.mood`.

**Scope:**

- Add an optional note field and a compact mood picker to the completion sheet or long-press edit for a check-in.
- Show notes in `HabitDetailScreen` and include them in reports and the JSON export.
- Decide whether a check-in mood is separate from the daily `Mood` entry; avoid double-counting in mood reports.
- Add a privacy option to hide notes/mood from widgets and notifications.

**Acceptance criteria:**

- A user can add, edit, and remove a note/mood on today's or a past check-in without changing completion status.
- Reports and export include the new fields.
- Existing data and CloudKit sync remain compatible.

### 6.2 Skip a day / vacation mode (F-02)

**Problem:** Pausing a habit currently counts missed days as broken streaks. Users need an intentional way to pause for illness, travel, or rest without losing progress.

**Scope:**

- Add "Skip today" and "Skip date range" actions from the habit menu.
- Represent skipped days with the existing `CompletionStatus.skipped` or a small dedicated model if range metadata is needed.
- Define report behavior: skipped days should not count as missed or completed; show them distinctly in heatmaps.
- Define how skipped days interact with weekly/monthly targets and streak freezes.

**Acceptance criteria:**

- A skipped day does not break the streak and does not inflate completion rate.
- Skipped days are visible and editable in habit history.
- Unit tests cover daily, weekly, monthly, and custom schedules.

### 6.3 Multiple reminders, snooze, and actions (F-11/F-12)

**Problem:** Each habit has at most one reminder, and the only quick notification action is "Mark as Done" for some habits. Users need flexibility and a way to defer.

**Scope:**

- Allow up to a small number of reminders per habit (for example, 3) with per-time enable/disable.
- Add notification actions: Done, Snooze 10 minutes, Snooze 1 hour, Skip today (if F-02 is available).
- Build a single notification budget manager shared by habits, mood, weekly recap, and focus sessions.
- Add a "Remind me later" action that reschedules one notification without changing the habit schedule.

**Acceptance criteria:**

- The app never schedules more than the pending-notification budget and explains when a limit is reached.
- Actions are idempotent and update widget timelines.
- Focus and Pomodoro notifications are not evicted by habit reminders.

### 6.4 Backup import/restore and data controls (F-27/F-46/F-51)

**Problem:** JSON export is labeled "backup" but cannot be restored, and there is no in-app delete-all control.

**Scope:**

- Add a versioned JSON schema with import validation, preview, and explicit replace/merge choice.
- Import habits, completions, moods, tags, custom moods, and focus records where appropriate.
- Add "Delete all data" with clear CloudKit/local/App Group consequences.
- Publish and link the privacy policy from Settings.

**Acceptance criteria:**

- Export → delete → import restores the core user data on a clean store.
- Invalid or newer-version backups are rejected without modifying existing data.
- Deletion removes local files, preferences, focus history, widgets data, and sync as documented.
- Privacy policy URL is live in Settings and App Store metadata.

### 6.5 Apple Health auto-completion (F-36)

**Problem:** Many habits (steps, exercise, sleep, mindful minutes, water) are already measured by Apple Health. Manual logging is redundant.

**Scope:**

- Read-only HealthKit access first; request write access only for explicit features such as mindful minutes.
- Let users map a habit to a health metric and threshold (for example, "Steps ≥ 8,000" or "Workout ≥ 20 minutes").
- Run checks on app foreground/background refresh and reflect completion in the widget and reports.
- Document that Health data is processed on device and never leaves the user's iCloud.

**Acceptance criteria:**

- Mapping UI explains what is read and why, with per-habit opt-out.
- Missing/denied permission does not break manual logging.
- Health-derived completions are clearly distinguishable from manual ones and are not double-counted.

### 6.6 On-device weekly coach (F-41)

**Problem:** The app has rich data and a good on-device mood summary, but no personalized habit coaching or weekly reflection.

**Scope:**

- Extend `MoodAISummaryCard` patterns to a weekly habit + mood review.
- Require iOS 26 and `SystemLanguageModel.default.availability == .available`; hide otherwise.
- Build a compact factual prompt from completion counts, best streak, mood trend, and tags — never raw notes unless the user explicitly enables note summaries.
- Provide one practical suggestion and no medical/diagnostic claims; allow retry and cache per data snapshot.

**Acceptance criteria:**

- No network requests are made; works in airplane mode.
- Summary is clearly labeled as written on device.
- Regenerates when data changes and does not block the report UI.
- Unit tests cover prompt generation and data redaction.

---

## 7. Explicitly Out of Scope / Not Recommended Now

- **Cloud AI or third-party LLM integration:** conflicts with the current privacy posture and requires a backend, consent, and privacy label changes.
- **Background noise libraries:** prior product decision removed built-in white noise/rain/rumble; keep user-imported music only unless a new decision is recorded.
- **Always-on location tracking:** high privacy/battery cost; revisit only as an opt-in, server-free feature if demand is clear.
- **A sixth primary tab:** the Liquid Notch tab bar is designed for five tabs; place new destinations inside Home, Habits, Focus, Mood, Reports, or Settings.
- **Account system or social graph:** do not add unless the product is ready for account deletion, moderation, reporting, blocking, and backend operations.
- **Paywalling existing privacy controls:** export, delete-all, and privacy policy links should stay free.

---

## 8. Success Measures

Because the app currently has no analytics SDK (and should keep it that way), use privacy-respecting signals:

- App Store Connect: crash-free rate, retention cohorts, conversion, ratings/reviews.
- Local-only optional diagnostics the user can share: crash/error categories, no notes or mood text.
- Feature adoption measured locally only if the user opts in; never transmit habit names, notes, or mood entries.

Suggested qualitative goals:

- Users can log a check-in with context in under 5 seconds.
- Reminder actions "Done" and "Snooze" work without opening the app.
- Import/restore is trusted enough that support does not need manual data recovery.
- Widgets and Live Activities stay consistent with the app state after every write.
- New features do not increase the number of unanswered notification/reminder issues.

---

## 9. Open Questions

1. Should skipped days count toward weekly/monthly goals, or only protect the streak?
2. Is a check-in mood separate from the daily mood, or should check-in mood update the daily mood? How do reports avoid double-counting?
3. Should habit tags be user-created labels, fixed starter tags, or both? How do tags appear on reports and widgets?
4. Should custom schedules be first-class frequency types or a set of per-habit rules (every N days/weeks, last day, weekdays)?
5. What is the minimum iOS version for new features? The app targets 18.6 today; some AI and Control Center features require newer releases.
6. Will Focus history remain device-local JSON, or should it move to SwiftData/CloudKit for multi-device continuity?
7. Should HealthKit access be read-only initially, and which metrics are in scope?
8. What is the policy for sharing mood or habit details on widgets/Lock Screen, especially on shared devices?

---

## 10. Immediate Next Step

Before starting any feature in this document, complete the stabilization work in `docs/APP_AUDIT_REPORT.md`:

1. Remove the visible placeholder text (`WeeklyHabitRowView.swift:61`).
2. Fix update checking (`AppVersionChecker.swift:35`).
3. Repair completion/streak/duration accounting and add unit tests.
4. Reload the widget after interactive logging.
5. Replace launch `fatalError` with recovery.
6. Reduce the notification budget conflict and delete dead code.

After that, start with **F-01 (check-in notes/mood)**, **F-02 (skip/vacation)**, **F-11/F-12 (reminders and actions)**, and **F-27/F-46/F-51 (restore, delete-all, privacy link)**. These deliver the most user value with the least architectural risk and make the data foundation better for every later feature.
