# UI Improvements: Habitizer

**Created:** 2026-12-20
**App:** Habitizer (HabitTracking) 4.3.2
**Companion documents:** `docs/FEATURE_NOTES.md` (roadmap; A-/F- entries),
`docs/POSSIBLE_NEW_FEATURES.md` (F-55, F-60, F-62, F-69), `docs/APP_AUDIT_REPORT.md`
(L-07, M-NEW-2, L-NEW-3). Planning document only; no app code is changed by this file.

---

## 1. Direction

Habitizer's identity is **the shape of a day**: the day-bands Habits tab is the
most distinctive surface in the app, the Liquid Notch bar is its signature
navigation, and the reports already use serif display numbers. The improvements
below lean into that identity instead of decorating around it: make the day
bands read as one continuous sky, give the numbers one deliberate typographic
voice, and keep everything else quiet.

Guiding constraints (carried from `docs/POSSIBLE_NEW_FEATURES.md`):

- **One signature, restraint elsewhere.** Spend the boldness on the day bands;
  keep tab bar, cards and settings disciplined.
- **Native frameworks only.** SwiftUI, system fonts (including the system
  serif), no third-party design SDKs.
- **No sixth tab; icons-only Liquid Notch bar stays.**
- **Accessibility is a quality gate, not polish** (Dynamic Type, VoiceOver,
  Reduce Motion — see U-09).

---

## 2. Summary

| ID   | Improvement                          | Area          | Effort | Related                          |
| ---- | ------------------------------------ | ------------- | ------ | -------------------------------- |
| U-01 | Day-arc band gradients               | Habits tab    | Medium | F-62 (option A drafted)          |
| U-02 | Dark-mode band adaptation            | Habits tab    | Small  | F-62 notes, not built            |
| U-03 | Two-voice typography                 | App-wide      | Medium | F-62, L-07                       |
| U-04 | Color-token consolidation            | Design system | Medium | M-03, L-04, F-62                 |
| U-05 | Empty-state voice                    | App-wide      | Small  | —                                |
| U-06 | One motion + haptic language         | App-wide      | Small  | —                                |
| U-07 | Tab-bar time-of-day tint (optional)  | Navigation    | Small  | U-01                             |
| U-08 | Time sheet VoiceOver labels          | Focus         | Small  | F-69                             |
| U-09 | Dynamic Type pass                    | App-wide      | Large  | L-07, F-52                       |

**Suggested order:** U-04 → U-01 + U-02 (one visual pass) → U-03 → U-08 →
U-05 → U-06 → U-09 → U-07 (optional last).

---

## 3. Details

### U-01 · Day-arc band gradients (the signature move)

**What:** the four bands are flat, disconnected blocks today
(`DayBandsScreen.swift:183-190`). Replace them with gradients that chain into
each other so the tab reads as one continuous day — dawn → warm light → dusk →
night — using the already-drafted F-62 option A palette:

| Band      | Gradient                        | Mood        |
| --------- | ------------------------------- | ----------- |
| Morning   | `#FFE3B3 → #FFC98B`             | dawn        |
| Afternoon | `#FFC98B → #9FD3EE`             | warm light into sky |
| Evening   | `#6B5A9E → #1C1F3B`             | dusk into night |
| Anytime   | sage `#E3ECDD`                  | neutral     |

The sun sits lower in Morning, the moon rises in Evening (positions already
exist at `DayBandsScreen.swift:249-271`); the "Now" pill takes the band's
colour (`:202-209`).

**Why:** this is the app's most-visited, most distinctive screen; a continuous
sky makes the identity unmistakable and gives every later colour decision a
home. **Depends on:** F-62 decision (adopt option A). **Verify:** simulator
screenshots light/dark at 06:00 / 14:00 / 21:00 band positions.

### U-02 · Dark-mode band adaptation

**What:** `DayBand.background` ignores the colour scheme
(`DayBandsScreen.swift:183-190`), so Morning's yellow glares in a dark UI at
night. Dim Morning / Afternoon / Anytime by ~15% in dark mode and darken their
ink; Evening (navy/cream) stays as-is. This is already noted in the F-62
options but never built.

**Why:** pairs with U-01 in the same pass; the Evening band should feel like
the day closing, not the only readable band. **Effort:** Small.

### U-03 · Two-voice typography

