# UI Improvements: Habitizer (HabitTracking)

**Created:** 2026-12-20
**App version:** 4.3.2
**Scope:** UI and UX only. No data-model, backend, or App Store scope changes.
**Companion documents:** `docs/FEATURE_NOTES.md`, `docs/POSSIBLE_NEW_FEATURES.md`, `docs/APP_AUDIT_REPORT.md`

This document lists UI improvements found in the current working tree. Line
numbers may drift as the code changes. The original audit's visible
`fsadfasdfs` placeholder finding is already fixed in the current tree; the
remaining findings below were re-checked against the live views.

Priority: **P0** visible defect or release blocker · **P1** important usability
or accessibility · **P2** polish and consistency.

---

## Priority summary

| ID    | Improvement                                      | Priority | Effort | Area                  |
| ----- | ------------------------------------------------ | :------: | :----: | --------------------- |
| UI-01 | Home weekly-habit duplication and delete bug     |    P0    | Small–Medium | Home            |
| UI-02 | Mood calendar weekday alignment                  |    P0    | Small  | Mood                  |
| UI-03 | Day-band dark-mode contrast                      |    P0    | Small  | Habits                |
| UI-04 | Add Habit save validation and error feedback     |    P0    | Small  | Forms                 |
| UI-05 | Onboarding replay exit path                      |    P0    | Small  | Onboarding            |
| UI-06 | Dynamic Type across custom layouts               |    P1    | Medium | App-wide              |
| UI-07 | 44 pt minimum tap targets                        |    P1    | Small–Medium | App-wide        |
| UI-08 | Contrast-safe text and accent system             |    P1    | Medium | App-wide              |
| UI-09 | Complete Reduce Motion coverage                  |    P1    | Small–Medium | Motion          |
| UI-10 | Chart and heatmap accessibility                  |    P1    | Medium | Reports               |
| UI-11 | Confirmation and feedback for destructive actions |   P1    | Small–Medium | App-wide        |
| UI-12 | Report charts follow the selected range          |    P1    | Medium | Reports               |
| UI-13 | Date navigation and label clarity                |    P2    | Small  | Home, Mood, Reports   |
| UI-14 | Shared design system and iPad layout             |    P2    | Large  | App-wide              |
| UI-15 | Localization and date formatting                 |    P2    | Medium–Large | App-wide       |

---

## P0: Fix first

### UI-01 — Home weekly-habit duplication and delete bug

**Problem:** Weekly habits appear in both the "This week" section and the
"To do" / "Completed" sections. Swipe-delete rebuilds a separate combined array,
so the deleted row may not be the row the user swiped.

**Evidence:**

- `HabitTracking/Screens/DailyHabitsScreen.swift:44-53` includes `.weekly` habits
  in `habitsForSelectedDate`.
- `HabitTracking/Screens/DailyHabitsScreen.swift:178-210` renders the weekly
  section and then the day sections from that same list.
- `HabitTracking/Screens/DailyHabitsScreen.swift:538-551` rebuilds
  `incomplete + completed + weekly` for deletion offsets.

**Suggested fix:** Exclude `.weekly` from `habitsForSelectedDate` and keep the
weekly list separate. Switch the sections to item-based deletion
(`ForEach(..., onDelete:)` with an ID lookup) and add confirmation or undo for
deleting a whole habit.

**Done when:** A weekly habit appears once on Home, and deleting a row always
removes that habit.

### UI-02 — Mood calendar weekday alignment

**Problem:** The weekday header is hardcoded Sunday-first, while the leading
padding is computed Monday-first. Most months show day numbers under the wrong
weekday.

**Evidence:**

- `HabitTracking/Screens/MoodScreenViews/MonthlyMoodCalendarView.swift:88`
  hardcodes `["S", "M", "T", "W", "T", "F", "S"]`.
- `HabitTracking/Screens/MoodScreenViews/MonthlyMoodCalendarView.swift:185-186`
  uses `(firstDayOfMonth + 5) % 7`, which is Monday-first.

**Suggested fix:** Derive symbols from
`calendar.veryShortStandaloneWeekdaySymbols` rotated by `calendar.firstWeekday`,
and compute leading days with
`(firstWeekday - calendar.firstWeekday + 7) % 7`. Match the approach already
used by `MonthHeatmap` in `HabitTracking/Screens/Habits/HabitDetailScreen.swift:318-319`.

**Done when:** The header and grid align for every first weekday and locale.

