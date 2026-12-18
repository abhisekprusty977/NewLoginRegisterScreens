//
//  VerifyEmailView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 18/12/26.
//

import SwiftUI

// MARK: - Main View
struct VerifyEmailView: View {
    @Environment(\.dismiss) private var dismiss

    var email: String = "Abhisek@gmail.com"
    @State private var code: String = ""
    @FocusState private var isCodeFieldFocused: Bool
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @State private var resendCountdown: Int = 0

    // Color Palette (Matches ScreenFour & ScreenFive)
    private let primaryBlue = Color(red: 0.14, green: 0.44, blue: 0.92)
    private let borderGray = Color.gray.opacity(0.32)
    private let codeLength: Int = 6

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
                            Text("Please verify your email address")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.center)

                            Text("We've sent an email to **\(email)**, please enter the code below.")
                                .font(.system(size: 14.5))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 36)
                        .padding(.horizontal, 8)

                        // 3. Enter Code Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Enter Code")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary.opacity(0.85))

                            ZStack {
                                // Hidden native TextField for seamless keyboard input & AutoFill
                                TextField("", text: $code)
                                    .keyboardType(.numberPad)
                                    .textContentType(.oneTimeCode)
                                    .focused($isCodeFieldFocused)
                                    .frame(width: 1, height: 1)
                                    .opacity(0.01)
                                    .onChange(of: code) { _, newValue in
                                        let filtered = newValue.filter { $0.isNumber }
                                        code = String(filtered.prefix(codeLength))
                                    }

                                // Visible 6-Digit Code Boxes
                                HStack(spacing: 10) {
                                    ForEach(0..<codeLength, id: \.self) { index in
                                        let digit = digitAt(index)
                                        let isCurrentBox = isCodeFieldFocused && index == code.count

                                        ZStack {
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color.white)
                                                .frame(height: 54)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .stroke(
                                                            isCurrentBox ? primaryBlue : borderGray,
                                                            lineWidth: isCurrentBox ? 1.6 : 1.2
                                                        )
                                                )

                                            Text(digit)
                                                .font(.system(size: 20, weight: .semibold))
                                                .foregroundColor(.primary)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    isCodeFieldFocused = true
                                }
                            }
                        }
                        .padding(.top, 40)

                        // 4. Primary Button: Create Acount
                        Button {
                            handleVerify()
                        } label: {
                            Text("Create Acount")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(primaryBlue)
                                .cornerRadius(10)
                                .shadow(color: primaryBlue.opacity(0.25), radius: 6, x: 0, y: 3)
                        }
                        .padding(.top, 34)

                        // 5. Resend Link
                        HStack(spacing: 4) {
                            Text("Didn't see your email?")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)

                            Button {
                                handleResend()
                            } label: {
                                Text(resendCountdown > 0 ? "Resend (\(resendCountdown)s)" : "Resend")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(resendCountdown > 0 ? .gray : primaryBlue)
                            }
                            .disabled(resendCountdown > 0)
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
        .onAppear {
            isCodeFieldFocused = true
        }
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Helpers
    private func digitAt(_ index: Int) -> String {
        guard index < code.count else { return "" }
        let stringIndex = code.index(code.startIndex, offsetBy: index)
        return String(code[stringIndex])
    }

    private func handleVerify() {
        if code.count < codeLength {
            triggerAlert("Please enter the \(codeLength)-digit verification code.")
        } else {
            isCodeFieldFocused = false
            triggerAlert("Email \(email) verified! Account created.")
        }
    }

    private func handleResend() {
        triggerAlert("A new verification code has been sent to \(email).")
        resendCountdown = 30
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if resendCountdown > 0 {
                resendCountdown -= 1
            } else {
                timer.invalidate()
            }
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    VerifyEmailView()
}
