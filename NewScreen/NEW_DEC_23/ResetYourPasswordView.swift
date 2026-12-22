//
//  ResetYourPasswordView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct ResetYourPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name if you export the illustration from Reset Your Password.pdf
    var illustrationAssetName: String = "reset_password_illustration"
    
    // Optional callback to route straight to ConfirmYourEmailView with the entered email
    var onSendCode: ((String) -> Void)? = nil
    
    // Form & UI State
    @State private var emailAddress: String = ""
    @State private var animateIllustration: Bool = false
    @FocusState private var isEmailFocused: Bool
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Exact Design System Colors (Consistent with RexodusSignInView, ConfirmYourEmailView & LoginSuccessfulView)
    private let brandRed = Color(red: 0.84, green: 0.02, blue: 0.02)
    private let fieldBg = Color(red: 0.96, green: 0.96, blue: 0.98)
    private let grabberGray = Color(red: 0.88, green: 0.89, blue: 0.92)
    private let circleBg = Color(red: 0.95, green: 0.96, blue: 0.98)
    private let slateBar = Color(red: 0.36, green: 0.40, blue: 0.48)
    private let softBlue = Color(red: 0.46, green: 0.72, blue: 0.98)
    private let softBlueLight = Color(red: 0.65, green: 0.82, blue: 0.99)
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.56, green: 0.59, blue: 0.64)
    
    // Strict email validation (blocks typos like "ab@gmail.combzbzbb")
    private var isValidEmail: Bool {
        let input = emailAddress.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let emailRegex = #"^[a-z0-9._%+-]+@[a-z0-9.-]+\.(com|in|org|net|co|io|edu|gov|me|info|biz|co\.in|org\.in)$"#
        return input.range(of: emailRegex, options: .regularExpression) != nil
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
                                // 1. Central Reset Password Illustration
                                Group {
                                    if UIImage(named: illustrationAssetName) != nil {
                                        Image(illustrationAssetName)
                                            .resizable()
                                            .scaledToFit()
                                    } else {
                                        resetIllustrationFallback
                                    }
                                }
                                .frame(height: 245)
                                .scaleEffect(animateIllustration ? 1.0 : 0.92)
                                .opacity(animateIllustration ? 1.0 : 0.0)
                                .padding(.top, 44)
                                
                                // 2. Headline & Subtitle
                                VStack(spacing: 12) {
                                    Text("Reset Your Password")
                                        .font(.system(size: 27, weight: .bold))
                                        .foregroundColor(textPrimary)
                                        .multilineTextAlignment(.center)
                                    
                                    Text("Enter your email address below\nand we'll send you a link with instructions")
                                        .font(.system(size: 15, weight: .regular))
                                        .foregroundColor(textMuted)
                                        .multilineTextAlignment(.center)
                                        .lineSpacing(4)
                                }
                                .padding(.top, 24)
                                .padding(.horizontal, 28)
                                
                                // 3. Email Address Input Field
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Email Address")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                    
                                    HStack(spacing: 12) {
                                        Image(systemName: "envelope")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(brandRed)
                                            .frame(width: 22)
                                        
                                        TextField(
                                            "",
                                            text: $emailAddress,
                                            prompt: Text("Enter Email Address")
                                                .foregroundColor(textMuted)
                                        )
                                        .font(.system(size: 15.5))
                                        .foregroundColor(textPrimary)
                                        .keyboardType(.emailAddress)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled(true)
                                        .focused($isEmailFocused)
                                        
                                        if isValidEmail {
                                            ZStack {
                                                Circle()
                                                    .fill(brandRed)
                                                    .frame(width: 24, height: 24)
                                                Image(systemName: "checkmark")
                                                    .font(.system(size: 11, weight: .bold))
                                                    .foregroundColor(.white)
                                            }
                                            .transition(.scale.combined(with: .opacity))
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .frame(height: 54)
                                    .background(isValidEmail || isEmailFocused ? Color.white : fieldBg)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(
                                                isValidEmail || isEmailFocused ? brandRed : Color.clear,
                                                lineWidth: 1.2
                                            )
                                    )
                                    .animation(.easeInOut(duration: 0.2), value: isValidEmail || isEmailFocused)
                                }
                                .padding(.horizontal, 26)
                                .padding(.top, 34)
                                
                                // 4. Solid Red "Send Verification Code" Button
                                Button {
                                    handleSendCode()
                                } label: {
                                    Text("Send Verification Code")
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
                                            message: "Contact our support team if you can't access your registered email."
                                        )
                                    }
                                    .foregroundColor(textPrimary)
                                    
                                    Text("|")
                                        .foregroundColor(textPrimary)
                                    
                                    Button("FAQ") {
                                        triggerAlert(
                                            title: "FAQ",
                                            message: "Reset links and verification codes usually arrive within 1 minute."
                                        )
                                    }
                                    .foregroundColor(textPrimary)
                                    
                                    Text("|")
                                        .foregroundColor(textPrimary)
                                    
                                    Button("Terms Of use") {
                                        triggerAlert(
                                            title: "Terms Of use",
                                            message: "By continuing, you agree to our Terms of Use and Privacy Policy."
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
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.74)) {
                animateIllustration = true
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Central Illustration (Matched to Reset Your Password.pdf)
    private var resetIllustrationFallback: some View {
        ZStack {
            // Soft outer circular halo
            Circle()
                .fill(circleBg)
                .frame(width: 242, height: 242)
            
            // Inner white floating card with stacked placeholder rows
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
                .frame(width: 170, height: 192)
                .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 6)
                .overlay(
                    VStack(spacing: 14) {
                        // Top inactive row
                        illustrationRow
                        Spacer().frame(height: 36)
                        // Bottom inactive row
                        illustrationRow
                    }
                        .padding(.horizontal, 14)
                )
                .offset(y: 12)
            
            // Highlighted Dark-Slate Pill Bar (matching center of prototype)
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(slateBar)
                .frame(width: 204, height: 48)
                .shadow(color: slateBar.opacity(0.24), radius: 10, x: 0, y: 6)
                .overlay(
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 6) {
                            Capsule()
                                .fill(Color.white.opacity(0.85))
                                .frame(width: 56, height: 9)
                            
                            HStack(spacing: 5) {
                                Capsule().fill(Color.white.opacity(0.85)).frame(width: 34, height: 9)
                                Capsule().fill(Color.white.opacity(0.85)).frame(width: 18, height: 9)
                                Capsule().fill(Color.white.opacity(0.85)).frame(width: 18, height: 9)
                                Capsule().fill(Color.white.opacity(0.85)).frame(width: 18, height: 9)
                                Capsule().fill(Color.white.opacity(0.85)).frame(width: 18, height: 9)
                            }
                        }
                        
                        Spacer()
                        
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(softBlueLight)
                            .frame(width: 22, height: 22)
                    }
                        .padding(.horizontal, 14)
                )
                .offset(y: 10)
            
            // Pointer hand icon hovering under the dark-slate bar
            Image(systemName: "hand.point.up.left.fill")
                .font(.system(size: 16))
                .foregroundColor(.white)
                .overlay(
                    Image(systemName: "hand.point.up.left")
                        .font(.system(size: 16))
                        .foregroundColor(.black.opacity(0.75))
                )
                .offset(x: 48, y: 40)
            
            // Top-right floating circular arrow badge
            Circle()
                .fill(Color.white)
                .frame(width: 40, height: 40)
                .shadow(color: Color.black.opacity(0.07), radius: 8, x: 0, y: 4)
                .overlay(
                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(slateBar)
                )
                .offset(x: 92, y: -74)
            
            // Decorative blue "×" marks & subtle dots
            Image(systemName: "xmark")
                .font(.system(size: 8, weight: .bold))
                .foregroundColor(softBlue)
                .offset(x: -102, y: -72)
            
            Image(systemName: "xmark")
                .font(.system(size: 8, weight: .bold))
                .foregroundColor(softBlue)
                .offset(x: -102, y: 84)
            
            Circle()
                .fill(Color.gray.opacity(0.28))
                .frame(width: 6, height: 6)
                .offset(x: -70, y: -104)
            
            Circle()
                .fill(Color.gray.opacity(0.18))
                .frame(width: 5, height: 5)
                .offset(x: -94, y: -96)
            
            Circle()
                .fill(Color.gray.opacity(0.26))
                .frame(width: 5, height: 5)
                .offset(x: 112, y: 102)
        }
        .frame(width: 280, height: 245)
    }
    
    private var illustrationRow: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(softBlue.opacity(0.75))
                .frame(width: 26, height: 26)
            
            VStack(alignment: .leading, spacing: 5) {
                Capsule()
                    .fill(Color.gray.opacity(0.28))
                    .frame(width: 40, height: 5)
                Capsule()
                    .fill(Color.gray.opacity(0.20))
                    .frame(width: 72, height: 5)
            }
            
            Spacer()
            
            Circle()
                .fill(Color.gray.opacity(0.22))
                .frame(width: 12, height: 12)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .background(Color(red: 0.96, green: 0.97, blue: 0.98))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
    
    // MARK: - Actions
    private func handleSendCode() {
        isEmailFocused = false
        let trimmedEmail = emailAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard isValidEmail else {
            triggerAlert(
                title: "Invalid Email",
                message: "Please enter a valid email address to receive your verification code."
            )
            return
        }
        
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onSendCode {
            onSendCode(trimmedEmail)
        } else {
            triggerAlert(
                title: "Verification Code Sent",
                message: "We've sent a verification code and instructions to \(trimmedEmail)."
            )
        }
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
        ResetYourPasswordView()
    }
}
