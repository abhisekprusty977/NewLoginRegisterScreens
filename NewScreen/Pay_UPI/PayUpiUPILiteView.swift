//
//  GPayUPILiteView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Bank Account Option Model
struct UPILiteBankAccount: Identifiable, Equatable {
    let id = UUID()
    let bankName: String
    let maskedNumber: String
    let shortCode: String

    var displayLabel: String {
        "\(bankName) \(maskedNumber) to UPI Lite"
    }
}

// MARK: - Main Single-Page View
struct PayUpiUPILiteView: View {
    @Environment(\.dismiss) private var dismiss

    // Interactive State (Matched verbatim to IMG_0382.PNG)
    @State private var amountText: String = "500"
    @FocusState private var isAmountFocused: Bool
    @State private var isAutoTopUpEnabled: Bool = true

    // Bank Selector State
    @State private var selectedBank: UPILiteBankAccount = UPILiteBankAccount(
        bankName: "ICICI Bank",
        maskedNumber: "••••4666",
        shortCode: "i"
    )
    private let bankAccounts: [UPILiteBankAccount] = [
        UPILiteBankAccount(bankName: "ICICI Bank", maskedNumber: "••••4666", shortCode: "i"),
        UPILiteBankAccount(bankName: "SBI Bank", maskedNumber: "••••8210", shortCode: "SBI"),
        UPILiteBankAccount(bankName: "HDFC Bank", maskedNumber: "••••3194", shortCode: "H")
    ]
    @State private var showBankPickerSheet: Bool = false

    // UI Sheets & Alerts
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Parsed numeric amount
    private var amountValue: Int {
        Int(amountText.filter { $0.isNumber }) ?? 0
    }

    private var formattedAmount: String {
        amountValue > 0 ? "₹\(amountValue)" : "₹0"
    }

    private var isValidAmount: Bool {
        amountValue >= 1 && amountValue <= 2000
    }

