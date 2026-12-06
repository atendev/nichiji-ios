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

Branch `feature/generate-the-app-store-screenshots`, last code commit 9d4151fc (pushed). Ticket claimed, AFK. Implementation council: round 1 Claude 7 / GPT 6 (manifest shape), round 2 Claude 7 / GPT 9, round 3 APPROVE Claude 8 / GPT 10 (two seats; Gemini model not in catalog, user accepted). Last audit round: 3 (this thread). Feature commit 75e361af.

Done:
- Pipeline compiled and ran green on CI first try (run 47615121860). All 7 PNGs are 1320x2868 and were read: 01-today, 02-kanji-detail, 03-review (dark), 04-dictionary ("water" shows 水 then obscure kanji, accepted), 05-you (streak 42), 06-lock-screen, 07-paywall ($4.99).
- Docs: CHANGELOG (folded into v1.0.0, no bump, since the app is unchanged), PROGRESS row, IMPLOG section written.
- Lock-screen status bar was black on dark; fixed with `.preferredColorScheme(.dark)`, pushed as a wip commit, CI run 47616472586 started.

Left, in order:
1. `gh run download 47616472586 -n screenshots -D build/ci-shots`, read `06-lock-screen.png` (status bar clock should be white). Iterate if not (CI fix attempts used: 0 of 3).
2. Remove the temporary `push:` trigger (and its comment) from `.github/workflows/screenshots.yml`; a new workflow cannot be dispatched until it is on main, so after merge the user runs it with workflow_dispatch.
3. Council round 4 (two seats) on the lock-screen and trigger hunks, then commit (short style, no co-author) and push.
4. Add Resolution to this ticket, delete this Handoff, run `python3 -I ~/.claude/skills/wayfinder-runner/wf-time.py close --slug <slug> --ticket 102 --name 'Generate the App Store screenshots in CI' --ticket-file <this file>`, move ticket to closed/, update map Decisions and Frontier.
5. Decision report, then the end-of-run merge question (AskUserQuestion: Merge / Don't merge). Mention: the lock shot is composed, the Dictionary shot shows obscure kanji below 水, `firstLearnedAt` unset in the seed, deviation for shot 2.

Files to read first: `.github/workflows/screenshots.yml`, `Nichiji/Screenshots/ScreenshotLockScreen.swift`, `tools/screenshots/make-screenshots.sh`.
