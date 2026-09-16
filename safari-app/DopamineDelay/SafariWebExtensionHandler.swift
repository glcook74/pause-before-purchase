import SafariServices
import os.log

class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {

    func beginRequest(with context: NSExtensionContext) {
        let item = context.inputItems.first as? NSExtensionItem
        let message = item?.userInfo?[SFExtensionMessageKey] as? [String: Any] ?? [:]

        let action = message["action"] as? String ?? ""

        Task { @MainActor in
            let response: [String: Any]

            switch action {
            case "getProStatus":
                await StoreManager.shared.refreshProStatus()
                let isPro = StoreManager.shared.isProActive
                response = ["isPro": isPro]

            case "checkProStatus":
                let isPro = StoreManager.shared.isProActive
                response = ["isPro": isPro]

            default:
                response = ["error": "Unknown action: \(action)"]
            }

            let responseItem = NSExtensionItem()
            responseItem.userInfo = [SFExtensionMessageKey: response]
            context.completeRequest(returningItems: [responseItem])
        }
    }
}