### UI-03 — Day-band dark-mode contrast

**Problem:** The day-bands header and tag filter use a dark navy ink on the dark
paper background, so the date and controls nearly disappear in dark mode.

**Evidence:**

- `HabitTracking/Screens/Habits/DayBandsScreen.swift:125-128` passes
  `DayBand.navy` into the tag filter and uses it as the foreground style.
- `HabitTracking/Screens/Habits/DayBandsScreen.swift:198` defines the navy as
  `Color(red: 0.11, green: 0.13, blue: 0.25)`.
- `HabitTracking/Models/Extensions/Color+Ext.swift:635-639` uses `#161412` for
  dark paper.

**Suggested fix:** Use `Color.textPrimary(for:)` or an `AppTheme` token for
header text and controls. Keep band-specific colors for the band surfaces, not
for small text on the page background.

**Done when:** Header text and controls meet contrast requirements in both
themes.

### UI-04 — Add Habit save validation and error feedback

**Problem:** The Save button is disabled for whitespace-only names with no
explanation. Update failures only print, new-habit saves use `try?`, and the
sheet dismisses even when saving fails, so the user loses input.

**Evidence:**

- `HabitTracking/Screens/HabitScreenViews/AddHabitView.swift:241` disables Save
  on `name.isEmpty` only.
- `HabitTracking/Screens/HabitScreenViews/AddHabitView.swift:488-491` prints an
  update error.
- `HabitTracking/Screens/HabitScreenViews/AddHabitView.swift:513` uses `try?`
  for a new habit.
- `HabitTracking/Screens/HabitScreenViews/AddHabitView.swift:519` always calls
  `dismiss()`.

**Suggested fix:** Trim the name, show inline validation, and explain why Save
is disabled. On save failure, show an alert and keep the sheet open. Add a
success toast or return to the new habit after saving.

**Done when:** Invalid or failed saves never discard the user's input silently.

### UI-05 — Onboarding replay exit path

**Problem:** The onboarding cover cannot be dismissed interactively, and Skip
appears only after the welcome step. A user replaying the tour from Settings
must complete all four steps to leave.

**Evidence:**

- `HabitTracking/Screens/Onboarding/OnboardingView.swift:127` always applies
  `.interactiveDismissDisabled()`.
- `HabitTracking/Screens/Onboarding/OnboardingView.swift:146-150` shows Skip
  only when `step != .welcome`.
- `HabitTracking/Screens/Settings/SettingsScreen.swift:147-149` reopens the tour
  by resetting the completed flag.

**Suggested fix:** Pass an `isReplay` flag or detect existing habits. On replay,
show Close/Skip on every step and allow interactive dismissal. Keep the strict
flow only for true first-run.

**Done when:** Replaying the tour can be exited immediately from any step.

---

## P1: Usability and accessibility

### UI-06 — Dynamic Type across custom layouts

**Problem:** About 96 fixed `.font(.system(size:))` calls and many fixed frames
prevent text and controls from scaling. Dense screens can clip or overlap at
accessibility sizes.

**Evidence:**

- `HabitTracking/Screens/LiquidTabBar.swift:129,193`
- `HabitTracking/Screens/Focus/FocusDialView.swift:103,337`
- `HabitTracking/Screens/Habits/DayBandsScreen.swift:199,423,452,462,523`
- `HabitTracking/Screens/HabitScreenViews/DayCardView.swift:55,184`
- `HabitTracking/Screens/ReportScreenView/WeekReportView.swift:77,199`
- `HabitTracking/Screens/Onboarding/OnboardingView.swift:223-249` is not
  scrollable.

**Suggested fix:** Replace custom sizes with semantic styles such as
`.system(.title2, design: .serif)` and use `@ScaledMetric` for dial, ring, icon,
and calendar geometry. Wrap onboarding, break, and goal content in `ScrollView`.
Use `ViewThatFits` or vertical stacks for chip rows and two-button layouts.

**Done when:** Every screen remains usable at the largest accessibility text
size without clipped or overlapping content.

### UI-07 — 44 pt minimum tap targets

**Problem:** Several controls are smaller than the 44×44 pt minimum.

**Evidence:**

- `HabitTracking/Screens/LiquidTabBar.swift:339` — Focus mini-bar pause is
  36×36.
- `HabitTracking/Screens/ReportScreen.swift:204` — period step buttons are
  36×36.
