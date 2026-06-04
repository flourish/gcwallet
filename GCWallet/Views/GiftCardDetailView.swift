import SwiftUI

struct GiftCardDetailView: View {
    @EnvironmentObject var store: GiftCardStore
    @Environment(\.dismiss) private var dismiss

    let card: GiftCard

    @State private var showingDeleteAlert = false
    @State private var showingEditSheet = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                cardHeaderView
                detailsSection
                if !card.notes.isEmpty {
                    notesSection
                }
            }
            .padding()
        }
        .navigationTitle(card.merchantName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button { showingEditSheet = true } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    Button(role: .destructive) { showingDeleteAlert = true } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .alert("Delete Gift Card", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                store.remove(card)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to delete this gift card? This cannot be undone.")
        }
        .sheet(isPresented: $showingEditSheet) {
            EditGiftCardView(card: card)
        }
    }

    private var cardHeaderView: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(hex: card.colorHex) ?? .blue)
            .frame(height: 180)
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(card.merchantName)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Spacer()
                    Text(card.formattedBalance)
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                    if !card.cardNumber.isEmpty {
                        Text(card.cardNumber)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
                .padding()
            }
            .shadow(radius: 4)
    }

    private var detailsSection: some View {
        VStack(spacing: 0) {
            detailRow(icon: "dollarsign.circle", label: "Balance", value: card.formattedBalance)
            Divider().padding(.leading, 48)
            detailRow(icon: "globe", label: "Currency", value: card.currency)
            if let expiry = card.expiryDate {
                Divider().padding(.leading, 48)
                detailRow(
                    icon: "calendar",
                    label: "Expiry",
                    value: expiry.formatted(date: .abbreviated, time: .omitted),
                    valueColor: card.isExpired ? .red : .primary
                )
            }
            if !card.cardNumber.isEmpty {
                Divider().padding(.leading, 48)
                detailRow(icon: "creditcard", label: "Card Number", value: card.cardNumber)
            }
            Divider().padding(.leading, 48)
            detailRow(
                icon: "clock",
                label: "Added",
                value: card.createdAt.formatted(date: .abbreviated, time: .omitted)
            )
        }
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Notes", systemImage: "note.text")
                .font(.headline)
            Text(card.notes)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func detailRow(
        icon: String,
        label: String,
        value: String,
        valueColor: Color = .primary
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 24)
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .foregroundStyle(valueColor)
                .fontWeight(.medium)
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        GiftCardDetailView(card: GiftCard.samples[0])
            .environmentObject(GiftCardStore())
    }
}
