//
//  SignupWithGoogleView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 18/12/26.
//

import SwiftUI

// MARK: - Main View
struct SignupWithGoogleView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var fullName: String = "Abhisek Prusty"
    @State private var email: String = "Abhisek@gmail.com"
    @State private var password: String = "********"
    @State private var confirmPassword: String = "********"
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    @State private var acceptedTerms: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette (Matches ScreenFour / LoginWithGoogleView)
    private let primaryBlue = Color(red: 0.14, green: 0.44, blue: 0.92)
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
                        // 2. Centered Title
                        Text("Signup")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 8)
                            .padding(.bottom, 24)

                        // 3. Sign up with Google Button
                        Button {
                            triggerAlert("Sign up with Google tapped")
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

                                Text("Sign up with Google")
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

                        // 4. Divider: "or sign up with"
                        HStack(spacing: 12) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.25))
                                .frame(height: 1)

                            Text("or sign up with")
                                .font(.system(size: 13.5))
                                .foregroundColor(.gray)
                                .lineLimit(1)
                                .fixedSize()

                            Rectangle()
                                .fill(Color.gray.opacity(0.25))
                                .frame(height: 1)
                        }
                        .padding(.vertical, 22)

                        // 5. Full Name Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Full Name")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary.opacity(0.85))

                            TextField("Enter your full name", text: $fullName)
                                .textInputAutocapitalization(.words)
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

                        // 6. Email Address Field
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
                        .padding(.top, 16)

                        // 7. Password Field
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
                                .font(.system(size: 15))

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
                        .padding(.top, 16)

                        // 8. Confirm Password Field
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
                                .font(.system(size: 15))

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
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(borderGray, lineWidth: 1.2)
                            )
                        }
                        .padding(.top, 16)

                        // 9. Terms & Privacy Checkbox
                        Button {
                            acceptedTerms.toggle()
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(acceptedTerms ? primaryBlue : Color.white)
                                        .frame(width: 20, height: 20)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 4)
                                                .stroke(acceptedTerms ? primaryBlue : Color.gray.opacity(0.55), lineWidth: 1.4)
                                        )

                                    if acceptedTerms {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding(.top, 2)

                                (
                                    Text("By Creating an Account, I accept Hiring Hub ")
                                        .foregroundColor(.gray)
                                    + Text("terms of Use")
                                        .foregroundColor(primaryBlue)
                                    + Text(" and ")
                                        .foregroundColor(.gray)
                                    + Text("Privacy Policy")
                                        .foregroundColor(primaryBlue)
                                )
                                .font(.system(size: 13))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 18)

                        // 10. Primary Signup Button
                        Button {
                            handleSignup()
                        } label: {
                            Text("Signup")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(primaryBlue)
                                .cornerRadius(10)
                                .shadow(color: primaryBlue.opacity(0.25), radius: 6, x: 0, y: 3)
                        }
                        .padding(.top, 24)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
                }

                // 11. Bottom Sign In Link
                HStack(spacing: 4) {
                    Text("Have an Account?")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)

                    Button("Sign in here") {
                        triggerAlert("Navigate to Sign in screen")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(primaryBlue)
                }
                .padding(.vertical, 18)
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
    private func handleSignup() {
        if fullName.trimmingCharacters(in: .whitespaces).isEmpty {
            triggerAlert("Please enter your full name.")
        } else if email.trimmingCharacters(in: .whitespaces).isEmpty {
            triggerAlert("Please enter your email address.")
        } else if password != confirmPassword {
            triggerAlert("Passwords do not match.")
        } else if !acceptedTerms {
            triggerAlert("Please accept the Terms of Use and Privacy Policy.")
        } else {
            triggerAlert("Account created for \(fullName)!")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    SignupWithGoogleView()
}
