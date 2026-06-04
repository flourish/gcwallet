import SwiftUI

struct AddGiftCardView: View {
    @EnvironmentObject var store: GiftCardStore
    @Environment(\.dismiss) private var dismiss

    @State private var merchantName = ""
    @State private var cardNumber = ""
    @State private var balance = ""
    @State private var currency = "USD"
    @State private var hasExpiryDate = false
    @State private var expiryDate = Date()
    @State private var notes = ""
    @State private var selectedColor = "#4A90E2"

    private let currencies = ["USD", "EUR", "GBP", "CAD", "AUD", "JPY", "CNY"]
    private let cardColors = [
        "#4A90E2", "#E24A4A", "#4AE24A", "#E2C94A",
        "#E24AE2", "#4AE2E2", "#FF9900", "#00704A", "#555555",
    ]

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
            .navigationTitle("Add Gift Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { saveCard() }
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
            colorPicker
        }
    }

    private var colorPicker: some View {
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

    private var notesSection: some View {
        Section("Notes") {
            TextField("Optional notes", text: $notes, axis: .vertical)
                .lineLimit(3...6)
        }
    }

    private func saveCard() {
        guard isValid else { return }
        let card = GiftCard(
            merchantName: merchantName.trimmingCharacters(in: .whitespaces),
            cardNumber: cardNumber,
            balance: Double(balance) ?? 0.0,
            currency: currency,
            expiryDate: hasExpiryDate ? expiryDate : nil,
            colorHex: selectedColor,
            notes: notes
        )
        store.add(card)
        dismiss()
    }
}

#Preview {
    AddGiftCardView().environmentObject(GiftCardStore())
}
