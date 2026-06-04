import Foundation
import Combine

final class GiftCardStore: ObservableObject {
    @Published private(set) var giftCards: [GiftCard] = []

    private let storageKey = "com.gcwallet.giftcards"

    init() {
        load()
    }

    func add(_ card: GiftCard) {
        giftCards.append(card)
        save()
    }

    func remove(_ card: GiftCard) {
        giftCards.removeAll { $0.id == card.id }
        save()
    }

    func remove(at offsets: IndexSet) {
        giftCards.remove(atOffsets: offsets)
        save()
    }

    func update(_ card: GiftCard) {
        guard let index = giftCards.firstIndex(where: { $0.id == card.id }) else { return }
        giftCards[index] = card
        save()
    }

    private func save() {
        guard let encoded = try? JSONEncoder().encode(giftCards) else { return }
        UserDefaults.standard.set(encoded, forKey: storageKey)
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([GiftCard].self, from: data)
        else { return }
        giftCards = decoded
    }
}
