# Airwell roadmap

> Priority tier 1 (2026-10-17): live blocker, work first. Order: live blockers, ship pushes, active features, portfolio, exploratory. See ~/Documents/Code/LOOP-HANDOFF.md.

## Release
- 1.1 is live on iPhone and Mac. Product Hunt from launch/producthunt.md.
- 1.2 (build 202612070149) submitted for iPhone and Mac on 2026-12-07. Goes live by itself when approved. Store screenshots still show 1.1, refresh them with the next version.

- [ ] 1.7 Airwell Pro: built; submit after 1.6 is approved, in its turn (one submission a week)

## UI gap matrix (mobbin, 2026-12-07)
Compared with Breathwrk, iBreathe, Oak, Open, State, The Breathing App, Headspace, Calm. One row at a time, until empty.

| Gap | Who has it | Size | Status |
|---|---|---|---|
| Soft sound at each change, off by default (the web app has one) | iBreathe, The Breathing App | M | done, 1.3: Settings > Sound, a tone made on the device, higher in, lower out, ambient on iPhone |
| Open meditation timer, no pattern (also in the notes list) | Oak, Open | M | done, 1.4: "Open" pattern, a plain timer with a faint ring, a slow swell and a bell at both ends |
| Save to Apple Health | iBreathe | M | done, 1.5: Settings > Save to Apple Health, off by default, writes Mindful Minutes and reads nothing; iPhone only (Health has no Mac app) |
| Home screen widget | iBreathe | L | done, 1.6: small and medium, streak and this week in the app's theme, read from the App Group; iPhone only for now |

## Native fleet
- [ ] Later: Android version, as a kmp/ module (covers Windows and Linux desktop too)
- [ ] Later: a CLI, breathe along in the terminal

## Infra
- /api + /mcp only if a backend feature ever needs one (none does yet).

## Ingested 2026-10-16

## Ingested 2026-10-30

## Ingested 2026-11-13

## Ingested 2026-11-16

## Ingested 2026-11-29
- [ ] Meditations on iPhone and Mac. In on the web app: four short guided ones, 2, 5 or 10 minutes
- [x] Affirmations with each breath, off by default: Words on the web app, Settings > Kind words with each breath on iPhone and Mac (1.7)
