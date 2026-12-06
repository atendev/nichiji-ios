#if SCREENSHOTS
import SwiftUI

/*--------------------------------gate----------------------------------------*/

/// Holds the app back until the seed finishes, so Today cannot assign a kanji of its own first. With no screenshot arguments it shows the app at once.
struct ScreenshotGate<Content: View>: View {
    private let launch: ScreenshotLaunch?
    private let services: ServiceContainer
    private let content: Content
    @State private var isSeeded = false
    @State private var failure: String?

    init(launch: ScreenshotLaunch?, services: ServiceContainer, @ViewBuilder content: () -> Content) {
        self.launch = launch
        self.services = services
        self.content = content()
    }

    var body: some View {
        if let launch {
            gated(launch)
        } else {
            content
        }
    }

    private func gated(_ launch: ScreenshotLaunch) -> some View {
        ZStack {
            Color.nichijiSurface.ignoresSafeArea()
            if let failure {
                Text("Seed failed: \(failure)")
                    .font(.nichijiCallout)
                    .padding()
            } else if isSeeded {
                switch launch.screen {
                case .app: content
                case .lockScreen: ScreenshotLockScreen()
                }
            }
        }
        .task { await seed() }
    }

    private func seed() async {
        guard !isSeeded else { return }
        let seed = ScreenshotSeed(learnerStore: services.learnerStore, contentStore: services.contentStore, clock: FixedDayProvider())
        do {
            try await seed.run()
            isSeeded = true
        } catch {
            failure = String(describing: error)
        }
    }
}
#endif
