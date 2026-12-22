//
//  EnterNewPasswordView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct EnterNewPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name if you export the illustration from Enter New Password.pdf
    var illustrationAssetName: String = "password"
    
    // Optional callback to advance to LoginSuccessfulView or RexodusSignInView
    var onPasswordUpdated: ((String) -> Void)? = nil
    
    // Form State
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""
    @State private var isNewPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    @State private var animateIllustration: Bool = false
    @FocusState private var focusedField: Field?
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    private enum Field {
        case newPassword
        case confirmPassword
    }
    
    // Exact Design System Colors (Consistent with RexodusSignInView & ResetYourPasswordView)
    private let brandRed = Color(red: 0.84, green: 0.02, blue: 0.02)
    private let fieldBg = Color(red: 0.96, green: 0.96, blue: 0.98)
    private let grabberGray = Color(red: 0.88, green: 0.89, blue: 0.92)
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.56, green: 0.59, blue: 0.64)
    private let phoneSlate = Color(red: 0.16, green: 0.20, blue: 0.24)
    
    // Validation
    private var isStrongPassword: Bool {
        newPassword.count >= 6
    }
    
    private var passwordsMatch: Bool {
        isStrongPassword && !confirmPassword.isEmpty && newPassword == confirmPassword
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
                                // 1. Central Password Illustration (uses Asset if added, else SwiftUI fallback)
                                Group {
                                    if UIImage(named: illustrationAssetName) != nil {
                                        Image(illustrationAssetName)
                                            .resizable()
                                            .scaledToFit()
                                    } else {
                                        passwordIllustrationFallback
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 235)
                                .scaleEffect(animateIllustration ? 1.0 : 0.92)
                                .opacity(animateIllustration ? 1.0 : 0.0)
                                .padding(.top, 42)
                                .padding(.horizontal, 18)
                                
                                // 2. Headline & Subtitle
                                VStack(spacing: 10) {
                                    Text("Enter New Password")
                                        .font(.system(size: 27, weight: .bold))
                                        .foregroundColor(textPrimary)
                                        .multilineTextAlignment(.center)
                                    
                                    Text("Set Complex passwords to protect")
                                        .font(.system(size: 15, weight: .regular))
                                        .foregroundColor(textMuted)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.top, 22)
                                .padding(.horizontal, 26)
                                
                                // 3. Password & Re Type Password Fields
                                VStack(alignment: .leading, spacing: 18) {
                                    passwordInputField(
                                        label: "Password",
                                        placeholder: "Enter your password",
                                        text: $newPassword,
                                        isVisible: $isNewPasswordVisible,
                                        field: .newPassword,
                                        showCheckmark: isStrongPassword
                                    )
                                    
                                    passwordInputField(
                                        label: "Re Type Password",
                                        placeholder: "Enter your password",
                                        text: $confirmPassword,
                                        isVisible: $isConfirmPasswordVisible,
                                        field: .confirmPassword,
                                        showCheckmark: passwordsMatch
                                    )
                                }
                                .padding(.horizontal, 26)
                                .padding(.top, 28)
                                
                                // 4. Solid Red "Set New Password" Button
                                Button {
                                    handleSetNewPassword()
                                } label: {
                                    Text("Set New Password")
                                        .font(.system(size: 16.5, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 54)
                                        .background(brandRed)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 26)
                                .padding(.top, 26)
                                
                                // 5. Footer Links: "Need Help | FAQ | Terms Of use"
                                HStack(spacing: 6) {
                                    Button("Need Help") {
                                        triggerAlert(
                                            title: "Need Help",
                                            message: "Contact our support team if you have trouble resetting your password."
                                        )
                                    }
                                    .foregroundColor(textPrimary)
                                    
                                    Text("|")
                                        .foregroundColor(textPrimary)
                                    
                                    Button("FAQ") {
                                        triggerAlert(
                                            title: "FAQ",
                                            message: "Use at least 6 characters with a mix of letters, numbers, and symbols."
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
    
    // MARK: - Password Field Helper
    private func passwordInputField(
        label: String,
        placeholder: String,
        text: Binding<String>,
        isVisible: Binding<Bool>,
        field: Field,
        showCheckmark: Bool
    ) -> some View {
        let isActive = focusedField == field || showCheckmark
        
        return VStack(alignment: .leading, spacing: 10) {
            Text(label)
                .font(.system(size: 14.5, weight: .semibold))
                .foregroundColor(textPrimary)
            
            HStack(spacing: 12) {
                Image(systemName: "lock")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(brandRed)
                    .frame(width: 22)
                
                if isVisible.wrappedValue {
                    TextField(
                        "",
                        text: text,
                        prompt: Text(placeholder)
                            .foregroundColor(textMuted)
                    )
                    .font(.system(size: 15))
                    .foregroundColor(textPrimary)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .focused($focusedField, equals: field)
                } else {
                    SecureField(
                        "",
                        text: text,
                        prompt: Text(placeholder)
                            .foregroundColor(textMuted)
                    )
                    .font(.system(size: 15))
                    .foregroundColor(textPrimary)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .focused($focusedField, equals: field)
                }
                
                if showCheckmark {
                    ZStack {
                        Circle()
                            .fill(brandRed)
                            .frame(width: 22, height: 22)
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
                
                Button {
                    isVisible.wrappedValue.toggle()
                } label: {
                    Image(systemName: isVisible.wrappedValue ? "eye" : "eye.slash")
                        .font(.system(size: 17))
                        .foregroundColor(textMuted)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(isActive ? Color.white : fieldBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isActive ? brandRed : Color.clear, lineWidth: 1.2)
            )
            .animation(.easeInOut(duration: 0.2), value: isActive)
        }
    }
    
    // MARK: - Fallback Illustration (matches Enter New Password.pdf)
    private var passwordIllustrationFallback: some View {
        ZStack {
            // Subtle background frames
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.gray.opacity(0.22), lineWidth: 1)
                .frame(width: 58, height: 78)
                .offset(x: -102, y: -12)
            
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.gray.opacity(0.22), lineWidth: 1)
                .frame(width: 54, height: 48)
                .offset(x: 96, y: -62)
            
            // Center Phone Mockup
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(phoneSlate)
                .frame(width: 146, height: 222)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white)
                        .padding(6)
                        .overlay(
                            VStack(spacing: 12) {
                                // Notch
                                Capsule()
                                    .fill(phoneSlate)
                                    .frame(width: 48, height: 10)
                                    .offset(y: -4)
                                
                                // Red Circular Lock Icon
                                Circle()
                                    .fill(brandRed)
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Image(systemName: "lock")
                                            .font(.system(size: 17, weight: .regular))
                                            .foregroundColor(.white)
                                    )
                                
                                Text("Password")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(phoneSlate)
                                
                                // 5 Asterisk Boxes
                                HStack(spacing: 4) {
                                    ForEach(0..<5, id: \.self) { _ in
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .stroke(Color.gray.opacity(0.35), lineWidth: 1)
                                            .frame(width: 20, height: 26)
                                            .overlay(
                                                Text("*")
                                                    .font(.system(size: 16, weight: .bold))
                                                    .foregroundColor(brandRed)
                                                    .offset(y: 2)
                                            )
                                    }
                                }
                                
                                // Mini Red "Done" Button
                                Capsule()
                                    .fill(brandRed)
                                    .frame(width: 104, height: 20)
                                    .overlay(
                                        Text("Done")
                                            .font(.system(size: 8.5, weight: .semibold))
                                            .foregroundColor(.white)
                                    )
                                    .padding(.top, 4)
                                
                                Spacer()
                                
                                // 3 Dots
                                HStack(spacing: 5) {
                                    Circle().fill(phoneSlate).frame(width: 4, height: 4)
                                    Circle().fill(phoneSlate).frame(width: 4, height: 4)
                                    Circle().fill(phoneSlate).frame(width: 4, height: 4)
                                }
                                .padding(.bottom, 10)
                            }
                        )
                )
            
            // Left Open Red Padlock Accent
            Image(systemName: "lock.open.fill")
                .font(.system(size: 46))
                .foregroundColor(brandRed)
                .rotationEffect(.degrees(-22))
                .offset(x: -92, y: -38)
            
            // Right Key Accent
            Image(systemName: "key.fill")
                .font(.system(size: 26))
                .foregroundColor(brandRed)
                .rotationEffect(.degrees(-45))
                .offset(x: 96, y: -12)
        }
    }
    
    // MARK: - Actions
    private func handleSetNewPassword() {
        focusedField = nil
        
        if newPassword.isEmpty || confirmPassword.isEmpty {
            triggerAlert(
                title: "Missing Password",
                message: "Please enter and confirm your new password."
            )
            return
        }
        
        if newPassword.count < 6 {
            triggerAlert(
                title: "Weak Password",
                message: "Please set a password with at least 6 characters."
            )
            return
        }
        
        if newPassword != confirmPassword {
            triggerAlert(
                title: "Password Mismatch",
                message: "Your new password and re-typed password do not match."
            )
            return
        }
        
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onPasswordUpdated {
            onPasswordUpdated(newPassword)
        } else {
            triggerAlert(
                title: "Password Updated!",
                message: "Your new password has been set successfully. You can now sign in."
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
        EnterNewPasswordView()
    }
}
