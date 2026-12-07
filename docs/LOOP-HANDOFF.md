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

- The matrix has nine rows, all `open`. Nothing in it has shipped, and the loop has not run a tick yet.
- No app code changed on 2026-12-07. The current code builds for the iOS Simulator.
- Today the session screen keeps the tab bar, does not keep the screen awake (no idle timer code exists in `ios/`), and has no pause or phase arc. That is row 1.
- The ending screen does not exist. Sessions snap back to the start. That is row 2.
- 1.1 is in the "In review" section of `roadmap.md`, written as it stands there. Check App Store Connect before saying anything about its state.

## Next, in order

1. Row 1, the full-screen session: no tab bar while a session runs, screen stays awake for the session, soft layered circle, arc for the phase, pause. Lives mostly in `BreatheView.swift` and `Runner.swift`.
2. Row 2, the ending: minutes, streak and a kind line when a session finishes, instead of snapping back. Uses `Library.swift` for the streak.
3. Rows 3 to 9 in the order they sit in `roadmap.md`: the "say what each pattern is for" text, the week strip with checks, affirmations and mantras, the soft sound at each change, the open meditation timer, Apple Health, and the home screen widget.

Each tick: take the top `open` row, build it, screenshot light and dark into `screenshots/`, compare with the rivals, change the row's status to `done` with the commit, commit and push. Then the next tick.

## Restart prompt

```
/loop /mobbin airwell until A+
```