**What:** the reports already set big numbers in the system serif
(`WeekReportView.swift:199`, `design: .serif`) — a genuinely distinctive
signature. Make it deliberate and consistent: **serif display for numbers and
times everywhere** (band titles, streaks, stats, hero numbers), **one sans for
labels and body**. Band titles are currently heavy sans at a fixed 30pt
(`DayBandsScreen.swift:199`); move them to the serif voice with a relative
text style.

**Why:** two deliberate roles beat nine inconsistent ones; no new font files —
the system serif (New York) is enough. **Depends on:** U-09 for the sizing
mechanics.

### U-04 · Color-token consolidation

**What:** `Color+Ext.swift` currently holds three lineages at once: legacy
slate/indigo/midnight tokens (`:52-75`), commented-out "budget" brand colors
from another project (`:164-172`), and the real accent (`Color.orange`,
`:161-163`) plus the band colors that live inside `DayBand`. Collapse into one
semantic layer — background / surface / ink / accent per scheme, plus named
band tokens — and delete the dead `Clr.swift` (fully commented out).

**Why:** after this, adopting U-01's palette is a one-file change; the audit's
M-03/L-04 cleanup already flags the dead code. **Effort:** Medium. **Do first**
— every later visual change builds on these tokens.

### U-05 · Empty-state voice

**What:** the bands have the best copy in the app ("Nothing planned this
morning.", "A free afternoon.", "A quiet evening." — `DayBandsScreen.swift:239-246`).
Extend the same register to Home, Reports, Focus and Mood empty states, each
ending in one gentle action ("Add your first habit") instead of a bare label.

**Why:** empty screens are invitations, and the voice already exists — this is
consistency work, not new writing. **Effort:** Small.

### U-06 · One motion + haptic language

**What:** unify the spring curve across the Liquid Notch bubble, band rows and
collection cards (one shared `Animation` constant), and define a small haptic
vocabulary: success on complete, soft tick on count-up, nothing on undo. Keep
the existing Reduce Motion paths.

**Why:** one physical feel makes the app feel like a single object; restraint
here is what makes the existing confetti/fireworks celebrations land.
**Effort:** Small.

### U-07 · Tab-bar time-of-day tint (optional)

**What:** let the Liquid Notch bubble take a subtle tint from the current time
band (warm in Morning, cool in Evening). Navigation then feels connected to the
day arc without adding a single element.

**Why:** optional garnish on U-01; keep the bar icons-only and the effect
understated — if it reads as decoration, drop it. **Effort:** Small.

### U-08 · Time sheet VoiceOver labels

**What:** `TimeEntrySheet` (in `FocusScreen.swift`) labels the wheels "h",
"min", "s", so VoiceOver reads out "h". Use "Hours", "Minutes", "Seconds".
Tracked as F-69.

**Why:** five-minute fix with real polish value. **Effort:** Small.

### U-09 · Dynamic Type pass

**What:** ~99 fixed `.font(.system(size: ...))` calls (audit L-07) defeat
Dynamic Type. Convert to relative text styles or `@ScaledMetric`, starting with
band titles, report headers, dials and dense report rows; test at accessibility
sizes; keep chart/heatmap content distinguishable without colour (F-54).

**Why:** accessibility and craft in one pass; the app already has strong
VoiceOver foundations (~85 explicit labels), this closes the sizing gap.
**Effort:** Large — schedule as its own release slice.

---

## 4. What not to do

- **No third typeface and no new font files.** System serif + system sans is
  the whole system.
- **No new tab or bar element.** Five tabs, icons only; the bubble stays quiet.
- **No extra per-band decoration.** Sun and moon are the only ornaments; adding
  clouds/stars/texture per band is how a signature becomes noise.
- **No new celebration styles.** The existing confetti/fireworks moment is
  enough; more effects reduce their impact.
- **No per-size-class palette forks** (iPad keeps the same design language).

---

## 5. Acceptance

- Light and dark screenshots of the Habits tab at morning/afternoon/evening
  positions read as one continuous day (U-01, U-02).
- Big numbers use the serif voice on every screen that shows one (U-03).
- `Color+Ext.swift` exposes one semantic layer; `Clr.swift` is gone (U-04).
- Every empty state has the band voice plus one action (U-05).
- The app remains usable and legible at the largest accessibility text sizes
  (U-09); Reduce Motion paths still skip the spring animations.