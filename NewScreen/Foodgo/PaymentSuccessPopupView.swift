//
//  PaymentSuccessPopupView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct PaymentSuccessPopupView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional callback to dismiss the popup or route back to Home
    var onGoBack: (() -> Void)? = nil

    // Entrance animation state
    @State private var animatePopup: Bool = false

    // Design System Colors (Foodgo signature palette)
    private let brandRed = Color(red: 0.94, green: 0.16, blue: 0.22)     // #EF2A39
    private let textMuted = Color(red: 0.50, green: 0.50, blue: 0.50)    // #808080
    private let backdropColor = Color(red: 0.93, green: 0.93, blue: 0.93) // Soft gray overlay matching prototype

    var body: some View {
        ZStack {
            // Soft dimmed backdrop
            backdropColor
                .ignoresSafeArea()

            // Centered White Popup Card
            VStack(spacing: 0) {
                // 1. Solid Red Circle Checkmark Badge
                ZStack {
                    Circle()
                        .fill(brandRed)
                        .frame(width: 90, height: 90)
                        .shadow(color: brandRed.opacity(0.24), radius: 12, x: 0, y: 6)

                    Image(systemName: "checkmark")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                }
                .scaleEffect(animatePopup ? 1.0 : 0.6)
                .opacity(animatePopup ? 1.0 : 0.0)
                .padding(.top, 36)

                // 2. Headline ("Success!")
                Text("Success!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(brandRed)
                    .padding(.top, 26)

                // 3. Message Body
                Text("Your payment was successful.\nA receipt for this purchase has\nbeen sent to your email.")
                    .font(.system(size: 14.5, weight: .regular))
                    .foregroundColor(textMuted)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.top, 14)
                    .padding(.horizontal, 26)

                // 4. "Go Back" Button
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    if let onGoBack {
                        onGoBack()
                    } else {
                        dismiss()
                    }
                } label: {
                    Text("Go Back")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 210, height: 56)
                        .background(brandRed)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: brandRed.opacity(0.26), radius: 10, x: 0, y: 5)
                }
                .buttonStyle(.plain)
                .padding(.top, 32)
                .padding(.bottom, 34)
            }
            .frame(maxWidth: 320)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 24, x: 0, y: 12)
            .scaleEffect(animatePopup ? 1.0 : 0.92)
            .opacity(animatePopup ? 1.0 : 0.0)
            .padding(.horizontal, 28)
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
                animatePopup = true
            }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}

// MARK: - Preview
#Preview {
    PaymentSuccessPopupView()
}
