//
//  StylishSignUpView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishSignUpView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional callbacks for navigation flow
    var onCreateAccountSuccess: ((String) -> Void)? = nil
    var onLoginTapped: (() -> Void)? = nil
    var onSocialLogin: ((SocialProvider) -> Void)? = nil
    
    // Form State
    @State private var usernameOrEmail: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    
    // Alert & Focus State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var focusedField: Field?
    
    private enum Field {
        case username, password, confirmPassword
    }
    
    enum SocialProvider: String {
        case google = "Google"
        case apple = "Apple"
        case facebook = "Facebook"
    }
    
    // Exact Palette matched to Sign Up.pdf & StylishSignInView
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
                    // 1. Headline ("Create an account")
                    Text("Create an\naccount")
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
                    secureInputField(
                        placeholder: "Password",
                        text: $password,
                        isVisible: $isPasswordVisible,
                        field: .password,
                        submitLabel: .next
                    ) {
                        focusedField = .confirmPassword
                    }
                    .padding(.top, 26)
                    
                    // 4. Confirm Password Input Field with Visibility Toggle
                    secureInputField(
                        placeholder: "Confirm Password",
                        text: $confirmPassword,
                        isVisible: $isConfirmPasswordVisible,
                        field: .confirmPassword,
                        submitLabel: .done
                    ) {
                        handleCreateAccount()
                    }
                    .padding(.top, 26)
                    
                    // 5. Public Offer Agreement Text
                    (
                        Text("By clicking the ")
                            .foregroundColor(textMuted)
                        + Text("Register")
                            .foregroundColor(brandRed)
                        + Text(" button, you agree\nto the public offer")
                            .foregroundColor(textMuted)
                    )
                    .font(.system(size: 12.5, weight: .regular))
                    .lineSpacing(3)
                    .padding(.top, 18)
                    
                    // 6. Primary "Create Account" Button
                    Button {
                        handleCreateAccount()
                    } label: {
                        Text("Create Account")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(brandRed)
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                            .shadow(color: brandRed.opacity(0.24), radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 38)
                    
                    // 7. "- OR Continue with -" Label
                    Text("- OR Continue with -")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(textMuted)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 42)
                    
                    // 8. Social Login Buttons (Google, Apple, Facebook)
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
                    
                    // 9. Bottom "I Already Have an Account Login" Row
                    HStack(spacing: 5) {
                        Text("I Already Have an Account")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(textMuted)
                        
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onLoginTapped {
                                onLoginTapped()
                            } else {
                                dismiss()
                            }
                        } label: {
                            Text("Login")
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
    
    // MARK: - Reusable Password Field Helper
    private func secureInputField(
        placeholder: String,
        text: Binding<String>,
        isVisible: Binding<Bool>,
        field: Field,
        submitLabel: SubmitLabel,
        onSubmit: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .font(.system(size: 18))
                .foregroundColor(textMuted)
                .frame(width: 22)
            
            Group {
                if isVisible.wrappedValue {
                    TextField(placeholder, text: text)
                } else {
                    SecureField(placeholder, text: text)
                }
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(textPrimary)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled(true)
            .focused($focusedField, equals: field)
            .submitLabel(submitLabel)
            .onSubmit(onSubmit)
            
            Button {
                isVisible.wrappedValue.toggle()
            } label: {
                Image(systemName: isVisible.wrappedValue ? "eye" : "eye.slash")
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
                .stroke(focusedField == field ? brandRed : fieldBorder, lineWidth: 1)
        )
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
                    title: "\(provider.rawValue) Sign Up",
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
    
    // MARK: - Registration Validation Action
    private func handleCreateAccount() {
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
                message: "Please create a password."
            )
            return
        }
        
        guard password == confirmPassword else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(
                title: "Password Mismatch",
                message: "Password and Confirm Password do not match."
            )
            return
        }
        
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onCreateAccountSuccess {
            onCreateAccountSuccess(trimmedUser)
        } else {
            triggerAlert(
                title: "Account Created",
                message: "Welcome, \(trimmedUser)! Your account is ready."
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
        StylishSignUpView()
    }
}
