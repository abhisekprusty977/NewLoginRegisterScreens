//
//  ShoppeLoginView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

struct ShoppeLoginView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name if you export the background bubbles from 03 Login.pdf
    var bubblesImageName: String = "bobbslogin"
    
    // Optional callbacks for navigation flow
    var onNext: ((String) -> Void)? = nil
    var onCancel: (() -> Void)? = nil
    
    // Form & UI State
    @State private var email: String = ""
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var isEmailFocused: Bool
    
    // Exact Palette matched to 03 Login.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.89, green: 0.93, blue: 1.00)      // #E3EDFF
    private let softBottomBlue = Color(red: 0.95, green: 0.97, blue: 1.00)// #F2F6FF
    private let fieldBg = Color(red: 0.97, green: 0.97, blue: 0.97)       // #F7F7F7
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    
    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()
                .onTapGesture {
                    isEmailFocused = false
                }
            
            // 1. Decorative Organic Background Bubbles
            backgroundBubbles
                .ignoresSafeArea()
            
            // 2. Main Content
            VStack(alignment: .leading, spacing: 0) {
                Spacer()
                
                // Headline ("Login")
                Text("Login")
                    .font(.system(size: 52, weight: .bold))
                    .foregroundColor(textPrimary)
                
                // Subtitle ("Good to see you back!" + Black Heart)
                HStack(spacing: 8) {
                    Text("Good to see you back!")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundColor(textPrimary)
                    
                    Image(systemName: "heart.fill")
                        .font(.system(size: 16))
                        .foregroundColor(textPrimary)
                }
                .padding(.top, 8)
                
                // Rounded Pill Email Input Field
                TextField("Email", text: $email)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(textPrimary)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .focused($isEmailFocused)
                    .submitLabel(.next)
                    .onSubmit {
                        handleNext()
                    }
                    .padding(.horizontal, 20)
                    .frame(height: 56)
                    .background(fieldBg)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(isEmailFocused ? brandBlue : .clear, lineWidth: 1.5)
                    )
                    .padding(.top, 26)
                
                // Primary "Next" Button
                Button {
                    handleNext()
                } label: {
                    Text("Next")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(brandBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: brandBlue.opacity(0.24), radius: 10, x: 0, y: 5)
                }
                .buttonStyle(.plain)
                .padding(.top, 42)
                
                // Secondary "Cancel" Button
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if let onCancel {
                        onCancel()
                    } else {
                        dismiss()
                    }
                } label: {
                    Text("Cancel")
                        .font(.system(size: 15.5, weight: .regular))
                        .foregroundColor(textPrimary.opacity(0.78))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .padding(.top, 12)
                .padding(.bottom, 26)
            }
            .padding(.horizontal, 20)
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Decorative Background Bubbles (Asset with Clean SwiftUI Fallback)
    @ViewBuilder
    private var backgroundBubbles: some View {
        if UIImage(named: bubblesImageName) != nil {
            Image(bubblesImageName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
        } else {
            GeometryReader { proxy in
                let w = proxy.size.width
                let h = proxy.size.height
                
                ZStack {
                    // Bottom-right soft light-blue blob (behind Email / Next / Cancel)
                    Ellipse()
                        .fill(softBottomBlue)
                        .frame(width: w * 1.15, height: h * 0.48)
                        .offset(x: w * 0.34, y: h * 0.38)
                    
                    // Top-left soft light-blue wave
                    Ellipse()
                        .fill(softBlue)
                        .frame(width: w * 1.05, height: h * 0.50)
                        .rotationEffect(.degrees(18))
                        .offset(x: -w * 0.24, y: -h * 0.30)
                    
                    // Top-left primary royal-blue wave
                    Circle()
                        .fill(brandBlue)
                        .frame(width: w * 0.96, height: w * 0.96)
                        .offset(x: -w * 0.34, y: -h * 0.38)
                    
                    // Middle-right royal-blue accent blob
                    Ellipse()
                        .fill(brandBlue)
                        .frame(width: w * 0.34, height: h * 0.20)
                        .rotationEffect(.degrees(-14))
                        .offset(x: w * 0.50, y: -h * 0.09)
                }
                .frame(width: w, height: h)
            }
        }
    }
    
    // MARK: - Validation & Next Action
    private func handleNext() {
        isEmailFocused = false
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedEmail.isEmpty else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(title: "Missing Email", message: "Please enter your email address.")
            return
        }
        
        guard isValidEmail(trimmedEmail) else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(title: "Invalid Email", message: "Please enter a valid email address.")
            return
        }
        
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onNext {
            onNext(trimmedEmail)
        } else {
            triggerAlert(
                title: "Welcome Back",
                message: "Proceeding to password verification for \(trimmedEmail)."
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
        ShoppeLoginView()
    }
}
