//
//  ShiftyChangePasswordView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ShiftyChangePasswordView: View {
    @Environment(\.dismiss) private var dismiss

    enum ActiveField {
        case currentPassword
        case newPassword
        case confirmNewPassword
    }

    // Pre-filled to match Change Password.pdf prototype state
    @State private var currentPassword: String = "chj4x99nc2,#"
    @State private var newPassword: String = "123456"
    @State private var confirmNewPassword: String = "123456"
    @State private var isCurrentVisible: Bool = true
    @State private var isNewVisible: Bool = false
    @State private var activeField: ActiveField = .confirmNewPassword
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to Change Password.pdf & ShiftyEditProfileView
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let borderGray = Color.gray.opacity(0.24)
    private let labelGray = Color.gray.opacity(0.75)
    private let successGreen = Color(red: 0.27, green: 0.77, blue: 0.45)
    private let keypadBackground = Color(red: 0.94, green: 0.95, blue: 0.97)

    private var passwordsMatch: Bool {
        !newPassword.isEmpty && newPassword == confirmNewPassword
    }

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet + Bottom Keypad
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Title & Subtitle
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Change Password")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)

                            Text("Please note changing password will required\nagain login to the app.")
                                .font(.system(size: 14.5))
                                .foregroundColor(.gray)
                                .lineSpacing(4)
                        }
                        .padding(.top, 26)
                        .padding(.bottom, 28)

                        // Floating-Label Input Fields
                        VStack(spacing: 20) {
                            // Current Password (Visible by default per prototype)
                            FloatingLabelField(
                                label: "Current Password",
                                borderColor: borderGray,
                                labelColor: labelGray
                            ) {
                                HStack {
                                    Group {
                                        if isCurrentVisible {
                                            TextField("Current Password", text: $currentPassword)
                                                .textInputAutocapitalization(.never)
                                                .autocorrectionDisabled()
                                        } else {
                                            SecureField("Current Password", text: $currentPassword)
                                        }
                                    }
                                    .font(.system(size: 15.5, weight: .medium))
                                    .foregroundColor(.primary)

                                    Button {
                                        isCurrentVisible.toggle()
                                    } label: {
                                        Image(systemName: isCurrentVisible ? "eye" : "eye.slash")
                                            .font(.system(size: 16))
                                            .foregroundColor(.gray.opacity(0.65))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .onTapGesture {
                                activeField = .currentPassword
                            }

                            // New Password (Masked with Eye Toggle)
                            FloatingLabelField(
                                label: "New Password",
                                borderColor: borderGray,
                                labelColor: labelGray
                            ) {
                                HStack {
                                    Group {
                                        if isNewVisible {
                                            TextField("New Password", text: $newPassword)
                                                .textInputAutocapitalization(.never)
                                                .autocorrectionDisabled()
                                        } else {
                                            SecureField("New Password", text: $newPassword)
                                        }
                                    }
                                    .font(.system(size: isNewVisible ? 15.5 : 18, weight: .bold))
                                    .foregroundColor(.primary)

                                    Button {
                                        isNewVisible.toggle()
                                    } label: {
                                        Image(systemName: isNewVisible ? "eye" : "eye.slash")
                                            .font(.system(size: 16))
                                            .foregroundColor(.gray.opacity(0.65))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .onTapGesture {
                                activeField = .newPassword
                            }

                            // Confirm New Password (Green Border + Green Dots + Green Checkmark when matched)
                            FloatingLabelField(
                                label: "Confirm New Password",
                                borderColor: passwordsMatch ? successGreen : borderGray,
                                labelColor: labelGray
                            ) {
                                HStack {
                                    SecureField("Confirm New Password", text: $confirmNewPassword)
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(passwordsMatch ? successGreen : .primary)

                                    if passwordsMatch {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 13.5, weight: .bold))
                                            .foregroundColor(successGreen)
                                    }
                                }
                            }
                            .onTapGesture {
                                activeField = .confirmNewPassword
                            }
                        }

                        Spacer()

                        // Full-Width Orange Save Password Button
                        Button {
                            handleSavePassword()
                        } label: {
                            Text("Save Password")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(accentOrange)
                                .cornerRadius(16)
                                .shadow(color: accentOrange.opacity(0.28), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                        .padding(.bottom, 16)
                    }
                    .padding(.horizontal, 20)

                    // 3. Custom Numeric Keypad (Matching Prototype)
                    CustomChangePasswordKeypad(
                        onDigitTap: { digit in
                            appendDigit(digit)
                        },
                        onDeleteTap: {
                            deleteLastCharacter()
                        }
                    )
                    .padding(.horizontal, 8)
                    .padding(.top, 10)
                    .padding(.bottom, 16)
                    .background(keypadBackground)
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert("Change Password", isPresented: $showAlert) {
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

            // Center: Change Password Title
            Text("Change Password")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right balance spacer
            Color.clear
                .frame(width: 40, height: 40)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .background(darkBarColor)
    }

    // MARK: - Keypad Routing Helpers
    private func appendDigit(_ digit: String) {
        switch activeField {
        case .currentPassword:
            currentPassword.append(digit)
        case .newPassword:
            newPassword.append(digit)
        case .confirmNewPassword:
            confirmNewPassword.append(digit)
        }
    }

    private func deleteLastCharacter() {
        switch activeField {
        case .currentPassword:
            if !currentPassword.isEmpty { currentPassword.removeLast() }
        case .newPassword:
            if !newPassword.isEmpty { newPassword.removeLast() }
        case .confirmNewPassword:
            if !confirmNewPassword.isEmpty { confirmNewPassword.removeLast() }
        }
    }

    // MARK: - Validation Helper
    private func handleSavePassword() {
        if currentPassword.isEmpty {
            triggerAlert("Please enter your current password.")
        } else if newPassword.isEmpty {
            triggerAlert("Please enter a new password.")
        } else if newPassword != confirmNewPassword {
            triggerAlert("New password and confirm password do not match.")
        } else {
            triggerAlert("Password updated successfully! Please log in again.")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Custom Numeric Keypad
struct CustomChangePasswordKeypad: View {
    let onDigitTap: (String) -> Void
    let onDeleteTap: () -> Void

    private let rows: [[(digit: String, letters: String)]] = [
        [("1", ""), ("2", "ABC"), ("3", "DEF")],
        [("4", "GHI"), ("5", "JKL"), ("6", "MNO")],
        [("7", "PQRS"), ("8", "TUV"), ("9", "WXYZ")]
    ]

    var body: some View {
        VStack(spacing: 8) {
            // Rows 1 - 9
            ForEach(0..<rows.count, id: \.self) { rowIndex in
                HStack(spacing: 8) {
                    ForEach(rows[rowIndex], id: \.digit) { key in
                        Button {
                            onDigitTap(key.digit)
                        } label: {
                            VStack(spacing: 1) {
                                Text(key.digit)
                                    .font(.system(size: 24, weight: .regular))
                                    .foregroundColor(.primary)

                                Text(key.letters)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.primary.opacity(0.65))
                                    .frame(height: 12)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white)
                            .cornerRadius(8)
                            .shadow(color: .black.opacity(0.12), radius: 0.5, x: 0, y: 1)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Bottom Row: Empty | 0 | Backspace
            HStack(spacing: 8) {
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)

                Button {
                    onDigitTap("0")
                } label: {
                    Text("0")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white)
                        .cornerRadius(8)
                        .shadow(color: .black.opacity(0.12), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)

                Button {
                    onDeleteTap()
                } label: {
                    Image(systemName: "delete.left")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ShiftyChangePasswordView()
}
