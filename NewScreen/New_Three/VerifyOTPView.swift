//
//  VerifyOTPView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI
internal import Combine

// MARK: - Main View
struct VerifyOTPView: View {
    @Environment(\.dismiss) private var dismiss

    var phoneNumber: String = "458-465-6466"
    @State private var otpCode: String = ""
    @FocusState private var isOTPFieldFocused: Bool
    @State private var secondsRemaining: Int = 12
    @State private var timerActive: Bool = true
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let otpLength: Int = 4
    private let borderGray = Color.gray.opacity(0.35)
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Centered "Verify" Title)
                ZStack {
                    Text("Verify")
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
                    VStack(spacing: 0) {
                        // 2. Top Illustration Area
                        // Replace with Image("VerifyIllustration").resizable().scaledToFit() once added to Assets.xcassets
                        //topIllustrationPlaceholder
                        Image("Verify").resizable().scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(height: 250)
                            .padding(.top, 18)

                        // 3. Heading & Subtitle
                        VStack(spacing: 10) {
                            Text("Enter OTP")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.primary)

                            VStack(spacing: 4) {
                                Text("An 4 digit OTP has been sent to")
                                    .font(.system(size: 14.5))
                                    .foregroundColor(.gray)

                                Text(phoneNumber)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                        }
                        .multilineTextAlignment(.center)
                        .padding(.top, 22)

                        // 4. 4-Digit OTP Input Boxes
                        ZStack {
                            // Hidden native TextField for seamless keyboard input & AutoFill
                            TextField("", text: $otpCode)
                                .keyboardType(.numberPad)
                                .textContentType(.oneTimeCode)
                                .focused($isOTPFieldFocused)
                                .frame(width: 1, height: 1)
                                .opacity(0.01)
                                .onChange(of: otpCode) { _, newValue in
                                    let filtered = newValue.filter { $0.isNumber }
                                    otpCode = String(filtered.prefix(otpLength))
                                }

                            // Visible 4-Digit Boxes
                            HStack(spacing: 16) {
                                ForEach(0..<otpLength, id: \.self) { index in
                                    let digit = digitAt(index)
                                    let isCurrentBox = isOTPFieldFocused && index == otpCode.count

                                    ZStack {
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(Color.white)
                                            .frame(width: 60, height: 60)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14)
                                                    .stroke(
                                                        isCurrentBox ? Color.black : borderGray,
                                                        lineWidth: isCurrentBox ? 1.8 : 1.2
                                                    )
                                            )

                                        Text(digit)
                                            .font(.system(size: 22, weight: .semibold))
                                            .foregroundColor(.primary)
                                    }
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                isOTPFieldFocused = true
                            }
                        }
                        .padding(.top, 30)

                        // 5. Primary Black Button: Verify
                        Button {
                            handleVerify()
                        } label: {
                            Text("Verify")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Color.black)
                                .cornerRadius(16)
                        }
                        .padding(.top, 32)

                        // 6. Resend OTP with Side-by-Side Live Timer
                        HStack(spacing: 6) {
                            Button {
                                handleResendOTP()
                            } label: {
                                Text("Resend OTP")
                                    .font(.system(size: 14.5, weight: .semibold))
                                    .foregroundColor(timerActive && secondsRemaining > 0 ? .gray : .primary)
                                    .underline(!(timerActive && secondsRemaining > 0))
                            }
                            .disabled(timerActive && secondsRemaining > 0)

                            if timerActive && secondsRemaining > 0 {
                                Text("(\(formattedTime(secondsRemaining)))")
                                    .font(.system(size: 14.5, weight: .medium, design: .monospaced))
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.top, 22)
                        .padding(.bottom, 30)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            isOTPFieldFocused = true
        }
        .onReceive(timer) { _ in
            guard timerActive else { return }
            if secondsRemaining > 0 {
                secondsRemaining -= 1
            } else {
                timerActive = false
            }
        }
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Top Illustration Placeholder
    /// Replace with `Image("VerifyIllustration").resizable().scaledToFit()` once exported to Assets.xcassets
    private var topIllustrationPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.gray.opacity(0.08))
                .frame(width: 250, height: 190)

            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 26))
                        .foregroundColor(.black.opacity(0.85))
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 26))
                        .foregroundColor(.gray)
                }

                Text("Verification")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.primary)

                HStack(spacing: 6) {
                    ForEach(["5", "3", "3", "8"], id: \.self) { num in
                        Text(num)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(width: 26, height: 28)
                            .background(Color.gray.opacity(0.18))
                            .cornerRadius(4)
                    }
                }

                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.black)
                    .frame(width: 76, height: 22)
                    .overlay(
                        Text("SUBMIT")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                    )
            }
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

    private func handleVerify() {
        if otpCode.count < otpLength {
            triggerAlert("Please enter the \(otpLength)-digit OTP code.")
        } else {
            isOTPFieldFocused = false
            triggerAlert("OTP \(otpCode) verified successfully!")
        }
    }

    private func handleResendOTP() {
        otpCode = ""
        secondsRemaining = 12
        timerActive = true
        isOTPFieldFocused = true
        triggerAlert("A new OTP has been sent to \(phoneNumber).")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    VerifyOTPView()
}
