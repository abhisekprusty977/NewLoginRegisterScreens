//
//  GettingStartedView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct GettingStartedView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var currentAddress: String = ""
    @State private var zipCode: String = ""
    @State private var selectedState: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    @State private var agreedToTerms: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let states = [
        "Odisha", "Delhi", "Maharashtra", "Karnataka",
        "Tamil Nadu", "West Bengal", "Gujarat", "Telangana"
    ]

    private let primaryBlue = Color(red: 0.08, green: 0.45, blue: 0.95)
    private let borderGray = Color.gray.opacity(0.28)
    private let fieldBackground = Color(red: 0.97, green: 0.98, blue: 0.99)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Centered "Register" Title)
                ZStack {
                    Text("Register")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)

                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.primary)
                                .frame(width: 40, height: 40)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Spacer()
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)

                // 2. Scrollable Form Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .center, spacing: 0) {
                        // Title & Subtitle
                        VStack(alignment: .center, spacing: 8) {
                            Text("Getting Started")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.primary)

                            Text("Seems you are new here,\nLet's set up your profile.")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                                .lineSpacing(4)
                        }
                        .padding(.top, 18)
                        .padding(.bottom, 24)

                        // Distinct Field Types Matching Prototype
                        VStack(spacing: 14) {
                            // Type 1: Standard Text Input (Full Name)
                            floatingInputRow(
                                icon: "person",
                                label: "Full Name",
                                placeholder: "Full Name",
                                text: $fullName,
                                autocapitalization: .words
                            )

                            // Type 2: Email Input (Email Address)
                            floatingInputRow(
                                icon: "envelope",
                                label: "Email Address",
                                placeholder: "Email Address",
                                text: $email,
                                keyboardType: .emailAddress,
                                autocapitalization: .never
                            )

                            // Type 3: Location / Address Input (Current Address)
                            floatingInputRow(
                                icon: "mappin.and.ellipse",
                                label: "Current Address",
                                placeholder: "Current Address",
                                text: $currentAddress,
                                autocapitalization: .words
                            )

                            // Type 4 & 5: Split Row — Numeric Zip Code + Dropdown State
                            HStack(spacing: 12) {
                                // Numeric Zip Code Field
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Zip Code")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.gray)

                                    HStack(spacing: 8) {
                                        Image(systemName: "number")
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)

                                        TextField("000000", text: $zipCode)
                                            .keyboardType(.numberPad)
                                            .font(.system(size: 15))
                                            .onChange(of: zipCode) { _, newValue in
                                                let digits = newValue.filter { $0.isNumber }
                                                zipCode = String(digits.prefix(6))
                                            }
                                    }
                                    .padding(.horizontal, 12)
                                    .frame(height: 50)
                                    .background(fieldBackground)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(borderGray, lineWidth: 1)
                                    )
                                }
                                .frame(maxWidth: .infinity)

                                // Dropdown Menu State Field
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("State")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.gray)

                                    Menu {
                                        ForEach(states, id: \.self) { state in
                                            Button(state) {
                                                selectedState = state
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 8) {
                                            Text(selectedState.isEmpty ? "State" : selectedState)
                                                .font(.system(size: 15))
                                                .foregroundColor(selectedState.isEmpty ? .gray.opacity(0.65) : .primary)
                                                .lineLimit(1)

                                            Spacer()

                                            Image(systemName: "chevron.down")
                                                .font(.system(size: 12, weight: .semibold))
                                                .foregroundColor(.gray)
                                        }
                                        .padding(.horizontal, 14)
                                        .frame(height: 50)
                                        .background(fieldBackground)
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(borderGray, lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                                .frame(maxWidth: .infinity)
                            }

                            // Type 6: Secure Field with Visibility Toggle (Password)
                            secureInputRow(
                                icon: "lock",
                                label: "Password",
                                placeholder: "Password",
                                text: $password,
                                isVisible: $isPasswordVisible
                            )

                            // Type 7: Secure Field with Visibility Toggle (Confirm Password)
                            secureInputRow(
                                icon: "lock.shield",
                                label: "Confirm Password",
                                placeholder: "Confirm Password",
                                text: $confirmPassword,
                                isVisible: $isConfirmPasswordVisible
                            )
                        }

                        // 3. Terms and Conditions Checkbox
                        Button {
                            agreedToTerms.toggle()
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(agreedToTerms ? primaryBlue : Color.white)
                                        .frame(width: 20, height: 20)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 4)
                                                .stroke(
                                                    agreedToTerms ? primaryBlue : Color.gray.opacity(0.55),
                                                    lineWidth: 1.4
                                                )
                                        )

                                    if agreedToTerms {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding(.top, 2)

                                (
                                    Text("By creating an account, you agree to our ")
                                        .foregroundColor(.gray)
                                    + Text("Term and Conditions")
                                        .foregroundColor(primaryBlue)
                                        .fontWeight(.medium)
                                )
                                .font(.system(size: 13.5))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 20)

                        // 4. Primary Continue Button
                        Button {
                            handleContinue()
                        } label: {
                            Text("Continue")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(primaryBlue)
                                .cornerRadius(14)
                                .shadow(color: primaryBlue.opacity(0.25), radius: 6, x: 0, y: 3)
                        }
                        .padding(.top, 24)

                        // 5. Bottom Login Link
                        HStack(spacing: 4) {
                            Text("Already have an account?")
                                .font(.system(size: 14.5))
                                .foregroundColor(.gray)

                            Button("Login") {
                                dismiss()
                            }
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundColor(primaryBlue)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 18)
                        .padding(.bottom, 28)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
        .navigationBarHidden(true)
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Distinct Input Builders
    private func floatingInputRow(
        icon: String,
        label: String,
        placeholder: String,
        text: Binding<String>,
        keyboardType: UIKeyboardType = .default,
        autocapitalization: TextInputAutocapitalization = .sentences
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.gray)

            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                    .frame(width: 20)

                TextField(placeholder, text: text)
                    .keyboardType(keyboardType)
                    .textInputAutocapitalization(autocapitalization)
                    .autocorrectionDisabled(keyboardType == .emailAddress)
                    .font(.system(size: 15))
            }
            .padding(.horizontal, 14)
            .frame(height: 50)
            .background(fieldBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderGray, lineWidth: 1)
            )
        }
    }

    private func secureInputRow(
        icon: String,
        label: String,
        placeholder: String,
        text: Binding<String>,
        isVisible: Binding<Bool>
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.gray)

            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundColor(.gray)
                    .frame(width: 20)

                Group {
                    if isVisible.wrappedValue {
                        TextField(placeholder, text: text)
                    } else {
                        SecureField(placeholder, text: text)
                    }
                }
                .font(.system(size: 15))

                Button {
                    isVisible.wrappedValue.toggle()
                } label: {
                    Image(systemName: isVisible.wrappedValue ? "eye" : "eye.slash")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .frame(height: 50)
            .background(fieldBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderGray, lineWidth: 1)
            )
        }
    }

    // MARK: - Validation Helper
    private func handleContinue() {
        if fullName.trimmingCharacters(in: .whitespaces).isEmpty {
            triggerAlert("Please enter your full name.")
        } else if email.trimmingCharacters(in: .whitespaces).isEmpty || !email.contains("@") {
            triggerAlert("Please enter a valid email address.")
        } else if currentAddress.trimmingCharacters(in: .whitespaces).isEmpty {
            triggerAlert("Please enter your current address.")
        } else if zipCode.trimmingCharacters(in: .whitespaces).isEmpty {
            triggerAlert("Please enter your zip code.")
        } else if selectedState.isEmpty {
            triggerAlert("Please select your state.")
        } else if password.isEmpty {
            triggerAlert("Please enter a password.")
        } else if password != confirmPassword {
            triggerAlert("Passwords do not match.")
        } else if !agreedToTerms {
            triggerAlert("Please agree to the Term and Conditions.")
        } else {
            triggerAlert("Profile set up successfully for \(fullName)!")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    GettingStartedView()
}
