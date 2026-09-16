import SwiftUI

@main
struct DopamineDelayApp: App {

    @StateObject private var store = StoreManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .task {
                    await store.loadProducts()
                    await store.refreshProStatus()
                }
        }
    }
}
