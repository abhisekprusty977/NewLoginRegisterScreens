//
//  ForgotPasswordOTPView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ForgotPasswordOTPView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var countryCode: String = "+91"
    @State private var mobileNumber: String = "4584656466"
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let countryCodes = ["+91", "+1", "+44", "+61", "+971"]
    private let borderGray = Color.gray.opacity(0.35)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Centered "Forgot" Title)
                ZStack {
                    Text("Forgot")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)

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
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Top Illustration Area
                        // Replace with Image("ForgotIllustration").resizable().scaledToFit() once added to Assets.xcassets
                        //topIllustrationPlaceholder
                        Image("Forgot").resizable().scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(height: 250)
                            .padding(.top, 10)
                            
                            

                        // 3. Heading & Subtitle
                        VStack(spacing: 10) {
                            Text("Forgot Password?")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)
                            Text("Don't worry! it happens. Please enter phone number associated with your account")
                                .font(.system(size: 14.5))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 20)
                        .padding(.horizontal, 8)

                        // 4. Mobile Number Field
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
                        .padding(.top, 32)

                        // 5. Primary Black Button: Get OTP
                        Button {
                            handleGetOTP()
                        } label: {
                            Text("Get OTP")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Color.black)
                                .cornerRadius(16)
                        }
                        .padding(.top, 26)
                        .padding(.bottom, 30)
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

    // MARK: - Top Illustration Placeholder
    /// Replace with `Image("ForgotIllustration").resizable().scaledToFit()` once exported to Assets.xcassets
    private var topIllustrationPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.gray.opacity(0.08))
                .frame(width: 220, height: 190)

            VStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 46))
                    .foregroundColor(.black.opacity(0.85))

                Text("Forgot Password?")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.gray)

                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.black)
                    .frame(width: 110, height: 22)
                    .overlay(
                        Text("Reset Password")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.white)
                    )
            }
        }
    }

    // MARK: - Helpers
    private func handleGetOTP() {
        let trimmed = mobileNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            triggerAlert("Please enter your mobile number.")
        } else {
            triggerAlert("OTP sent to \(countryCode) \(trimmed).")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ForgotPasswordOTPView()
}
