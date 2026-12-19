//
//  ShiftyNoCardConfirmationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Saved Card Model
struct ShiftySavedCard: Identifiable {
    let id = UUID()
    let holderName: String
    let cardNumber: String
    let expiry: String
    let isDefault: Bool

    var maskedNumber: String {
        let digits = cardNumber.filter { $0.isNumber }
        let last4 = String(digits.suffix(4))
        return "•••• •••• •••• \(last4.isEmpty ? "4242" : last4)"
    }
}

// MARK: - Main View
struct ShiftyNoCardConfirmationView: View {
    @Environment(\.dismiss) private var dismiss

    // State (starts empty to match No Card.pdf verbatim)
    @State private var savedCards: [ShiftySavedCard] = []
    @State private var selectedCardID: UUID?
    @State private var showAddCardSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Prototype route & distance values
    var pickupAddress: String = "2045 Lodgeville Street, Eagan"
    var distanceText: String = "1.2km"

    // Color Palette matched to Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let borderGray = Color.gray.opacity(0.18)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Rounded Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    // Top Location & Distance Bar
                    locationDistanceCard
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                    // Section Header: "My Cards" + "Add New"
                    HStack {
                        Text("My Cards")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.primary)

                        Spacer()

                        Button {
                            showAddCardSheet = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus")
                                    .font(.system(size: 11.5, weight: .bold))
                                Text("Add New")
                                    .font(.system(size: 13.5, weight: .semibold))
                            }
                            .foregroundColor(accentOrange)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(accentOrange.opacity(0.10))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 26)
                    .padding(.bottom, 12)

                    // Empty State vs Saved Cards List
                    if savedCards.isEmpty {
                        emptyCardStateView
                    } else {
                        savedCardsListView
                    }

                    Spacer()

                    // Bottom Button ("Back" when empty, or "Confirm" / "Back")
                    VStack(spacing: 12) {
                        if !savedCards.isEmpty {
                            Button {
                                triggerAlert("Payment confirmed with selected card.")
                            } label: {
                                Text("Confirm Payment")
                                    .font(.system(size: 16.5, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(accentOrange)
                                    .cornerRadius(16)
                                    .shadow(color: accentOrange.opacity(0.28), radius: 8, x: 0, y: 4)
                            }
                            .buttonStyle(.plain)
                        }

                        Button {
                            dismiss()
                        } label: {
                            Text("Back")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(savedCards.isEmpty ? .white : darkBarColor)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(savedCards.isEmpty ? accentOrange : sheetBackground)
                                .cornerRadius(16)
                                .shadow(
                                    color: savedCards.isEmpty ? accentOrange.opacity(0.28) : .clear,
                                    radius: 8, x: 0, y: 4
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddCardSheet) {
            ShiftyAddCardSheet(accentOrange: accentOrange, darkBarColor: darkBarColor) { newCard in
                withAnimation(.easeInOut(duration: 0.25)) {
                    savedCards.append(newCard)
                    selectedCardID = newCard.id
                }
            }
            .presentationDetents([.medium, .large])
            .presentationCornerRadius(28)
        }
        .alert("Confirmation", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section
    private var headerSection: some View {
        HStack {
            // Left: Back Arrow
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer()

            // Center: Confirmation Title
            Text("Confirmation")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right: Bell Icon with Gray Clapper & Orange Notification Dot
            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    ZStack(alignment: .bottom) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)

                        Circle()
                            .fill(Color.gray.opacity(0.75))
                            .frame(width: 5, height: 5)
                            .offset(y: 1)
                    }

                    Circle()
                        .fill(accentOrange)
                        .frame(width: 6.5, height: 6.5)
                        .offset(x: 3, y: -3)
                }
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .background(darkBarColor)
        .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
    }

    // MARK: - 2. Location & Distance Preview Bar
    private var locationDistanceCard: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(darkBarColor)
                    .frame(width: 24, height: 24)
                Circle()
                    .fill(Color.white)
                    .frame(width: 8, height: 8)
            }

            Text(pickupAddress)
                .font(.system(size: 14.5, weight: .semibold))
                .foregroundColor(.primary)
                .lineLimit(1)

            Spacer()

            Text(distanceText)
                .font(.system(size: 12.5, weight: .bold))
                .foregroundColor(accentOrange)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(accentOrange.opacity(0.10))
                .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(borderGray, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 3)
    }

    // MARK: - 3. Empty State ("Add your card")
    private var emptyCardStateView: some View {
        VStack(spacing: 20) {
            Spacer()

            // Illustrated Card Badge
            ZStack {
                Circle()
                    .fill(sheetBackground)
                    .frame(width: 126, height: 126)

                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(accentOrange.opacity(0.12))
                    .frame(width: 88, height: 58)
                    .rotationEffect(.degrees(-8))

                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(darkBarColor)
                    .frame(width: 86, height: 56)
                    .overlay(
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.white.opacity(0.75))
                                    .frame(width: 16, height: 11)
                                Spacer()
                                Circle()
                                    .fill(accentOrange)
                                    .frame(width: 10, height: 10)
                            }
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.white.opacity(0.45))
                                .frame(width: 48, height: 5)
                        }
                        .padding(10)
                    )
                    .shadow(color: .black.opacity(0.14), radius: 10, x: 0, y: 5)
            }

            VStack(spacing: 10) {
                Text("Add your card")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundColor(.primary)

                Text("It's seems like you don't add any credit\nor debit card. Add card for faster access")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            .padding(.horizontal, 32)

            Spacer()
        }
    }

    // MARK: - 4. Saved Cards List (Shown after user adds a card)
    private var savedCardsListView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                ForEach(savedCards) { card in
                    let isSelected = selectedCardID == card.id
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedCardID = card.id
                        }
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(isSelected ? darkBarColor : sheetBackground)
                                    .frame(width: 48, height: 34)
                                Image(systemName: "creditcard.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(isSelected ? .white : darkBarColor)
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(card.maskedNumber)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.primary)
                                Text("\(card.holderName) • Exp \(card.expiry)")
                                    .font(.system(size: 12.5))
                                    .foregroundColor(.gray)
                            }

                            Spacer()

                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(accentOrange)
                            } else {
                                Circle()
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1.5)
                                    .frame(width: 21, height: 21)
                            }
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(isSelected ? accentOrange : borderGray, lineWidth: isSelected ? 1.5 : 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Interactive Add Card Bottom Sheet
struct ShiftyAddCardSheet: View {
    @Environment(\.dismiss) private var dismiss
    let accentOrange: Color
    let darkBarColor: Color
    let onSave: (ShiftySavedCard) -> Void

    @State private var holderName: String = ""
    @State private var cardNumber: String = ""
    @State private var expiry: String = ""
    @State private var cvv: String = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                VStack(alignment: .leading, spacing: 14) {
                    inputField(title: "Cardholder Name", placeholder: "e.g. Abhisek Prusty", text: $holderName)
                    inputField(title: "Card Number", placeholder: "1234 5678 9012 3456", text: $cardNumber, keyboard: .numberPad)

                    HStack(spacing: 14) {
                        inputField(title: "Expiry Date", placeholder: "MM/YY", text: $expiry, keyboard: .numbersAndPunctuation)
                        inputField(title: "CVV", placeholder: "123", text: $cvv, keyboard: .numberPad)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                Spacer()

                Button {
                    let newCard = ShiftySavedCard(
                        holderName: holderName.isEmpty ? "Card Holder" : holderName,
                        cardNumber: cardNumber.isEmpty ? "4242" : cardNumber,
                        expiry: expiry.isEmpty ? "12/29" : expiry,
                        isDefault: true
                    )
                    onSave(newCard)
                    dismiss()
                } label: {
                    Text("Save Card")
                        .font(.system(size: 16.5, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(accentOrange)
                        .cornerRadius(16)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .navigationTitle("Add New Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(darkBarColor)
                }
            }
        }
    }

    private func inputField(
        title: String,
        placeholder: String,
        text: Binding<String>,
        keyboard: UIKeyboardType = .default
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary)

            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(Color(red: 0.96, green: 0.97, blue: 0.98))
                .cornerRadius(12)
        }
    }
}

// MARK: - Preview
#Preview {
    ShiftyNoCardConfirmationView()
}