- `HabitTracking/Screens/HabitScreenViews/WeeklyHabitRowView.swift:93` — day
  circles are 36×36.
- `HabitTracking/Screens/HabitScreenViews/AddHabitView.swift:203,264,335` —
  swatches and icon cells are 32–40 pt.

**Suggested fix:** Apply `.frame(minWidth: 44, minHeight: 44)` to the tappable
area (not necessarily the visible glyph) and keep
`.contentShape(Rectangle())`. For dense rows, enlarge the row container's hit
area instead of every circle.

**Done when:** All interactive controls have at least a 44 pt hit area.

### UI-08 — Contrast-safe text and accent system

**Problem:** Several foreground/background pairs fail contrast, especially
white on orange/yellow and tertiary text on paper. Habit-tinted labels can also
fail for light inks.

**Evidence:**

- `HabitTracking/Screens/Onboarding/OnboardingView.swift:284` — white on orange.
- `HabitTracking/Screens/ReportScreen.swift:351` — white on the accent rail.
- `HabitTracking/Models/Extensions/Color+Ext.swift:371-377` — tertiary text is
  `#9A9184` on `#F8F3EA` (about 2.8:1).
- `HabitTracking/Screens/Habits/HabitDetailScreen.swift:349-363` — white day
  numbers on light calendar fills.

**Suggested fix:** Add a contrast-safe helper such as
`Ink.readableText(on:)` that returns dark ink for light fills. Darken tertiary
text, use primary ink on accent fills, and avoid white as the default on
habit-tinted surfaces.

**Done when:** Text meets WCAG AA contrast in both themes for all accent and
habit colors.

### UI-09 — Complete Reduce Motion coverage

**Problem:** Reduce Motion is respected in some places but ignored by several
springs and transforms.

**Evidence:**

- `HabitTracking/Screens/LiquidTabBar.swift:78,96,102,230`
- `HabitTracking/Screens/Focus/FocusDialView.swift:114,223`
- `HabitTracking/Screens/Celebration/CelebrationOverlay.swift:60,105,149`
- `HabitTracking/Screens/MainTabView.swift:117`

**Suggested fix:** Gate every transform, spring, and symbol effect behind
`reduceMotion`, using `.animation(reduceMotion ? nil : ...)` or a transaction.
Keep opacity-only feedback when motion is reduced.

**Done when:** Enabling Reduce Motion removes spatial movement from the tab bar,
dial, onboarding, toast, and update banner.

### UI-10 — Chart and heatmap accessibility

**Problem:** Heatmaps convey state mostly by fill or outline, and charts have no
per-point values or summaries for VoiceOver.

**Evidence:**

- `HabitTracking/Screens/HabitScreenViews/HabitHeatmapView.swift:41-55`
- `HabitTracking/Screens/ReportScreenView/HeatmapCalendarView.swift:129-200`
- `HabitTracking/Screens/ReportScreenView/HabitCompletionChart.swift`
- `HabitTracking/Screens/MoodScreenViews/MoodTrendChart.swift`

**Suggested fix:** Add per-day/per-week `accessibilityLabel` values, chart
descriptors or summaries, a non-color completion marker (checkmark, shape, or
stroke), and a visible legend. Keep the information available without color.

**Done when:** VoiceOver can read each heatmap cell and chart point, and state is
distinguishable without color.

### UI-11 — Confirmation and feedback for destructive actions

**Problem:** Several destructive actions have no confirmation or visible
feedback, and some save failures are silent.

**Evidence:**

- `HabitTracking/Screens/HabitScreenViews/HabitRowView.swift` — long-press
  "Reset" wipes the day's progress.
- `HabitTracking/Screens/Focus/FocusScreen.swift:332-347` — reset timer sits
  beside Settings.
- `HabitTracking/Screens/MoodScreenViews/MoodInputSheet.swift:163-169` — save
  errors only print.
- `HabitTracking/Screens/Habits/HabitDetailScreen.swift:190-219` — duplicate,
  pause, and archive have no confirmation or toast.

**Suggested fix:** Add confirmation dialogs for reset and destructive habit
actions, and use the existing toaster for success/failure. For reset, offer undo
where practical.

**Done when:** Destructive actions require confirmation and every failed write
produces visible feedback.

### UI-12 — Report charts follow the selected range

**Problem:** The year chart is capped at 52 loop iterations but advances seven
days per iteration, so it renders only about seven points. Charts also receive
only the period, not the offset, so stepping to a previous period updates the
headline but not the chart.

