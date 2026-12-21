# Habitizer: social video ads

Three short vertical ads for TikTok, Instagram Reels and YouTube Shorts.
All footage is the real app. Never add ratings, download counts or reviews
that aren't real.

**Specs for every ad:** 1080×1920 (9:16), 15–25 s, captions on screen the whole
time (most people watch muted), music instead of a voiceover, hook in the first
1–2 s, the App Store name on the end card. Make 3 versions of each ad with
different hooks and keep the one with the best 3-second view rate.

**Recording:** the app has a debug-only demo mode that plays each scene by
itself on clean sample data. See "Recording the footage" at the end.

---

## Ad 1: "The satisfying one" (celebrations)

**Who it's for:** anyone who likes checking things off; broad audience.
**Music:** upbeat, bright, a drop when the fireworks hit (pick a trending
sound in CapCut / Instagram).

| Time    | On screen (app)                                   | Caption                                 |
| ------- | ------------------------------------------------- | --------------------------------------- |
| 0–2 s   | Habits tab, day bands, last habits unchecked      | POV: you finish every habit today       |
| 2–9 s   | Habits get checked one by one, water glasses fill | one tap each ✔                          |
| 9–13 s  | Last habit checked → fireworks, "All done" toast  | and then this happens 🎆                |
| 13–17 s | Tab bar bubble slides Home → Reports              | streaks, reports, all in one place      |
| 17–20 s | End card                                          | Habitizer · free on the App Store       |

**Alternative hooks:** "the most satisfying habit tracker" · "I do my habits
just to see this" · "tell me you finished your day without telling me".

**Post text:** Finishing your day has never looked this good 🎆 Habitizer is
free on the App Store. #habittracker #productivity #selfimprovement
#dailyroutine #thatgirl #studytok

---

## Ad 2: "Phone down, focus on" (Focus timer)

**Who it's for:** students, people working from home, "study with me" fans.
**Music:** lo-fi, calm.

| Time    | On screen (app)                                         | Caption                                   |
| ------- | ------------------------------------------------------- | ----------------------------------------- |
| 0–2 s   | Focus dial set to 25 min                                | my phone finally helps me focus           |
| 2–7 s   | Press ▶, the ring starts counting down                  | 25 minutes. one habit. go.                |
| 7–11 s  | Switch tabs: the mini timer follows above the tab bar   | the timer follows you everywhere          |
| 11–16 s | Break screen with the breathing orb                     | then it makes you take a real break 🫁    |
| 16–20 s | End card                                                | Habitizer · free on the App Store         |

**Shot to add from a real iPhone (can't be recorded in the Simulator):** lock
the phone mid-session so the Lock Screen countdown shows, then tap Pause on it.
Caption: "even on my Lock Screen". Put it at 7–11 s.

**Alternative hooks:** "study with me but the app is cute" · "the Pomodoro app
that tells you to breathe" · "I stopped doom-scrolling during study sessions".

**Post text:** 25 minutes of focus, a real break, repeat. Your habits log
themselves. Free on the App Store. #studywithme #pomodoro #studytok
#productivity #focus

---

## Ad 3: "My day, in colours" (day bands + kindness)

**Who it's for:** people who quit other habit apps because one missed day
broke everything.
**Music:** warm, acoustic.

| Time    | On screen (app)                                      | Caption                                       |
| ------- | ---------------------------------------------------- | --------------------------------------------- |
| 0–2 s   | Day bands: Morning, Afternoon, Evening               | a habit tracker that matches your day         |
| 2–7 s   | Habits checked in their own band                     | morning, afternoon, evening ☀️🌙              |
| 7–11 s  | Theme flips from light to dark                       | day or night                                  |
| 11–16 s | Reports tab: week bars and streaks                   | see how your week is going                    |
| 16–20 s | End card                                             | Habitizer · free on the App Store             |

**Extra shot to record on the phone:** long-press a habit → "Skip Several
Days…" (vacation mode). Caption: "and a day off won't break your streak".

**Alternative hooks:** "habit apps made me feel guilty, this one doesn't" ·
"my morning, afternoon and evening, sorted".

**Post text:** Habits for your morning, afternoon and evening, and a day off
won't break your streak. Free on the App Store. #habits #morningroutine
#nightroutine #selfcare #productivity

---

## Recording the footage

Debug builds only. Each scene starts with fresh sample habits in a throwaway
store, so your real data is never shown or changed.

```sh
# in the Simulator or on a device from Xcode: Edit Scheme → Arguments
-adDemo celebrate   # Ad 1
-adDemo focus       # Ad 2
-adDemo bands       # Ad 3
```

The finished clips (with captions and an end card, no music) are in
`docs/marketing/videos/`: `habitizer_ad_celebrate.mp4` (17 s),
`habitizer_ad_focus.mp4` (21 s), `habitizer_ad_bands.mp4` (17 s). They were
recorded on a fresh Simulator with no Apple account, so no sign-in prompt
appears. To remake one, record the scene, then run the assembler in
`docs/marketing/tools/` (`make_ad.swift` plus one JSON file per ad listing
the clip's segments and the caption timings):

```sh
xcrun --sdk macosx swiftc -O make_ad.swift -o make_ad
./make_ad celebrate.json habitizer_ad_celebrate.mp4
``` Add music in CapCut, TikTok or Instagram: their
libraries are licensed for posting there.

**On a real iPhone:** Control Center → Screen Recording, with Do Not Disturb on
so no notifications appear. Record the Lock Screen and vacation-mode shots
there.

## Posting plan

- Week 1: post each ad once per platform (3 ads × 3 platforms), same time of
  day.
- Check the 3-second view rate and watch time after 48 h; remake the weakest
  hook.
- Week 2: post the best ad's other hooks; reply to comments with short
  screen recordings.
- If you pay for ads, start small with the best organic performer only.
