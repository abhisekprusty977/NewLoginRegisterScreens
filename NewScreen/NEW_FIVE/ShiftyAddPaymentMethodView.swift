//
//  ShiftyAddPaymentMethodView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Payment Method Type
enum AddPaymentTab: String, CaseIterable {
    case paypal = "PayPal"
    case creditCard = "Credit Card"

    var icon: String {
        switch self {
        case .paypal: return "p.circle.fill"
        case .creditCard: return "creditcard.fill"
        }
    }
}

// MARK: - Active Numeric Keypad Field
enum CardNumericField {
    case cardNumber
    case expDate
    case cvv
}

// MARK: - Keypad Key Model
struct KeypadItem: Identifiable {
    let id = UUID()
    let digit: String
    let letters: String
    var isBackspace: Bool = false
    var isEmpty: Bool = false
}

// MARK: - Main View
struct ShiftyAddPaymentMethodView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to return the newly added card
    var onAddCard: ((ShiftyPaymentCardItem) -> Void)?

    // State matched verbatim to Add New Card.pdf
    @State private var selectedMethod: AddPaymentTab = .creditCard
    @State private var cardHolderName: String = "Nguyen Van Linh"
    @State private var cardNumberDigits: String = "3356142465579999"
    @State private var expDateDigits: String = "0125"
    @State private var cvvDigits: String = "999"
    @State private var saveCardInfo: Bool = true
    @State private var activeNumericField: CardNumericField = .cardNumber

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let keypadBackground = Color(red: 0.93, green: 0.94, blue: 0.96)
    private let successGreen = Color(red: 0.27, green: 0.77, blue: 0.41)
    private let borderGray = Color.gray.opacity(0.18)

    // Custom Numeric Keypad layout matching Add New Card.pdf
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

    // Formatted Display Strings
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

    private var isCardNumberValid: Bool {
        cardNumberDigits.count == 16
    }

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Rounded Header
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            // PayPal / Credit Card Toggle Cards
                            paymentMethodTabs
                                .padding(.top, 20)

                            if selectedMethod == .creditCard {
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

                                // Number Card Field (Editable + Checkmark + Clear button)
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Number Card")
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundColor(.primary)

                                    HStack(spacing: 8) {
                                        TextField(
                                            "0000 0000 0000 0000",
                                            text: Binding(
                                                get: { formattedCardNumber },
                                                set: { newValue in
                                                    cardNumberDigits = String(newValue.filter { $0.isNumber }.prefix(16))
                                                }
                                            )
                                        )
                                        .keyboardType(.numberPad)
                                        .font(.system(size: 15.5, weight: .semibold, design: .monospaced))
                                        .foregroundColor(.primary)
                                        .onTapGesture {
                                            activeNumericField = .cardNumber
                                        }

                                        if !cardNumberDigits.isEmpty {
                                            Button {
                                                activeNumericField = .cardNumber
                                                cardNumberDigits = ""
                                            } label: {
                                                Image(systemName: "xmark.circle.fill")
                                                    .font(.system(size: 16))
                                                    .foregroundColor(.gray.opacity(0.55))
                                            }
                                            .buttonStyle(.plain)
                                        }

                                        if isCardNumberValid {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 19))
                                                .foregroundColor(successGreen)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .frame(height: 50)
                                    .background(sheetBackground)
                                    .cornerRadius(14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(
                                                activeNumericField == .cardNumber ? accentOrange : borderGray,
                                                lineWidth: activeNumericField == .cardNumber ? 1.5 : 1
                                            )
                                    )
                                }

                                // Exp. Date & CVV Side-by-Side Editable Fields
                                HStack(spacing: 14) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Exp. Date")
                                            .font(.system(size: 13.5, weight: .semibold))
                                            .foregroundColor(.primary)

                                        TextField(
                                            "MM/YY",
                                            text: Binding(
                                                get: { formattedExpDate },
                                                set: { newValue in
                                                    expDateDigits = String(newValue.filter { $0.isNumber }.prefix(4))
                                                }
                                            )
                                        )
                                        .keyboardType(.numberPad)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.primary)
                                        .padding(.horizontal, 16)
                                        .frame(height: 50)
                                        .background(sheetBackground)
                                        .cornerRadius(14)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(
                                                    activeNumericField == .expDate ? accentOrange : borderGray,
                                                    lineWidth: activeNumericField == .expDate ? 1.5 : 1
                                                )
                                        )
                                        .onTapGesture {
                                            activeNumericField = .expDate
                                        }
                                    }

                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("CVV")
                                            .font(.system(size: 13.5, weight: .semibold))
                                            .foregroundColor(.primary)

                                        TextField(
                                            "•••",
                                            text: Binding(
                                                get: { cvvDigits },
                                                set: { newValue in
                                                    cvvDigits = String(newValue.filter { $0.isNumber }.prefix(3))
                                                }
                                            )
                                        )
                                        .keyboardType(.numberPad)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.primary)
                                        .padding(.horizontal, 16)
                                        .frame(height: 50)
                                        .background(sheetBackground)
                                        .cornerRadius(14)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(
                                                    activeNumericField == .cvv ? accentOrange : borderGray,
                                                    lineWidth: activeNumericField == .cvv ? 1.5 : 1
                                                )
                                        )
                                        .onTapGesture {
                                            activeNumericField = .cvv
                                        }
                                    }
                                }

                                // Save this card information Checkbox
                                Button {
                                    withAnimation(.easeInOut(duration: 0.16)) {
                                        saveCardInfo.toggle()
                                    }
                                } label: {
                                    HStack(spacing: 10) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 6)
                                                .fill(saveCardInfo ? accentOrange : Color.clear)
                                                .frame(width: 22, height: 22)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 6)
                                                        .stroke(
                                                            saveCardInfo ? accentOrange : Color.gray.opacity(0.45),
                                                            lineWidth: 1.5
                                                        )
                                                )

                                            if saveCardInfo {
                                                Image(systemName: "checkmark")
                                                    .font(.system(size: 11.5, weight: .bold))
                                                    .foregroundColor(.white)
                                            }
                                        }

                                        Text("Save this card information")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.primary)

                                        Spacer()
                                    }
                                }
                                .buttonStyle(.plain)
                                .padding(.top, 2)
                            } else {
                                // PayPal Placeholder Form
                                VStack(spacing: 14) {
                                    Image(systemName: "p.circle.fill")
                                        .font(.system(size: 46))
                                        .foregroundColor(Color(red: 0.00, green: 0.44, blue: 0.85))
                                        .padding(.top, 12)

                                    Text("Connect your PayPal account for fast and secure checkout.")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 12)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 28)
                                .background(sheetBackground)
                                .cornerRadius(18)
                            }

                            // Full-Width Orange "Add" Button
                            Button {
                                handleAddCard()
                            } label: {
                                Text("Add")
                                    .font(.system(size: 16.5, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 52)
                                    .background(accentOrange)
                                    .cornerRadius(16)
                                    .shadow(color: accentOrange.opacity(0.28), radius: 8, x: 0, y: 4)
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 4)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                    }

                    // 3. Built-in Custom Numeric Keypad
                    if selectedMethod == .creditCard {
                        customNumericKeypad
                    }
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert("Payment Method", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section
    private var headerSection: some View {
        HStack {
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

            Text("Add Payment Method")
                .font(.system(size: 18.5, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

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
        .padding(.bottom, 16)
        .background(darkBarColor)
        .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
    }

    // MARK: - 2. PayPal / Credit Card Tabs
    private var paymentMethodTabs: some View {
        HStack(spacing: 14) {
            ForEach(AddPaymentTab.allCases, id: \.self) { tab in
                let isSelected = selectedMethod == tab

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedMethod = tab
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(isSelected ? .white : darkBarColor)

                        Text(tab.rawValue)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(isSelected ? .white : .primary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(isSelected ? darkBarColor : sheetBackground)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? darkBarColor : borderGray, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 3. Custom Numeric Keypad
    private var customNumericKeypad: some View {
        LazyVGrid(columns: keypadColumns, spacing: 8) {
            ForEach(keypadItems) { item in
                if item.isEmpty {
                    Color.clear
                        .frame(height: 50)
                } else if item.isBackspace {
                    Button {
                        handleBackspace()
                    } label: {
                        Image(systemName: "delete.left.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(darkBarColor)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } else {
                    Button {
                        handleDigitTap(item.digit)
                    } label: {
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
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .padding(.bottom, 26)
        .background(keypadBackground)
    }

    // MARK: - Keypad Input Helpers
    private func handleDigitTap(_ digit: String) {
        switch activeNumericField {
        case .cardNumber:
            if cardNumberDigits.count < 16 {
                cardNumberDigits.append(digit)
            }
        case .expDate:
            if expDateDigits.count < 4 {
                expDateDigits.append(digit)
            }
        case .cvv:
            if cvvDigits.count < 3 {
                cvvDigits.append(digit)
            }
        }
    }

    private func handleBackspace() {
        switch activeNumericField {
        case .cardNumber:
            if !cardNumberDigits.isEmpty {
                cardNumberDigits.removeLast()
            }
        case .expDate:
            if !expDateDigits.isEmpty {
                expDateDigits.removeLast()
            }
        case .cvv:
            if !cvvDigits.isEmpty {
                cvvDigits.removeLast()
            }
        }
    }

    private func handleAddCard() {
        if selectedMethod == .paypal {
            triggerAlert("PayPal account linked successfully.")
            return
        }

        let last4 = String(cardNumberDigits.suffix(4))
        let prefix4 = String(cardNumberDigits.prefix(4))
        let masked = "\(prefix4.isEmpty ? "3356" : prefix4)-XXXX-XXXX - \(last4.isEmpty ? "9999" : last4)"

        let newCard = ShiftyPaymentCardItem(
            cardNumber: masked,
            holderName: cardHolderName.isEmpty ? "Nguyen Van Linh" : cardHolderName,
            validThru: formattedExpDate.isEmpty ? "01/25" : formattedExpDate,
            gradientColors: [
                Color(red: 0.12, green: 0.13, blue: 0.16),
                Color(red: 0.22, green: 0.24, blue: 0.29)
            ]
        )

        onAddCard?(newCard)
        if onAddCard != nil {
            dismiss()
        } else {
            triggerAlert("Card added!\nName: \(newCard.holderName)\nNumber: \(formattedCardNumber)\nExp: \(newCard.validThru) • Saved: \(saveCardInfo ? "Yes" : "No")")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyAddPaymentMethodView()
}
