//
//  RegistrationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct RegistrationView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var countryCode: String = "+91"
    @State private var mobileNumber: String = "1712345678"
    @State private var email: String = "abc12@gmail.com"
    @State private var password: String = "*******"
    @State private var confirmPassword: String = "*********"
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let countryCodes = ["+91", "+1", "+44", "+61", "+971"]
    private let borderGray = Color.gray.opacity(0.35)
    private let googleRed = Color(red: 0.92, green: 0.26, blue: 0.21)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Centered Register Title
                    Text("Register")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 36)
                        .padding(.bottom, 30)

                    // 2. Mobile Number Field (Matches ScreenEight & ScreenNine style)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Enter your mobile number")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary.opacity(0.85))

                        HStack(spacing: 12) {
                            // Country Code Dropdown (+91 v)
                            Menu {
                                ForEach(countryCodes, id: \.self) { code in
                                    Button(code) {
                                        countryCode = code
                                    }
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Text(countryCode)
                                        .font(.system(size: 15.5, weight: .regular))
                                        .foregroundColor(.primary)

                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(.primary)
                                }
                            }

                            // Phone Number Input
                            TextField("0000000000", text: $mobileNumber)
                                .keyboardType(.numberPad)
                                .textContentType(.telephoneNumber)
                                .font(.system(size: 15.5))
                                .foregroundColor(.primary.opacity(0.8))
                                .onChange(of: mobileNumber) { _, newValue in
                                    let filtered = newValue.filter { $0.isNumber }
                                    mobileNumber = String(filtered.prefix(10))
                                }

                            Spacer(minLength: 4)

                            // Trailing Solid Black Checkmark Icon
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(mobileNumber.count == 10 ? .black : .gray.opacity(0.35))
                        }
                        .padding(.horizontal, 18)
                        .frame(height: 54)
                        .background(Color.white)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(borderGray, lineWidth: 1.2)
                        )
                    }

                    // 3. Email Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Enter your email")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary.opacity(0.85))

                        TextField("abc12@gmail.com", text: $email)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .font(.system(size: 15.5))
                            .foregroundColor(.primary.opacity(0.8))
                            .padding(.horizontal, 18)
                            .frame(height: 54)
                            .background(Color.white)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(borderGray, lineWidth: 1.2)
                            )
                    }
                    .padding(.top, 16)

                    // 4. Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Enter your password")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary.opacity(0.85))

                        HStack {
                            Group {
                                if isPasswordVisible {
                                    TextField("Enter your password", text: $password)
                                } else {
                                    SecureField("Enter your password", text: $password)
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
                        .padding(.horizontal, 18)
                        .frame(height: 54)
                        .background(Color.white)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(borderGray, lineWidth: 1.2)
                        )
                    }
                    .padding(.top, 16)

                    // 5. Re-Enter Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Re-Enter your password")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primary.opacity(0.85))

                        HStack {
                            Group {
                                if isConfirmPasswordVisible {
                                    TextField("Re-Enter your password", text: $confirmPassword)
                                } else {
                                    SecureField("Re-Enter your password", text: $confirmPassword)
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
                        .padding(.horizontal, 18)
                        .frame(height: 54)
                        .background(Color.white)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(borderGray, lineWidth: 1.2)
                        )
                    }
                    .padding(.top, 16)

                    // 6. Primary Black Button: Sign Up
                    Button {
                        handleSignUp()
                    } label: {
                        Text("Sign Up")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.black)
                            .cornerRadius(16)
                    }
                    .padding(.top, 26)

                    // 7. Bottom Sign In Link
                    HStack(spacing: 4) {
                        Text("Don't have an account?")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)

                        Button("Sign in") {
                            dismiss()
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 18)

                    // 8. Divider: "or"
                    HStack(spacing: 12) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.25))
                            .frame(height: 1)

                        Text("or")
                            .font(.system(size: 13.5))
                            .foregroundColor(.gray)
                            .lineLimit(1)
                            .fixedSize()

                        Rectangle()
                            .fill(Color.gray.opacity(0.25))
                            .frame(height: 1)
                    }
                    .padding(.vertical, 20)

                    // 9. Social Auth Buttons
                    VStack(spacing: 14) {
                        // Continue with Google
                        Button {
                            triggerAlert("Continue with Google tapped")
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 24, height: 24)
                                    Text("G")
                                        .font(.system(size: 17, weight: .bold, design: .rounded))
                                        .foregroundColor(googleRed)
                                }

                                Text("Continue with Google")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.primary.opacity(0.88))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(borderGray, lineWidth: 1.2)
                            )
                        }
                        .buttonStyle(.plain)

                        // Continue with Apple
                        Button {
                            triggerAlert("Continue with Apple tapped")
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "apple.logo")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.primary)

                                Text("Continue with Apple")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.primary.opacity(0.88))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(borderGray, lineWidth: 1.2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.bottom, 28)
                }
                .padding(.horizontal, 24)
            }
        }
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Helpers
    private func handleSignUp() {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if mobileNumber.count < 10 {
            triggerAlert("Please enter a valid 10-digit mobile number.")
        } else if trimmedEmail.isEmpty || !trimmedEmail.contains("@") {
            triggerAlert("Please enter a valid email address.")
        } else if password.isEmpty {
            triggerAlert("Please enter your password.")
        } else if password != confirmPassword {
            triggerAlert("Passwords do not match.")
        } else {
            triggerAlert("Registration successful for \(countryCode) \(mobileNumber)!")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    RegistrationView()
}
