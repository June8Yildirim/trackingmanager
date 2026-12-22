# Feature Notes: Habitizer Development

Every feature done, planned, suggested or turned down for Habitizer, in one
table per priority. Done items sit in their table with status Done, after the
open ones. All descriptions are under **Descriptions** further down, each one
inside a collapsible group per priority (P1, P2…), and each feature is collapsible too.
Last updated: 2026-12-20.

**Tags:** `B-` built before this list existed · `A-` stabilization · `F-`
feature (F-01 to F-57 match `docs/POSSIBLE_NEW_FEATURES.md`) · `X-` turned
down. Older notes used roadmap numbers (#1–#24) and backlog numbers; each
description says what it was.

**Status:** Done · In progress · Planned (agreed, next up) · Candidate (strong
next step) · Decision pending · Idea · Deferred (needs prerequisites or demand)
· Turned down.

**Priority:** P1 next update · P2 retention · P3 later / standing out · P4
paid-tier extras · P5 paid version itself · — turned down. Habitizer stays
**free** for the near future, so anything that only makes sense in a paid
version is P4 or P5.

**Counts:** Candidate 24, Done 24, Idea 23, Deferred 15, Turned down 5, Planned 2, In progress 1, Decision pending 1; 95 in total.

**Sections:**
1. P1: next update
2. P2: retention
3. P3: later / standing out
4. P4: paid-tier extras
5. P5: paid version
6. Turned down
7. Descriptions

---

## P1: next update

The core app and the next update: done items, then what's next (flexible reminders, data safety, the privacy page, dead-code cleanup). (29 items)

| Tag           | Development                                | Area          | Status           | Priority |
| ------------- | ------------------------------------------ | ------------- | ---------------- | -------- |
| [F-11](#f-11) | Multiple reminders per habit               | Reminders     | Candidate        | P1       |
| [F-12](#f-12) | Snooze and skip notification actions       | Reminders     | Candidate        | P1       |
| [F-27](#f-27) | Restore from JSON backup                   | Data          | Candidate        | P1       |
| [F-46](#f-46) | Delete all data                            | Privacy       | Candidate        | P1       |
| [F-51](#f-51) | Privacy policy and transparency page       | Privacy       | In progress      | P1       |
| [F-59](#f-59) | Dead-code cleanup                          | Code quality  | Planned          | P1       |
| [A-01](#a-01) | Audit stabilization fixes                  | Code quality  | Done             | P1       |
| [B-01](#b-01) | Focus tab (Pomodoro timer)                 | Focus         | Done             | P1       |
| [B-02](#b-02) | Focus Live Activity & Lock Screen          | Focus         | Done             | P1       |
| [B-03](#b-03) | Siri, Control Center & Focus filter        | Integrations  | Done             | P1       |
| [B-04](#b-04) | My music (imported background music)       | Focus         | Done             | P1       |
| [B-05](#b-05) | Reminder chime every N minutes             | Focus         | Done             | P1       |
| [B-06](#b-06) | Completion celebrations                    | Habits        | Done             | P1       |
| [B-07](#b-07) | Onboarding                                 | Onboarding    | Done             | P1       |
| [B-08](#b-08) | Unified Settings                           | Settings      | Done             | P1       |
| [B-09](#b-09) | Export (CSV and JSON)                      | Data          | Done             | P1       |
| [B-10](#b-10) | Habit templates                            | Habits        | Done             | P1       |
| [B-11](#b-11) | All habits + habit detail                  | Habits        | Done             | P1       |
| [B-12](#b-12) | Day bands (Habits tab)                     | Habits        | Done             | P1       |
| [B-13](#b-13) | Counted-habit layouts                      | Habits        | Done             | P1       |
| [B-14](#b-14) | Reports redesign                           | Reports       | Done             | P1       |
| [B-15](#b-15) | Floating Add button                        | Home          | Done             | P1       |
| [B-16](#b-16) | Liquid Notch tab bar                       | Navigation    | Done             | P1       |
| [B-17](#b-17) | Custom moods                               | Moods         | Done             | P1       |
| [B-18](#b-18) | Corner theme switch                        | Settings      | Done             | P1       |
| [B-19](#b-19) | User guide (help.html + wiki)              | Docs          | Done             | P1       |
| [F-01](#f-01) | Check-in notes and mood                    | Habits        | Done             | P1       |
| [F-02](#f-02) | Skip a day / vacation mode                 | Habits        | Done             | P1       |
| [F-57](#f-57) | Tags and tag filters                       | Habits        | Done             | P1       |

## P2: retention

Reasons to come back every day and every week: richer history, widgets, insights, milestones, Health, accessibility. (22 items)

| Tag           | Development                                | Area          | Status           | Priority |
| ------------- | ------------------------------------------ | ------------- | ---------------- | -------- |
| [F-03](#f-03) | Check-in history editing                   | Habits        | Candidate        | P2       |
| [F-04](#f-04) | Adaptive schedules                         | Habits        | Candidate        | P2       |
| [F-05](#f-05) | Checklist habit type                       | Habits        | Candidate        | P2       |
| [F-07](#f-07) | Habit stacking / routines                  | Habits        | Deferred         | P2       |
| [F-08](#f-08) | Pause with preserved streak                | Habits        | Candidate        | P2       |
| [F-16](#f-16) | Streak and mood widgets                    | Widgets       | Done             | P2       |
| [F-17](#f-17) | Focus timer widget / Lock Screen accessory | Widgets       | Candidate        | P2       |
| [F-18](#f-18) | More App Intents and Shortcuts             | Integrations  | Candidate        | P2       |
| [F-20](#f-20) | Live Activity redesign + session intention | Focus         | Candidate        | P2       |
| [F-22](#f-22) | Share cards                                | Reports       | Candidate        | P2       |
| [F-23](#f-23) | Year in review                             | Reports       | Candidate        | P2       |
| [F-26](#f-26) | Deeper habit-mood correlations             | Reports       | Candidate        | P2       |
| [F-30](#f-30) | Milestones and badges                      | Motivation    | Candidate        | P2       |
| [F-31](#f-31) | Weekly recap card and notification         | Motivation    | Candidate        | P2       |
| [F-36](#f-36) | Apple Health auto-completion               | Integrations  | Candidate        | P2       |
| [F-41](#f-41) | On-device weekly coach                     | AI            | Candidate        | P2       |
| [F-49](#f-49) | Sync status and troubleshooting            | Privacy       | Candidate        | P2       |
| [F-50](#f-50) | Temp export cleanup                        | Privacy       | Candidate        | P2       |
| [F-52](#f-52) | Dynamic Type and VoiceOver pass            | Accessibility | Candidate        | P2       |
| [F-53](#f-53) | Localization                               | Accessibility | Candidate        | P2       |
| [F-62](#f-62) | Day-band colour palette                    | Design        | Decision pending | P2       |
| [F-69](#f-69) | Time sheet VoiceOver labels                | Accessibility | Planned          | P2       |

## P3: later / standing out

Nice-to-have and platform-depth ideas, plus anything waiting on demand or prerequisites. (37 items)

| Tag           | Development                                | Area          | Status           | Priority |
| ------------- | ------------------------------------------ | ------------- | ---------------- | -------- |
| [F-06](#f-06) | Streak habit type                          | Habits        | Idea             | P3       |
| [F-09](#f-09) | Bulk habit actions                         | Habits        | Idea             | P3       |
| [F-10](#f-10) | Save a habit as a template                 | Habits        | Idea             | P3       |
| [F-13](#f-13) | Quiet hours and reminder summary           | Reminders     | Idea             | P3       |
| [F-14](#f-14) | Location or context reminders              | Reminders     | Deferred         | P3       |
| [F-15](#f-15) | Reminder delivery diagnostics              | Reminders     | Idea             | P3       |
| [F-19](#f-19) | Spotlight and Siri suggestions             | Integrations  | Deferred         | P3       |
| [F-21](#f-21) | "Done today" summary widget                | Widgets       | Idea             | P3       |
| [F-24](#f-24) | Custom date-range reports                  | Reports       | Idea             | P3       |
| [F-25](#f-25) | Report export as PDF or image              | Reports       | Idea             | P3       |
| [F-28](#f-28) | CSV import                                 | Data          | Deferred         | P3       |
| [F-29](#f-29) | Scheduled automatic local backup           | Data          | Idea             | P3       |
| [F-32](#f-32) | Optional challenges                        | Motivation    | Deferred         | P3       |
| [F-33](#f-33) | Focus together (SharePlay)                 | Social        | Candidate        | P3       |
| [F-34](#f-34) | Groups, compare & race                     | Social        | Deferred         | P3       |
| [F-35](#f-35) | Accountability partner (local)             | Social        | Deferred         | P3       |
| [F-37](#f-37) | Apple Watch app                            | Integrations  | Deferred         | P3       |
| [F-38](#f-38) | Extend the Focus filter                    | Integrations  | Idea             | P3       |
| [F-39](#f-39) | Shortcuts automation recipes               | Integrations  | Idea             | P3       |
| [F-40](#f-40) | iPad enhancements                          | Design        | Idea             | P3       |
| [F-42](#f-42) | Habit plan generator                       | AI            | Deferred         | P3       |
| [F-43](#f-43) | Smart rescheduling suggestions             | AI            | Deferred         | P3       |
| [F-44](#f-44) | Guided reflection prompts                  | AI            | Idea             | P3       |
| [F-45](#f-45) | Natural-language check-ins                 | AI            | Deferred         | P3       |
| [F-47](#f-47) | Face ID / passcode lock                    | Privacy       | Idea             | P3       |
| [F-48](#f-48) | Hide sensitive details on widgets          | Privacy       | Idea             | P3       |
| [F-54](#f-54) | Colour-blind-safe patterns                 | Accessibility | Idea             | P3       |
| [F-55](#f-55) | Photo background for Focus                 | Focus         | Candidate        | P3       |
| [F-56](#f-56) | Custom accent colour                       | Design        | Deferred         | P3       |
| [F-60](#f-60) | "Flow" Focus stats redesign                | Focus         | Idea             | P3       |
| [F-61](#f-61) | Screen Time link                           | Integrations  | Deferred         | P3       |
| [F-63](#f-63) | Saved music link                           | Focus         | Idea             | P3       |
| [F-65](#f-65) | Apple Music via MusicKit                   | Focus         | Idea             | P3       |
| [F-66](#f-66) | Calm sounds and break sounds               | Focus         | Deferred         | P3       |
| [F-67](#f-67) | Imported music in the Files app            | Focus         | Idea             | P3       |
| [F-68](#f-68) | Exclude imported music from backups        | Focus         | Idea             | P3       |
| [F-70](#f-70) | Rename "round" to "orbit"                  | Focus         | Idea             | P3       |

## P4: paid-tier extras

Ideas that were only proposed as Premium perks. Habitizer stays free for the near future, so these wait. (1 item)

| Tag           | Development                                | Area          | Status           | Priority |
| ------------- | ------------------------------------------ | ------------- | ---------------- | -------- |
| [F-64](#f-64) | Bundled royalty-free tracks                | Focus         | Idea             | P4       |

## P5: paid version

The paid version itself. Not planned for the near future. (1 item)

| Tag           | Development                                | Area          | Status           | Priority |
| ------------- | ------------------------------------------ | ------------- | ---------------- | -------- |
| [F-58](#f-58) | Premium paywall                            | Monetization  | Deferred         | P5       |

## Turned down

Tried or considered, and decided against, with the reason. (5 items)

| Tag           | Development                                | Area          | Status           | Priority |
| ------------- | ------------------------------------------ | ------------- | ---------------- | -------- |
| [X-01](#x-01) | Round ＋ tab beside the tab bar             | Navigation    | Turned down      | —        |
| [X-02](#x-02) | Embedded YouTube player for focus music    | Focus         | Turned down      | —        |
| [X-03](#x-03) | Built-in noise sounds                      | Focus         | Turned down      | —        |
| [X-04](#x-04) | Wheel-picker extras                        | Focus         | Turned down      | —        |
| [X-05](#x-05) | Calendar & events widget                   | Widgets       | Turned down      | —        |

---

## Descriptions

Grouped like the tables above. Open a priority group, then open a feature inside it.

<details>
<summary><b>P1: next update</b> (29 items)</summary>

<a id="f-11"></a>
<details>
<summary><b>F-11 · Multiple reminders per habit</b> — Reminders · Candidate · P1</summary>

*(Was roadmap #15.)* Several reminder times per day (morning and evening water). Move from one `reminderTime` to a small list, with a single notification-budget manager shared by habits, mood, weekly recap and Focus so iOS's 64-pending limit is never exceeded and Focus notifications aren't evicted.

</details>

<a id="f-12"></a>
<details>
<summary><b>F-12 · Snooze and skip notification actions</b> — Reminders · Candidate · P1</summary>

Notification actions: **Done**, **Snooze 10 min**, **Snooze 1 h**, **Skip today** (with F-02), **Remind tomorrow**, for yes/no, counted and timed habits, routed through `HabitActions`. Actions must be idempotent and refresh widgets.

</details>

<a id="f-27"></a>
<details>
<summary><b>F-27 · Restore from JSON backup</b> — Data · Candidate · P1</summary>

Import the JSON export (B-09) with a versioned schema, validation, a preview and an explicit Replace / Merge choice. Covers habits, completions, moods, custom moods, tags and focus records.

- **Accept when:** export → delete → import restores the core data on a clean store; invalid or newer-version files are rejected without touching existing data.

</details>

<a id="f-46"></a>
<details>
<summary><b>F-46 · Delete all data</b> — Privacy · Candidate · P1</summary>

A confirmed action in Settings that clears habits, check-ins, moods, custom moods, focus history, imported music, App Group/widget data and preferences. `DataSeeder.clearAllData` exists but is unused and incomplete. Define and test the CloudKit deletion behaviour.

</details>

<a id="f-51"></a>
<details>
<summary><b>F-51 · Privacy policy and transparency page</b> — Privacy · In progress · P1</summary>

`index.html` (repo root) is rewritten for Habitizer 4.3.2 and `docs/PRIVACY_IOS.md` holds the App Store privacy answers ("Data Not Collected"), manifests, permissions and App Review notes.

**Remaining before release:**

- Fill `[YOUR SUPPORT EMAIL]` in `index.html`.
- Host `index.html` and `help.html` together (e.g. GitHub Pages).
- Put the URL in App Store Connect and in `AppLinks.privacyPolicy` so the Settings row appears.
- Keep the policy in step with on-device AI, CloudKit, and any future HealthKit or sharing feature.

</details>

<a id="f-59"></a>
<details>
<summary><b>F-59 · Dead-code cleanup</b> — Code quality · Planned · P1</summary>

*(Was roadmap #7.)* Delete unused code (~3,000 lines): `Screens/HabitScreenViews/PomodoroScreen.swift` (old timer, `TimePickerComponent`, flip clock), `test.swift`, `Screens/ReportScreenView/temp.swift`, the old `ReportScreen.habitsReport` / `MoodReportView` year paths once the new reports are confirmed, and unused models (`HabitTemplate`, commented-out `HabitMilestone` / `HabitSkipping`) unless F-10 / F-30 / F-02 revive them.

- **Keep** `button.swift`: `HabitRowView` uses its `HabitProgressButton`.
- Also delete the outdated `docs/*_V1.0.md` privacy files; `docs/PRIVACY_IOS.md` replaces them.

</details>

<a id="a-01"></a>
<details>
<summary><b>A-01 · Audit stabilization fixes</b> — Code quality · Done · P1</summary>

**Done 2026-12-20.** One write path for every check-in (`Shared/HabitActions.swift`): one record per day, legacy duplicates merged, counters recomputed from the records after every change and once at launch for existing data (H-02). Timed habits log minutes per day (H-03). Placeholder text removed (C-01). The update check works, at most once a day, with one shared `AppStoreInfo.id` (H-01). The widget redraws after a tap (H-04). Launch never crashes: iCloud store, then local store, then a temporary store with a notice (H-05). Reminders budget around the Focus timer's 22 reserved slots, under 64 in total (M-02). Weekly/custom habits get weekday pickers and monthly ones a day picker (short months use their last day); habits without days show every day in the app, reminders and widget alike (H-NEW-1). Sample data only in debug builds (M-01). Checked with `-debugCheckInSelfTest YES` (24 checks, all pass; `Shared/CheckInSelfTest.swift`). Still open: a real unit-test target (M-08) and the Medium/Low audit items.

**Original plan:**

From `docs/APP_AUDIT_REPORT.md`: fix the Critical and High findings before adding features:

1. Remove visible placeholder text (`WeeklyHabitRowView.swift:61`).
2. Fix update checking (`AppVersionChecker.swift:35`).
3. Repair completion / streak / duration accounting and add unit tests.
4. Reload widgets after interactive logging.
5. Replace the launch `fatalError` with recovery.
6. Reduce the notification-budget conflict (iOS keeps at most 64 pending notifications).

**Why first:** most candidates below (F-01, F-02, F-11, F-27) build on these code paths.

</details>

<a id="b-01"></a>
<details>
<summary><b>B-01 · Focus tab (Pomodoro timer)</b> — Focus · Done · P1</summary>

The **Focus** tab is the app's timer. You set a length by dragging the rings of the dial, or tap a preset (5, 15, 25, 45 or 60 minutes). In Pomodoro mode it runs focus → short break → focus, with a long break after 4 rounds; round dots under the dial show where you are. A coloured progress ring shrinks as time runs out.

- **Habit link:** the dropdown above the dial picks a timed habit ("Focus on Reading"); finished minutes are logged to that habit. It shows a 🔒 while a session runs.
- **Break screen:** when a break starts the tab turns dark: a breathing orb (in 4 s, hold 2, out 6), the countdown, tips (Stretch, Hydrate, Look far away, Walk on long breaks), **Add 2 min** and **Start next round**.
- **Also:** stats, session notes, keep-screen-awake, end sounds (Chime, Bell, Digital).
- **Engine:** `Observables/FocusSession.swift` survives the app being killed; history is a local JSON file (`FocusHistory.json`), not SwiftData.
- **Files:** `Screens/Focus/` (`FocusScreen`, `FocusDialView`, `FocusBreakView`, `FocusStatsScreen`, `FocusSettingsScreen`).

</details>

<a id="b-02"></a>
<details>
<summary><b>B-02 · Focus Live Activity & Lock Screen</b> — Focus · Done · P1</summary>

While a session or break runs, a Live Activity shows on the Lock Screen and in the Dynamic Island: the dial, habit name, round ("2/4"), live countdown and a progress line. Large **Pause / Resume** and **End** pill buttons work without opening the app (App Intents, iOS 17+). When a session ends the banner shows "Done 🎉" for 5 minutes.

- A new Live Activity can only start while the app is on screen; Siri and Control Center open the app for that reason.
- Inside the app, a **mini Focus timer** docks above the tab bar on every tab except Focus (see B-16).
- **Files:** `HabitWidgets/FocusLiveActivity.swift`, `Shared/FocusControlIntents.swift`.

</details>

<a id="b-03"></a>
<details>
<summary><b>B-03 · Siri, Control Center & Focus filter</b> — Integrations · Done · P1</summary>

Ways to start or control a session without opening the Focus tab first:

- **Siri:** "Start focus in Habitizer", "Start focus on Reading in Habitizer", "Pause focus in Habitizer".
- **Control Center / Lock Screen control / Action button:** "Start Focus" (`HabitWidgets/FocusControl.swift`).
- **iPhone Focus filter:** Settings → Focus → Work → Add Filter → Habitizer → "Start a focus session". iOS doesn't let apps turn a Focus mode *on*, so it only works in that direction (`Intents/FocusFilter.swift`).

</details>

<a id="b-04"></a>
<details>
<summary><b>B-04 · My music (imported background music)</b> — Focus · Done · P1</summary>

Users import their own MP3, M4A, WAV, AAC or AIFF files (Settings → Focus Timer → Background music → **My music** → Import audio files). Music starts with a focus round, pauses with it (and resumes at the same spot), and stops on breaks. One track repeats, or **Play all in order** loops the list. It keeps playing with the screen locked and mixes with Spotify / Apple Music.

- Files are copied into Application Support/`FocusMusic`: offline, private to the app, included in iPhone backups, deleted with the app. Swipe to remove.
- The built-in white noise / rain / rumble generator was removed on request (see X-03).
- Needs the `audio` background mode: be ready to explain it to App Review.
- **Files:** `Observables/FocusSoundPlayer.swift` (`FocusMusicLibrary`), `FocusSettings.swift`.

</details>

<a id="b-05"></a>
<details>
<summary><b>B-05 · Reminder chime every N minutes</b> — Focus · Done · P1</summary>

During a focus round a chime notification fires every N minutes ("1 hour of focus — Reading · 30 minutes left"). Setting: Off / 15 / 30 / 45 / 60 min, default **30**. Paused time doesn't count; pausing cancels pending chimes and resuming reschedules them. No chime in the last minute of a round or during breaks. Works locked or closed because it's a scheduled notification using the round's end sound.

- Limit: if the next round auto-starts while the app is closed, its chimes are scheduled the next time the app opens.

</details>

<a id="b-06"></a>
<details>
<summary><b>B-06 · Completion celebrations</b> — Habits · Done · P1</summary>

Finishing a habit for today shows a toast ("Nice work!") with the habit's icon, plus about 90 confetti pieces in the habit's colour, and a success haptic. Finishing the **last habit of the day** adds three firework bursts and "Every habit ticked off". Fires for yes/no, counted (reaching the target) and timed habits, on any tab; not for back-filled days or widget check-offs.

- Reduce Motion: toast only. VoiceOver reads the message. Never blocks taps.
- Switch: Settings → Appearance → Celebrations (`celebrations.enabled`). Debug: `-demoCelebration one` / `all`.
- **File:** `Screens/Celebration/CelebrationOverlay.swift`.

</details>

<a id="b-07"></a>
<details>
<summary><b>B-07 · Onboarding</b> — Onboarding · Done · P1</summary>

*(Was roadmap #8.)* A 4-step first-run tour: welcome → goals → starter habits → reminders. New users get it instead of the sample data; users who already have habits skip it. A Skip button on every step helps iCloud users on a second device. Replay: Settings → Show the welcome tour. Debug: `-showOnboarding YES`.

- **File:** `Screens/Onboarding/OnboardingView.swift` (also holds the shared `StarterHabit` list, see B-10).

</details>

<a id="b-08"></a>
<details>
<summary><b>B-08 · Unified Settings</b> — Settings · Done · P1</summary>

*(Was roadmap #9.)* One Settings screen for the whole app: Appearance (theme switch, celebrations), Reminders, Moods, Focus Timer, Your data (export), About (rate, share, welcome tour, version). Every entry point opens it on the right page: Home ⚙︎ (main page), Focus ⚙︎ (`startAt: .focus`), Mood and Reports 🔔 (`startAt: .reminders`). The sheet follows the chosen theme immediately.

- **To do:** set `AppLinks.privacyPolicy` once the policy is hosted; the "Privacy policy" row stays hidden until then (see F-51).
- **File:** `Screens/Settings/SettingsScreen.swift`.

</details>

<a id="b-09"></a>
<details>
<summary><b>B-09 · Export (CSV and JSON)</b> — Data · Done · P1</summary>

*(Was roadmap #11.)* Settings → Your data:

- **Spreadsheet (CSV):** one row per check-in (date, habit, category, value, target, status, notes). Values starting with `=`, `+`, `-` or `@` get a `'` prefix so spreadsheets can't run them as formulas.
- **Full backup (JSON):** habits and settings, check-ins, moods, focus sessions.
- Both open the share sheet (Files, Mail, AirDrop). Restore is not built yet (F-27).
- **File:** `Shared/DataExporter.swift`.

</details>

<a id="b-10"></a>
<details>
<summary><b>B-10 · Habit templates</b> — Habits · Done · P1</summary>

New Habit opens with a **"Start from a template"** row of 28 cards (Walk, Read, Drink water…). Tapping one fills name, category, type, target, unit, colour, icon and "When". Not shown when editing. The icon picker became a grid of 38 icons. Templates are shared with onboarding (`StarterHabit.all`). The old `HabitTemplate` SwiftData model is still unused (see F-10, F-59).

- **File:** `Screens/HabitScreenViews/AddHabitView.swift`.

</details>

<a id="b-11"></a>
<details>
<summary><b>B-11 · All habits + habit detail</b> — Habits · Done · P1</summary>

A collection and management screen (it used to be the Habits tab; now it opens from the stack button on the Habits tab as a sheet with Done).

- Summary strip (active habits, best streak, this week %), Active / Paused / Archived filter, search, group (category / none) and sort (my order, name, streak, completion, newest).
- Cards: icon tile, schedule, 7-day dots, current and best streak, 30-day %.
- Swipe right pause/resume; swipe left edit, archive, delete; long-press menu adds Duplicate. Delete asks first and offers "Archive instead". Drag to reorder (`Habit.sortOrder`). Empty states with starter habits. iPad split view.
- **Habit detail:** streak ring vs best, 6 stat tiles, 12-month heatmap, month calendar, recent notes, Pause / Archive / Duplicate / Delete.
- Paused and archived habits no longer send reminders. Resuming restarts the streak until F-02 exists.
- **Files:** `Screens/AllHabitScreen.swift`, `Screens/Habits/` (`HabitStats`, `HabitCollectionCard`, `HabitDetailScreen`).

</details>

<a id="b-12"></a>
<details>
<summary><b>B-12 · Day bands (Habits tab)</b> — Habits · Done · P1</summary>

The Habits tab shows today as coloured bands: **Morning** (yellow, sun), **Afternoon** (blue), **Evening** (navy, moon) and **Anytime** (neutral, only when used). A "Now, 14:20" pill marks the current band. Check off right in the band; timed habits have ▶ which opens the Focus timer set to that habit. Long-press a habit to edit.

- New **"When"** field (Anytime / Morning / Afternoon / Evening) on each habit, set in the form and by templates. Older habits fall back to their reminder time, else Anytime. Stored as the optional `Habit.timeOfDayRaw` (iCloud-safe).
- Colour palette still open: see F-62.
- **File:** `Screens/Habits/DayBandsScreen.swift`.

</details>

<a id="b-13"></a>
<details>
<summary><b>B-13 · Counted-habit layouts</b> — Habits · Done · P1</summary>

Counted habits pick a layout by target:

| Target | Layout |
| ------ | ------ |
| 1–8    | Tappable units: glasses for drinks, the habit's own icon otherwise |
| 9–30   | Segmented bar with large − / ＋ |
| > 30   | Progress bar with ＋1 / ＋5 / ＋10 chips and undo |

- Press and hold the "12 of 20 pages" count to type an exact amount. Logging past the goal is allowed.
- Drinks are detected by whole words in name/unit (water, coffee, tea, glass, cup, ml…) or a drop/cup icon, so "Team meeting" isn't a drink.
- Home rows: a met goal shows "132 min" (not "132 of 20 min"), labels never wrap, and the line drops the bar, then the streak, when space is short (`ViewThatFits`).

</details>

<a id="b-14"></a>
<details>
<summary><b>B-14 · Reports redesign</b> — Reports · Done · P1</summary>

A vertical tab rail (**Habits / Mood** × **Week / Month / Year**) in the theme's card colour, selected tabs filled with the accent; ‹ › steps through periods.

- **Habits Week:** "38 of 52 done so far", daily bars, Going well / Slipping cards.
- **Habits Month:** change vs last month, daily bars, 3 key numbers, each week with day pills and habit bars.
- **Habits Year:** "getting steadier" headline, 12 monthly bars, cards with the last 4 months.
- **Mood:** good / okay / low by mood score (4–5 / 3 / 1–2), dot plot or monthly bars, "What your good days have in common" (only habits with enough data, top 6), then the original **AI summary**, Summary, Mood trend, tags and notes for the chosen period.
- **Files:** `Screens/ReportScreenView/` (`ReportStats`, `WeekReportView`, `MonthReportView`, `MoodDaysReportView`, `YearReportView`). Debug: `-reportSection Mood -reportPeriod Month`.

</details>

<a id="b-15"></a>
<details>
<summary><b>B-15 · Floating Add button</b> — Home · Done · P1</summary>

Home's ＋ is a 58 pt round floating button at the bottom-right above the tab bar; ⚙︎ Settings moved to the top-right. The Home list has 72 pt extra bottom space so the last habit can scroll above the button. The old hourglass (Focus) button was removed: the Focus tab covers it.

- **File:** `Screens/DailyHabitsScreen.swift`.

</details>

<a id="b-16"></a>
<details>
<summary><b>B-16 · Liquid Notch tab bar</b> — Navigation · Done · P1</summary>

A custom tab bar (design "03 Liquid Notch") replaces the system one. The selected tab is a dark glass bubble sitting in a round notch cut into the bar's top edge. Switching **slides** the bubble and notch to the new tab while it **scales** down, then springs back; longer slides dip more. Bar 54 pt, about 8 pt above the screen bottom. Liquid Glass on iOS 26, frosted blur before.

- A page-coloured backdrop fades content out above the bar; every tab reserves room for it (`tabBarSpace`).
- Mini Focus timer docks above the bar (B-02). Reduce Motion: quick fade. Haptic on switch, VoiceOver names each tab.
- **Files:** `Screens/LiquidTabBar.swift`, wired in `Screens/MainTabView.swift`.

</details>

<a id="b-17"></a>
<details>
<summary><b>B-17 · Custom moods</b> — Moods · Done · P1</summary>

Users make their own moods: emoji, name, colour and a feeling (Positive / Neutral / Negative). Add from the mood picker's "＋ New mood" tile, edit with a long press, or manage in Settings → Moods.

- A logged day stores the built-in mood with the same feeling (so scores, weather and reports keep working) plus `customMoodID`, `customEmoji`, `customName`, `customColorHex`; screens use `Mood.displayEmoji` / `displayName` / `displayColor`.
- Editing a custom mood updates past days; deleting it keeps past days' emoji and name.
- **File:** `Screens/MoodScreenViews/CustomMoods.swift`.

</details>

<a id="b-18"></a>
<details>
<summary><b>B-18 · Corner theme switch</b> — Settings · Done · P1</summary>

Settings → Appearance shows a small preview card with a knob on a track bending around its top-right corner. Tap or drag it: the knob slides around the corner (spring, ~0.35 s), the sun turns into a moon, and the theme changes when the knob lands, for the whole app and the Settings sheet. "Match iPhone setting" keeps Automatic. Interruptible; Reduce Motion fades.

- **File:** `Screens/Settings/CornerThemeSwitch.swift`. Debug: `-demoThemeSwitch YES`, `-openSettings YES`.

</details>

<a id="b-19"></a>
<details>
<summary><b>B-19 · User guide (help.html + wiki)</b> — Docs · Done · P1</summary>

A self-contained user guide, `help.html` at the repo root (sidebar contents, dark mode, FAQ), ready to host next to the privacy policy. The same content exists as Markdown in `docs/wiki/` (10 pages: Getting started, Today, Habits, Focus timer, Moods, Reports, Widgets & Siri, Settings & data, FAQ).

- Keep it updated whenever a screen's names change.

</details>

<a id="f-01"></a>
<details>
<summary><b>F-01 · Check-in notes and mood</b> — Habits · Done · P1</summary>

**Done 2026-12-20.** Long-press a habit (Habits tab or Home) → **Add Note**: a sheet with a 5-step mood (😣 🙁 😐 🙂 😄) and a note. It never changes whether the day is done; clearing the day's progress keeps the note. Home rows show a small note icon; the habit detail page lists recent notes with their mood and has "Add a Note for Today". Notes and moods are in the CSV and JSON export. Check-in moods are separate from the daily mood log, so reports don't double-count. Files: `Screens/Habits/CheckInViews.swift` (`CheckInNoteSheet`, `CheckInMood`), `HabitActions.setContext`.

**Original plan:**

*(Was roadmap #5.)* Attach an optional note and/or mood to a single check-in. `HabitCompletion.notes` and `.mood` already exist but are never filled.

- **Scope:** long-press a check (or a small sheet) to add a note and a compact mood; show them in the habit detail's "Recent notes", reports and the JSON export.
- **Decide:** is a check-in mood separate from the daily mood? Reports must not double-count.
- **Accept when:** a note/mood can be added, edited and removed on today or a past day without changing completion; existing data and CloudKit stay compatible.

</details>

<a id="f-02"></a>
<details>
<summary><b>F-02 · Skip a day / vacation mode</b> — Habits · Done · P1</summary>

**Done 2026-12-20.** Long-press a habit → **Skip Today** / **Undo Skip**, or **Skip Several Days…** (also on the habit detail page) to skip every scheduled, not-done day in a date range. Skipped days don't break the streak, aren't counted as missed or as attempts, aren't due in reports (a "–" mark) or in the completion rate, are left blank in the heatmaps, and get no reminder; the widget doesn't show them either. Decision: skipped days are simply not due. Resuming a paused habit still restarts the streak (F-08). Files: `HabitActions.setSkipped` / `skipRange`, `SkipDaysSheet`.

**Original plan:**

*(Was roadmap #3.)* Mark a day or a range as intentionally skipped (illness, travel, rest) so streaks don't break. `CompletionStatus.skipped` exists; `HabitSkipping` is commented out.

- **Scope:** "Skip today" and "Skip date range" in the habit menu; skipped days shown distinctly in heatmaps; they count as neither missed nor done.
- **Decide:** do skipped days count toward weekly/monthly targets? How do they interact with the streak freeze?
- Also fixes "resuming a paused habit restarts its streak" (see F-08).
- **Accept when:** unit tests cover daily, weekly, monthly and custom schedules.

</details>

<a id="f-57"></a>
<details>
<summary><b>F-57 · Tags and tag filters</b> — Habits · Done · P1</summary>

**Done 2026-12-20.** New `Habit.tags` (optional list of strings, iCloud-safe). The habit form has a **Tags** section: type a tag (commas add several) or tap a suggestion (tags already in use plus Morning, Work, Health, Home, Fitness, Learning). Tags show on All habits cards and the habit detail page. The Habits tab and All habits get an **All · #Work · #Health** filter bar; All habits can also **group by tag**, and search matches tags. Tags are in the export. Decision: user-created tags with starter suggestions; the old `HabitTag` model stays unused. Not done: tag filters on Home and in Reports.

**Original plan:**

*(Was roadmap #2.)* Label habits (Morning, Work, Health) and filter or group Home, Habits and Reports by tag. `HabitTag` exists with no UI. Decide between user-created and starter tags, show tags on cards and details, and whether reports get tag analytics.

</details>

</details>

<details>
<summary><b>P2: retention</b> (22 items)</summary>

<a id="f-03"></a>
<details>
<summary><b>F-03 · Check-in history editing</b> — Habits · Candidate · P2</summary>

A calendar or list to add, edit or remove a past day's check-in (back-filling after travel). Every write must go through one domain service so counters and streaks stay correct (audit H-02).

</details>

<a id="f-04"></a>
<details>
<summary><b>F-04 · Adaptive schedules</b> — Habits · Candidate · P2</summary>

Every N days, every N weeks, "last day of the month", weekdays / weekends only, start-date-relative schedules. `HabitFrequency` today is daily / weekly / monthly / custom weekdays. Extend the model deliberately, migrate `customFrequencyDays`, and never silently treat an unsupported frequency as daily.

</details>

<a id="f-05"></a>
<details>
<summary><b>F-05 · Checklist habit type</b> — Habits · Candidate · P2</summary>

*(Was roadmap #6.)* A habit made of sub-steps ("Morning routine": bed, stretch, plan, brush teeth). `HabitType.checklist` exists but behaves like the other types. Needs a child-step model or completion sub-values, a progress display, a widget summary and report rules; plan the SwiftData/CloudKit migration.

</details>

<a id="f-07"></a>
<details>
<summary><b>F-07 · Habit stacking / routines</b> — Habits · Deferred · P2</summary>

*(Was roadmap #20.)* "After I make coffee → stretch 5 min": finishing one habit prompts the next. Start as a simple ordered routine group, then add trigger automation. Needs clear scheduling and notification rules. Strong retention feature.

</details>

<a id="f-08"></a>
<details>
<summary><b>F-08 · Pause with preserved streak</b> — Habits · Candidate · P2</summary>

Pause a habit for a chosen period without breaking the streak. Extends F-02. Today's decision is "paused days count as missed"; change it only with clear copy and report behaviour.

</details>

<a id="f-16"></a>
<details>
<summary><b>F-16 · Streak and mood widgets</b> — Widgets · Done · P2</summary>

**Done 2026-12-21.** Four widgets besides Today's Habits: Mood Weather (one-tap logging), Habit Streak (choose the habit), This Week, and Focus (starts the timer on a timed habit through `habittracking://focus?habit=<id>`). Also fixed: active habits were fetched with an enum predicate that throws before iOS 27, which left Today's Habits empty and broke habit reminders, streak refresh and Siri; everything now uses `HabitActions.activeHabits(in:)`.

**Original plan:**

*(Was roadmap #14.)* Small / medium widgets for best streak, week completion or today's mood. Only Today's Habits exists now. Reuse `TodaySnapshot` loading and reload all timelines after writes.

</details>

<a id="f-17"></a>
<details>
<summary><b>F-17 · Focus timer widget / Lock Screen accessory</b> — Widgets · Candidate · P2</summary>

Lock Screen accessory widgets showing the current round with Pause / Resume / End where iOS allows. The Live Activity (B-02) and Control Center control exist; don't duplicate timer state.

</details>

<a id="f-18"></a>
<details>
<summary><b>F-18 · More App Intents and Shortcuts</b> — Integrations · Candidate · P2</summary>

Skip today, add a note, update a count, ask for a streak, start Focus with a duration or habit. Existing intents cover logging a habit, mood, progress and Focus.

</details>

<a id="f-20"></a>
<details>
<summary><b>F-20 · Live Activity redesign + session intention</b> — Focus · Candidate · P2</summary>

*(Was backlog #5, from the design mockup.)* A progress ring with "3/4" in the middle instead of the dial picture, a "ROUND · DEEP FOCUS" label and the time, and an **intention** line ("Outline chapter 3 of the thesis") under it. Needs an optional "What are you working on?" field before starting, stored on the session and in `FocusRecord`. Restyle the existing Pause (filled) / End (outlined) buttons to match.

</details>

<a id="f-22"></a>
<details>
<summary><b>F-22 · Share cards</b> — Reports · Candidate · P2</summary>

*(Was backlog #2 / roadmap #17.)* After a session or each week, render an image card ("1h 15m focused · 12-day streak") with `ImageRenderer`, styled like the Flow design (F-60), and share it with `ShareLink`. No server; free word of mouth and the first step toward friends comparing progress. Offer a privacy-safe version without mood notes and an accessible text alternative.

</details>

<a id="f-23"></a>
<details>
<summary><b>F-23 · Year in review</b> — Reports · Candidate · P2</summary>

*(Was roadmap #22.)* A December recap: total completions, longest streak, best month, mood trend, top habit, shareable via F-22. Make it available on demand, not only in December.

</details>

<a id="f-26"></a>
<details>
<summary><b>F-26 · Deeper habit-mood correlations</b> — Reports · Candidate · P2</summary>

Show which habits, tags or time bands go with better mood days, building on "What your good days have in common" (B-14) and `MoodInsights`. Always say "based on N days" and avoid causal claims.

</details>

<a id="f-30"></a>
<details>
<summary><b>F-30 · Milestones and badges</b> — Motivation · Candidate · P2</summary>

*(Was roadmap #4.)* Celebrate 7 / 30 / 100 / 365-day streaks and other milestones with `CelebrationOverlay` (B-06). `HabitMilestone` is commented out; store earned badges locally and make them VoiceOver-friendly.

</details>

<a id="f-31"></a>
<details>
<summary><b>F-31 · Weekly recap card and notification</b> — Motivation · Candidate · P2</summary>

The weekly recap notification exists. Make it richer (streak, best habit, mood) and open a recap screen with a shareable summary (F-22).

</details>

<a id="f-36"></a>
<details>
<summary><b>F-36 · Apple Health auto-completion</b> — Integrations · Candidate · P2</summary>

*(Was roadmap #12.)* Complete habits from steps, workouts, sleep, mindful minutes or water ("Steps ≥ 8,000"). Read-only HealthKit first; per-habit mapping UI that explains what is read; manual logging still works if denied; Health-based completions marked and never double-counted. Needs the HealthKit entitlement, purpose strings and a privacy label update.

</details>

<a id="f-41"></a>
<details>
<summary><b>F-41 · On-device weekly coach</b> — AI · Candidate · P2</summary>

*(Was roadmap #16.)* A weekly habit + mood review with one small next step, extending `MoodAISummaryCard` (Foundation Models, iOS 26, on device only). Prompt from counts, best streak, mood trend and tags, never raw notes unless enabled. No medical claims; works in airplane mode; labelled "written on device"; cached per data snapshot.

</details>

<a id="f-49"></a>
<details>
<summary><b>F-49 · Sync status and troubleshooting</b> — Privacy · Candidate · P2</summary>

Show the iCloud account and sync status, the last successful save, and a safe diagnostic export (no personal notes). Pairs with the launch-recovery fix (A-01).

</details>

<a id="f-50"></a>
<details>
<summary><b>F-50 · Temp export cleanup</b> — Privacy · Candidate · P2</summary>

Delete the temporary CSV/JSON files after sharing finishes so private data doesn't linger in the temp folder. Small.

</details>

<a id="f-52"></a>
<details>
<summary><b>F-52 · Dynamic Type and VoiceOver pass</b> — Accessibility · Candidate · P2</summary>

*(Was roadmap #24.)* About 99 fixed `.system(size:)` fonts; move to text styles or `@ScaledMetric`, add summaries and labels for charts, heatmaps and dense report rows, and test at accessibility sizes.

</details>

<a id="f-53"></a>
<details>
<summary><b>F-53 · Localization</b> — Accessibility · Candidate · P2</summary>

*(Was roadmap #24.)* Turkish, Spanish, German… with String Catalogs. All strings are English literals today in views, widgets, notifications and App Intents. Each language opens a new App Store market.

</details>

<a id="f-62"></a>
<details>
<summary><b>F-62 · Day-band colour palette</b> — Design · Decision pending · P2</summary>

Three palettes were proposed for B-12; the current one is yellow / blue / navy / beige.

- **A. "Sky through the day" (recommended):** gradients that continue band to band: Morning `#FFE3B3 → #FFC98B` (dawn), Afternoon `#FFC98B → #9FD3EE`, Evening `#6B5A9E → #1C1F3B` (dusk into night), Anytime sage `#E3ECDD`. The sun sits lower in Morning, the moon rises in Evening, the Now pill takes the band's colour.
- **B. "Warm paper":** butter `#F6D98B`, soft terracotta `#F2B48C`, the app's ink `#2B2620`, paper `#EFE7DA` with a dashed outline.
- **C. "Bold & clear":** sunflower `#FFCB47`, teal `#4DB6AC`, indigo `#3D2C8D`, off-white `#F2EDE4`.
- Any option: dim Morning / Afternoon / Anytime ~15% in dark mode and darken their text.

</details>

<a id="f-69"></a>
<details>
<summary><b>F-69 · Time sheet VoiceOver labels</b> — Accessibility · Planned · P2</summary>

In `TimeEntrySheet` (`FocusScreen.swift`) the wheels are labelled "h", "min" and "s", so VoiceOver reads "h". Use "Hours", "Minutes", "Seconds". A few minutes of work.

</details>

</details>

<details>
<summary><b>P3: later / standing out</b> (37 items)</summary>

<a id="f-06"></a>
<details>
<summary><b>F-06 · Streak habit type</b> — Habits · Idea · P3</summary>

*(Was roadmap #6.)* `HabitType.streak` exists. Decide how it differs from a yes/no habit that already tracks streaks (e.g. a consecutive-day target with milestone emphasis) before building, to avoid duplicating streak logic.

</details>

<a id="f-09"></a>
<details>
<summary><b>F-09 · Bulk habit actions</b> — Habits · Idea · P3</summary>

Select several habits in All habits to pause, archive, tag or delete at once. Reuse the `HabitManagement` actions from B-11.

</details>

<a id="f-10"></a>
<details>
<summary><b>F-10 · Save a habit as a template</b> — Habits · Idea · P3</summary>

Save your own habit as a reusable template (duplicate already exists). The unused `HabitTemplate` model could back a local custom-template store shown next to the 28 built-in templates (B-10).

</details>

<a id="f-13"></a>
<details>
<summary><b>F-13 · Quiet hours and reminder summary</b> — Reminders · Idea · P3</summary>

A window in Settings → Reminders that silences or batches reminders (mood and weekly recap included).

</details>

<a id="f-14"></a>
<details>
<summary><b>F-14 · Location or context reminders</b> — Reminders · Deferred · P3</summary>

"Remind me at the gym / when I leave home". Needs Core Location region monitoring (often "Always" permission) with privacy and battery cost. Only with strong demand; Shortcuts recipes (F-39) may cover it without in-app location.

</details>

<a id="f-15"></a>
<details>
<summary><b>F-15 · Reminder delivery diagnostics</b> — Reminders · Idea · P3</summary>

A small panel explaining why a reminder didn't fire: permission denied, Focus mode, notification budget reached. Cuts support questions.

</details>

<a id="f-19"></a>
<details>
<summary><b>F-19 · Spotlight and Siri suggestions</b> — Integrations · Deferred · P3</summary>

*(Was roadmap #23.)* Index habits with Core Spotlight and donate intents so Siri suggests "Log water" at the usual time. Never index mood notes or journal text.

</details>

<a id="f-21"></a>
<details>
<summary><b>F-21 · "Done today" summary widget</b> — Widgets · Idea · P3</summary>

A medium widget with today's mood, habits left and the next reminder. Widgets stay read-mostly; all writes go through intents.

</details>

<a id="f-24"></a>
<details>
<summary><b>F-24 · Custom date-range reports</b> — Reports · Idea · P3</summary>

Pick any start and end date and compare with the previous period. Needs `ReportRange` for arbitrary ranges and tests around week/month boundaries.

</details>

<a id="f-25"></a>
<details>
<summary><b>F-25 · Report export as PDF or image</b> — Reports · Idea · P3</summary>

Save or share a whole report as PDF / PNG with native rendering (`ImageRenderer`), no PDF SDK.

</details>

<a id="f-28"></a>
<details>
<summary><b>F-28 · CSV import</b> — Data · Deferred · P3</summary>

Import history from a spreadsheet (migrating from other apps) with column mapping and duplicate handling. After F-27.

</details>

<a id="f-29"></a>
<details>
<summary><b>F-29 · Scheduled automatic local backup</b> — Data · Idea · P3</summary>

Periodically write an export to Files / iCloud Drive with the user's permission. User-controlled and transparent; not a substitute for CloudKit sync.

</details>

<a id="f-32"></a>
<details>
<summary><b>F-32 · Optional challenges</b> — Motivation · Deferred · P3</summary>

7- or 21-day challenges built from templates ("Drink water every day"), reusing starter habits and milestones. Avoid guilt-based streak pressure.

</details>

<a id="f-33"></a>
<details>
<summary><b>F-33 · Focus together (SharePlay)</b> — Social · Candidate · P3</summary>

*(Was backlog #3 / roadmap #18.)* In a FaceTime call or Messages chat, everyone's timer runs in sync, breaks included, so friends can "race" live. `GroupActivities` with a `FocusTogetherActivity`; send start / pause / end plus the shared end time, and each device runs its own `FocusSession`. No accounts, moderation or server.

</details>

<a id="f-34"></a>
<details>
<summary><b>F-34 · Groups, compare & race</b> — Social · Deferred · P3</summary>

*(Was backlog #6.)* Persistent friend groups, weekly leaderboards, comparisons. Only after F-22 and F-33 show demand.

- **Needs:** accounts and a server (CloudKit `CKShare` hand-written, or Firebase / Supabase); in-app account deletion (guideline 5.1.1(v)); report and block for shared content (guideline 1.2), a must if photos are shared; updated privacy policy and labels; opt-in sharing of totals, not raw history.
- **Anti-cheating:** nothing stops someone leaving the timer running; a start-of-session "proof photo" or activity check would help.

</details>

<a id="f-35"></a>
<details>
<summary><b>F-35 · Accountability partner (local)</b> — Social · Deferred · P3</summary>

Share a read-only weekly summary card with one partner, user-initiated. A server-free step before full social features.

</details>

<a id="f-37"></a>
<details>
<summary><b>F-37 · Apple Watch app</b> — Integrations · Deferred · P3</summary>

*(Was roadmap #13.)* Check off habits and run Focus from the wrist, with complications and Smart Stack widgets. Large; share model/store code, no second source of truth. Start with a simple Today list and one complication.

</details>

<a id="f-38"></a>
<details>
<summary><b>F-38 · Extend the Focus filter</b> — Integrations · Idea · P3</summary>

The Focus filter exists (B-03). Extend it only if it stays understandable, e.g. a chosen habit or duration per Focus mode. Document that apps can't turn a system Focus on.

</details>

<a id="f-39"></a>
<details>
<summary><b>F-39 · Shortcuts automation recipes</b> — Integrations · Idea · P3</summary>

Ready-made shortcuts ("When I arrive at the gym, log workout") documented in the guide, instead of in-app location permission.

</details>

<a id="f-40"></a>
<details>
<summary><b>F-40 · iPad enhancements</b> — Design · Idea · P3</summary>

Better split view for habits and detail, keyboard shortcuts, a large-screen report layout. Don't fork the data model per size class.

</details>

<a id="f-42"></a>
<details>
<summary><b>F-42 · Habit plan generator</b> — AI · Deferred · P3</summary>

Turn a goal ("sleep better") into 2–3 starter habits with schedules and reminders. On-device model or a deterministic template system; the user always confirms before habits are created.

</details>

<a id="f-43"></a>
<details>
<summary><b>F-43 · Smart rescheduling suggestions</b> — AI · Deferred · P3</summary>

Suggest moving a habit to a time or day that matches past completions. Needs enough data and a clear explanation; never changes schedules or streaks silently.

</details>

<a id="f-44"></a>
<details>
<summary><b>F-44 · Guided reflection prompts</b> — AI · Idea · P3</summary>

Optional, skippable journaling prompts after check-ins or on low-mood days. Notes stay on device / private iCloud.

</details>

<a id="f-45"></a>
<details>
<summary><b>F-45 · Natural-language check-ins</b> — AI · Deferred · P3</summary>

"I drank 5 glasses and felt tired" parsed into a completion and a mood, with a confirmation step. Only after F-01 is stable.

</details>

<a id="f-47"></a>
<details>
<summary><b>F-47 · Face ID / passcode lock</b> — Privacy · Idea · P3</summary>

Optional biometric lock for the app or the mood/notes screens (LocalAuthentication), with fallback and lock timing.

</details>

<a id="f-48"></a>
<details>
<summary><b>F-48 · Hide sensitive details on widgets</b> — Privacy · Idea · P3</summary>

A "Hide sensitive details" setting so widgets and Live Activities don't show mood or habit names on shared devices or the Lock Screen.

</details>

<a id="f-54"></a>
<details>
<summary><b>F-54 · Colour-blind-safe patterns</b> — Accessibility · Idea · P3</summary>

Pair mood and habit colours with shapes, icons or patterns so charts and heatmaps work without colour.

</details>

<a id="f-55"></a>
<details>
<summary><b>F-55 · Photo background for Focus</b> — Focus · Candidate · P3</summary>

*(Was backlog #1 / roadmap #19.)* Take or pick a photo as the Focus background.

- **Pick:** `PhotosPicker` (no permission prompt). **Take:** camera, needs `NSCameraUsageDescription`.
- Shrink to ~1500 px, save as JPEG in Application Support, store the file name in `FocusSettings`.
- Show it **blurred and darkened** (blur ~20, black overlay ~45%) so the dial stays readable.
- Setting: focus, breaks or both (the break screen suits it best); "Remove photo".
- The Live Activity can show at most a small thumbnail.
- **Open question:** focus, breaks or both by default?

</details>

<a id="f-56"></a>
<details>
<summary><b>F-56 · Custom accent colour</b> — Design · Deferred · P3</summary>

Let users pick an accent beyond light / dark / system. The tint currently follows today's mood, so avoid conflicting with mood colours and keep contrast.

</details>

<a id="f-60"></a>
<details>
<summary><b>F-60 · "Flow" Focus stats redesign</b> — Focus · Idea · P3</summary>

*(Was backlog #4, from the design mockup.)* Restyle `FocusStatsScreen`: a large "1h 15m" focused today, "3 rounds closed" and a streak badge; a day arc (06 → 24) with a dot per session and a "now" marker; this week's bars with today highlighted and the week total; a recent sessions list (time, note or habit, minutes).

</details>

<a id="f-61"></a>
<details>
<summary><b>F-61 · Screen Time link</b> — Integrations · Deferred · P3</summary>

*(Was roadmap #21.)* Count less phone time as a habit, or block distracting apps during a Focus round, with FamilyControls / DeviceActivity. Needs Apple's Family Controls entitlement approval and a careful privacy review. Very attractive but the hardest item here.

</details>

<a id="f-63"></a>
<details>
<summary><b>F-63 · Saved music link</b> — Focus · Idea · P3</summary>

Store a YouTube / Spotify / Apple Music link; ▶ opens it in that app while Habitizer's timer runs. Small. (YouTube can't play in the background inside the app; see X-02.)

</details>

<a id="f-65"></a>
<details>
<summary><b>F-65 · Apple Music via MusicKit</b> — Focus · Idea · P3</summary>

Pick a playlist on the Focus screen and play it in the background. Needs the MusicKit capability, and each user needs an Apple Music subscription. Songs from the Music app can't be imported as files (copy protection).

</details>

<a id="f-66"></a>
<details>
<summary><b>F-66 · Calm sounds and break sounds</b> — Focus · Deferred · P3</summary>

Generated ambient sounds (pad, ocean, fireplace) and sound during breaks. Note the decision to remove built-in noise (X-03): revisit only with a new decision.

</details>

<a id="f-67"></a>
<details>
<summary><b>F-67 · Imported music in the Files app</b> — Focus · Idea · P3</summary>

Move `FocusMusic` to Documents and turn on file sharing so it appears under Files → On My iPhone → Habitizer → Focus Music, and users can drop MP3s in directly.

</details>

<a id="f-68"></a>
<details>
<summary><b>F-68 · Exclude imported music from backups</b> — Focus · Idea · P3</summary>

Mark `FocusMusic` "exclude from backup" to save the user's iCloud backup space; they'd re-import after restoring a phone.

</details>

<a id="f-70"></a>
<details>
<summary><b>F-70 · Rename "round" to "orbit"</b> — Focus · Idea · P3</summary>

The design mockups say "orbit"; the app says "round" everywhere. Optional wording change across Focus, Live Activity and the guide.

</details>

</details>

<details>
<summary><b>P4: paid-tier extras</b> (1 item)</summary>

<a id="f-64"></a>
<details>
<summary><b>F-64 · Bundled royalty-free tracks</b> — Focus · Idea · P4</summary>

Lo-fi, piano and nature tracks shipped with the app, playable locked and offline. Needs licensed royalty-free audio. Was meant as a Premium perk (F-58), so it waits with the paywall; it could also ship free.

</details>

</details>

<details>
<summary><b>P5: paid version</b> (1 item)</summary>

<a id="f-58"></a>
<details>
<summary><b>F-58 · Premium paywall</b> — Monetization · Deferred · P5</summary>

*(Was roadmap #10.)* **Not planned for the near future: Habitizer stays free.** Kept here in case a paid tier comes later. The app has no in-app purchases. Possible plan: StoreKit 2 `SubscriptionStoreView`, about **\$2.99 / month**, **\$19.99 / year**, **\$39.99 lifetime**, 7-day free trial.

- **Free:** up to 5 habits, the basic timer, day bands, reports.
- **Premium candidates:** unlimited habits, Pomodoro cycles, imported music and bundled tracks (F-64), Lock Screen controls, Focus stats, photo backgrounds (F-55), the 12-month heatmap and per-habit insights, extra widgets.
- **Never paywall** export, delete-all or privacy controls.
- Needs restore purchases, a paywall entry in Settings, and App Store Connect products.

</details>

</details>

<details>
<summary><b>Turned down</b> (5 items)</summary>

<a id="x-01"></a>
<details>
<summary><b>X-01 · Round ＋ tab beside the tab bar</b> — Navigation · Turned down · —</summary>

Tried with the Liquid Glass tab bar: with 5 tabs iOS counted it as a 6th tab and moved Reports into "More". Adding stays on Home's floating ＋ (B-15) and the Habits ＋.

</details>

<a id="x-02"></a>
<details>
<summary><b>X-02 · Embedded YouTube player for focus music</b> — Focus · Turned down · —</summary>

YouTube's terms only allow the official visible player, which stops when the screen locks, and App Review rejects background YouTube playback (guideline 5.2.3). A saved link (F-63) is the allowed alternative.

</details>

<a id="x-03"></a>
<details>
<summary><b>X-03 · Built-in noise sounds</b> — Focus · Turned down · —</summary>

White noise, Soft rain and Deep rumble were built, then removed on request; background sound is the user's own music only (B-04).

</details>

<a id="x-04"></a>
<details>
<summary><b>X-04 · Wheel-picker extras</b> — Focus · Turned down · —</summary>

A circular mask over wheel pickers, a "Now" button and stepper buttons in the time sheet: redundant or wrong for a duration picker. The dial (B-01) is the circular input.

</details>

<a id="x-05"></a>
<details>
<summary><b>X-05 · Calendar & events widget</b> — Widgets · Turned down · —</summary>

Built on 2026-12-16 by mistake and removed: the events screen belonged to the HomeSync project, not Habitizer.

</details>

</details>

---

## Decided

- **Habitizer stays free for the near future** (2026-12-20). No paywall; paid-only ideas are P4 / P5.
- **Custom tab bar, not the system one.** The Liquid Notch bar draws the notch and bubble itself; the system bar is hidden on every tab. Icons only (no labels), VoiceOver still reads names. A 6th tab doesn't fit: iOS moved Reports into "More" when a round "+" tab was tried, so adding stays on the Home and Habits + buttons.
- **Habits tab = today's day bands** (changed 2026-12-18; was the management screen). Management lives under **All habits** (stack button on the Habits tab). Home stays the list view of today.
- **Glasses only for drinks** in counted habits; other habits use their own icon, and big targets use a bar (see C).
- **Reports count good / okay / low days by mood score** (4–5 / 3 / 1–2) everywhere, so the new header and the original Summary card always agree.
- **A calendar & events widget was built and then removed** (2026-12-16): it belonged in the HomeSync project, not Habitizer.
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
- `Screens/Habits/DayBandsScreen.swift`: the Habits tab (day bands); `Screens/AllHabitScreen.swift`: All habits (sheet from the Habits tab)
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

## Build health (2026-12-20)

- Clean build of the app and the widget extension: **0 errors, 0 warnings**.
- App and widget are both **4.3.2**. The widget fell behind twice (3.4.0, then 4.1.0) and App Store Connect rejects mismatched versions: **keep `MARKETING_VERSION` the same on both targets** when bumping the version.
- Fixed: paused/archived habits still sent reminders (`NotificationManager` now skips them).
- "No such module 'SwiftData'" and similar red errors in Xcode's editor are indexing noise, not real errors: the build succeeds. If they stick, delete DerivedData and reopen the project.

## Docs and web pages

- `index.html`: public privacy policy (root). `help.html`: public user guide
  (root). Both are self-contained; host them together.
- `docs/PRIVACY_IOS.md`: App Store privacy answers, privacy manifests,
  permissions, capabilities, App Review notes, pre-release checklist.
- `docs/wiki/`: the user guide as Markdown pages.

## Debug launch arguments (Debug builds only)

| Argument                                  | Does                                                       |
| ----------------------------------------- | ---------------------------------------------------------- |
| `-startTab N`                             | Opens a tab (0 Home, 1 Habits, 2 Mood, 3 Reports, 4 Focus) |
| `-showOnboarding YES`                     | Shows the welcome tour even when habits exist              |
| `-openSettings YES`                       | Opens Settings at launch                                   |
| `-demoThemeSwitch YES`                    | Flips the theme switch every 2 s                           |
| `-demoCelebration one` / `all`            | Plays a sample celebration                                 |
| `-reportSection Mood -reportPeriod Month` | Opens a report                                             |
| `-debugSeedMoods 60`                      | Fills the last 60 days with sample moods                   |
| `-debugLogMood happy -debugMoodNote "…"`  | Logs today's mood                                          |
| `-app.appearance light` / `dark`          | Forces the theme (overrides the in-app switch)             |