    // Design System Colors (Matched strictly to IMG_0382.PNG)
    private let bannerBg = Color(red: 0.96, green: 0.97, blue: 0.99)
    private let bannerBottomStrip = Color(red: 0.74, green: 0.85, blue: 0.99)
    private let softBlue = Color(red: 0.56, green: 0.73, blue: 0.98)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let transferCardBg = Color(red: 0.95, green: 0.97, blue: 0.99)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.30, green: 0.32, blue: 0.35)
    private let iciciOrange = Color(red: 0.95, green: 0.43, blue: 0.13)
    private let iciciMaroon = Color(red: 0.68, green: 0.14, blue: 0.14)
    private let upiOrange = Color(red: 0.95, green: 0.48, blue: 0.13)
    private let upiGreen = Color(red: 0.08, green: 0.56, blue: 0.24)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar (<, ?, ⋮)
                headerBar

                // 2. Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Hero Illustration Banner (GeometryReader bounded)
                        heroBannerIllustration

                        // Content Section
                        VStack(alignment: .leading, spacing: 0) {
                            Text("UPI Lite")
                                .font(.system(size: 24, weight: .regular))
                                .foregroundColor(textPrimary)
                                .padding(.top, 26)

                            Text("Fast, safe, and PIN-free payments up to ₹1000")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(textPrimary)
                                .padding(.top, 18)

                            // Floating-Label Outlined Amount TextField
                            floatingAmountField
                                .padding(.top, 26)

                            // Set up auto top-up Checkbox Row
                            autoTopUpRow
                                .padding(.top, 24)

                            Spacer(minLength: 42)

                            // Transfer from Bank Card
                            transferFromCard

                            // Full-width Blue "Add ₹500" Pill Button
                            Button {
                                handleAddMoney()
                            } label: {
                                Text("Add \(formattedAmount)")
                                    .font(.system(size: 15.5, weight: .medium))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(isValidAmount ? primaryBlue : Color.gray.opacity(0.45))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            .disabled(!isValidAmount)
                            .padding(.top, 22)

                            // Terms of Service & Privacy Notice Disclaimer
                            termsDisclaimerView
                                .padding(.top, 16)

                            // "POWERED BY UPI" Footer
                            poweredByUPIFooter
                                .padding(.top, 24)
                                .padding(.bottom, 24)
                        }
                        .padding(.horizontal, 22)
                    }
                    .frame(maxWidth: .infinity)
                }
                .onTapGesture {
                    isAmountFocused = false
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showBankPickerSheet) {
            bankPickerSheet
                .presentationDetents([.height(300)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("UPI Lite Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("UPI Lite FAQs") {
                triggerAlert(title: "UPI Lite FAQs", message: "Enjoy instant, PIN-free payments up to ₹1,000 directly from your device balance.")
            }
            Button("Disable UPI Lite", role: .destructive) {
                triggerAlert(title: "Disable UPI Lite", message: "Any remaining balance will be transferred back to \(selectedBank.bankName) \(selectedBank.maskedNumber).")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Sticky Top Navigation Bar
    private var headerBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer()

            HStack(spacing: 4) {
                Button {
                    triggerAlert(
                        title: "About UPI Lite",
                        message: "UPI Lite lets you make fast, safe, and PIN-free payments up to ₹1000. Your balance stays on this device only."
                    )
                } label: {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundColor(textPrimary)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Button {
                    showMenuSheet = true
                } label: {
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .frame(width: 36, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.white)
    }

    // MARK: - 2. Hero Illustration Banner (IMG_0382.PNG)
    private var heroBannerIllustration: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .bottom) {
                bannerBg

                // Bottom soft blue floor strip
                Rectangle()
                    .fill(bannerBottomStrip)
                    .frame(height: 36)

                // Left Basket with Orange
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(softBlue.opacity(0.65), lineWidth: 5)
                        .frame(width: 78, height: 96)
                        .background(Color.white.opacity(0.4))
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 52, height: 52)
                        .overlay(
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 12))
                                .foregroundColor(upiGreen)
                                .offset(y: -6)
                        )
                        .offset(x: 6, y: 18)
                }
                .position(x: w * 0.08, y: 124)

                // Center Blue QR Stand
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(softBlue)
                        .frame(width: 108, height: 132)
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white)
                        .frame(width: 78, height: 78)
                        .overlay(
                            Image(systemName: "qrcode.viewfinder")
                                .font(.system(size: 50, weight: .medium))
                                .foregroundColor(textPrimary)
                        )
                }
                .position(x: w * 0.455, y: 124)

                // Right Hand Holding Phone ("G Pay / UPI LITE / ₹1000 / Pay")
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white)
                        .frame(width: 92, height: 158)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color(red: 0.44, green: 0.46, blue: 0.49), lineWidth: 6)
                        )
                        .overlay(
                            VStack(spacing: 5) {
                                HStack(spacing: 3) {
                                    Text("G")
                                        .font(.system(size: 14, weight: .heavy))
                                        .foregroundColor(linkBlue)
                                    Text("Pay")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(textSecondary)
                                }
                                Text("UPI LITE")
                                    .font(.system(size: 9, weight: .black))
                                    .italic()
                                    .foregroundColor(textSecondary)
                                    .padding(.bottom, 6)

                                Text("₹1000")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(linkBlue)

                                Text("Pay")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 4)
                                    .background(linkBlue)
                                    .clipShape(Capsule())
                            }
                        )

                    // Hand silhouette on right edge of phone
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 46))
                        .foregroundColor(Color(red: 0.62, green: 0.42, blue: 0.28))
                        .rotationEffect(.degrees(-25))
                        .offset(x: 42, y: 44)
                }
                .position(x: w * 0.745, y: 128)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 224)
        .clipped()
    }

    // MARK: - 3. Floating-Label Outlined Amount Input Field
    private var floatingAmountField: some View {
        ZStack(alignment: .topLeading) {
            HStack(spacing: 2) {
                Text("₹")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(textPrimary)

                TextField("500", text: $amountText)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(textPrimary)
                    .keyboardType(.numberPad)
                    .focused($isAmountFocused)

                Spacer()

                if !amountText.isEmpty {
                    Button {
                        amountText = ""
                        isAmountFocused = true
                    } label: {
                        Image(systemName: "xmark.circle")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundColor(textPrimary.opacity(0.8))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 58)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(isAmountFocused ? primaryBlue : Color.gray.opacity(0.65), lineWidth: isAmountFocused ? 1.5 : 1)
            )
            .padding(.top, 8)

            // Floating Label breaking top border
            Text("Add money to UPI Lite")
                .font(.system(size: 12.5, weight: .regular))
                .foregroundColor(isAmountFocused ? primaryBlue : textSecondary)
                .padding(.horizontal, 6)
                .background(Color.white)
                .padding(.leading, 12)
        }
    }

    // MARK: - 4. Set up auto top-up Checkbox Row
    private var autoTopUpRow: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.16)) {
                isAutoTopUpEnabled.toggle()
            }
        } label: {
            HStack(alignment: .top, spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(isAutoTopUpEnabled ? primaryBlue : Color.white)
                        .frame(width: 20, height: 20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .stroke(isAutoTopUpEnabled ? primaryBlue : Color.gray.opacity(0.65), lineWidth: 1.5)
                        )
                    if isAutoTopUpEnabled {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .padding(.top, 2)

                VStack(alignment: .leading, spacing: 5) {
                    Text("Set up auto top-up")
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)

                    Text("Add \(formattedAmount) when balance is below \(formattedAmount)")
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                }

                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - 5. Transfer from Bank Card
    private var transferFromCard: some View {
        Button {
            showBankPickerSheet = true
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Transfer from")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(textPrimary)

                    Text(selectedBank.displayLabel)
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                }

                Spacer()

                // Bank Icon -> UPI Lite Triangle Icon
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                        .frame(width: 42, height: 28)
                        .overlay(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [iciciOrange, iciciMaroon],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 18, height: 18)
                                .overlay(
                                    Text(selectedBank.shortCode)
                                        .font(.system(size: selectedBank.shortCode.count > 1 ? 6 : 10, weight: .heavy, design: .serif))
                                        .italic()
                                        .foregroundColor(.white)
                                )
                        )

                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(textPrimary)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                        .frame(width: 42, height: 28)
                        .overlay(
                            Image(systemName: "play.fill")
                                .font(.system(size: 13))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [upiOrange, upiGreen],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        )
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(transferCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 6. Terms of Service & Privacy Notice
    private var termsDisclaimerView: some View {
        VStack(spacing: 3) {
            Text("Balance stays on this device only. By continuing, you agree to")
                .font(.system(size: 12.5))
                .foregroundColor(textPrimary.opacity(0.9))
                .multilineTextAlignment(.center)

            HStack(spacing: 4) {
                Text("the")
                    .font(.system(size: 12.5))
                    .foregroundColor(textPrimary.opacity(0.9))
                Button {
                    triggerAlert(title: "Terms of Service", message: "Opening Google Pay UPI Lite Terms of Service.")
                } label: {
                    Text("Terms of Service")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(linkBlue)
                        .underline()
                }
                .buttonStyle(.plain)

                Text("and")
                    .font(.system(size: 12.5))
                    .foregroundColor(textPrimary.opacity(0.9))

                Button {
                    triggerAlert(title: "Privacy Notice", message: "Opening Google Pay Privacy Notice.")
                } label: {
                    Text("Privacy Notice")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(linkBlue)
                        .underline()
                }
                .buttonStyle(.plain)

                Text(".")
                    .font(.system(size: 12.5))
                    .foregroundColor(textPrimary.opacity(0.9))
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 7. Powered by UPI Footer
    private var poweredByUPIFooter: some View {
        VStack(spacing: 1) {
            Text("POWERED BY")
                .font(.system(size: 7.5, weight: .semibold))
                .foregroundColor(textSecondary)
                .tracking(0.5)

            HStack(spacing: 2) {
                Text("UPI")
                    .font(.system(size: 20, weight: .black))
                    .italic()
                    .foregroundColor(textSecondary)
                Image(systemName: "play.fill")
                    .font(.system(size: 12))
                    .foregroundColor(upiGreen)
            }

            Text("UNIFIED PAYMENTS INTERFACE")
                .font(.system(size: 4.8, weight: .bold))
                .foregroundColor(textSecondary)
                .tracking(0.3)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Bank Picker Sheet
    private var bankPickerSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Select bank account")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)

            VStack(spacing: 10) {
                ForEach(bankAccounts) { bank in
                    Button {
                        selectedBank = bank
                        showBankPickerSheet = false
                    } label: {
                        HStack {
                            Text("\(bank.bankName) \(bank.maskedNumber)")
                                .font(.system(size: 15.5, weight: .medium))
                                .foregroundColor(textPrimary)
                            Spacer()
                            if bank == selectedBank {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(primaryBlue)
                            }
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 50)
                        .background(transferCardBg)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer()
        }
        .padding(.horizontal, 22)
    }

    // MARK: - Actions
    private func handleAddMoney() {
        isAmountFocused = false
        let autoText = isAutoTopUpEnabled ? " with auto top-up enabled below \(formattedAmount)." : "."
        triggerAlert(
            title: "Adding \(formattedAmount) to UPI Lite",
            message: "Transferring from \(selectedBank.bankName) \(selectedBank.maskedNumber)\(autoText)"
        )
    }

    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiUPILiteView()
}
