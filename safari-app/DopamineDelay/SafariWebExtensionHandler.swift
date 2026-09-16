import SafariServices
import AppKit
import os.log

/// Native messaging bridge between the extension's JavaScript and StoreKit.
///
/// IMPORTANT (Xcode): this file belongs to the *Extension* target.
/// StoreManager.swift must be a member of BOTH the app target and the
/// extension target (File Inspector → Target Membership), because this
/// handler calls StoreManager directly.
class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {

    /// Custom URL scheme registered by the container app (Info.plist → URL Types).
    private static let upgradeURL = URL(string: "dopaminedelay://upgrade")!

    func beginRequest(with context: NSExtensionContext) {
        let item = context.inputItems.first as? NSExtensionItem
        let message = item?.userInfo?[SFExtensionMessageKey] as? [String: Any] ?? [:]
        let action = message["action"] as? String ?? ""

        Task { @MainActor in
            let response: [String: Any]

            switch action {
            case "getProStatus":
                // Re-check with StoreKit, then answer.
                await StoreManager.shared.refreshProStatus()
                response = ["isPro": StoreManager.shared.isProActive]

            case "checkProStatus":
                // Cheap answer: last known value (falls back to the App Group flag).
                let cached = UserDefaults(suiteName: StoreManager.appGroupID)?
                    .bool(forKey: "isProActive") ?? false
                response = ["isPro": StoreManager.shared.isProActive || cached]

            case "openApp":
                // Open the container app on its purchase screen.
                let opened = NSWorkspace.shared.open(Self.upgradeURL)
                response = ["opened": opened]

            default:
                response = ["error": "Unknown action: \(action)"]
            }

            let responseItem = NSExtensionItem()
            responseItem.userInfo = [SFExtensionMessageKey: response]
            context.completeRequest(returningItems: [responseItem])
        }
    }
}
