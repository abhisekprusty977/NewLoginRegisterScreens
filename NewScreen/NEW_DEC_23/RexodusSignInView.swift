//
//  RexodusSignInView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct RexodusSignInView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name if you export the red "R" lightning logo into Assets.xcassets
    var logoAssetName: String = "rexodus_logo"
    
    // Form State
    @State private var emailOrPhone: String = ""
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var keepMeSignedIn: Bool = false
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Exact Colors matched to Screenshot 2026-12-23 at 1.53.51 AM.png
    private let brandRed = Color(red: 0.84, green: 0.02, blue: 0.02)
    private let fieldBg = Color(red: 0.96, green: 0.96, blue: 0.98)
    private let grabberGray = Color(red: 0.88, green: 0.89, blue: 0.92)
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.56, green: 0.59, blue: 0.64)
    private let facebookBlue = Color(red: 0.09, green: 0.47, blue: 0.95)
    private let dividerLight = Color(red: 0.93, green: 0.94, blue: 0.95)
    
    private var isValidEmailOrPhone: Bool {
        let input = emailOrPhone.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        // 1. Strict Email Check (blocks typos like "ab@gmail.combzbzbb")
        let emailRegex = #"^[a-z0-9._%+-]+@[a-z0-9.-]+\.(com|in|org|net|co|io|edu|gov|me|info|biz|co\.in|org\.in)$"#
        let isEmail = input.range(of: emailRegex, options: .regularExpression) != nil
        
        // 2. Phone Number Check (10–15 digits)
        let digitsOnly = input.filter(\.isNumber)
        let isPhone = (10...15).contains(digitsOnly.count)
        && input.allSatisfy { $0.isNumber || $0 == "+" || $0 == " " || $0 == "-" }
        
        return isEmail || isPhone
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
                                // 1. Header ("Welcome Back!" & Subtitle)
                                VStack(spacing: 10) {
                                    Text("Welcome Back!")
                                        .font(.system(size: 26, weight: .bold))
                                        .foregroundColor(textPrimary)
                                    
                                    Text("Let’s login for explore continues")
                                        .font(.system(size: 14.5, weight: .regular))
                                        .foregroundColor(textMuted)
                                }
                                .padding(.top, 44)
                                
                                // 2. REXODUS GAMING Logo Mark
                                VStack(spacing: 14) {
                                    if UIImage(named: logoAssetName) != nil {
                                        Image(logoAssetName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 58, height: 62)
                                    } else {
                                        RexodusRLogo()
                                            .fill(brandRed)
                                            .frame(width: 52, height: 60)
                                    }
                                    
                                    Text("REXODUS GAMING")
                                        .font(.system(size: 22, weight: .heavy))
                                        .tracking(0.6)
                                        .foregroundColor(textPrimary)
                                        .scaleEffect(x: 0.78, y: 1.08) // Condensed wordmark feel
                                }
                                .padding(.top, 20)
                                .padding(.bottom, 26)
                                
                                // 3. Input Fields
                                VStack(alignment: .leading, spacing: 18) {
                                    // Email or Phone Number
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text("Email or Phone Number")
                                            .font(.system(size: 14.5, weight: .semibold))
                                            .foregroundColor(textPrimary)
                                        
                                        HStack(spacing: 12) {
                                            Image(systemName: "envelope")
                                                .font(.system(size: 16, weight: .medium))
                                                .foregroundColor(brandRed)
                                                .frame(width: 22)
                                            
                                            TextField(
                                                "",
                                                text: $emailOrPhone,
                                                prompt: Text("Enter your email")
                                                    .foregroundColor(textMuted)
                                            )
                                            .font(.system(size: 15))
                                            .foregroundColor(textPrimary)
                                            .keyboardType(.emailAddress)
                                            .textInputAutocapitalization(.never)
                                            .autocorrectionDisabled(true)
                                            
                                            if isValidEmailOrPhone {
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
                                        .frame(height: 52)
                                        .background(isValidEmailOrPhone ? Color.white : fieldBg)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(isValidEmailOrPhone ? brandRed : Color.clear, lineWidth: 1.2)
                                        )
                                        .animation(.easeInOut(duration: 0.2), value: isValidEmailOrPhone)
                                    }
                                    
                                    // Password
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text("Password")
                                            .font(.system(size: 14.5, weight: .semibold))
                                            .foregroundColor(textPrimary)
                                        
                                        HStack(spacing: 12) {
                                            Image(systemName: "lock")
                                                .font(.system(size: 16, weight: .medium))
                                                .foregroundColor(brandRed)
                                                .frame(width: 22)
                                            
                                            if isPasswordVisible {
                                                TextField(
                                                    "",
                                                    text: $password,
                                                    prompt: Text("Enter your password")
                                                        .foregroundColor(textMuted)
                                                )
                                                .font(.system(size: 15))
                                                .foregroundColor(textPrimary)
                                                .textInputAutocapitalization(.never)
                                                .autocorrectionDisabled(true)
                                            } else {
                                                SecureField(
                                                    "",
                                                    text: $password,
                                                    prompt: Text("Enter your password")
                                                        .foregroundColor(textMuted)
                                                )
                                                .font(.system(size: 15))
                                                .foregroundColor(textPrimary)
                                                .textInputAutocapitalization(.never)
                                                .autocorrectionDisabled(true)
                                            }
                                            
                                            Button {
                                                isPasswordVisible.toggle()
                                            } label: {
                                                Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                                                    .font(.system(size: 17))
                                                    .foregroundColor(textMuted)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                        .padding(.horizontal, 16)
                                        .frame(height: 52)
                                        .background(fieldBg)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    
                                    // Keep me signed in + Forgot password
                                    HStack {
                                        Button {
                                            keepMeSignedIn.toggle()
                                        } label: {
                                            HStack(spacing: 10) {
                                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                    .fill(keepMeSignedIn ? brandRed : Color.clear)
                                                    .frame(width: 20, height: 20)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                            .stroke(
                                                                keepMeSignedIn ? brandRed : Color.gray.opacity(0.38),
                                                                lineWidth: 1.2
                                                            )
                                                    )
                                                    .overlay(
                                                        Image(systemName: "checkmark")
                                                            .font(.system(size: 11, weight: .bold))
                                                            .foregroundColor(.white)
                                                            .opacity(keepMeSignedIn ? 1 : 0)
                                                    )
                                                
                                                Text("Keep me signed in")
                                                    .font(.system(size: 13.5, weight: .regular))
                                                    .foregroundColor(textMuted)
                                            }
                                        }
                                        .buttonStyle(.plain)
                                        
                                        Spacer()
                                        
                                        Button {
                                            triggerAlert(
                                                title: "Forgot password",
                                                message: "Enter your registered email or phone number to receive a reset link."
                                            )
                                        } label: {
                                            Text("Forgot password")
                                                .font(.system(size: 13.5, weight: .semibold))
                                                .foregroundColor(brandRed)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding(.top, 4)
                                }
                                .padding(.horizontal, 26)
                                
                                // 4. Primary "Sign in" Button
                                Button {
                                    handleSignIn()
                                } label: {
                                    Text("Sign in")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 54)
                                        .background(brandRed)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 26)
                                .padding(.top, 26)
                                
                                // 5. "You can Connect with" Social Divider
                                HStack(spacing: 12) {
                                    Rectangle()
                                        .fill(dividerLight)
                                        .frame(height: 1)
                                    
                                    Text("You can Connect with")
                                        .font(.system(size: 13.5, weight: .regular))
                                        .foregroundColor(textMuted)
                                        .fixedSize()
                                    
                                    Rectangle()
                                        .fill(dividerLight)
                                        .frame(height: 1)
                                }
                                .padding(.horizontal, 26)
                                .padding(.top, 26)
                                
                                // 6. Social Icons Row (Facebook, Google, Apple) — aligned on the exact same line
                                HStack(alignment: .center, spacing: 18) {
                                    // Facebook
                                    Button {
                                        triggerAlert(title: "Facebook Sign In", message: "Continuing with Facebook.")
                                    } label: {
                                        Circle()
                                            .fill(facebookBlue)
                                            .frame(width: 44, height: 44)
                                            .overlay(
                                                Text("f")
                                                    .font(.system(size: 30, weight: .bold))
                                                    .foregroundColor(.white)
                                                    .offset(x: 1, y: 4)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                    
                                    // Google
                                    Button {
                                        triggerAlert(title: "Google Sign In", message: "Continuing with your Google account.")
                                    } label: {
                                        GoogleGMark()
                                            .frame(width: 44, height: 44)
                                    }
                                    .buttonStyle(.plain)
                                    
                                    // Apple
                                    Button {
                                        triggerAlert(title: "Apple Sign In", message: "Continuing with your Apple ID.")
                                    } label: {
                                        Image(systemName: "apple.logo")
                                            .font(.system(size: 36, weight: .medium))
                                            .foregroundColor(.black)
                                            .frame(width: 44, height: 44)
                                            .offset(y: -2) // Visually centers Apple's leaf stem with the circles
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.top, 20)
                                
                                // 7. Footer: "Don't have an account? Sign Up here"
                                HStack(spacing: 4) {
                                    Text("Don’t have an account?")
                                        .font(.system(size: 13.5, weight: .medium))
                                        .foregroundColor(textPrimary)
                                    
                                    Button {
                                        triggerAlert(
                                            title: "Sign Up",
                                            message: "Navigating to Create Account screen."
                                        )
                                    } label: {
                                        Text("Sign Up here")
                                            .font(.system(size: 13.5, weight: .semibold))
                                            .foregroundColor(brandRed)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.top, 26)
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
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Sign In Validation
    private func handleSignIn() {
        let user = emailOrPhone.trimmingCharacters(in: .whitespacesAndNewlines)
        if user.isEmpty || password.isEmpty {
            triggerAlert(
                title: "Missing Details",
                message: "Please enter both your email/phone number and password."
            )
            return
        }
        
        triggerAlert(
            title: "Welcome Back!",
            message: keepMeSignedIn
            ? "Signed in as \(user). We'll keep you signed in."
            : "Signed in as \(user)."
        )
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Custom Red "R" Lightning Bolt Logo Shape
private struct RexodusRLogo: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        
        // Outer stylized "R" silhouette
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

// MARK: - Multicolor Google "G" Mark
private struct GoogleGMark: View {
    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0.58, to: 0.88)
                .stroke(Color(red: 0.92, green: 0.26, blue: 0.21), style: StrokeStyle(lineWidth: 7.5, lineCap: .butt))
            Circle()
                .trim(from: 0.38, to: 0.58)
                .stroke(Color(red: 0.98, green: 0.74, blue: 0.02), style: StrokeStyle(lineWidth: 7.5, lineCap: .butt))
            Circle()
                .trim(from: 0.14, to: 0.38)
                .stroke(Color(red: 0.20, green: 0.66, blue: 0.33), style: StrokeStyle(lineWidth: 7.5, lineCap: .butt))
            Circle()
                .trim(from: 0.0, to: 0.14)
                .stroke(Color(red: 0.26, green: 0.52, blue: 0.96), style: StrokeStyle(lineWidth: 7.5, lineCap: .butt))
            
            // Horizontal bar of the "G"
            Rectangle()
                .fill(Color(red: 0.26, green: 0.52, blue: 0.96))
                .frame(width: 17, height: 7.2)
                .offset(x: 8)
        }
        .padding(4)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        RexodusSignInView()
    }
}
