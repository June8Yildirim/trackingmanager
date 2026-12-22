# Habitizer: iOS Privacy Documentation

App version **4.3.2** · bundle `ca.yildirim.HabitTracking` · iOS 18.6+ · last
reviewed 2026-12-21.

This is the single source of truth for privacy on iOS: what the app stores,
what to answer in App Store Connect, what the privacy manifests declare, which
permissions and capabilities are used, and what to tell App Review. It replaces
the older `*_V1.0.md` privacy files in this folder, which describe version 1.0.

The public privacy policy is `index.html` (repository root); the user guide is
`help.html`.

---

## 1. Summary

| Question | Answer |
| --- | --- |
| Does the app collect data (App Store definition)? | **No.** Nothing is sent to the developer or any third party. |
| Does the app track users? | **No.** No IDFA, no ATT prompt, no tracking domains. |
| Accounts or sign-in? | **None.** iCloud sync uses the user's own Apple Account. |
| Third-party SDKs? | **None.** No Swift packages, analytics, ads or crash reporters. |
| Servers? | **None.** The only network request is Apple's App Store lookup. |
| AI? | Apple's **on-device** Foundation Models only; nothing leaves the device. |

---

## 2. App Store Connect → App Privacy

Answer: **"No, we do not collect data from this app."** The label then shows
**Data Not Collected**.

Why this is correct under Apple's definition ("collect" = transmit data off the
device in a way that the developer or third parties can access it for longer
than needed to serve the request):

- **iCloud / CloudKit sync** stores habits, check-ins and moods in the user's
  **private** CloudKit database. The developer cannot read it. Apple's guidance
  treats data that only the user can access in their own iCloud as not
  collected.
- **App Store version check** (at most once a day, or each time the
  app opens while an update is required) sends only the app's public
  App Store ID and the storefront country to `itunes.apple.com`. It contains no user data and is not
  stored by the developer.
- **On-device AI**, notifications, widgets and Live Activities all run locally.
- **Exports and "Share with a friend"** only happen when the user chooses a
  destination in the share sheet.

Tracking: **No**. Privacy policy URL: the hosted `index.html`. Also set it in
`AppLinks.privacyPolicy` (`Screens/Settings/SettingsScreen.swift`) so the
"Privacy policy" row appears in Settings.

> Re-check this section whenever a feature sends data off the device (analytics,
> crash reporting, a server, social features, HealthKit sync to a backend…).

---

## 3. Data inventory

| Data | Where it's stored | Synced via iCloud | Leaves the device |
| --- | --- | --- | --- |
| Habits (name, icon, color, tags, schedule, target, When, reminder time, status, order) | SwiftData store in the App Group container | Yes, private DB | Only to the user's iCloud |
| Check-ins (date, amount, status incl. skipped days, note, "how it felt" mood 1–5) | SwiftData | Yes | Only to the user's iCloud |
| Moods (mood, note, tags, custom mood emoji / name / color) | SwiftData | Yes | Only to the user's iCloud |
| Custom moods (`EmojiItem`) | SwiftData | Yes | Only to the user's iCloud |
| Focus sessions (times, length, habit, note) | `FocusHistory.json` on device | No | No |
| Focus timer state | `UserDefaults` | No | No |
| Imported music files | Application Support/FocusMusic | No | No (included in device backups) |
| Settings and preferences | `UserDefaults` (app + App Group) | No | No |
| Widget snapshot of today's habits | App Group container | No | No |
| Exports (CSV / JSON) | Temporary file, shared only when the user picks a destination | No | Only by user action |

Nothing is stored about the user's identity: no name, email, phone, contacts,
location, photos, health, calendar or device identifiers.

---

## 4. Privacy manifests (`PrivacyInfo.xcprivacy`)

Both targets ship a manifest with identical contents:

- `HabitTracking/PrivacyInfo.xcprivacy` (app)
- `HabitWidgets/PrivacyInfo.xcprivacy` (widget extension)

| Key | Value |
| --- | --- |
| `NSPrivacyTracking` | `false` |
| `NSPrivacyTrackingDomains` | empty |
| `NSPrivacyCollectedDataTypes` | empty |
| `NSPrivacyAccessedAPITypes` | `NSPrivacyAccessedAPICategoryUserDefaults` with reasons `CA92.1` and `1C8F.1` |

Reason codes:

- **CA92.1**: reads and writes `UserDefaults` that only the app itself uses
  (settings, timer state).
- **1C8F.1**: reads and writes `UserDefaults` in the App Group
  `group.ca.yildirim.HabitTracking`, shared only between the app and its own
  widget extension.

