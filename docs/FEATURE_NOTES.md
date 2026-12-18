# Feature Notes: Habitizer Development

Roadmap, decisions and what's built, for the whole app. Last updated: 2026-12-17.

---

## Backlog (suggested order)

### 1. Photo background (small)

Let users take or pick a photo to use as the Focus screen background.

- **Pick:** `PhotosPicker` (no permission prompt). **Take:** camera via `UIImagePickerController`. Needs `NSCameraUsageDescription` in `Info.plist`.
- Shrink the photo (about 1500 px on the long side), save it as JPEG in Application Support, and store the file name in `FocusSettings`.
- Show it **blurred and darkened** behind the dial (blur about 20 and a black overlay at about 45%), or the tick marks become hard to read.
- Setting: use the photo for **focus**, **breaks**, or **both**. The calm break screen with the breathing orb suits it best.
- Add a "Remove photo" option.
- The Lock Screen banner can't show a full photo (Live Activity size limits). At most a small thumbnail copied to the App Group.
- **Open question:** focus, breaks, or both by default?

### 2. Share cards (no server)

After a session or at the end of the week, make an image card ("1h 15m focused · 12-day streak") and share it with `ShareLink`.

- Draw the card with `ImageRenderer`, styled like the "Flow" design (see 4).
- Free word-of-mouth, and the first step toward friends comparing progress.

### 3. Focus together with SharePlay (no server)

Start a FaceTime call or Messages chat, and everyone's timer runs in sync, breaks included. Friends can "race" live.

- `GroupActivities` framework, with a `FocusTogetherActivity: GroupActivity`.
- Send start, pause and end events plus the shared end time; each device runs its own `FocusSession`.
- No accounts, no moderation, no server costs.

### 4. "Flow" stats redesign (from the design mockup)

Restyle `FocusStatsScreen`:

- Large "1h 15m" in focus today, "3 rounds closed", and a streak badge
- A day arc (06 → 24) with a dot for each session and a marker for "now"
- This week's bars with today highlighted, and the week total
- A recent sessions list (time, note or habit, minutes)

### 5. Live Activity redesign + session intention (from the design mockup)

- A progress ring with "3/4" in the middle instead of the dial picture; "ROUND · DEEP FOCUS" label and the time
- An **intention** line under the time ("Outline chapter 3 of the thesis"). Needs a new optional "What are you working on?" field before starting, stored on the session and in `FocusRecord`.
- Pause (filled) / End (outlined) buttons. Already built, but restyle to match.

### 6. Groups, compare & race (large: only after 2 and 3 show demand)

Persistent friend groups, weekly leaderboards, comparisons.

**Needs:**

