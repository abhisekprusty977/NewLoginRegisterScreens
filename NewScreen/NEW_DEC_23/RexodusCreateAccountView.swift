//
//  RexodusCreateAccountView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct RexodusCreateAccountView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset names if you export the graphics from Create your account.pdf
    var logoAssetName: String = "rexodus_logo"
    var illustrationAssetName: String = "create"
    
    // Form State
    @State private var emailOrPhone: String = ""
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Optional callback to advance to the next step (e.g. OTP / Password / Success)
    var onContinue: ((String) -> Void)? = nil
    
    // Exact Colors matched to RexodusSignInView & LoginSuccessfulView
    private let brandRed = Color(red: 0.84, green: 0.02, blue: 0.02)
    private let fieldBg = Color(red: 0.96, green: 0.96, blue: 0.98)
    private let grabberGray = Color(red: 0.88, green: 0.89, blue: 0.92)
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.56, green: 0.59, blue: 0.64)
    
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
                                        RexodusRLogo()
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
                                
                                // 3. Central Sign-Up Illustration
                                Group {
                                    if UIImage(named: illustrationAssetName) != nil {
                                        Image(illustrationAssetName)
                                            .resizable()
                                            .scaledToFit()
                                    } else {
                                        signUpIllustrationFallback
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 290) // Increased from 196 -> 290 (adjust to 280–310 as needed)
                                .padding(.top, 14)
                                .padding(.horizontal, 12)
                                
                                // 4. Email or Phone Number Input Field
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
                                            prompt: Text("Hello@tyler.com")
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
                                .padding(.horizontal, 26)
                                .padding(.top, 26)
                                
                                // 5. Solid Red "Continue" Button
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
                                .padding(.top, 24)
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
    
    // MARK: - Fallback Sign-Up Illustration (matches Create your account.pdf layout)
    private var signUpIllustrationFallback: some View {
        ZStack {
            // Subtle background browser cards
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.94, green: 0.95, blue: 0.96))
                .frame(width: 210, height: 120)
                .offset(x: -18, y: -14)
            
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.91, green: 0.92, blue: 0.94))
                .frame(width: 170, height: 110)
                .offset(x: 24, y: 12)
            
            // Stylized phone mockup in center
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.25, green: 0.29, blue: 0.34))
                .frame(width: 96, height: 170)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white)
                        .padding(5)
                        .overlay(
                            VStack(spacing: 10) {
                                Circle()
                                    .fill(brandRed)
                                    .frame(width: 22, height: 22)
                                    .overlay(
                                        Image(systemName: "person.fill")
                                            .font(.system(size: 11))
                                            .foregroundColor(.white)
                                    )
                                    .padding(.top, 10)
                                
                                Capsule().fill(Color.gray.opacity(0.22)).frame(width: 64, height: 12)
                                Capsule().fill(Color.gray.opacity(0.22)).frame(width: 64, height: 12)
                                Capsule().fill(Color.gray.opacity(0.22)).frame(width: 64, height: 12)
                                
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(brandRed)
                                    .frame(width: 52, height: 16)
                                    .overlay(
                                        Text("SIGN UP")
                                            .font(.system(size: 6, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                                Spacer()
                            }
                        )
                )
            
            // Top-right floating red padlock
            Image(systemName: "lock.fill")
                .font(.system(size: 28))
                .foregroundColor(brandRed)
                .rotationEffect(.degrees(-12))
                .offset(x: 56, y: -62)
            
            // Left floating thumbs-up bubble
            Circle()
                .fill(Color.white)
                .frame(width: 34, height: 34)
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                .overlay(
                    Image(systemName: "hand.thumbsup.fill")
                        .font(.system(size: 14))
                        .foregroundColor(brandRed)
                )
                .offset(x: -74, y: -24)
        }
    }
    
    // MARK: - Continue Action
    private func handleContinue() {
        let input = emailOrPhone.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isValidEmailOrPhone else {
            alertTitle = "Invalid Input"
            alertMessage = "Please enter a valid email address or 10-digit phone number to continue."
            showAlert = true
            return
        }
        
        if let onContinue {
            onContinue(input)
        } else {
            alertTitle = "Account Ready"
            alertMessage = "Continuing registration with \(input)."
            showAlert = true
        }
    }
}

// MARK: - Custom Red "R" Lightning Bolt Logo Shape
private struct RexodusRLogo: Shape {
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
        RexodusCreateAccountView()
    }
}
