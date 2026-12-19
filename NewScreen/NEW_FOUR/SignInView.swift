//
//  SignInView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct SignInView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var email: String = "hannah.turin@email.com"
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var rememberMe: Bool = true
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matching ScreenSeventeen
    private let primaryBlue = Color(red: 0.08, green: 0.45, blue: 0.95)
    private let borderGray = Color.gray.opacity(0.28)
    private let fieldBackground = Color(red: 0.98, green: 0.98, blue: 0.99)
    private let googleRed = Color(red: 0.92, green: 0.26, blue: 0.21)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 1. Header Title & Subtitle
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Let's Sign You In")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(.primary)

                            Text("Welcome back, you've\nbeen missed!")
                                .font(.system(size: 17, weight: .regular))
                                .foregroundColor(.gray)
                                .lineSpacing(4)
                        }
                        .padding(.top, 44)
                        .padding(.bottom, 34)

                        // 2. Email Address Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email Address")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary.opacity(0.85))

                            TextField("hannah.turin@email.com", text: $email)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.system(size: 15.5))
                                .padding(.horizontal, 16)
                                .frame(height: 52)
                                .background(fieldBackground)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(borderGray, lineWidth: 1.1)
                                )
                        }

                        // 3. Password Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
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
                            .frame(height: 52)
                            .background(fieldBackground)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(borderGray, lineWidth: 1.1)
                            )
                        }
                        .padding(.top, 20)

                        // 4. Remember Me Checkbox & Forgot Password? Link
                        HStack {
                            Button {
                                rememberMe.toggle()
                            } label: {
                                HStack(alignment: .center, spacing: 10) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(rememberMe ? primaryBlue : Color.white)
                                            .frame(width: 20, height: 20)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 4)
                                                    .stroke(
                                                        rememberMe ? primaryBlue : Color.gray.opacity(0.55),
                                                        lineWidth: 1.4
                                                    )
                                            )

                                        if rememberMe {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                    }

                                    Text("Remember Me")
                                        .font(.system(size: 14))
                                        .foregroundColor(.primary.opacity(0.8))
                                }
                            }
                            .buttonStyle(.plain)

                            Spacer()

                            Button("Forgot Password?") {
                                triggerAlert("Forgot Password tapped for \(email)")
                            }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(primaryBlue)
                        }
                        .padding(.top, 18)

                        // 5. Primary Login Button
                        Button {
                            handleLogin()
                        } label: {
                            Text("Login")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(primaryBlue)
                                .cornerRadius(14)
                                .shadow(color: primaryBlue.opacity(0.25), radius: 6, x: 0, y: 3)
                        }
                        .padding(.top, 30)

                        // 6. Divider: "OR"
                        HStack(spacing: 12) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.25))
                                .frame(height: 1)

                            Text("OR")
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundColor(.gray)
                                .lineLimit(1)
                                .fixedSize()

                            Rectangle()
                                .fill(Color.gray.opacity(0.25))
                                .frame(height: 1)
                        }
                        .padding(.vertical, 26)

                        // 7. Continue with Google Button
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
                                    .font(.system(size: 15.5, weight: .medium))
                                    .foregroundColor(.primary.opacity(0.88))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(borderGray, lineWidth: 1.2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                }

                // 8. Bottom Sign Up Link
                HStack(spacing: 4) {
                    Text("Don't have an account?")
                        .font(.system(size: 14.5))
                        .foregroundColor(.gray)

                    Button("Sign Up") {
                        triggerAlert("Navigate to Sign Up screen")
                    }
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(primaryBlue)
                }
                .padding(.vertical, 20)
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
    private func handleLogin() {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedEmail.isEmpty || !trimmedEmail.contains("@") {
            triggerAlert("Please enter a valid email address.")
        } else if password.isEmpty {
            triggerAlert("Please enter your password.")
        } else {
            triggerAlert("Signed in as \(trimmedEmail)")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    SignInView()
}
