# Airwell loop handoff (2026-12-07, 01:48)

## What the loop is

Each tick takes the top open row of the UI gap matrix in `roadmap.md`, builds it in the native app, screenshots the result in light and dark, compares it with the rivals, then commits and pushes. The loop stops when the matrix is empty and every screen is A+. The rivals are Breathwrk, iBreathe, Oak, Open, State, The Breathing App, Headspace and Calm, judged from their App Store screenshots.

Rules that hold on every tick:
- Native only (`ios/App/`, iOS and Mac). Never a web view.
- Strings go in `scripts/make_strings.py`, never in `Localizable.xcstrings`. New text needs all 11 languages.
- No emojis in the UI. Pull before editing, stage by exact path.
- Build before commit: `cd ios && xcodegen generate`, then the iOS Simulator build from `CLAUDE.md`.
- Never claim a row is done until it is built, screenshotted in both modes and committed.

## Where things stand
1.2 is on main: full-screen session with pause, an ending with a kind line, pattern rings and purposes, the week strip. Tests pass, checked on iPhone in dark and light and on the Mac in dark. Submitted for iPhone and Mac on 2026-12-07, waiting for review.

## Next, in order
1. The gap matrix is built: sound (1.3), open timer (1.4), Apple Health (1.5), widget (1.6). Next: a Mac widget, then the `apple` skill checks over every screen before 2.0. Apple account: HealthKit and the App Group `group.com.nulljosh.breathe` are on the app ID, and `com.nulljosh.breathe.widget` is registered (2026-12-18); the old provisioning profiles are invalid, so the next signed build makes new ones.

## Restart prompt

```
/loop /mobbin airwell until A+
```
