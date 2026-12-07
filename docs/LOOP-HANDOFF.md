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
1.2 is on main: full-screen session with pause, an ending with a kind line, pattern rings and purposes, the week strip. Tests pass, checked on iPhone in dark and light and on the Mac in dark. Not submitted: the weekly gate is blocked.

## Next, in order
1. Submit 1.2 once the gate opens or Joshua says yes for Airwell.
2. The rows left in `roadmap.md`: sound, meditation timer, Apple Health, widget.

## Restart prompt

```
/loop /mobbin airwell until A+
```
