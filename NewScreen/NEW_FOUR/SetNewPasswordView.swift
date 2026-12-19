//
//  SetNewPasswordView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct SetNewPasswordView: View {
    @Environment(\.dismiss) private var dismiss

    enum ActiveField {
        case password
        case confirmPassword
    }

    @State private var password: String = "••••••"
    @State private var confirmPassword: String = "••••••"
    @State private var activeField: ActiveField = .password
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    @State private var isShiftEnabled: Bool = true
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matching ScreenSeventeen–ScreenTwentyOne
    private let primaryBlue = Color(red: 0.08, green: 0.45, blue: 0.95)
    private let borderGray = Color.gray.opacity(0.28)
    private let fieldBackground = Color(red: 0.98, green: 0.98, blue: 0.99)
    private let keyboardBackground = Color(red: 0.82, green: 0.84, blue: 0.86)
    private let specialKeyColor = Color(red: 0.67, green: 0.69, blue: 0.72)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Header & Form Content
                VStack(alignment: .leading, spacing: 0) {
                    // Title & Subtitle
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Set new password")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.primary)

                        Text("Create strong and secured\nnew password.")
                            .font(.system(size: 17, weight: .regular))
                            .foregroundColor(.gray)
                            .lineSpacing(4)
                    }
                    .padding(.top, 44)
                    .padding(.bottom, 30)

                    // Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary.opacity(0.85))

                        HStack {
                            Group {
                                if isPasswordVisible {
                                    TextField("Password", text: $password)
                                } else {
                                    SecureField("Password", text: $password)
                                }
                            }
                            .font(.system(size: 15.5))

                            Button {
                                isPasswordVisible.toggle()
                            } label: {
                                Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 52)
                        .background(fieldBackground)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(activeField == .password ? primaryBlue : borderGray, lineWidth: activeField == .password ? 1.5 : 1.1)
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            activeField = .password
                        }
                    }

                    // Confirm Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Confirm Password")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary.opacity(0.85))

                        HStack {
                            Group {
                                if isConfirmPasswordVisible {
                                    TextField("Confirm Password", text: $confirmPassword)
                                } else {
                                    SecureField("Confirm Password", text: $confirmPassword)
                                }
                            }
                            .font(.system(size: 15.5))

                            Button {
                                isConfirmPasswordVisible.toggle()
                            } label: {
                                Image(systemName: isConfirmPasswordVisible ? "eye" : "eye.slash")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 52)
                        .background(fieldBackground)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(activeField == .confirmPassword ? primaryBlue : borderGray, lineWidth: activeField == .confirmPassword ? 1.5 : 1.1)
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            activeField = .confirmPassword
                        }
                    }
                    .padding(.top, 18)

                    Spacer()

                    // Full-Width Save Password Button
                    Button {
                        handleSavePassword()
                    } label: {
                        Text("Save Password")
                            .font(.system(size: 16.5, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(primaryBlue)
                            .cornerRadius(14)
                            .shadow(color: primaryBlue.opacity(0.25), radius: 6, x: 0, y: 3)
                    }
                    .padding(.bottom, 18)
                }
                .padding(.horizontal, 24)

                // 2. Custom iOS-Style QWERTY Keyboard
                CustomSetPasswordKeyboard(
                    isShiftEnabled: $isShiftEnabled,
                    onKeyTap: { char in
                        let value = isShiftEnabled ? char.uppercased() : char.lowercased()
                        if activeField == .password {
                            password.append(value)
                        } else {
                            confirmPassword.append(value)
                        }
                    },
                    onDeleteTap: {
                        if activeField == .password, !password.isEmpty {
                            password.removeLast()
                        } else if activeField == .confirmPassword, !confirmPassword.isEmpty {
                            confirmPassword.removeLast()
                        }
                    },
                    onSpaceTap: {
                        if activeField == .password {
                            password.append(" ")
                        } else {
                            confirmPassword.append(" ")
                        }
                    },
                    onGoTap: {
                        handleSavePassword()
                    },
                    keyboardBackground: keyboardBackground,
                    specialKeyColor: specialKeyColor
                )
            }
        }
        .navigationBarHidden(true)
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Helpers
    private func handleSavePassword() {
        if password.isEmpty {
            triggerAlert("Please enter a new password.")
        } else if password != confirmPassword {
            triggerAlert("Passwords do not match.")
        } else {
            triggerAlert("Your new password has been saved successfully!")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Custom QWERTY Keyboard
struct CustomSetPasswordKeyboard: View {
    @Binding var isShiftEnabled: Bool
    let onKeyTap: (String) -> Void
    let onDeleteTap: () -> Void
    let onSpaceTap: () -> Void
    let onGoTap: () -> Void
    let keyboardBackground: Color
    let specialKeyColor: Color

    private let row1 = ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"]
    private let row2 = ["A", "S", "D", "F", "G", "H", "J", "K", "L"]
    private let row3 = ["Z", "X", "C", "V", "B", "N", "M"]

    var body: some View {
        VStack(spacing: 11) {
            // Row 1: Q - P
            HStack(spacing: 6) {
                ForEach(row1, id: \.self) { key in
                    keyButton(label: key)
                }
            }

            // Row 2: A - L
            HStack(spacing: 6) {
                ForEach(row2, id: \.self) { key in
                    keyButton(label: key)
                }
            }
            .padding(.horizontal, 18)

            // Row 3: Shift | Z - M | Backspace
            HStack(spacing: 6) {
                Button {
                    isShiftEnabled.toggle()
                } label: {
                    Image(systemName: isShiftEnabled ? "shift.fill" : "shift")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.primary)
                        .frame(width: 42, height: 42)
                        .background(isShiftEnabled ? Color.white : specialKeyColor)
                        .cornerRadius(6)
                        .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)

                Spacer(minLength: 2)

                ForEach(row3, id: \.self) { key in
                    keyButton(label: key)
                }

                Spacer(minLength: 2)

                Button {
                    onDeleteTap()
                } label: {
                    Image(systemName: "delete.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.primary)
                        .frame(width: 42, height: 42)
                        .background(specialKeyColor)
                        .cornerRadius(6)
                        .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)
            }

            // Row 4: 123 | space | Go
            HStack(spacing: 6) {
                Button {
                    // Toggle numeric layout hook
                } label: {
                    Text("123")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.primary)
                        .frame(width: 88, height: 42)
                        .background(specialKeyColor)
                        .cornerRadius(6)
                        .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)

                Button {
                    onSpaceTap()
                } label: {
                    Text("space")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(Color.white)
                        .cornerRadius(6)
                        .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)

                Button {
                    onGoTap()
                } label: {
                    Text("Go")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.primary)
                        .frame(width: 88, height: 42)
                        .background(specialKeyColor)
                        .cornerRadius(6)
                        .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)
            }

            // Bottom Emoji & Microphone Bar
            HStack {
                Image(systemName: "face.smiling")
                    .font(.system(size: 24))
                    .foregroundColor(Color.black.opacity(0.55))

                Spacer()

                Image(systemName: "mic")
                    .font(.system(size: 22))
                    .foregroundColor(Color.black.opacity(0.55))
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
        }
        .padding(.horizontal, 4)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(keyboardBackground.ignoresSafeArea(edges: .bottom))
    }

    private func keyButton(label: String) -> some View {
        Button {
            onKeyTap(label)
        } label: {
            Text(isShiftEnabled ? label.uppercased() : label.lowercased())
                .font(.system(size: 21, weight: .regular))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(Color.white)
                .cornerRadius(6)
                .shadow(color: .black.opacity(0.25), radius: 0.5, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    SetNewPasswordView()
}
