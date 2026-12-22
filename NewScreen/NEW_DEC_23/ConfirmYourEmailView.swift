//
//  ConfirmYourEmailView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI
internal import Combine


struct ConfirmYourEmailView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Pass the user's email from RexodusCreateAccountView
    var userEmail: String = "Hello@tyler.com"
    // Optional asset name if you export the OTP illustration from Confirm Your Email.pdf
    var illustrationAssetName: String = "OTP"
    
    // Optional callback to advance to LoginSuccessfulView or Home
    var onVerified: ((String) -> Void)? = nil
    
    // Verification & Timer State
    @State private var verificationCode: String = ""
    @State private var secondsRemaining: Int = 183 // 3:03 matching prototype
    @State private var timerActive: Bool = true
    @FocusState private var isCodeFieldFocused: Bool
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // Exact Design System Colors (Consistent with RexodusSignInView & RexodusCreateAccountView)
    private let brandRed = Color(red: 0.84, green: 0.02, blue: 0.02)
    private let fieldBg = Color(red: 0.96, green: 0.96, blue: 0.98)
    private let grabberGray = Color(red: 0.88, green: 0.89, blue: 0.92)
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.56, green: 0.59, blue: 0.64)
    
    private var isValidCode: Bool {
        verificationCode.count == 5 && verificationCode.allSatisfy(\.isNumber)
    }
    
    private var formattedTime: String {
        let minutes = secondsRemaining / 60
        let seconds = secondsRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                // Pure black status bar backdrop
                Color.black
                    .ignoresSafeArea()
                
                // Rounded-top white sheet matching the prototype
                VStack(spacing: 0) {
                    Spacer(minLength: max(geo.safeAreaInsets.top, 12))
                    
                    UnevenRoundedRectangle(
                        topLeadingRadius: 34,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 34,
                        style: .continuous
                    )
                    .fill(Color.white)
                    .overlay(alignment: .top) {
                        // Top sheet grabber handle
                        Capsule()
                            .fill(grabberGray)
                            .frame(width: 58, height: 5)
                            .padding(.top, 16)
                    }
                    .overlay(
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 0) {
                                // 1. Central OTP Illustration (uses Asset if added, else clean SwiftUI fallback)
                                Group {
                                    if UIImage(named: illustrationAssetName) != nil {
                                        Image(illustrationAssetName)
                                            .resizable()
                                            .scaledToFill()
                                    } else {
                                        otpIllustrationFallback
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 235)
                                .padding(.top, 46)
                                .padding(.horizontal, 18)
                                
                                // 2. Headline & Subtitle with red email highlight
                                VStack(spacing: 12) {
                                    Text("Confirm Your Email")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(textPrimary)
                                        .multilineTextAlignment(.center)
                                    
                                    VStack(spacing: 5) {
                                        Text("We’ve sent 5 digits verification code")
                                            .font(.system(size: 15, weight: .regular))
                                            .foregroundColor(textMuted)
                                        
                                        HStack(spacing: 4) {
                                            Text("to")
                                                .font(.system(size: 15, weight: .regular))
                                                .foregroundColor(textMuted)
                                            
                                            Text(userEmail)
                                                .font(.system(size: 15, weight: .medium))
                                                .foregroundColor(brandRed)
                                        }
                                    }
                                }
                                .padding(.top, 26)
                                .padding(.horizontal, 26)
                                
                                // 3. Enter Verification Code Field
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Enter Verification Code")
                                        .font(.system(size: 15.5, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                    
                                    HStack(spacing: 12) {
                                        // Red envelope badge icon
                                        Image(systemName: "envelope.badge")
                                            .font(.system(size: 17, weight: .medium))
                                            .foregroundColor(brandRed)
                                            .frame(width: 24)
                                        
                                        // 5-digit OTP TextField
                                        TextField(
                                            "",
                                            text: $verificationCode,
                                            prompt: Text("59382")
                                                .foregroundColor(textMuted.opacity(0.65))
                                        )
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(textPrimary)
                                        .keyboardType(.numberPad)
                                        .textContentType(.oneTimeCode)
                                        .focused($isCodeFieldFocused)
                                        .onChange(of: verificationCode) { _, newValue in
                                            let filtered = newValue.filter(\.isNumber)
                                            verificationCode = String(filtered.prefix(5))
                                        }
                                        
                                        // Right-aligned live Resend Timer / Button
                                        Button {
                                            handleResendCode()
                                        } label: {
                                            Text(timerActive ? "Resend in \(formattedTime)" : "Resend Code")
                                                .font(.system(size: 14, weight: timerActive ? .regular : .semibold))
                                                .foregroundColor(timerActive ? textMuted : brandRed)
                                                .monospacedDigit()
                                        }
                                        .buttonStyle(.plain)
                                        .disabled(timerActive)
                                    }
                                    .padding(.horizontal, 16)
                                    .frame(height: 56)
                                    .background(isValidCode || isCodeFieldFocused ? Color.white : fieldBg)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(
                                                isValidCode || isCodeFieldFocused ? brandRed : Color.clear,
                                                lineWidth: 1.2
                                            )
                                    )
                                    .animation(.easeInOut(duration: 0.2), value: isValidCode || isCodeFieldFocused)
                                }
                                .padding(.horizontal, 26)
                                .padding(.top, 38)
                                
                                // 4. Solid Red "Verify and Create Account" Button
                                Button {
                                    handleVerify()
                                } label: {
                                    Text("Verify and Create Account")
                                        .font(.system(size: 16.5, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 54)
                                        .background(brandRed)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 26)
                                .padding(.top, 22)
                                
                                // 5. Footer Links: "Need Help | FAQ | Terms Of use"
                                HStack(spacing: 6) {
                                    Button("Need Help") {
                                        triggerAlert(
                                            title: "Need Help",
                                            message: "Contact our support team if you didn't receive the verification code."
                                        )
                                    }
                                    .foregroundColor(textPrimary)
                                    
                                    Text("|")
                                        .foregroundColor(textPrimary)
                                    
                                    Button("FAQ") {
                                        triggerAlert(
                                            title: "FAQ",
                                            message: "Check your spam or junk folder if the email doesn't arrive within a minute."
                                        )
                                    }
                                    .foregroundColor(textPrimary)
                                    
                                    Text("|")
                                        .foregroundColor(textPrimary)
                                    
                                    Button("Terms Of use") {
                                        triggerAlert(
                                            title: "Terms Of use",
                                            message: "By creating an account, you agree to our Terms of Use and Privacy Policy."
                                        )
                                    }
                                    .foregroundColor(textPrimary)
                                }
                                .font(.system(size: 13.5, weight: .semibold))
                                .buttonStyle(.plain)
                                .padding(.top, 22)
                                .padding(.bottom, max(geo.safeAreaInsets.bottom + 18, 32))
                            }
                        }
                    )
                    .ignoresSafeArea(edges: .bottom)
                }
            }
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .onReceive(timer) { _ in
            guard timerActive else { return }
            if secondsRemaining > 0 {
                secondsRemaining -= 1
            } else {
                timerActive = false
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Fallback OTP Illustration (matches Confirm Your Email.pdf)
    private var otpIllustrationFallback: some View {
        ZStack {
            // Subtle background laptop/screen card
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(red: 0.86, green: 0.88, blue: 0.90))
                .frame(width: 240, height: 158)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color(red: 0.25, green: 0.31, blue: 0.36))
                        .padding(10)
                        .overlay(
                            VStack(spacing: 12) {
                                Text("Enter Your OTP")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.white)
                                
                                HStack(spacing: 6) {
                                    ForEach(0..<6, id: \.self) { index in
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .fill(Color.white.opacity(0.28))
                                            .frame(width: 22, height: 26)
                                            .overlay(
                                                Text(index == 0 ? "*" : "")
                                                    .font(.system(size: 15, weight: .bold))
                                                    .foregroundColor(.white.opacity(0.85))
                                            )
                                    }
                                }
                                
                                Capsule()
                                    .fill(brandRed)
                                    .frame(width: 68, height: 18)
                                    .overlay(
                                        Text("Continue")
                                            .font(.system(size: 7.5, weight: .semibold))
                                            .foregroundColor(.white)
                                    )
                            }
                        )
                )
                .offset(x: 16, y: -12)
            
            // Floating "Messages OTP / 088123" card
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white)
                .frame(width: 92, height: 54)
                .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 4)
                .overlay(
                    VStack(spacing: 3) {
                        HStack(spacing: 3) {
                            Image(systemName: "envelope.fill")
                                .font(.system(size: 7))
                                .foregroundColor(brandRed)
                            Text("Messages OTP")
                                .font(.system(size: 7, weight: .medium))
                                .foregroundColor(textPrimary)
                        }
                        Text("088123")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(textPrimary)
                    }
                )
                .offset(x: -54, y: 12)
            
            // Decorative dark-slate leaf accent on right
            Image(systemName: "leaf.fill")
                .font(.system(size: 46))
                .foregroundColor(Color(red: 0.20, green: 0.27, blue: 0.32))
                .rotationEffect(.degrees(22))
                .offset(x: 106, y: 58)
        }
    }
    
    // MARK: - Actions
    private func handleVerify() {
        isCodeFieldFocused = false
        guard isValidCode else {
            triggerAlert(
                title: "Invalid Code",
                message: "Please enter the 5-digit verification code sent to \(userEmail)."
            )
            return
        }
        
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onVerified {
            onVerified(verificationCode)
        } else {
            triggerAlert(
                title: "Email Verified!",
                message: "Your code (\(verificationCode)) has been verified. Account created successfully."
            )
        }
    }
    
    private func handleResendCode() {
        secondsRemaining = 183
        timerActive = true
        verificationCode = ""
        triggerAlert(
            title: "Code Resent",
            message: "A new 5-digit verification code has been sent to \(userEmail)."
        )
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ConfirmYourEmailView()
    }
}
