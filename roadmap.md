# Airwell roadmap

> Priority tier 1 (2026-10-17): live blocker, work first. Order: live blockers, ship pushes, active features, portfolio, exploratory. See ~/Documents/Code/LOOP-HANDOFF.md.

## Handoff 2026-12-30: finish iPhone 2.0

- Mac 2.0 (build 202612301201) submitted with both subscriptions, waiting for review (submission 39911ffe-3295-4b97-a976-a3d608a5a1da).
- iPhone 2.0 not submitted. Version 05a985b3-9861-4067-88f4-6a13c5a29ecb has text and notes; build 202612301200 is uploaded. Needs: new iPhone screenshots and Apple Watch screenshots from the `shots` run on PR 35, attach the build, add the version to a review submission, submit. Joshua already said yes.
- Then merge PR 35, close PR 30, `npx wrangler deploy`, update the labs GTM.md row.
- Not yet seen on screen: the Mac plans sheet after the side-by-side fix.

## Versions

Each big number is one promise. Nothing moves to the next until the last one is live and used.

- **2.0, it feels right.** Translated meditations, the watch app, the Mac widget, a Mac app that looks like one. In progress.
- **3.0, it has a voice.** Spoken guidance for the four meditations, ambient sound (rain, ocean), sleep timer, meditations on the watch.
- **4.0, it follows you.** iCloud sync of patterns and history across iPhone, watch and Mac. No account.
- **5.0, it fits your day.** Siri and Shortcuts, lock screen and watch face widgets, Live Activity, a Mac menu bar breather, Focus filters.
- **6.0, it teaches.** Short courses (sleep, stress, focus) built from patterns and meditations, a week at a time.
- **7.0, it notices.** Heart rate before and after on the watch, stored in Health, shown as your own trend. No medical claims.
- **8.0, everywhere.** Android, Windows and Linux from `kmp/` at parity, on their stores. iPad and Apple TV layouts.
- **9.0, together.** Breathe with someone at the same pace, over SharePlay.
- **10.0, the quiet standard.** The one breathing app people name: rebuilt on a decade of small fixes, every screen A+, every language read by a native speaker, $1,000 a month from Pro.
- **25.0, on every surface.** Vision Pro, CarPlay (parked only), a web embed anyone can put on their site.
- **50.0, useful to others.** Clinics and schools use it: an offline classroom mode, a printed pattern card, studied with someone qualified before anything is claimed.
- **100.0, still here.** Runs on whatever people wear then, opens in one tap, collects nothing, and your streak from today still counts.

## Release
- 1.1 is live on iPhone and Mac. Product Hunt from launch/producthunt.md.
- 1.2 (build 202612070149) submitted for iPhone and Mac on 2026-12-07. Goes live by itself when approved. Store screenshots still show 1.1, refresh them with the next version.

- [ ] 1.7 Airwell Pro: 1.6 is live, so it is next. Joshua said yes on 2026-12-28. The weekly check was full that day, so not before about 2027-01-04 (`week_gate.py` decides)

## UI gap matrix (mobbin, 2026-12-07)
Compared with Breathwrk, iBreathe, Oak, Open, State, The Breathing App, Headspace, Calm. One row at a time, until empty.

| Gap | Who has it | Size | Status |
|---|---|---|---|
| Soft sound at each change, off by default (the web app has one) | iBreathe, The Breathing App | M | done, 1.3: Settings > Sound, a tone made on the device, higher in, lower out, ambient on iPhone |
| Open meditation timer, no pattern (also in the notes list) | Oak, Open | M | done, 1.4: "Open" pattern, a plain timer with a faint ring, a slow swell and a bell at both ends |
| Save to Apple Health | iBreathe | M | done, 1.5: Settings > Save to Apple Health, off by default, writes Mindful Minutes and reads nothing; iPhone only (Health has no Mac app) |
| Home screen widget | iBreathe | L | done, 1.6: small and medium, streak and this week in the app's theme, read from the App Group; iPhone only for now |

## Native fleet
- [ ] Android, Windows and Linux: first version is in `kmp/` (five patterns, four lengths, the circle). Left: build and try it on each, then pause, sound, history, reminders, your own patterns, translations and Reduce Motion
- [ ] Later: a CLI, breathe along in the terminal

## Infra
- /api + /mcp only if a backend feature ever needs one (none does yet).

## Ingested 2026-10-16

## Ingested 2026-10-30

## Ingested 2026-11-13

## Ingested 2026-11-16

## Ingested 2026-11-29
- [ ] Meditations on iPhone and Mac. In on the web app: four short guided ones, 2, 5 or 10 minutes (`MEDITATIONS` in `web/app/index.html`). Words with each breath are in on all three (Settings on iPhone and Mac)
