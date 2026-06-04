import SwiftUI

struct GiftCardListView: View {
    @EnvironmentObject var store: GiftCardStore
    @State private var showingAddCard = false
    @State private var searchText = ""

    private var filteredCards: [GiftCard] {
        guard !searchText.isEmpty else { return store.giftCards }
        return store.giftCards.filter {
            $0.merchantName.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.giftCards.isEmpty {
                    emptyStateView
                } else {
                    cardList
                }
            }
            .navigationTitle("Gift Cards")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddCard = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search cards")
            .sheet(isPresented: $showingAddCard) {
                AddGiftCardView()
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "giftcard.fill")
                .font(.system(size: 72))
                .foregroundStyle(.secondary)
            Text("No Gift Cards")
                .font(.title2.bold())
            Text("Tap + to add your first gift card.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
    }

    private var cardList: some View {
        List {
            ForEach(filteredCards) { card in
                NavigationLink(destination: GiftCardDetailView(card: card)) {
                    GiftCardRowView(card: card)
                }
            }
            .onDelete { offsets in
                let toDelete = offsets.map { filteredCards[$0] }
                toDelete.forEach { store.remove($0) }
            }
        }
        .listStyle(.insetGrouped)
    }
}

struct GiftCardRowView: View {
    let card: GiftCard

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(hex: card.colorHex) ?? .blue)
                .frame(width: 44, height: 44)
                .overlay {
                    Text(String(card.merchantName.prefix(1)))
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(card.merchantName)
                    .font(.headline)
                if !card.cardNumber.isEmpty {
                    Text(card.cardNumber)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(card.formattedBalance)
                    .font(.subheadline.bold())
                if card.isExpired {
                    Text("Expired")
                        .font(.caption2)
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Color hex initialiser (used across all views)

extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            return nil
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    let store = GiftCardStore()
    GiftCard.samples.forEach { store.add($0) }
    return GiftCardListView().environmentObject(store)
}
