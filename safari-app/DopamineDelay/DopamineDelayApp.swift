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
                // Opened via dopaminedelay://upgrade from the Safari extension.
                // The window shows the Pro section, so just bring the app forward.
                .onOpenURL { _ in
                    NSApplication.shared.activate(ignoringOtherApps: true)
                }
        }
    }
}
