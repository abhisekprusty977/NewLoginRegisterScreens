//
//  ForgotPasswordView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 18/12/26.
//

import SwiftUI

// MARK: - Main View
struct ForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var email: String = "Abhisek@gmail.com"
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette (Matches ScreenFour, ScreenFive & ScreenSix)
    private let primaryBlue = Color(red: 0.14, green: 0.44, blue: 0.92)
    private let borderGray = Color.gray.opacity(0.32)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Menu Icon)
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

                    Button {
                        triggerAlert("Menu tapped")
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.primary)
                            .frame(width: 40, height: 40)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Title & Subtitle
                        VStack(spacing: 12) {
                            Text("Forgot Password")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.center)

                            Text("Enter the email address registered with your account. We'll send you a link to reset your password.")
                                .font(.system(size: 14.5))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 36)
                        .padding(.horizontal, 8)

                        // 3. Email Address Field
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
                        .padding(.top, 38)

                        // 4. Primary Button: Submit
                        Button {
                            handleSubmit()
                        } label: {
                            Text("Submit")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(primaryBlue)
                                .cornerRadius(10)
                                .shadow(color: primaryBlue.opacity(0.25), radius: 6, x: 0, y: 3)
                        }
                        .padding(.top, 30)

                        // 5. Bottom Login Link
                        HStack(spacing: 4) {
                            Text("Remembered password?")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)

                            Button("Login to your account") {
                                dismiss()
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(primaryBlue)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 24)
                    }
                    .padding(.horizontal, 24)
                }

                Spacer()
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
    private func handleSubmit() {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedEmail.isEmpty || !trimmedEmail.contains("@") {
            triggerAlert("Please enter a valid email address.")
        } else {
            triggerAlert("A password reset link has been sent to \(trimmedEmail).")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ForgotPasswordView()
}
