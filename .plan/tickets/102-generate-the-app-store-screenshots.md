---
id: "102"
title: Generate the App Store screenshots in CI
type: task
mode: AFK
status: open
blocked_by: []
claimed: true
---

## Question

Can a CI run produce the seven 6.9" App Store screenshots (1320 × 2868) from the release UI, with no phone and no hand-taking?

## Notes

Skills: `unslop`. Status: draft plan, waiting for the user to approve the decisions below. Flip `mode` to AFK once they do.
The shots come from [app-store-listing.md](../assets/app-store-listing.md): Today, kanji detail, Review session, Dictionary search, You tab, a lock-screen widget, the paywall, in that order, light mode with one dark shot. "Prepare the v1.0 release build" ([054](054-prepare-the-v1-release-build.md)) needs them before submission.
The CI runner is a Mac (`runs-on: xcode-27`) and the user's machine is Linux, so everything runs in CI. The agent downloads the artifact with `gh run download` and checks each image before the user sees it.

### How it works

1. `NichijiUITests/ScreenshotTests.swift` launches the app with seed arguments, walks the shots in order and attaches one `XCTAttachment` PNG per shot, named `01-today` to `07-paywall`.
2. `make screenshots` boots an iPhone 17 Pro Max simulator, sets a clean status bar (`xcrun simctl status_bar booted override`: 9:41, full battery, full bars), runs only that test, then extracts the PNGs from the `.xcresult` with `xcresulttool` into `build/screenshots/`.
3. `ci.yml` gets a `screenshots` input on the manual run. It runs only the screenshot job (no TestFlight upload) and uploads `build/screenshots/` as an artifact kept for 14 days.
4. The job fails if any PNG is not 1320 × 2868.

### Decisions to approve

1. **Seed code lives in a new `Screenshots` build configuration**, Release plus a `SCREENSHOTS` flag, like Internal's `DEV_UNLOCK`. The seed hook sits behind `#if SCREENSHOTS`, so the App Store build has none of it. The shots come from Release optimisation and rendering, as the listing asks. The simulator build needs no signing, so the target passes `CODE_SIGNING_ALLOWED=NO`.
2. **Fixed clock.** A `DayProvider` that returns one chosen day (proposed: a Tuesday, no holiday) so the streak, due counts and dates never change between runs.
3. **Seeded learner**, so no screen looks empty:
   - 42 straight days of study log entries, so the streak shows 42.
   - About 140 kanji in progress across the learning stages, with a believable known, learning and new mix.
   - 14 reviews due today, so the Review session has a queue.
   - Today's kanji is 学, with its stroke order, readings and example words all showing.
   - The Dictionary shot searches "water", which lists 水 first.
4. **Pro state per shot.** Shots 1 to 6 run with Pro unlocked, so nothing shows a lock. Shot 7 runs locked, from the same Dictionary entry point the review notes name, so the paywall shows the real StoreKit price ($4.99 from `Config/Nichiji.storekit`). If the simulator can't load the StoreKit file in a CI test run, the paywall shot is the one to fall back to the user's phone for.
5. **The widget shot.** UI tests can't photograph the real lock screen, and a simulator can't be scripted to add a lock-screen widget. Proposal: a test-only SwiftUI view renders the app's real accessory widget views with `ImageRenderer` and sets them on a plain lock-screen frame (wallpaper gradient, clock and date). The widget is the real UI, but the lock screen around it is composed. Alternatives are to drop this slot and use the home-screen widget instead, or to take it by hand on a phone.
6. **The dark shot.** Proposal: the Review session, run again with the dark appearance forced. Say if you'd rather have another screen dark.

### Out of scope

The iPad and 6.5" sets (the listing is iPhone 6.9" only), localized shots, and the Pro purchase's review screenshot, which is the paywall shot reused (`07-paywall`).

## Resolution

## Handoff

Branch `feature/generate-the-app-store-screenshots` (off the 054 release branch), code at 8deffee9. Ticket claimed, mode AFK. User approved the decisions, the two-seat council and the composed lock-screen shot.

Done:
- Decisions audited: round 1 and 2 of the decision council. Claude seat 6 then 8 (APPROVE), GPT seat 9 (APPROVE), Gemini seat unavailable (`gemini-4-argon-high` is not in the Antigravity catalog). Decisions are in `/tmp/claude-1000/-home-aten-Documents-Github-nichiji-ios/83a37925-2536-4ec6-b4fa-4566a66db2d0/scratchpad/102-decisions.md` (may be gone; they match the Question and the plan above).
- Code written, not compiled, not linted, not audited: `Nichiji/Screenshots/*`, `NichijiScreenshotTests/ScreenshotTests.swift`, `tools/screenshots/make-screenshots.sh`, `.github/workflows/screenshots.yml`, plus hooks in `NichijiApp.swift`, `project.yml`, `Makefile`, `.swiftlint.yml` and a `kanjiTile-<id>` identifier in `DictionaryView.swift`.

Left, in order:
1. Read the diff; check `make test` is unchanged and `xcodegen` accepts the new scheme.
2. Implementation council audit (round 1 of the implementation audit; pick a working third seat or get the user's OK for two).
3. Deviation: Today's kanji is not tappable, so shot 2 goes Dictionary tab, scroll, tap `kanjiTile-学`. Record it.
4. Known gaps: `recordReview` never sets `firstLearnedAt`; `xcresulttool` manifest shape is guessed; lock-screen accessory views may lack `AccessoryWidgetBackground` outside a widget.
5. Add `CHANGELOG.md` v1.0.0 entry lines and PROGRESS/IMPLOG notes; record the resolution; close the ticket (move to `closed/`, map Decisions and Frontier).
6. Push, `gh workflow run screenshots.yml --ref <branch>`, watch, `gh run download`, read each PNG, iterate (expect 2-4 rounds; three failed CI fix attempts stops the run).

Files to read first: `project.yml`, `Nichiji/Screenshots/ScreenshotSeed.swift`, `NichijiScreenshotTests/ScreenshotTests.swift`, `tools/screenshots/make-screenshots.sh`.
