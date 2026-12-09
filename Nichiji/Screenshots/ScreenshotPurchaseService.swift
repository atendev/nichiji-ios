#if SCREENSHOTS
import Foundation

/*--------------------------------service-------------------------------------*/

/// A purchase service with a fixed answer and the store price, since StoreKit returns no products on the CI simulator.
struct ScreenshotPurchaseService: PurchaseService {
    /// Matches `Config/Nichiji.storekit`. Check it against App Store Connect before the shots go out.
    static let price = "$4.99"

    let access: ProAccess

    func cachedAccess() -> ProAccess { access }

    func refreshAccess() async -> ProAccess { access }

    func productInfo() async throws -> ProProductInfo {
        ProProductInfo(displayName: "Nichiji Pro", displayPrice: Self.price)
    }

    func purchase() async throws -> PurchaseOutcome { .purchased(access) }

    func restorePurchases() async throws -> ProAccess { access }

    func accessUpdates() -> AsyncStream<ProAccess> {
        AsyncStream { $0.finish() }
    }
}
#endif
