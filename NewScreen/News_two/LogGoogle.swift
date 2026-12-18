//
//  LogGoogle.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 18/12/26.
//

import SwiftUI

// MARK: - Main View
struct LoginWithGoogleView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var email: String = "Abhisek@gmail.com"
    @State private var password: String = "********"
    @State private var isPasswordVisible: Bool = false
    @State private var keepMeSignedIn: Bool = true
    @State private var showPasswordError: Bool = true
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette
    private let primaryBlue = Color(red: 0.14, green: 0.44, blue: 0.92)
    private let errorRed = Color(red: 0.88, green: 0.22, blue: 0.22)
    private let borderGray = Color.gray.opacity(0.32)
    private let googleRed = Color(red: 0.92, green: 0.26, blue: 0.21)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Back Navigation Bar
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.primary)
                            .frame(width: 40, height: 40)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Title
                        Text("Login")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 10)
                            .padding(.bottom, 26)

                        // 3. Sign in with Google Button
                        Button {
                            triggerAlert("Sign in with Google tapped")
                        } label: {
                            HStack(spacing: 12) {
                                // Google "G" Badge
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 24, height: 24)
                                    Text("G")
                                        .font(.system(size: 17, weight: .bold, design: .rounded))
                                        .foregroundColor(googleRed)
                                }

                                Text("Sign in with Google")
                                    .font(.system(size: 15.5, weight: .medium))
                                    .foregroundColor(.primary.opacity(0.85))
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

                        // 4. Divider: "or sign in with"
                        HStack(spacing: 12) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.25))
                                .frame(height: 1)

                            Text("or sign in with")
                                .font(.system(size: 13.5))
                                .foregroundColor(.gray)
                                .lineLimit(1)
                                .fixedSize()

                            Rectangle()
                                .fill(Color.gray.opacity(0.25))
                                .frame(height: 1)
                        }
                        .padding(.vertical, 26)

                        // 5. Email Address Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email Address")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary.opacity(0.85))

                            TextField("Enter your email", text: $email)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.system(size: 15))
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(borderGray, lineWidth: 1.2)
                                )
                        }

                        // 6. Password Field + Forgot Password + Validation Error
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Password")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.primary.opacity(0.85))

                                Spacer()

                                Button("Forgot Password") {
                                    triggerAlert("Forgot Password tapped")
                                }
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundColor(primaryBlue)
                            }

                            HStack {
                                Group {
                                    if isPasswordVisible {
                                        TextField("Password", text: $password)
                                    } else {
                                        SecureField("Password", text: $password)
                                    }
                                }
                                .font(.system(size: 15))
                                .onChange(of: password) { _, newValue in
                                    // Clear error automatically when user edits the password
                                    if !newValue.isEmpty {
                                        showPasswordError = false
                                    }
                                }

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
                                    .stroke(showPasswordError ? errorRed : borderGray, lineWidth: 1.2)
                            )

                            // Inline Error Message
                            if showPasswordError {
                                HStack(spacing: 6) {
                                    Image(systemName: "exclamationmark.circle")
                                        .font(.system(size: 12))
                                    Text("Please enter correct password")
                                        .font(.system(size: 12.5))
                                }
                                .foregroundColor(errorRed)
                                .padding(.top, 2)
                            }
                        }
                        .padding(.top, 20)

                        // 7. Keep me signed in Checkbox
                        Button {
                            keepMeSignedIn.toggle()
                        } label: {
                            HStack(alignment: .center, spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(keepMeSignedIn ? primaryBlue : Color.white)
                                        .frame(width: 20, height: 20)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 4)
                                                .stroke(keepMeSignedIn ? primaryBlue : Color.gray.opacity(0.55), lineWidth: 1.4)
                                        )

                                    if keepMeSignedIn {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }

                                Text("Keep me signed in")
                                    .font(.system(size: 14))
                                    .foregroundColor(.primary.opacity(0.8))
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 18)

                        // 8. Primary Login Button
                        Button {
                            handleLogin()
                        } label: {
                            Text("Login")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(primaryBlue)
                                .cornerRadius(10)
                                .shadow(color: primaryBlue.opacity(0.25), radius: 6, x: 0, y: 3)
                        }
                        .padding(.top, 26)
                    }
                    .padding(.horizontal, 24)
                }

                // 9. Bottom Sign Up Link
                HStack(spacing: 4) {
                    Text("Don't have an Account?")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)

                    Button("Sign up here") {
                        triggerAlert("Navigate to Sign up screen")
                    }
                    .font(.system(size: 14, weight: .semibold))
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
        if password.isEmpty || password.count < 6 {
            showPasswordError = true
        } else {
            showPasswordError = false
            triggerAlert("Logged in as \(email)")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    LoginWithGoogleView()
}
