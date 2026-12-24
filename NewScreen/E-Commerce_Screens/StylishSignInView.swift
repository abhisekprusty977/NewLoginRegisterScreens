//
//  StylishSignInView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishSignInView: View {
    // Optional callbacks for navigation flow
    var onLoginSuccess: ((String) -> Void)? = nil
    var onForgotPassword: (() -> Void)? = nil
    var onSignUp: (() -> Void)? = nil
    var onSocialLogin: ((SocialProvider) -> Void)? = nil
    
    // Form State
    @State private var usernameOrEmail: String = ""
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    
    // Alert & Focus State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var focusedField: Field?
    
    private enum Field {
        case username, password
    }
    
    enum SocialProvider: String {
        case google = "Google"
        case apple = "Apple"
        case facebook = "Facebook"
    }
    
    // Exact Palette matched to Sign In.pdf & Stylish onboarding screens
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)     // #F83758
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.40, green: 0.40, blue: 0.40)    // #676767
    private let fieldBg = Color(red: 0.95, green: 0.95, blue: 0.95)      // #F3F3F3
    private let fieldBorder = Color(red: 0.66, green: 0.66, blue: 0.66)  // #A8A8A9
    private let socialBg = Color(red: 0.99, green: 0.95, blue: 0.96)     // #FCF3F6
    
    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()
                .onTapGesture {
                    focusedField = nil
                }
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Headline ("Welcome Back!")
                    Text("Welcome\nBack!")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(textPrimary)
                        .lineSpacing(4)
                        .padding(.top, 26)
                    
                    // 2. Username or Email Input Field
                    HStack(spacing: 12) {
                        Image(systemName: "person.fill")
                            .font(.system(size: 18))
                            .foregroundColor(textMuted)
                            .frame(width: 22)
                        
                        TextField("Username or Email", text: $usernameOrEmail)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(textPrimary)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .focused($focusedField, equals: .username)
                            .submitLabel(.next)
                            .onSubmit {
                                focusedField = .password
                            }
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 55)
                    .background(fieldBg)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(focusedField == .username ? brandRed : fieldBorder, lineWidth: 1)
                    )
                    .padding(.top, 36)
                    
                    // 3. Password Input Field with Visibility Toggle
                    HStack(spacing: 12) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 18))
                            .foregroundColor(textMuted)
                            .frame(width: 22)
                        
                        Group {
                            if isPasswordVisible {
                                TextField("Password", text: $password)
                            } else {
                                SecureField("Password", text: $password)
                            }
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(textPrimary)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .focused($focusedField, equals: .password)
                        .submitLabel(.done)
                        .onSubmit {
                            handleLogin()
                        }
                        
                        Button {
                            isPasswordVisible.toggle()
                        } label: {
                            Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                                .font(.system(size: 17))
                                .foregroundColor(textMuted)
                                .frame(width: 28, height: 28)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 55)
                    .background(fieldBg)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(focusedField == .password ? brandRed : fieldBorder, lineWidth: 1)
                    )
                    .padding(.top, 26)
                    
                    // 4. Right-aligned "Forgot Password?" Link
                    HStack {
                        Spacer()
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onForgotPassword {
                                onForgotPassword()
                            } else {
                                triggerAlert(
                                    title: "Forgot Password",
                                    message: "Navigating to the Reset Password screen."
                                )
                            }
                        } label: {
                            Text("Forgot Password?")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(brandRed)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 10)
                    
                    // 5. Primary "Login" Button
                    Button {
                        handleLogin()
                    } label: {
                        Text("Login")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(brandRed)
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                            .shadow(color: brandRed.opacity(0.24), radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 46)
                    
                    // 6. "- OR Continue with -" Label
                    Text("- OR Continue with -")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(textMuted)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 64)
                    
                    // 7. Social Login Buttons (Google, Apple, Facebook)
                    HStack(spacing: 14) {
                        socialButton(provider: .google) {
                            Text("G")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.92, green: 0.26, blue: 0.21),
                                            Color(red: 0.98, green: 0.74, blue: 0.02),
                                            Color(red: 0.20, green: 0.66, blue: 0.33),
                                            Color(red: 0.26, green: 0.52, blue: 0.96)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        
                        socialButton(provider: .apple) {
                            Image(systemName: "apple.logo")
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(.black)
                        }
                        
                        socialButton(provider: .facebook) {
                            Text("f")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 0.09, green: 0.47, blue: 0.95))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 20)
                    
                    // 8. Bottom "Create An Account Sign Up" Row
                    HStack(spacing: 5) {
                        Text("Create An Account")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(textMuted)
                        
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onSignUp {
                                onSignUp()
                            } else {
                                triggerAlert(
                                    title: "Sign Up",
                                    message: "Navigating to the Create Account screen."
                                )
                            }
                        } label: {
                            Text("Sign Up")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(brandRed)
                                .underline()
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 28)
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 28)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Social Button Helper
    private func socialButton<Content: View>(
        provider: SocialProvider,
        @ViewBuilder icon: () -> Content
    ) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onSocialLogin {
                onSocialLogin(provider)
            } else {
                triggerAlert(
                    title: "\(provider.rawValue) Sign In",
                    message: "Continue with your \(provider.rawValue) account."
                )
            }
        } label: {
            ZStack {
                Circle()
                    .fill(socialBg)
                    .frame(width: 54, height: 54)
                    .overlay(
                        Circle()
                            .stroke(brandRed, lineWidth: 1)
                    )
                
                icon()
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Login Validation Action
    private func handleLogin() {
        focusedField = nil
        let trimmedUser = usernameOrEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedUser.isEmpty else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(
                title: "Missing Username",
                message: "Please enter your username or email address."
            )
            return
        }
        
        guard !password.isEmpty else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(
                title: "Missing Password",
                message: "Please enter your password."
            )
            return
        }
        
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onLoginSuccess {
            onLoginSuccess(trimmedUser)
        } else {
            triggerAlert(
                title: "Login Successful",
                message: "Welcome back, \(trimmedUser)!"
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
        StylishSignInView()
    }
}
