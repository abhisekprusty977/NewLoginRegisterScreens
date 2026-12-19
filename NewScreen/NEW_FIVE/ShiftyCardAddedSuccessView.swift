//
//  ShiftyCardAddedSuccessView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View (Add Payment Method + Success Overlay)
struct ShiftyCardAddedSuccessView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback fired when user taps "GO BACK TO PAYMENT"
    var onGoBackToPayment: (() -> Void)?

    // Control popup visibility (defaults to true to match Payment Method.pdf immediately)
    @State private var showSuccessPopup: Bool = true

    // Underlying form state (reuses ScreenFortyTwo layout & data)
    @State private var selectedMethod: AddPaymentTab = .creditCard
    @State private var cardHolderName: String = "Nguyen Van Linh"
    @State private var cardNumberDigits: String = "3356142465579999"
    @State private var expDateDigits: String = "0125"
    @State private var cvvDigits: String = "999"
    @State private var activeNumericField: CardNumericField = .cardNumber

    // Color Palette matched strictly to Payment Method.pdf
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let keypadBackground = Color(red: 0.93, green: 0.94, blue: 0.96)
    private let borderGray = Color.gray.opacity(0.18)

    private let keypadItems: [KeypadItem] = [
        KeypadItem(digit: "1", letters: ""),
        KeypadItem(digit: "2", letters: "ABC"),
        KeypadItem(digit: "3", letters: "DEF"),
        KeypadItem(digit: "4", letters: "GHI"),
        KeypadItem(digit: "5", letters: "JKL"),
        KeypadItem(digit: "6", letters: "MNO"),
        KeypadItem(digit: "7", letters: "PQRS"),
        KeypadItem(digit: "8", letters: "TUV"),
        KeypadItem(digit: "9", letters: "WXYZ"),
        KeypadItem(digit: "", letters: "", isEmpty: true),
        KeypadItem(digit: "0", letters: ""),
        KeypadItem(digit: "", letters: "", isBackspace: true)
    ]

    private let keypadColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)

    private var formattedCardNumber: String {
        var result = ""
        for (index, char) in cardNumberDigits.enumerated() {
            if index > 0 && index % 4 == 0 {
                result.append(" ")
            }
            result.append(char)
        }
        return result
    }

    private var formattedExpDate: String {
        if expDateDigits.count <= 2 {
            return expDateDigits
        }
        let prefix = expDateDigits.prefix(2)
        let suffix = expDateDigits.dropFirst(2)
        return "\(prefix)/\(suffix)"
    }

    var body: some View {
        ZStack {
            // 1. Background Screen (Add Payment Method)
            VStack(spacing: 0) {
                headerSection

                VStack(spacing: 0) {
                    // Subtle top notch handle matching prototype
                    Capsule()
                        .fill(Color.gray.opacity(0.28))
                        .frame(width: 42, height: 4)
                        .padding(.top, 10)

                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            paymentMethodTabs
                                .padding(.top, 16)

                            // Name Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Name")
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundColor(.primary)

                                TextField("Cardholder Name", text: $cardHolderName)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.primary)
                                    .padding(.horizontal, 16)
                                    .frame(height: 50)
                                    .background(sheetBackground)
                                    .cornerRadius(14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(borderGray, lineWidth: 1)
                                    )
                            }

                            // Number Card Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Number Card")
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundColor(.primary)

                                Text(formattedCardNumber)
                                    .font(.system(size: 15.5, weight: .semibold, design: .monospaced))
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 16)
                                    .frame(height: 50)
                                    .background(sheetBackground)
                                    .cornerRadius(14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(borderGray, lineWidth: 1)
                                    )
                            }

                            // Exp. Date & CVV Row
                            HStack(spacing: 14) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Exp. Date")
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundColor(.primary)

                                    Text(formattedExpDate)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.primary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.horizontal, 16)
                                        .frame(height: 50)
                                        .background(sheetBackground)
                                        .cornerRadius(14)
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("CVV")
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundColor(.primary)

                                    Text(cvvDigits)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.primary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.horizontal, 16)
                                        .frame(height: 50)
                                        .background(sheetBackground)
                                        .cornerRadius(14)
                                }
                            }

                            Spacer(minLength: 24)
                        }
                        .padding(.horizontal, 20)
                    }

                    // Bottom Numeric Keypad (dimmed behind overlay)
                    customNumericKeypad
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
            .background(darkBarColor.ignoresSafeArea())
            .blur(radius: showSuccessPopup ? 0.5 : 0)

            // 2. Dark Dimmed Backdrop + Centered Success Modal
            if showSuccessPopup {
                Color.black.opacity(0.84)
                    .ignoresSafeArea()
                    .transition(.opacity)

                successModalCard
                    .padding(.horizontal, 28)
                    .transition(.scale(scale: 0.92).combined(with: .opacity))
            }
        }
        .navigationBarHidden(true)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: showSuccessPopup)
    }

    // MARK: - Success Modal Card (Matches Payment Method.pdf verbatim)
    private var successModalCard: some View {
        ZStack(alignment: .top) {
            // White Rounded Card Body
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 62) // Space for overlapping orange circle

                Text("Card Added Successfully")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundColor(darkBarColor)
                    .multilineTextAlignment(.center)

                Text("Go back to your payment page and\nselect new card to pay!")
                    .font(.system(size: 14.5, weight: .regular))
                    .foregroundColor(Color.gray.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.top, 12)
                    .padding(.horizontal, 16)

                Button {
                    showSuccessPopup = false
                    if let onGoBackToPayment = onGoBackToPayment {
                        onGoBackToPayment()
                    } else {
                        dismiss()
                    }
                } label: {
                    Text("GO BACK TO PAYMENT")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(accentOrange)
                        .tracking(0.4)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, 26)
                .padding(.bottom, 12)
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: .black.opacity(0.28), radius: 24, x: 0, y: 12)
            .padding(.top, 42) // Push white card down so circle overlaps halfway

            // Overlapping Circular Orange Credit Card Badge
            ZStack {
                Circle()
                    .fill(accentOrange)
                    .frame(width: 84, height: 84)
                    .shadow(color: accentOrange.opacity(0.35), radius: 12, x: 0, y: 6)

                Image(systemName: "creditcard.fill")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(.white)
            }
        }
    }

    // MARK: - Background Header Section
    private var headerSection: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)

            Spacer()

            Text("Add Payment Method")
                .font(.system(size: 18.5, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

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
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 16)
        .background(darkBarColor)
    }

    // MARK: - Background PayPal / Credit Card Tabs
    private var paymentMethodTabs: some View {
        HStack(spacing: 14) {
            ForEach(AddPaymentTab.allCases, id: \.self) { tab in
                let isSelected = selectedMethod == tab
                Text(tab.rawValue)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(isSelected ? accentOrange : darkBarColor)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(isSelected ? accentOrange.opacity(0.08) : sheetBackground)
                    .cornerRadius(14)
            }
        }
    }

    // MARK: - Background Custom Numeric Keypad
    private var customNumericKeypad: some View {
        LazyVGrid(columns: keypadColumns, spacing: 8) {
            ForEach(keypadItems) { item in
                if item.isEmpty {
                    Color.clear
                        .frame(height: 50)
                } else if item.isBackspace {
                    Image(systemName: "delete.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(darkBarColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                } else {
                    VStack(spacing: 1) {
                        Text(item.digit)
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(.primary)

                        if !item.letters.isEmpty {
                            Text(item.letters)
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundColor(.gray)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.white)
                    .cornerRadius(8)
                    .shadow(color: .black.opacity(0.08), radius: 1, x: 0, y: 1)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .padding(.bottom, 26)
        .background(keypadBackground)
    }
}

// MARK: - Reusable Overlay Modifier (To show directly on top of ScreenFortyTwo.swift)
struct ShiftyCardAddedPopupOverlay: View {
    let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    let onGoBack: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.84)
                .ignoresSafeArea()

            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: 62)

                    Text("Card Added Successfully")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundColor(darkBarColor)
                        .multilineTextAlignment(.center)

                    Text("Go back to your payment page and\nselect new card to pay!")
                        .font(.system(size: 14.5))
                        .foregroundColor(Color.gray.opacity(0.65))
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .padding(.top, 12)
                        .padding(.horizontal, 16)

                    Button(action: onGoBack) {
                        Text("GO BACK TO PAYMENT")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(accentOrange)
                            .tracking(0.4)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 26)
                    .padding(.bottom, 12)
                }
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.28), radius: 24, x: 0, y: 12)
                .padding(.top, 42)

                ZStack {
                    Circle()
                        .fill(accentOrange)
                        .frame(width: 84, height: 84)
                        .shadow(color: accentOrange.opacity(0.35), radius: 12, x: 0, y: 6)

                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 28)
        }
    }
}

// MARK: - Preview
#Preview {
    ShiftyCardAddedSuccessView()
}