**Evidence:**

- `HabitTracking/Screens/ReportScreenView/HabitCompletionChart.swift:47-57`
- `HabitTracking/Screens/ReportScreenView/HabitCompletionChart.swift:89-93`
- `HabitTracking/Screens/ReportScreen.swift:120-122` — period offset controls.
- `HabitTracking/Screens/ReportScreen.swift:289` — chart receives
  `selectedPeriod` only.

**Suggested fix:** Pass the computed `ReportRange` or `DateInterval` into the
charts. Aggregate the year by month, label the x-axis to match, and add y-axis
labels plus an empty state.

**Done when:** Stepping periods changes both the chart data and the chart axis,
and the year view shows twelve monthly points.

---

## P2: Polish and consistency

### UI-13 — Date navigation and label clarity

**Problem:** A few labels and controls are ambiguous or inconsistent.

**Evidence:**

- `HabitTracking/Screens/DailyHabitsScreen.swift:356` says "Today's Progress"
  even when another date is selected.
- `HabitTracking/Screens/DailyHabitsScreen.swift:245,269` — date chevrons lack
  labels and large hit areas.
- `HabitTracking/Screens/MoodScreen.swift:75-83` — the "+" button has no label
  and resets the selected date to today.
- Report and calendar views allow navigating into future periods.

**Suggested fix:** Rename the progress heading to the selected date, label
"Previous day" / "Next day", enlarge the chevron hit areas, label the Mood "+"
as "Log mood" and log the selected date, and disable forward navigation at the
current period.

**Done when:** Date controls are self-explanatory and cannot enter future
periods unintentionally.

### UI-14 — Shared design system and iPad layout

**Problem:** Card radii, padding, empty states, month headers, and heat cells are
reimplemented with slightly different values. iPad layouts duplicate the iPhone
screens instead of sharing structure.

**Evidence:**

- `HabitTracking/Screens/DailyHabitsScreen.swift:294-472` duplicates the list for
  iPad and omits the day card and mood access.
- `HabitTracking/Screens/Habits/DayBandsScreen.swift:57-79` places the header
  inside the scrolling content.
- Card styles vary across `HabitCollectionCard.swift`, `WeekReportView.swift`,
  `YearReportView.swift`, and `RepositoryHabitCard.swift`.
- Empty states are duplicated in `WeekCalendarView`, `MonthCalendarView`, and
  `HeatmapCalendarView`.

**Suggested fix:** Extract shared `AppCard`, `EmptyStateView`, `MonthStepper`,
and `HeatCell` components plus spacing/radius tokens. Use one content view for
iPhone and iPad, keep headers in a toolbar or `safeAreaInset`, and cap content
width on regular-width screens.

**Done when:** New screens use shared components, and iPad shows the same core
content as iPhone with a wider layout rather than a separate implementation.

### UI-15 — Localization and date formatting

**Problem:** There is no String Catalog, several dates use fixed
`DateFormatter` formats, and some labels use `rawValue.capitalized` or
device-specific wording.

**Evidence:**

- No `.xcstrings` or `.strings` files in the project.
- `HabitTracking/Screens/HabitScreenViews/WeeklyHabitRowView.swift:125-135`
- `HabitTracking/Screens/ReportScreenView/WeekCalendarView.swift:28-43`
- `HabitTracking/Screens/ReportScreenView/Utils.swift:41-48` abbreviates names by
  first letters.
- `HabitTracking/Screens/Settings/SettingsScreen.swift:77` says "Match iPhone
  setting".

**Suggested fix:** Add a String Catalog, use `Date.FormatStyle` / `formatted()`,
add `displayName` properties instead of `.capitalized` raw values, and use
device-neutral wording such as "Match system setting".

**Done when:** User-facing strings are localizable and dates respect the user's
locale and calendar.

---

## Suggested sequence

1. **Release blockers:** UI-01 to UI-05.
2. **Accessibility pass:** UI-06 to UI-08, UI-10, UI-11.
3. **Motion and reports:** UI-09, UI-12, UI-13.
4. **Consolidation:** UI-14, UI-15.

## Out of scope

- Data-model, sync, notification-budget, and backend changes (see
  `docs/APP_AUDIT_REPORT.md` and `docs/POSSIBLE_NEW_FEATURES.md`).
- New features and monetization.
- App Store metadata and privacy policy work.