- Accounts and a server: CloudKit sharing (`CKShare`, hand-written code since SwiftData doesn't cover shared databases) **or** Firebase or Supabase.
- **In-app account deletion** (App Review guideline 5.1.1(v)).
- **Report and block** for shared content (guideline 1.2). This is a must if photos are shared.
- Updated privacy policy and App Store privacy labels (`docs/APP_STORE_PRIVACY_V1.0.md`, `docs/PRIVACY_POLICY_V1.0.md`).
- Opt-in only, and share totals rather than raw session history.
- **Anti-cheating:** nothing stops someone leaving the timer running. A "proof photo" at the start of a session (ties in with 1) or a minimum-activity check would help.

---

## App-wide feature roadmap (from the full app review, 2026-12-17)

Status: ✅ built · 🚧 in progress · ⬜ not started.

### Phase 1: earning and first-run (next update)

| #   | Feature                 | Status | Summary                                      |
| --- | ----------------------- | :----: | -------------------------------------------- |
| 7   | Dead-code cleanup       |   ⬜   | Delete 3 unused screens (~2,400 lines)       |
| 8   | Onboarding              |   ✅   | Welcome → goals → starter habits → reminders |
| 9   | Unified Settings        |   ✅   | One Settings screen, opened from every tab   |
| 10  | Premium paywall         |   ⬜   | StoreKit 2 subscription with 7-day trial     |
| 11  | Export & backup         |   ✅   | CSV and JSON export from Settings            |
| H   | Habits tab redesign     |   ✅   | Manage habits + habit detail screen          |
| T   | Liquid Notch tab bar    |   ✅   | Custom glass tab bar with sliding bubble     |
| 1   | Habit templates         |   ✅   | 28 templates at the top of New Habit         |
| M   | Custom moods            |   ✅   | Your own moods: emoji, name, color, feeling  |
| S   | Corner theme switch     |   ✅   | Light/dark knob sliding around a card corner |

**Details**

- **7. Dead-code cleanup:** `PomodoroScreen.swift` (770 lines), `test.swift`
  (674) and `ReportScreenView/temp.swift` (955) are unused. Keep
  `button.swift`: `HabitRowView` uses its `HabitProgressButton`.
- **8. Onboarding:** 4 steps: welcome → goals → starter habits (15
  `StarterHabit`s) → reminders. New users get it instead of the sample data;
  users who already have habits skip it. Skip button on every step (for iCloud
  users on a 2nd device). Replay: Settings → Show the welcome tour. Debug:
  `-showOnboarding YES`. `Screens/Onboarding/OnboardingView.swift`.
- **9. Unified Settings:** Appearance (theme, celebrations), Reminders, Focus
  timer, Your data (export), About (rate, share, welcome tour, version). Every
  entry point opens it: Home ⚙︎ (main page), Focus ⚙︎ (`startAt: .focus`), Mood
  and Reports 🔔 (`startAt: .reminders`). `FocusSettingsScreen` and
  `ReminderSettingsView` are pages inside it. `Screens/Settings/SettingsScreen.swift`.
  **Todo:** set `AppLinks.privacyPolicy` once the policy is hosted (the row is
  hidden until then).
- **10. Premium paywall:** StoreKit 2 `SubscriptionStoreView`. About \$2.99 a
  month, \$19.99 a year, \$39.99 lifetime, 7-day trial. Free: 5 habits and the
  basic timer. Premium: unlimited habits, Focus extras (cycles, music, Lock
  Screen controls, stats), photo backgrounds, export, widgets beyond Today.
- **11. Export & backup:** CSV (one row per check-in) and JSON (habits,
  check-ins, moods, focus sessions). `Shared/DataExporter.swift`. Import or
  restore from JSON is not built yet.
- **H. Habits tab redesign:** a collection and management screen instead of a
  copy of Home. Summary strip (active, top streak, done this week), Active /
  Paused / Archived filter, search, group (category or none) and sort (my order,
  name, streak, completion, newest). Habit cards with icon tile, schedule,
  streak, 7-day strip, best streak and 30-day %. Swipe and long-press actions,
  delete with confirmation ("Archive instead"), drag to reorder
  (`Habit.sortOrder`), empty states with starter habits, iPad split view. Tap a
  card → **habit detail**: streak ring, 6 stat tiles, 12-month heatmap, month
  calendar, recent notes, Pause / Archive / Duplicate / Delete.
  `Screens/AllHabitScreen.swift`, `Screens/Habits/`.
- **T. Liquid Notch tab bar:** replaces the system tab bar (design "03 Liquid
  Notch"). The selected tab is a dark glass bubble sitting in a round notch cut
  into the bar's top edge. Switching slides the bubble and notch to the new tab
  while it shrinks, then springs back (a bigger dip for longer slides). Bar 54
  pt, about 8 pt above the screen bottom. A page-colored backdrop fades content
  out above the bar; every tab reserves room for it (`tabBarSpace`). The mini
  Focus timer docks above the bar on every tab but Focus. Reduce Motion: a quick
  fade. `Screens/LiquidTabBar.swift`, wired in `MainTabView.swift`.
- **1. Habit templates:** a "Start from a template" row of cards at the top of
  New Habit (not when editing). Tapping one fills in name, category, type,
  target, unit, color and icon. Uses `StarterHabit.all` (28 templates, shared
  with onboarding). The icon picker is now a grid of 38 icons. The unused
  `HabitTemplate` model is still unused. `AddHabitView.swift`.
- **M. Custom moods:** make your own moods (emoji, name, color, and a feeling:
  Positive / Neutral / Negative). Stored as `EmojiItem` rows with a
  `custom.<Feeling>` category. A logged day saves the built-in mood with the
  same feeling in `moodType` (so scores, weather and reports work) plus
  `customMoodID`, `customEmoji`, `customName`, `customColorHex`; screens show
  `Mood.displayEmoji` / `displayName` / `displayColor`. Editing a custom mood
  updates past days; deleting it keeps past days' emoji and name. Add from the
  mood picker's "New mood" tile, edit with a long press, or manage in Settings →
  Moods. `Screens/MoodScreenViews/CustomMoods.swift`.
- **S. Corner theme switch:** Settings → Appearance shows a preview card with a
  knob on a track that bends around its top-right corner. Tap or slide it: the
  knob travels around the corner and the sun turns into a moon. "Match iPhone
  setting" toggle for Automatic. `Screens/Settings/CornerThemeSwitch.swift`.
  Debug: `-openSettings YES` opens Settings at launch.

### Phase 2: retention

| #   | Feature                        | Status | Summary                                  |
| --- | ------------------------------ | :----: | ---------------------------------------- |
| 2   | Tags                           |   ⬜   | Filter and group habits by tag           |
| 3   | Skip a day / vacation mode     |   ⬜   | Pause without breaking the streak        |
| 4   | Milestones & badges            |   ⬜   | Badges at 7 / 30 / 100 / 365 days        |
| 5   | Notes & mood per check-in      |   ⬜   | Long-press a check to add a note or mood |
| 6   | Checklist & streak habit types |   ⬜   | Sub-steps, e.g. a morning routine        |
| 14  | More widgets                   |   ⬜   | Streak, heatmap, Focus, mood widgets     |
| 15  | Smarter reminders              |   ⬜   | Several times a day, location, snooze    |
| 22  | Year in review                 |   ⬜   | Shareable December recap                 |

**Details**

- **2. Tags:** `HabitTag` model exists with no UI. Filter and group Home by tag
  (Morning, Work…).
- **3. Skip a day / vacation mode:** `HabitSkipping` is commented out;
  `CompletionStatus.skipped` already exists. The streak must not break on
  skipped days. Also fixes resuming a paused habit resetting its streak.
- **4. Milestones & badges:** `HabitMilestone` is commented out. Reuse
  `CelebrationOverlay` for the badge moment.
- **5. Notes & mood per check-in:** `HabitCompletion.notes` and `.mood` exist
  but are never filled. Feed them into Reports (habit ↔ mood) and the habit
  detail screen's "Recent notes".
- **6. Checklist & streak habit types:** `HabitType.checklist` / `.streak` exist
  but behave like the others.
- **14. More widgets:** only Today's Habits exists.
- **15. Smarter reminders:** several times per day, location-based, a "remind
  me later" action.
- **22. Year in review:** totals, longest streak, best month, mood trend.

### Phase 3: standing out

| #   | Feature                      | Status | Summary                                    |
| --- | ---------------------------- | :----: | ------------------------------------------ |
| 12  | Apple Health                 |   ⬜   | Auto-complete from steps, workouts, sleep  |
| 13  | Apple Watch app              |   ⬜   | Check off habits, run Focus on the wrist   |
| 16  | On-device AI coach           |   ⬜   | Weekly review and habit suggestions        |
| 17  | Share cards                  |   ⬜   | See backlog item 2                         |
| 18  | Focus together (SharePlay)   |   ⬜   | See backlog item 3                         |
| 19  | Photo background for Focus   |   ⬜   | See backlog item 1                         |
| 20  | Habit stacking               |   ⬜   | "After coffee → stretch" chains            |
| 21  | Screen Time link             |   ⬜   | Less phone time as a habit, block apps     |
| 23  | Spotlight & Siri suggestions |   ⬜   | Habits in Spotlight, Siri suggests logging |
| 24  | Accessibility & localization |   ⬜   | VoiceOver pass, then Turkish, Spanish…     |

**Details**

- **12. Apple Health:** steps, workouts, sleep, mindful minutes, water. Needs
  the HealthKit entitlement and a privacy label update.
- **16. On-device AI coach:** extend `MoodAISummaryCard` (Foundation Models,
  iOS 26): weekly review, habit suggestions, turning a goal into habits.
- **21. Screen Time link:** FamilyControls / DeviceActivity. Needs Apple's
  Family Controls entitlement approval.
- **23. Spotlight & Siri suggestions:** index habits with Core Spotlight;
  donate intents so Siri suggests "Log water".

### Already built (Focus tab and since)

Habits tab redesign + habit detail screen · Liquid Notch tab bar with sliding bubble and Focus mini timer · Home's hourglass (Focus timer) button removed: the Focus tab covers it · Focus tab with Pomodoro cycles, presets, progress ring, break screen, Live Activity with Pause/End, stats, notes, Focus filter, Siri/Control Center, keep awake · imported background music ("My music", built-in noise removed) · reminder chime every N minutes (default 30) · habit-completion confetti, fireworks when all done.

---

## Small cleanups

- [ ] Delete dead code: `Screens/HabitScreenViews/PomodoroScreen.swift` (contains the unused `TimePickerComponent` and flip clock), and `test.swift` if it turns out to be unused. Keep `button.swift`: `HabitRowView` uses its `HabitProgressButton`.
- [ ] `TimeEntrySheet` (in `FocusScreen.swift`): the wheels are labeled "h", "min" and "s", so VoiceOver reads out "h". Use "Hours", "Minutes", "Seconds" for accessibility.
- [ ] Optional: rename "round" to "orbit" everywhere, to match the design mockups (currently "round").

## Decided

- **Custom tab bar, not the system one.** The Liquid Notch bar draws the notch and bubble itself; the system bar is hidden on every tab. Icons only (no labels), VoiceOver still reads names. A 6th tab doesn't fit: iOS moved Reports into "More" when a round "+" tab was tried, so adding stays on the Home and Habits + buttons.
- **Habits tab = manage, Home = do.** The Habits tab never shows check-off buttons.
- **Paused and archived habits don't remind** and leave Home. Resuming restarts the streak (paused days count as missed) until "skip a day / vacation mode" (roadmap 3) exists.

- **One Settings screen** for the app. Screens don't get their own settings sheets; they open `SettingsScreen(startAt:)` on the relevant page.
- **No Focus shortcut on Home.** The Focus tab is the way in (also Lock Screen banner, Siri, Control Center).
- **Background sound is the user's own music only** (built-in white noise / rain / rumble removed). Imported files live in Application Support/FocusMusic, are deleted with the app, and are included in iPhone backups.
- The **Focus** tab keeps its name. It's the app's timer tab, not the iPhone's Focus mode.
- Focus history is a JSON file on the device (`FocusHistory.json`), **not SwiftData**, so the CloudKit schema is unchanged. Trade-off: history doesn't sync between devices.
- Ideas suggested and turned down: a circular mask over wheel pickers, a "Now" button for durations, and stepper buttons in the time sheet. These are redundant or don't fit a duration picker.

---

## What's built (for reference)

**Files**

- `Observables/FocusSession.swift`: the timer engine (phases, cycles, Live Activity, notifications, logging; survives the app being killed)
- `Observables/FocusSettings.swift`, `FocusHistory.swift`, `FocusSoundPlayer.swift`
- `Screens/Focus/`: `FocusScreen` (tab), `FocusDialView`, `FocusBreakView`, `FocusStatsScreen`, `FocusSettingsScreen` (Focus page inside Settings)
- `Screens/Settings/SettingsScreen.swift`: unified Settings, `AppAppearance`, `AppLinks`, `ShareSheet`
- `Screens/Onboarding/OnboardingView.swift`: first-run tour and `StarterHabit` list
- `Shared/DataExporter.swift`: CSV and JSON export
- `Screens/Celebration/CelebrationOverlay.swift`: completion toast, confetti, fireworks
- `Screens/LiquidTabBar.swift`: `LiquidTabBar`, `NotchedBarShape`, `FocusMiniBar`
- `Screens/AllHabitScreen.swift`: the Habits tab
- `Screens/Habits/`: `HabitStats.swift` (schedule text, done days, completion rate, filter/sort/group enums, `HabitManagement` actions), `HabitCollectionCard.swift` (card, `HabitIconTile`, `HabitStatTile`), `HabitDetailScreen.swift` (detail, `YearHeatmap`, `MonthHeatmap`)
- `Shared/FocusControlIntents.swift`: Pause / Resume / End / Start intents (compiled into the app and the widget)
- `Intents/FocusFilter.swift`: Focus mode filter
- `HabitWidgets/FocusLiveActivity.swift`, `FocusControl.swift`

**Features:** Pomodoro cycles · presets · progress ring · Lock Screen and Dynamic Island Pause/Resume/End · stats · Focus mode filter · end sounds and imported background music · keep awake · Siri, Shortcuts and Control Center · session notes · break screen with breathing guide, Add 2 min and Start next round.

**Known limits**

- iOS doesn't let apps turn a Focus mode on. The filter works the other way around (a Focus turning on starts the timer).
- A new Live Activity can only start with the app open on screen. If a phase ends while the app is closed, the banner says "Done" until the app is opened (notifications still fire).
- The `audio` background mode was added so imported music keeps playing with the screen locked. Be ready to explain it to App Review.
- Lock Screen buttons and Control Center need iOS 17 or 18 and up.

## Build health (2026-12-17)

- Clean build of the app and the widget extension: **0 errors, 0 warnings**.
- Fixed: the widget extension's version (3.4.0) didn't match the app's (4.1.0). App Store Connect rejects an upload with mismatched versions, so both are now 4.1.0. **Keep `MARKETING_VERSION` the same on both targets** when bumping the version.
- Fixed: paused/archived habits still sent reminders (`NotificationManager` now skips them).
- "No such module 'SwiftData'" and similar red errors in Xcode's editor are indexing noise, not real errors: the build succeeds. If they stick, delete DerivedData and reopen the project.
