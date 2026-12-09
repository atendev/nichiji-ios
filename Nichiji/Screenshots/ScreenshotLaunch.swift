#if SCREENSHOTS
import UIKit

/*--------------------------------launch--------------------------------------*/

/// The App Store screenshot run, read from launch arguments. Without `-screenshotSeed` the app starts normally.
struct ScreenshotLaunch: Sendable {
    /// Argument names, mirrored in `NichijiScreenshotTests/ScreenshotTests.swift`.
    enum Argument {
        static let seed = "-screenshotSeed"
        static let pro = "-screenshotPro"
        static let dark = "-screenshotDark"
        static let proUnlocked = "unlocked"
    }

    let isPro: Bool
    let isDark: Bool

    static let current = ScreenshotLaunch(arguments: ProcessInfo.processInfo.arguments)

    init?(arguments: [String]) {
        guard arguments.contains(Argument.seed) else { return nil }
        isPro = Self.value(after: Argument.pro, in: arguments) == Argument.proUnlocked
        isDark = arguments.contains(Argument.dark)
    }

    private static func value(after name: String, in arguments: [String]) -> String? {
        guard let index = arguments.firstIndex(of: name), index + 1 < arguments.count else { return nil }
        return arguments[index + 1]
    }

    /// Wipes the App Group suite and writes the preferences every shot starts from. Runs before the first frame.
    @MainActor
    func prepare() {
        UIView.setAnimationsEnabled(false)
        guard let defaults = UserDefaults(suiteName: AppStorageGroup.suiteName) else { return }
        defaults.removePersistentDomain(forName: AppStorageGroup.suiteName)
        LearnerPreferencesSnapshot(
            hasCompletedOnboarding: true,
            appearanceMode: isDark ? .dark : .light,
            reminderEnabled: false,
            selectedJLPTLevel: .n4
        ).save(to: defaults)
        ProEntitlementCache.savePurchased(isPro, to: defaults)
    }
}
#endif
