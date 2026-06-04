import SwiftUI

struct EditGiftCardView: View {
    @EnvironmentObject var store: GiftCardStore
    @Environment(\.dismiss) private var dismiss

    let card: GiftCard

    @State private var merchantName: String
    @State private var cardNumber: String
    @State private var balance: String
    @State private var currency: String
    @State private var hasExpiryDate: Bool
    @State private var expiryDate: Date
    @State private var notes: String
    @State private var selectedColor: String

    private let currencies = ["USD", "EUR", "GBP", "CAD", "AUD", "JPY", "CNY"]
    private let cardColors = [
        "#4A90E2", "#E24A4A", "#4AE24A", "#E2C94A",
        "#E24AE2", "#4AE2E2", "#FF9900", "#00704A", "#555555",
    ]

    init(card: GiftCard) {
        self.card = card
        _merchantName = State(initialValue: card.merchantName)
        _cardNumber = State(initialValue: card.cardNumber)
        _balance = State(initialValue: card.balance > 0 ? String(card.balance) : "")
        _currency = State(initialValue: card.currency)
        _hasExpiryDate = State(initialValue: card.expiryDate != nil)
        _expiryDate = State(initialValue: card.expiryDate ?? Date())
        _notes = State(initialValue: card.notes)
        _selectedColor = State(initialValue: card.colorHex)
    }

    private var isValid: Bool {
        !merchantName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                cardInfoSection
                balanceSection
                expirySection
                appearanceSection
                notesSection
            }
            .navigationTitle("Edit Gift Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveChanges() }
                        .disabled(!isValid)
                }
            }
        }
    }

    private var cardInfoSection: some View {
        Section("Card Info") {
            TextField("Merchant Name", text: $merchantName)
            TextField("Card Number (optional)", text: $cardNumber)
                .keyboardType(.numbersAndPunctuation)
        }
    }

    private var balanceSection: some View {
        Section("Balance") {
            HStack {
                Picker("Currency", selection: $currency) {
                    ForEach(currencies, id: \.self) { Text($0) }
                }
                .pickerStyle(.menu)
                TextField("0.00", text: $balance)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
        }
    }

    private var expirySection: some View {
        Section("Expiry") {
            Toggle("Has Expiry Date", isOn: $hasExpiryDate)
            if hasExpiryDate {
                DatePicker("Expiry Date", selection: $expiryDate, displayedComponents: .date)
            }
        }
    }

    private var appearanceSection: some View {
        Section("Appearance") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(cardColors, id: \.self) { hex in
                        Circle()
                            .fill(Color(hex: hex) ?? .blue)
                            .frame(width: 36, height: 36)
                            .overlay {
                                if selectedColor == hex {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.white)
                                        .fontWeight(.bold)
                                }
                            }
                            .onTapGesture { selectedColor = hex }
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }

    private var notesSection: some View {
        Section("Notes") {
            TextField("Optional notes", text: $notes, axis: .vertical)
                .lineLimit(3...6)
        }
    }

    private func saveChanges() {
        guard isValid else { return }
        var updated = card
        updated.merchantName = merchantName.trimmingCharacters(in: .whitespaces)
        updated.cardNumber = cardNumber
        updated.balance = Double(balance) ?? 0.0
        updated.currency = currency
        updated.expiryDate = hasExpiryDate ? expiryDate : nil
        updated.colorHex = selectedColor
        updated.notes = notes
        store.update(updated)
        dismiss()
    }
}

#Preview {
    EditGiftCardView(card: GiftCard.samples[0])
        .environmentObject(GiftCardStore())
}
