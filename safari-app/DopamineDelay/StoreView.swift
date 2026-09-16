import SwiftUI
import StoreKit
import AppKit

struct StoreView: View {

    @ObservedObject private var store = StoreManager.shared

    @State private var isPurchasing = false
    @State private var errorMessage: String?
    @State private var showError = false

    var body: some View {
        VStack(spacing: 20) {

            if store.isProActive {
                proActiveView
            } else {
                upgradeView
            }
        }
        .padding(24)
        .task {
            await store.loadProducts()
            await store.refreshProStatus()
        }
        .alert("Something went wrong", isPresented: $showError) {
            Button("OK") { showError = false }
        } message: {
            Text(errorMessage ?? "Please try again.")
        }
    }

    // MARK: - Pro Active

    private var proActiveView: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 48))
                .foregroundColor(Color(red: 0.16, green: 0.49, blue: 0.42))

            Text("Dopamine Delay Pro")
                .font(.title2.bold())

            Text("You have full access to all Pro features.")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button("Manage Subscription") {
                // macOS: AppStore.showManageSubscriptions(in:) is iOS-only,
                // so open the App Store subscriptions page instead.
                if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                    NSWorkspace.shared.open(url)
                }
            }
            .buttonStyle(.link)
            .padding(.top, 8)
        }
    }

    // MARK: - Upgrade

    private var upgradeView: some View {
        VStack(spacing: 16) {
            Text("Upgrade to Pro")
                .font(.title2.bold())

            Text("Unlock dark pattern alerts, full behaviour insights, purchase history, and more.")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            if store.products.isEmpty {
                ProgressView("Loading prices...")
            } else {
                ForEach(store.products, id: \.id) { product in
                    productButton(product)
                }
            }

            Button("Restore Purchases") {
                Task {
                    await store.restorePurchases()
                }
            }
            .buttonStyle(.link)
            .padding(.top, 4)
        }
    }

    private func productButton(_ product: Product) -> some View {
        Button {
            Task {
                isPurchasing = true
                defer { isPurchasing = false }
                do {
                    _ = try await store.purchase(product)
                } catch {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(product.displayName)
                        .font(.headline)
                    Text(product.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text(product.displayPrice)
                    .font(.headline)
            }
            .padding()
            .background(Color(red: 0.16, green: 0.49, blue: 0.42).opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
        .disabled(isPurchasing)
    }
}
