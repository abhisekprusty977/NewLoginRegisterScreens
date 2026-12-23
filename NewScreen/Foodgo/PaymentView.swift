//
//  PaymentView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct PaymentView: View {
    @Environment(\.dismiss) private var dismiss

    // Configurable order values (defaults match Payment.pdf)
    var orderAmount: Double = 16.48
    var taxAmount: Double = 0.3
    var deliveryFee: Double = 1.5
    var totalAmount: Double = 18.19
    var estimatedDeliveryTime: String = "15-30mins"

    // Optional callback to route to a payment confirmation / success screen
    var onPayNow: ((PaymentMethodType, Bool) -> Void)? = nil

    // Interactive State
    @State private var selectedMethod: PaymentMethodType = .masterCard
    @State private var saveCardDetails: Bool = true
    @State private var showSuccessPopup: Bool = false
    @State private var showSearchAlert: Bool = false

    // Design System Colors (Foodgo signature palette)
    private let brandRed = Color(red: 0.94, green: 0.16, blue: 0.22)     // #EF2A39
    private let darkCharcoal = Color(red: 0.24, green: 0.18, blue: 0.18) // #3C2F2F
    private let textMuted = Color(red: 0.49, green: 0.49, blue: 0.49)
    private let cardLightBg = Color(red: 0.95, green: 0.96, blue: 0.96)
    private let dividerColor = Color(red: 0.94, green: 0.94, blue: 0.94)
    private let visaBlue = Color(red: 0.10, green: 0.12, blue: 0.44)

    enum PaymentMethodType: String, CaseIterable, Identifiable {
        case masterCard = "Credit card"
        case visa = "Debit card"

        var id: String { rawValue }

        var maskedNumber: String {
            switch self {
            case .masterCard:
                return "5105 **** **** 0505"
            case .visa:
                return "3566 **** **** 0505"
            }
        }
    }

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Search)
                topNavBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Order Summary Section
                        Text("Order summary")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(darkCharcoal)
                            .padding(.top, 22)

                        VStack(spacing: 14) {
                            summaryRow(label: "Order", value: "$\(String(format: "%.2f", orderAmount))")
                            summaryRow(label: "Taxes", value: "$0.3")
                            summaryRow(label: "Delivery fees", value: "$1.5")

                            Rectangle()
                                .fill(dividerColor)
                                .frame(height: 1)
                                .padding(.vertical, 6)

                            HStack {
                                Text("Total:")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(darkCharcoal)

                                Spacer()

                                Text("$\(String(format: "%.2f", totalAmount))")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(darkCharcoal)
                            }

                            HStack {
                                Text("Estimated delivery time:")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(darkCharcoal)

                                Spacer()

                                Text(estimatedDeliveryTime)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(darkCharcoal)
                            }
                            .padding(.top, 6)
                        }
                        .padding(.top, 20)

                        // 3. Payment Methods Section
                        Text("Payment methods")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(darkCharcoal)
                            .padding(.top, 44)

                        VStack(spacing: 18) {
                            // Credit Card (MasterCard)
                            paymentCard(
                                method: .masterCard,
                                isDark: selectedMethod == .masterCard
                            )

                            // Debit Card (VISA)
                            paymentCard(
                                method: .visa,
                                isDark: selectedMethod == .visa
                            )
                        }
                        .padding(.top, 20)

                        // 4. Save Card Details Checkbox
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                saveCardDetails.toggle()
                            }
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(saveCardDetails ? brandRed : Color.clear)
                                    .frame(width: 20, height: 20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .stroke(
                                                saveCardDetails ? brandRed : Color.gray.opacity(0.45),
                                                lineWidth: 1.4
                                            )
                                    )
                                    .overlay(
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(.white)
                                            .opacity(saveCardDetails ? 1 : 0)
                                    )

                                Text("Save card details for future payments")
                                    .font(.system(size: 14.5, weight: .regular))
                                    .foregroundColor(textMuted)

                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 24)
                        .padding(.bottom, 32)
                    }
                    .padding(.horizontal, 20)
                }

                // 5. Bottom Total Price & "Pay Now" Bar
                bottomPayBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 22)
                    .background(Color.white)
            }
            .disabled(showSuccessPopup)

            // 6. PaymentSuccessPopupView Overlay
            if showSuccessPopup {
                PaymentSuccessPopupView {
                    withAnimation(.easeOut(duration: 0.2)) {
                        showSuccessPopup = false
                    }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .navigationBarHidden(true)
        .alert("Search", isPresented: $showSearchAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Search menu items from the Home screen.")
        }
    }

    // MARK: - 1. Top Navigation Bar
    private var topNavBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(darkCharcoal)
                    .frame(width: 40, height: 40, alignment: .leading)
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                showSearchAlert = true
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(darkCharcoal)
                    .frame(width: 40, height: 40, alignment: .trailing)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - 2. Summary Row Helper
    private func summaryRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 16.5, weight: .regular))
                .foregroundColor(textMuted)

            Spacer()

            Text(value)
                .font(.system(size: 16.5, weight: .medium))
                .foregroundColor(textMuted)
        }
    }

    // MARK: - 3. Selectable Payment Card
    private func paymentCard(method: PaymentMethodType, isDark: Bool) -> some View {
        let isSelected = selectedMethod == method

        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) {
                selectedMethod = method
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            HStack(spacing: 16) {
                // Card Network Logo
                Group {
                    if method == .masterCard {
                        masterCardLogo
                    } else {
                        visaLogo
                    }
                }
                .frame(width: 58, alignment: .center)

                // Card Title & Masked Number
                VStack(alignment: .leading, spacing: 5) {
                    Text(method.rawValue)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(isDark ? .white : darkCharcoal)

                    Text(method.maskedNumber)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(isDark ? .white.opacity(0.68) : textMuted)
                        .tracking(0.3)
                }

                Spacer()

                // Custom Radio Indicator
                ZStack {
                    Circle()
                        .stroke(
                            isDark ? Color.white : Color.gray.opacity(0.55),
                            lineWidth: 2
                        )
                        .frame(width: 22, height: 22)

                    if isSelected {
                        Circle()
                            .fill(isDark ? Color.white : darkCharcoal)
                            .frame(width: 11, height: 11)
                    }
                }
            }
            .padding(.horizontal, 20)
            .frame(height: 82)
            .background(isDark ? darkCharcoal : cardLightBg)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(
                color: isDark ? darkCharcoal.opacity(0.24) : Color.black.opacity(0.04),
                radius: 12,
                x: 0,
                y: 6
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - MasterCard Overlapping Circles Logo
    private var masterCardLogo: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.92, green: 0.00, blue: 0.11))
                .frame(width: 30, height: 30)
                .offset(x: -9)

            Circle()
                .fill(Color(red: 0.97, green: 0.62, blue: 0.11).opacity(0.92))
                .frame(width: 30, height: 30)
                .offset(x: 9)
        }
    }

    // MARK: - VISA Wordmark Logo
    private var visaLogo: some View {
        Text("VISA")
            .font(.system(size: 19, weight: .black, design: .default))
            .italic()
            .foregroundColor(visaBlue)
    }

    // MARK: - 4. Bottom Total Price & Pay Now Bar
    private var bottomPayBar: some View {
        HStack(alignment: .center, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total price")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(textMuted)

                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("$")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(brandRed)

                    Text(String(format: "%.2f", totalAmount))
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(darkCharcoal)
                        .contentTransition(.numericText())
                }
            }

            Spacer()

            Button {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                onPayNow?(selectedMethod, saveCardDetails)
                withAnimation(.easeInOut(duration: 0.2)) {
                    showSuccessPopup = true
                }
            } label: {
                Text("Pay Now")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 196, height: 64)
                    .background(darkCharcoal)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: darkCharcoal.opacity(0.28), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        PaymentView()
    }
}
