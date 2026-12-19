//
//  ResetEmailSentView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ResetEmailSentView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matching ScreenSeventeen–ScreenTwenty
    private let primaryBlue = Color(red: 0.08, green: 0.45, blue: 0.95)
    private let softBlueBackground = Color(red: 0.92, green: 0.96, blue: 1.00)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // 1. Confirmation Illustration / Mail Badge
                // Replace with Image("ResetEmailIllustration").resizable().scaledToFit() if using a custom asset
                ZStack {
                    Circle()
                        .fill(softBlueBackground)
                        .frame(width: 120, height: 120)

                    Image(systemName: "envelope.badge.shield.half.filled")
                        .font(.system(size: 50, weight: .medium))
                        .foregroundColor(primaryBlue)
                }
                .padding(.bottom, 32)

                // 2. Title & Subtitle
                VStack(spacing: 14) {
                    Text("Reset email sent")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)

                    Text("We have sent all required\ninstructions details to your\nmail.")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                }
                .padding(.horizontal, 32)

                Spacer()

                // 3. Primary Button: Go to Login page
                Button {
                    handleGoToLogin()
                } label: {
                    Text("Go to Login page")
                        .font(.system(size: 16.5, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(primaryBlue)
                        .cornerRadius(14)
                        .shadow(color: primaryBlue.opacity(0.25), radius: 6, x: 0, y: 3)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .navigationBarHidden(true)
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Helpers
    private func handleGoToLogin() {
        // Hook this up to your NavigationPath or dismiss() to pop back to SignInView
        alertMessage = "Navigating to Login page..."
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ResetEmailSentView()
}