Other required-reason API categories (file timestamp, system boot time, disk
space, active keyboards) are **not used** (checked 2026-12-18). If code starts
using e.g. file creation/modification dates or `systemUptime`, add the category
and reason to **both** manifests.

---

## 5. Permissions

| Permission | How it's requested | Purpose | Info.plist string |
| --- | --- | --- | --- |
| Notifications | At runtime: onboarding's reminder step, or the first time a reminder / focus session needs it | Habit and mood reminders, weekly recap, focus alerts and chimes | None needed |
| Live Activities | `NSSupportsLiveActivities = YES`; user can turn off in Settings | Focus timer on the Lock Screen and Dynamic Island | None needed |
| Files (import) | System file picker (`fileImporter`), user-chosen files only | Importing focus music | None needed |
| Siri & Shortcuts | App Intents / App Shortcuts | Voice and Shortcuts actions | None needed |
| Focus filter | `SetFocusFilterIntent` | Start a session when a Focus turns on | None needed |

Not used: camera, photo library, microphone, location, contacts, calendars,
reminders, HealthKit, motion, Bluetooth, local network, tracking (ATT). No
`NS…UsageDescription` keys are present, and none should be added unless such a
feature is built.

---

## 6. Capabilities and Info.plist

| Item | Value | Why |
| --- | --- | --- |
| App Groups | `group.ca.yildirim.HabitTracking` | Share data with the widget and Live Activity |
| iCloud (CloudKit) | `iCloud.ca.yildirim.HabitTracking` | Private sync of habits, check-ins and moods |
| Push notifications (`aps-environment`) | production | CloudKit's silent change notifications for sync |
| `UIBackgroundModes` → `audio` | | Imported focus music keeps playing with the screen locked |
| `UIBackgroundModes` → `remote-notification` | | CloudKit sync updates |
| `UIBackgroundModes` → `fetch` | | `BGAppRefreshTask` (`ca.yildirim.HabitTracking.refresh`) to update streaks, reminders and widgets |
| `NSSupportsLiveActivities` | YES | Focus timer Live Activity |
| `ITSAppUsesNonExemptEncryption` | NO | Only Apple's built-in encryption (HTTPS, iCloud) is used, so no export documentation is needed |

App Transport Security: default (HTTPS only). The single network endpoint is
`https://itunes.apple.com/lookup`.

---

## 7. Notes for App Review

Paste into **App Review Information → Notes** when relevant:

> Habitizer stores all data on the device and in the user's private iCloud
> (CloudKit). It has no accounts, servers, analytics or third-party SDKs.
>
> **Background audio:** In the Focus tab, users can import their own audio files
> (Settings → Focus Timer → Background music → My music) to play during focus
> sessions. Playback continues while the screen is locked, which is why the
> `audio` background mode is enabled. To test: open Focus, set Background music
> to My music, import any MP3 from Files, start a session and lock the device.
>
> **Live Activity:** starting a focus session shows the timer on the Lock Screen
> with Pause and End buttons.
>
> **On-device AI:** the Mood report's summary uses Apple's on-device Foundation
> Models (iOS 26, Apple Intelligence). It only appears on supported devices and
> sends nothing off the device.

No demo account is needed.

---

## 8. User rights and deletion

| Request | How the user does it |
| --- | --- |
| See their data | Everything is visible in the app |
| Correct or delete an item | Edit or delete any habit, check-in, mood or focus session in the app |
| Export (portability) | Settings → Your data → Spreadsheet (CSV) or Full backup (JSON) |
| Stop syncing | iPhone Settings → [name] → iCloud → Habitizer |
| Delete everything | Delete the app; for synced data, iPhone Settings → [name] → iCloud → Manage Account Storage → Habitizer |

Because the developer holds no user data, GDPR / CCPA access, correction and
deletion requests are fully handled by the user on their device and iCloud
account. There is no account, so App Store guideline 5.1.1(v) (in-app account
deletion) does not apply.

---

## 9. Children and age rating

- Not directed at children; no data is collected from anyone.
- No user-generated content is shared with other users, no chat, no web
  browsing, no ads. Suggested age rating: **4+**.
- Not a "Kids Category" app.

---

## 10. Before each release

- [ ] Any new data leaving the device? Update section 2 and the App Store
  label.
- [ ] Any new permission? Add the `NS…UsageDescription` string and section 5.
- [ ] Any new required-reason API? Update **both** privacy manifests (section 4).
- [ ] Any new third-party SDK? Check that it ships its own privacy manifest and
  add its data to the label.
- [ ] App and widget `MARKETING_VERSION` match (App Store Connect rejects a
  mismatch).
- [ ] `index.html` "Last updated" date and version are current, and it's hosted
  at the URL entered in App Store Connect.
- [ ] Support email filled in (`index.html` → Contact).
