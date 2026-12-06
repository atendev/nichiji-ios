import SwiftUI
import SwiftData
import UIKit

/*-----------------------------------app----------------------------------*/

@main
@MainActor
struct NichijiApp: App {
    @AppStorage(
        LearnerPreferenceKey.appearanceMode.rawValue,
        store: UserDefaults(suiteName: AppStorageGroup.suiteName)
    )
    private var appearanceModeRaw: String = AppearanceMode.system.rawValue

    private var preferredColorScheme: ColorScheme? {
        (AppearanceMode(rawValue: appearanceModeRaw) ?? .system).colorScheme
    }

    private let modelContainer: ModelContainer
    private let services: ServiceContainer
    @State private var proAccess: ProAccessModel

    init() {
        #if SCREENSHOTS
        ScreenshotLaunch.current?.prepare()
        #endif
        // Seed Bold Text before the first frame. The root modifier keeps it live afterwards.
        BoldTextStore.shared.update(isEnabled: UIAccessibility.isBoldTextEnabled)
        Self.reloadWidgetsIfBoldTextChanged()
        let schema = Schema.nichijiLearner
        do {
            let container = try Self.makeModelContainer(for: schema)
            let contentStore = BundledKanjiContentStore()
            let learnerStore = SwiftDataLearnerStore(modelContainer: container)
            let dayProvider = Self.makeDayProvider()
            let defaults = UserDefaults(suiteName: AppStorageGroup.suiteName) ?? .standard
            self.modelContainer = container
            let dailyKanjiService = DefaultDailyKanjiService(
                contentStore: contentStore,
                learnerStore: learnerStore,
                dayProvider: dayProvider,
                preferencesProvider: { LearnerPreferencesSnapshot.load(from: defaults) }
            )
            let reviewService = DefaultReviewService(learnerStore: learnerStore, dayProvider: dayProvider)
            self.services = ServiceContainer(
                dayProvider: dayProvider,
                contentStore: contentStore,
                learnerStore: learnerStore,
                dailyKanjiService: dailyKanjiService,
                pronunciationService: AVSpeechPronunciationService(),
                reminderScheduler: SystemReminderScheduler(
                    dailyKanjiService: dailyKanjiService,
                    dayProvider: dayProvider,
                    reviewService: reviewService
                ),
                reviewService: reviewService,
                widgetRefresher: SystemWidgetRefresher()
            )
            self._proAccess = State(
                initialValue: ProAccessModel(service: Self.makePurchaseService(), widgetRefresher: SystemWidgetRefresher())
            )
        } catch {
            fatalError("Unable to initialize the learner store: \(error)")
        }
    }

    /// Builds the shared store, falling back to the app sandbox when the App Group
    /// container is unavailable (hosted unit tests and sideloaded installs).
    private static func makeModelContainer(for schema: Schema) throws -> ModelContainer {
        // Hosted unit tests launch the app unsigned, so the App Group container is unavailable.
        if usesInMemoryStore {
            return try ModelContainer(
                for: schema,
                configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            )
        }

        // SwiftData traps (rather than throwing) when the App Group container is
        // missing, so probe availability before attempting the grouped configuration.
        let groupAvailable = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: AppStorageGroup.suiteName
        ) != nil

        if groupAvailable {
            do {
                let shared = ModelConfiguration(
                    schema: schema,
                    groupContainer: .identifier(AppStorageGroup.suiteName),
                    cloudKitDatabase: .none
                )
                return try ModelContainer(for: schema, configurations: shared)
            } catch {
                // Sideloaded re-signing can strip the App Group entitlement; run standalone.
            }
        }

        return try ModelContainer(
            for: schema,
            configurations: ModelConfiguration(schema: schema, cloudKitDatabase: .none)
        )
    }

    private static var usesInMemoryStore: Bool {
        #if SCREENSHOTS
        if ScreenshotLaunch.current != nil { return true }
        #endif
        return ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    private static func makeDayProvider() -> any DayProvider {
        #if SCREENSHOTS
        if ScreenshotLaunch.current != nil { return FixedDayProvider() }
        #endif
        return SystemDayProvider()
    }

    private static func makePurchaseService() -> any PurchaseService {
        #if SCREENSHOTS
        if let launch = ScreenshotLaunch.current {
            return ScreenshotPurchaseService(access: launch.isPro ? .purchased : .locked)
        }
        #endif
        return StoreKitPurchaseService()
    }

    /// Reloads the widget timelines when Bold Text differs from the value the app last saw, which also catches a toggle made while the app was closed.
    private static func reloadWidgetsIfBoldTextChanged() {
        let defaults = UserDefaults(suiteName: AppStorageGroup.suiteName) ?? .standard
        if BoldTextStore.shared.recordSeen(in: defaults) {
            SystemWidgetRefresher().reloadTimelines()
        }
    }

    @ViewBuilder private var rootContent: some View {
        #if SCREENSHOTS
        ScreenshotGate(launch: ScreenshotLaunch.current, services: services) { ContentView() }
        #else
        ContentView()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            rootContent
                .japaneseTypesetting()
                .honoursBoldText {
                    Self.reloadWidgetsIfBoldTextChanged()
                }
                .preferredColorScheme(preferredColorScheme)
                .modelContainer(modelContainer)
                .environment(\.serviceContainer, services)
                .environment(proAccess)
                .task {
                    await proAccess.start()
                }
        }
    }
}
