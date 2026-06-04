import Foundation

struct GiftCard: Identifiable, Codable, Hashable {
    let id: UUID
    var merchantName: String
    var cardNumber: String
    var balance: Double
    var currency: String
    var expiryDate: Date?
    var colorHex: String
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        merchantName: String,
        cardNumber: String = "",
        balance: Double = 0.0,
        currency: String = "USD",
        expiryDate: Date? = nil,
        colorHex: String = "#4A90E2",
        notes: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.merchantName = merchantName
        self.cardNumber = cardNumber
        self.balance = balance
        self.currency = currency
        self.expiryDate = expiryDate
        self.colorHex = colorHex
        self.notes = notes
        self.createdAt = createdAt
    }

    var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: balance)) ?? "\(currency) \(balance)"
    }

    var isExpired: Bool {
        guard let expiry = expiryDate else { return false }
        return expiry < Date()
    }
}

extension GiftCard {
    static let samples: [GiftCard] = [
        GiftCard(
            merchantName: "Starbucks",
            cardNumber: "1234 5678 9012",
            balance: 25.50,
            currency: "USD",
            colorHex: "#00704A"
        ),
        GiftCard(
            merchantName: "Amazon",
            cardNumber: "XXXX-XXXX-XXXX",
            balance: 100.00,
            currency: "USD",
            colorHex: "#FF9900"
        ),
        GiftCard(
            merchantName: "Apple Store",
            cardNumber: "4321 8765 2109",
            balance: 50.00,
            currency: "USD",
            expiryDate: Calendar.current.date(byAdding: .year, value: 1, to: Date()),
            colorHex: "#555555"
        ),
    ]
}
