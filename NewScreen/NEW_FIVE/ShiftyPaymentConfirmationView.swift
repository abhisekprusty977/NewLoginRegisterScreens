//
//  ShiftyPaymentConfirmationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Payment Card Model
struct ShiftyPaymentCardItem: Identifiable, Equatable {
    let id = UUID()
    let cardNumber: String
    let holderName: String
    let validThru: String
    let gradientColors: [Color]
}

// MARK: - Main View
struct ShiftyPaymentConfirmationView: View {
    @Environment(\.dismiss) private var dismiss

    // Pre-loaded card matched verbatim to Payment.pdf
    @State private var cards: [ShiftyPaymentCardItem] = [
        ShiftyPaymentCardItem(
            cardNumber: "8700-XXXX-XXXX - 9830",
            holderName: "Sarah B. Daz",
            validThru: "11/25",
            gradientColors: [
                Color(red: 0.12, green: 0.13, blue: 0.16),
                Color(red: 0.22, green: 0.24, blue: 0.29)
            ]
        )
    ]

    @State private var selectedCardIndex: Int = 0
    @State private var showAddCardSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Prototype values
    var pickupAddress: String = "2045 Lodgeville Street, Eagan"
    var distanceText: String = "1.2km"
    var totalAmount: Int = 56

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
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 24) {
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

                            // Visual Bank Card(s) Carousel
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                                        let isSelected = selectedCardIndex == index
                                        Button {
                                            withAnimation(.easeInOut(duration: 0.2)) {
                                                selectedCardIndex = index
                                            }
                                        } label: {
                                            bankCardView(card: card, isSelected: isSelected)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 4)
                            }

                            // Active Card Page Indicator Dots (when multiple cards exist)
                            if cards.count > 1 {
                                HStack(spacing: 6) {
                                    ForEach(0..<cards.count, id: \.self) { index in
                                        Capsule()
                                            .fill(selectedCardIndex == index ? accentOrange : Color.gray.opacity(0.28))
                                            .frame(width: selectedCardIndex == index ? 20 : 7, height: 7)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }

                    // Bottom Action Buttons: Confirm ($56) + Cancel
                    VStack(spacing: 12) {
                        Button {
                            handleConfirmPayment()
                        } label: {
                            Text("Confirm ($\(totalAmount))")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(accentOrange)
                                .cornerRadius(16)
                                .shadow(color: accentOrange.opacity(0.28), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)

                        Button {
                            dismiss()
                        } label: {
                            Text("Cancel")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(darkBarColor)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(sheetBackground)
                                .cornerRadius(16)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 30)
                    .background(Color.white)
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddCardSheet) {
            ShiftyAddCardSheet(accentOrange: accentOrange, darkBarColor: darkBarColor) { newCard in
                let formatted = ShiftyPaymentCardItem(
                    cardNumber: newCard.maskedNumber,
                    holderName: newCard.holderName,
                    validThru: newCard.expiry,
                    gradientColors: [
                        Color(red: 0.98, green: 0.42, blue: 0.14),
                        Color(red: 0.88, green: 0.28, blue: 0.10)
                    ]
                )
                withAnimation(.easeInOut(duration: 0.25)) {
                    cards.append(formatted)
                    selectedCardIndex = cards.count - 1
                }
            }
            .presentationDetents([.medium, .large])
            .presentationCornerRadius(28)
        }
        .alert("Payment", isPresented: $showAlert) {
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

    // MARK: - 3. Visual Bank Card View
    private func bankCardView(card: ShiftyPaymentCardItem, isSelected: Bool) -> some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 26) {
                // Top Row: Chip Icon + Card Network Circles
                HStack {
                    Image(systemName: "wave.3.right")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white.opacity(0.75))

                    Spacer()

                    HStack(spacing: -8) {
                        Circle()
                            .fill(accentOrange.opacity(0.9))
                            .frame(width: 24, height: 24)
                        Circle()
                            .fill(Color(red: 1.00, green: 0.72, blue: 0.14).opacity(0.85))
                            .frame(width: 24, height: 24)
                    }
                }

                // Masked Card Number
                Text(card.cardNumber)
                    .font(.system(size: 18.5, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)

                // Bottom Row: Holder Name & Valid Thru
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Card Holder")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.60))

                        Text(card.holderName)
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 3) {
                        Text("Valid Thru")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.60))

                        Text(card.validThru)
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(22)
            .frame(width: 318, height: 192)
            .background(
                LinearGradient(
                    colors: card.gradientColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(isSelected ? accentOrange : Color.clear, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.14), radius: 12, x: 0, y: 6)

            // Selected Checkmark Badge
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(accentOrange)
                    .background(Circle().fill(Color.white).frame(width: 18, height: 18))
                    .padding(14)
            }
        }
    }

    // MARK: - Helpers
    private func handleConfirmPayment() {
        let activeCard = cards[selectedCardIndex]
        triggerAlert("Payment of $\(totalAmount) confirmed!\nCard: \(activeCard.cardNumber)\nHolder: \(activeCard.holderName)")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyPaymentConfirmationView()
}
