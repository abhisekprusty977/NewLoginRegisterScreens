//
//  RexodusCreateAccountStep2View.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct RexodusCreateAccountStep2View: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name if you export the red "R" lightning logo into Assets.xcassets
    var logoAssetName: String = "rexodus_logo"
    
    // Form State
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Optional callback to route to LoginSuccessfulView or Home
    var onContinue: ((String, String) -> Void)? = nil
    
    // Exact Design System Colors (Consistent with RexodusSignInView & RexodusCreateAccountView)
    private let brandRed = Color(red: 0.84, green: 0.02, blue: 0.02)
    private let fieldBg = Color(red: 0.96, green: 0.96, blue: 0.98)
    private let grabberGray = Color(red: 0.88, green: 0.89, blue: 0.92)
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.56, green: 0.59, blue: 0.64)
    
    private var passwordsMatch: Bool {
        !password.isEmpty && !confirmPassword.isEmpty && password == confirmPassword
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
                                // 1. Header ("Create Your Account" & Subtitle)
                                VStack(spacing: 10) {
                                    Text("Create Your Account")
                                        .font(.system(size: 26, weight: .bold))
                                        .foregroundColor(textPrimary)
                                    
                                    Text("Create account for exploring news")
                                        .font(.system(size: 14.5, weight: .regular))
                                        .foregroundColor(textMuted)
                                }
                                .padding(.top, 44)
                                
                                // 2. REXODUS GAMING Logo Mark
                                VStack(spacing: 12) {
                                    if UIImage(named: logoAssetName) != nil {
                                        Image(logoAssetName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 54, height: 58)
                                    } else {
                                        RexodusStep2RLogo()
                                            .fill(brandRed)
                                            .frame(width: 48, height: 56)
                                    }
                                    
                                    Text("REXODUS GAMING")
                                        .font(.system(size: 20, weight: .heavy))
                                        .tracking(0.6)
                                        .foregroundColor(textPrimary)
                                        .scaleEffect(x: 0.78, y: 1.08)
                                }
                                .padding(.top, 18)
                                .padding(.bottom, 26)
                                
                                // 3. Form Fields
                                VStack(alignment: .leading, spacing: 18) {
                                    // First Name
                                    nameField(
                                        label: "First Name",
                                        placeholder: "First Name",
                                        text: $firstName
                                    )
                                    
                                    // Last Name
                                    nameField(
                                        label: "Last Name",
                                        placeholder: "Last Name",
                                        text: $lastName
                                    )
                                    
                                    // Password
                                    passwordField(
                                        label: "Password",
                                        placeholder: "Enter your password",
                                        text: $password,
                                        isVisible: $isPasswordVisible,
                                        showMatchCheck: false
                                    )
                                    
                                    // Confirm Password
                                    passwordField(
                                        label: "Confirm Password",
                                        placeholder: "Confirm Password",
                                        text: $confirmPassword,
                                        isVisible: $isConfirmPasswordVisible,
                                        showMatchCheck: passwordsMatch
                                    )
                                }
                                .padding(.horizontal, 26)
                                
                                // 4. Solid Red "Continue" Button
                                Button {
                                    handleContinue()
                                } label: {
                                    Text("Continue")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 54)
                                        .background(brandRed)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 26)
                                .padding(.top, 28)
                                .padding(.bottom, max(geo.safeAreaInsets.bottom + 24, 42))
                            }
                        }
                    )
                    .ignoresSafeArea(edges: .bottom)
                }
            }
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Name Field Helper
    private func nameField(label: String, placeholder: String, text: Binding<String>) -> some View {
        let isFilled = !text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        
        return VStack(alignment: .leading, spacing: 10) {
            Text(label)
                .font(.system(size: 14.5, weight: .semibold))
                .foregroundColor(textPrimary)
            
            HStack(spacing: 12) {
                Image(systemName: "person.text.rectangle")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(brandRed)
                    .frame(width: 22)
                
                TextField(
                    "",
                    text: text,
                    prompt: Text(placeholder)
                        .foregroundColor(textMuted)
                )
                .font(.system(size: 15))
                .foregroundColor(textPrimary)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled(true)
                
                if isFilled {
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
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(isFilled ? Color.white : fieldBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isFilled ? brandRed : Color.clear, lineWidth: 1.2)
            )
            .animation(.easeInOut(duration: 0.2), value: isFilled)
        }
    }
    
    // MARK: - Password Field Helper
    private func passwordField(
        label: String,
        placeholder: String,
        text: Binding<String>,
        isVisible: Binding<Bool>,
        showMatchCheck: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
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
                }
                
                if showMatchCheck {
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
            .background(showMatchCheck ? Color.white : fieldBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(showMatchCheck ? brandRed : Color.clear, lineWidth: 1.2)
            )
            .animation(.easeInOut(duration: 0.2), value: showMatchCheck)
        }
    }
    
    // MARK: - Form Validation
    private func handleContinue() {
        let first = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let last = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if first.isEmpty || last.isEmpty {
            triggerAlert(
                title: "Missing Name",
                message: "Please enter both your first name and last name."
            )
            return
        }
        
        if password.count < 6 {
            triggerAlert(
                title: "Weak Password",
                message: "Please enter a password with at least 6 characters."
            )
            return
        }
        
        if password != confirmPassword {
            triggerAlert(
                title: "Password Mismatch",
                message: "Your password and confirm password do not match."
            )
            return
        }
        
        if let onContinue {
            onContinue(first, last)
        } else {
            triggerAlert(
                title: "Account Created!",
                message: "Welcome, \(first) \(last). Your account is ready."
            )
        }
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Custom Red "R" Lightning Bolt Logo Shape
private struct RexodusStep2RLogo: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        
        path.move(to: CGPoint(x: w * 0.06, y: h * 0.04))
        path.addLine(to: CGPoint(x: w * 0.68, y: h * 0.04))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.96, y: h * 0.30),
            control: CGPoint(x: w * 0.96, y: h * 0.08)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.66, y: h * 0.56),
            control: CGPoint(x: w * 0.95, y: h * 0.50)
        )
        path.addLine(to: CGPoint(x: w * 0.96, y: h * 0.96))
        path.addLine(to: CGPoint(x: w * 0.06, y: h * 0.96))
        path.addLine(to: CGPoint(x: w * 0.06, y: h * 0.50))
        path.addLine(to: CGPoint(x: w * 0.36, y: h * 0.50))
        path.addLine(to: CGPoint(x: w * 0.36, y: h * 0.72))
        path.addLine(to: CGPoint(x: w * 0.60, y: h * 0.28))
        path.addLine(to: CGPoint(x: w * 0.36, y: h * 0.28))
        path.addLine(to: CGPoint(x: w * 0.36, y: h * 0.36))
        path.addLine(to: CGPoint(x: w * 0.06, y: h * 0.36))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        RexodusCreateAccountStep2View()
    }
}
