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

- The matrix has nine rows, all still `open`. Nothing has shipped.
- Work has started on branch `ui-1.2`, not merged and not shipped. Five of the nine rows are coded there: full-screen session with pause, ending screen with a kind line, pattern purposes and rings, week strip, affirmations. Tests and screenshots are not verified yet. Do not touch the `ui-1.2` branch or its worktree from main.
- Main itself is unchanged by this work. The current code builds for the iOS Simulator.
- Today the session screen keeps the tab bar, does not keep the screen awake (no idle timer code exists in `ios/`), and has no pause or phase arc. That is row 1.
- The ending screen does not exist. Sessions snap back to the start. That is row 2.
- 1.1 is in the "In review" section of `roadmap.md`, written as it stands there. Check App Store Connect before saying anything about its state.

## Next, in order

1. Finish `ui-1.2` (rows 1 to 5 are coded there). Run the tests, check each screen in light and dark on iPhone and Mac, then merge to main. Keep the rows open until that merge and the checks pass.
2. Then the rows still on main, in `roadmap.md` order: soft sound at each change (off by default), open meditation timer, Save to Apple Health, home screen widget.

Each tick: take the top `open` row, build it, screenshot light and dark into `screenshots/`, compare with the rivals, change the row's status to `done` with the commit, commit and push. Then the next tick.

## Restart prompt

```
/loop /mobbin airwell until A+
```
