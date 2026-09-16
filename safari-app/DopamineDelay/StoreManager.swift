import StoreKit
import os.log

@MainActor
final class StoreManager: ObservableObject {

    static let shared = StoreManager()

    static let monthlyID = "com.kailietech.dopaminedelay.pro.monthly"
    static let yearlyID  = "com.kailietech.dopaminedelay.pro.yearly"

    /// App Group shared by the app and the extension (enable in both targets'
    /// Signing & Capabilities). If Xcode rejects the "group." prefix on macOS,
    /// use "<TEAMID>.com.kailietech.dopaminedelay" here and in both targets.
    static let appGroupID = "group.com.kailietech.dopaminedelay"

    private static let productIDs: Set<String> = [monthlyID, yearlyID]

    @Published private(set) var products: [Product] = []
    @Published private(set) var isProActive = false
    @Published private(set) var currentSubscription: StoreKit.Transaction?

    private var updateTask: Task<Void, Never>?

    private init() {
        updateTask = Task { [weak self] in
            for await result in StoreKit.Transaction.updates {
                guard let self else { return }
                if let verified = try? result.payloadValue {
                    await self.refreshProStatus()
                    await verified.finish()
                }
            }
        }
    }

    deinit {
        updateTask?.cancel()
    }

    func loadProducts() async {
        do {
            let fetched = try await Product.products(for: Self.productIDs)
            products = fetched.sorted { $0.price < $1.price }
        } catch {
            os_log("StoreManager: failed to load products – %{public}@", error.localizedDescription)
        }
    }

    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try verification.payloadValue
            await refreshProStatus()
            await transaction.finish()
            return transaction
        case .pending:
            return nil
        case .userCancelled:
            return nil
        @unknown default:
            return nil
        }
    }

    func restorePurchases() async {
        try? await AppStore.sync()
        await refreshProStatus()
    }

    func refreshProStatus() async {
        var foundActive = false

        for id in Self.productIDs {
            guard let result = await StoreKit.Transaction.currentEntitlement(for: id) else {
                continue
            }
            if let transaction = try? result.payloadValue,
               transaction.revocationDate == nil {
                foundActive = true
                currentSubscription = transaction
                break
            }
        }

        isProActive = foundActive
        broadcastProStatus(foundActive)
    }

    private func broadcastProStatus(_ isPro: Bool) {
        let info: [String: Any] = ["isPro": isPro]
        DistributedNotificationCenter.default().postNotificationName(
            Notification.Name("com.kailietech.dopaminedelay.proStatusChanged"),
            object: nil,
            userInfo: info,
            deliverImmediately: true
        )

        UserDefaults(suiteName: Self.appGroupID)?.set(isPro, forKey: "isProActive")
    }
}
