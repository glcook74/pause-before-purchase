import SwiftUI
import SafariServices

struct ContentView: View {

    @EnvironmentObject var store: StoreManager
    @State private var extensionEnabled = false

    var body: some View {
        VStack(spacing: 24) {

            // Header
            VStack(spacing: 8) {
                Text("⏸")
                    .font(.system(size: 48))
                Text("Dopamine Delay")
                    .font(.title.bold())
                Text("Pause before you purchase")
                    .foregroundColor(.secondary)
            }

            Divider()

            // Extension status
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: extensionEnabled ? "checkmark.circle.fill" : "exclamationmark.circle")
                        .foregroundColor(extensionEnabled ? .green : .orange)
                    Text(extensionEnabled ? "Extension is enabled in Safari" : "Extension needs to be enabled")
                        .font(.subheadline)
                }

                Button("Open Safari Extension Settings") {
                    SFSafariApplication.showPreferencesForExtension(
                        withIdentifier: "com.kailietech.dopaminedelay.Extension"
                    ) { error in
                        if let error {
                            print("Could not open Safari prefs: \(error)")
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.16, green: 0.49, blue: 0.42))
            }

            Divider()

            // Pro section
            StoreView()

            Spacer()

            // Footer
            Text("A productivity tool, not a medical device.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(32)
        .frame(minWidth: 420, minHeight: 520)
        .onAppear {
            checkExtensionState()
        }
    }

    private func checkExtensionState() {
        SFSafariExtensionManager.getStateOfSafariExtension(
            withIdentifier: "com.kailietech.dopaminedelay.Extension"
        ) { state, error in
            DispatchQueue.main.async {
                extensionEnabled = state?.isEnabled ?? false
            }
        }
    }
}
