//
//  StylishForgotPasswordView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional callback after valid email submission
    var onSubmitSuccess: ((String) -> Void)? = nil
    
    // Form State
    @State private var email: String = ""
    
    // Alert & Focus State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var isEmailFocused: Bool
    
    // Exact Palette matched to Forgot password.pdf & StylishSignInView
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)     // #F83758
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.40, green: 0.40, blue: 0.40)    // #676767
    private let fieldBg = Color(red: 0.95, green: 0.95, blue: 0.95)      // #F3F3F3
    private let fieldBorder = Color(red: 0.66, green: 0.66, blue: 0.66)  // #A8A8A9
    
    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()
                .onTapGesture {
                    isEmailFocused = false
                }
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Headline ("Forgot password?")
                    Text("Forgot\npassword?")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(textPrimary)
                        .lineSpacing(4)
                        .padding(.top, 26)
                    
                    // 2. Email Address Input Field
                    HStack(spacing: 12) {
                        Image(systemName: "envelope.fill")
                            .font(.system(size: 17))
                            .foregroundColor(textMuted)
                            .frame(width: 22)
                        
                        TextField("Enter your email address", text: $email)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(textPrimary)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .focused($isEmailFocused)
                            .submitLabel(.done)
                            .onSubmit {
                                handleSubmit()
                            }
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 55)
                    .background(fieldBg)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(isEmailFocused ? brandRed : fieldBorder, lineWidth: 1)
                    )
                    .padding(.top, 36)
                    
                    // 3. Helper Note with Red Asterisk
                    (
                        Text("* ")
                            .foregroundColor(brandRed)
                        + Text("We will send you a message to set or reset\nyour new password")
                            .foregroundColor(textMuted)
                    )
                    .font(.system(size: 12.5, weight: .regular))
                    .lineSpacing(3)
                    .padding(.top, 20)
                    
                    // 4. Primary "Submit" Button
                    Button {
                        handleSubmit()
                    } label: {
                        Text("Submit")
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
    
    // MARK: - Submit & Email Validation
    private func handleSubmit() {
        isEmailFocused = false
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedEmail.isEmpty else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(
                title: "Missing Email",
                message: "Please enter your email address."
            )
            return
        }
        
        guard isValidEmail(trimmedEmail) else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(
                title: "Invalid Email",
                message: "Please enter a valid email address."
            )
            return
        }
        
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onSubmitSuccess {
            onSubmitSuccess(trimmedEmail)
        } else {
            triggerAlert(
                title: "Message Sent",
                message: "We have sent a password reset message to \(trimmedEmail)."
            )
        }
    }
    
    private func isValidEmail(_ value: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$"#
        return value.range(of: pattern, options: .regularExpression) != nil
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
        StylishForgotPasswordView()
    }
}
