//
//  MobileLoginView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 18/12/26.
//

import SwiftUI

// MARK: - Main View
struct MobileLoginView: View {
    @State private var mobileNumber: String = "1712345678"
    @State private var password: String = "**************"
    @State private var isPasswordVisible: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @State private var countryCode: String = "+91"
    private let countryCodes = ["+91", "+1", "+44", "+61", "+971"]

    // Color Palette
    private let primaryBlack = Color.black
    private let borderGray = Color.gray.opacity(0.35)
    private let googleRed = Color(red: 0.92, green: 0.26, blue: 0.21)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Centered Login Title
                    Text("Login")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 44)
                        .padding(.bottom, 34)

                    // 2. Mobile Number Field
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

                            // Phone Number Text Field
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

                            // Trailing Valid Checkmark Icon
                            if mobileNumber.count == 10 {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.black)
                            }
                        }
                        .padding(.horizontal, 18)
                        .frame(height: 54)
                        .background(Color.white)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.gray.opacity(0.35), lineWidth: 1.2)
                        )
                    }

                    // 3. Password Field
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
                        .padding(.horizontal, 16)
                        .frame(height: 50)
                        .background(Color.white)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(borderGray, lineWidth: 1.2)
                        )
                    }
                    .padding(.top, 18)

                    // 4. Forgot Password Link (Right-aligned)
                    HStack {
                        Spacer()
                        Button("Forgot Password?") {
                            triggerAlert("Password reset requested for \(mobileNumber)")
                        }
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(.primary.opacity(0.85))
                    }
                    .padding(.top, 12)

                    // 5. Primary Login Button
                    Button {
                        handleLogin()
                    } label: {
                        Text("Login")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(primaryBlack)
                            .cornerRadius(10)
                    }
                    .padding(.top, 22)

                    // 6. Sign Up Link
                    HStack(spacing: 4) {
                        Text("Don't have an account?")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)

                        Button("Sign Up") {
                            triggerAlert("Navigate to Sign Up screen")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 18)

                    // 7. Divider: "or"
                    orDivider
                        .padding(.vertical, 22)

                    // 8. Social Login Buttons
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
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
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
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(borderGray, lineWidth: 1.2)
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // 9. Second Divider: "or"
                    orDivider
                        .padding(.vertical, 20)

                    // 10. Continue as Guest
                    Button {
                        triggerAlert("Continuing as Guest")
                    } label: {
                        Text("Continue as Guest")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)
                            .underline()
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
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

    // MARK: - Reusable "or" Divider
    private var orDivider: some View {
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
    }

    // MARK: - Helpers
    private func handleLogin() {
        let trimmedPhone = mobileNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedPhone.isEmpty {
            triggerAlert("Please enter your mobile number.")
        } else if password.isEmpty {
            triggerAlert("Please enter your password.")
        } else {
            triggerAlert("Logging in with \(trimmedPhone)")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    MobileLoginView()
}
