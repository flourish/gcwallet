import SwiftUI

@main
struct GCWalletApp: App {
    @StateObject private var store = GiftCardStore()

    var body: some Scene {
        WindowGroup {
            GiftCardListView()
                .environmentObject(store)
        }
    }
}
