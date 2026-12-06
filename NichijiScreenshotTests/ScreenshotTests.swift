import XCTest

/*--------------------------------arguments-----------------------------------*/

/// Launch argument names, mirrored in `Nichiji/Screenshots/ScreenshotLaunch.swift`.
enum ScreenshotArgument {
    static let seed = ["-screenshotSeed", "1"]
    static let proUnlocked = ["-screenshotPro", "unlocked"]
    static let proLocked = ["-screenshotPro", "locked"]
    static let lockScreen = ["-screenshotScreen", "lockScreen"]
    static let dark = ["-screenshotDark"]
}

/*---------------------------------tests--------------------------------------*/

/// Walks the seeded app to each App Store screen and attaches one PNG per shot.
final class ScreenshotTests: XCTestCase {
    private let timeout: TimeInterval = 30
    private let settleDelay: TimeInterval = 1.5

    @MainActor
    func testTakeScreenshots() throws {
        continueAfterFailure = false
        try shootToday()
        try shootKanjiDetail()
        try shootReview()
        try shootDictionarySearch()
        try shootYou()
        try shootLockScreen()
        try shootPaywall()
    }

    /*---------------------------------shots----------------------------------*/

    @MainActor
    private func shootToday() throws {
        let app = launch(ScreenshotArgument.proUnlocked)
        try wait(for: app.buttons["Got it"], "Today's Got it button")
        capture("01-today")
    }

    @MainActor
    private func shootKanjiDetail() throws {
        let app = launch(ScreenshotArgument.proUnlocked)
        try tap(app.tabBars.buttons["Dictionary"], "the Dictionary tab")
        let tile = app.buttons["kanjiTile-学"]
        try wait(for: tile, "the 学 tile")
        for _ in 0..<10 where !tile.isHittable {
            app.swipeUp()
        }
        try tap(tile, "the 学 tile")
        try wait(for: app.buttons["Play pronunciation"], "the kanji detail screen")
        capture("02-kanji-detail")
    }

    @MainActor
    private func shootReview() throws {
        let app = launch(ScreenshotArgument.proUnlocked + ScreenshotArgument.dark)
        try tap(app.tabBars.buttons["Review"], "the Review tab")
        try tap(app.buttons["Start review"], "Start review")
        try wait(for: app.buttons["Close review"], "the review session")
        pause()
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4)).tap()
        capture("03-review")
    }

    @MainActor
    private func shootDictionarySearch() throws {
        let app = launch(ScreenshotArgument.proUnlocked)
        try tap(app.tabBars.buttons["Dictionary"], "the Dictionary tab")
        let field = app.textFields["Search the dictionary"]
        try tap(field, "the search field")
        field.typeText("water")
        try wait(for: app.staticTexts["水"].firstMatch, "the water results")
        app.keyboards.buttons["search"].tap()
        capture("04-dictionary")
    }

    @MainActor
    private func shootYou() throws {
        let app = launch(ScreenshotArgument.proUnlocked)
        try tap(app.tabBars.buttons["You"], "the You tab")
        try wait(for: app.staticTexts["You"].firstMatch, "the You header")
        capture("05-you")
    }

    @MainActor
    private func shootLockScreen() throws {
        let app = launch(ScreenshotArgument.proUnlocked + ScreenshotArgument.lockScreen)
        try wait(for: app.staticTexts["9:41"], "the composed lock screen")
        capture("06-lock-screen")
    }

    @MainActor
    private func shootPaywall() throws {
        let app = launch(ScreenshotArgument.proLocked)
        try tap(app.tabBars.buttons["Dictionary"], "the Dictionary tab")
        try tap(app.buttons["Draw a kanji"], "Draw a kanji")
        try wait(for: app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Unlock for'")).firstMatch, "the paywall price")
        capture("07-paywall")
    }

    /*--------------------------------helpers---------------------------------*/

    @MainActor
    private func launch(_ arguments: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ScreenshotArgument.seed + arguments
        app.launch()
        addUIInterruptionMonitor(withDescription: "System alert") { alert in
            alert.buttons.firstMatch.tap()
            return true
        }
        return app
    }

    @MainActor
    private func wait(for element: XCUIElement, _ name: String) throws {
        guard element.waitForExistence(timeout: timeout) else {
            XCTFail("Timed out waiting for \(name)")
            throw ScreenshotError.missing(name)
        }
    }

    @MainActor
    private func tap(_ element: XCUIElement, _ name: String) throws {
        try wait(for: element, name)
        element.tap()
    }

    @MainActor
    private func pause() {
        Thread.sleep(forTimeInterval: settleDelay)
    }

    @MainActor
    private func capture(_ name: String) {
        pause()
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}

private enum ScreenshotError: Error {
    case missing(String)
}
