//
//  OTPVerificationKeypadView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI
internal import Combine

// MARK: - Main View
struct OTPVerificationKeypadView: View {
    @Environment(\.dismiss) private var dismiss

    var phoneNumber: String = "(+1) 999 999 999"
    @State private var otpCode: String = ""
    @State private var secondsRemaining: Int = 50
    @State private var timerActive: Bool = true
    @State private var cursorVisible: Bool = true
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let otpLength: Int = 4
    private let borderGray = Color.gray.opacity(0.28)
    private let keypadBackground = Color(red: 0.94, green: 0.95, blue: 0.97)
    private let submitBlue = Color(red: 0.08, green: 0.45, blue: 0.95)
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let cursorTimer = Timer.publish(every: 0.55, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Header & OTP Content
                VStack(spacing: 0) {
                    // Title & Subtitle
                    VStack(spacing: 12) {
                        Text("OTP Verification")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.primary)

                        VStack(spacing: 4) {
                            Text("An Authentecation code has been sent to")
                                .font(.system(size: 15.5))
                                .foregroundColor(.gray)

                            Text(phoneNumber)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primary)
                        }
                    }
                    .multilineTextAlignment(.center)
                    .padding(.top, 44)

                    // 4-Digit OTP Boxes with Blinking Cursor Pipe
                    HStack(spacing: 16) {
                        ForEach(0..<otpLength, id: \.self) { index in
                            let digit = digitAt(index)
                            let isCurrentBox = index == otpCode.count

                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white)
                                    .frame(width: 62, height: 62)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(
                                                isCurrentBox ? submitBlue : borderGray,
                                                lineWidth: isCurrentBox ? 1.8 : 1.2
                                            )
                                    )

                                if !digit.isEmpty {
                                    Text(digit)
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundColor(.primary)
                                } else if isCurrentBox && cursorVisible {
                                    Rectangle()
                                        .fill(submitBlue)
                                        .frame(width: 2, height: 26)
                                }
                            }
                        }
                    }
                    .padding(.top, 36)

                    Spacer()

                    // Full-Width Submit Button
                    Button {
                        handleSubmit()
                    } label: {
                        Text("Submit")
                            .font(.system(size: 16.5, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(otpCode.count == otpLength ? submitBlue : submitBlue.opacity(0.65))
                            .cornerRadius(14)
                    }
                    .padding(.bottom, 18)

                    // Code Sent / Resend Countdown Link
                    HStack(spacing: 4) {
                        if timerActive && secondsRemaining > 0 {
                            Text("Code Sent.")
                                .font(.system(size: 14.5))
                                .foregroundColor(.gray)

                            Text("Resend Code in \(formattedTime(secondsRemaining))")
                                .font(.system(size: 14.5, weight: .medium, design: .monospaced))
                                .foregroundColor(submitBlue)
                        } else {
                            Text("Didn't receive the code?")
                                .font(.system(size: 14.5))
                                .foregroundColor(.gray)

                            Button("Resend Code") {
                                handleResendCode()
                            }
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundColor(submitBlue)
                        }
                    }
                    .padding(.bottom, 22)
                }
                .padding(.horizontal, 24)

                // 2. Custom Numeric Keypad
                CustomOTPKeypad(
                    onDigitTap: { digit in
                        if otpCode.count < otpLength {
                            otpCode.append(digit)
                        }
                    },
                    onDeleteTap: {
                        if !otpCode.isEmpty {
                            otpCode.removeLast()
                        }
                    }
                )
                .padding(.horizontal, 8)
                .padding(.top, 10)
                .padding(.bottom, 16)
                .background(keypadBackground)
            }
        }
        .onReceive(timer) { _ in
            guard timerActive else { return }
            if secondsRemaining > 0 {
                secondsRemaining -= 1
            } else {
                timerActive = false
            }
        }
        .onReceive(cursorTimer) { _ in
            cursorVisible.toggle()
        }
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Helpers
    private func digitAt(_ index: Int) -> String {
        guard index < otpCode.count else { return "" }
        let stringIndex = otpCode.index(otpCode.startIndex, offsetBy: index)
        return String(otpCode[stringIndex])
    }

    private func formattedTime(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func handleSubmit() {
        if otpCode.count < otpLength {
            triggerAlert("Please enter the \(otpLength)-digit authentication code.")
        } else {
            triggerAlert("OTP \(otpCode) verified successfully for \(phoneNumber)!")
        }
    }

    private func handleResendCode() {
        otpCode = ""
        secondsRemaining = 50
        timerActive = true
        triggerAlert("A new authentication code has been sent to \(phoneNumber).")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Custom Numeric Keypad
struct CustomOTPKeypad: View {
    let onDigitTap: (String) -> Void
    let onDeleteTap: () -> Void

    private let rows: [[(digit: String, letters: String)]] = [
        [("1", ""), ("2", "ABC"), ("3", "DEF")],
        [("4", "GHI"), ("5", "JKL"), ("6", "MNO")],
        [("7", "PQRS"), ("8", "TUV"), ("9", "WXYZ")]
    ]

    var body: some View {
        VStack(spacing: 8) {
            // Rows 1 - 9
            ForEach(0..<rows.count, id: \.self) { rowIndex in
                HStack(spacing: 8) {
                    ForEach(rows[rowIndex], id: \.digit) { key in
                        Button {
                            onDigitTap(key.digit)
                        } label: {
                            VStack(spacing: 1) {
                                Text(key.digit)
                                    .font(.system(size: 24, weight: .regular))
                                    .foregroundColor(.primary)

                                Text(key.letters)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.primary.opacity(0.65))
                                    .frame(height: 12)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white)
                            .cornerRadius(8)
                            .shadow(color: .black.opacity(0.12), radius: 0.5, x: 0, y: 1)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Bottom Row: Empty | 0 | Backspace
            HStack(spacing: 8) {
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)

                Button {
                    onDigitTap("0")
                } label: {
                    Text("0")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white)
                        .cornerRadius(8)
                        .shadow(color: .black.opacity(0.12), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)

                Button {
                    onDeleteTap()
                } label: {
                    Image(systemName: "delete.left")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    OTPVerificationKeypadView()
}
