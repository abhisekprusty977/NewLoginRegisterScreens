//
//  ShoppePasswordRecoveryView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

enum ShoppeRecoveryMethod: String, CaseIterable {
    case sms = "SMS"
    case email = "Email"
}

struct ShoppePasswordRecoveryView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional asset names (reuses romina_avatar from ShoppePasswordView)
    var avatarImageName: String = "prof"
    var bubblesImageName: String = "bobright"

    // Optional callbacks for navigation flow
    var onNext: ((ShoppeRecoveryMethod) -> Void)? = nil
    var onCancel: (() -> Void)? = nil

    // Selection & Alert State (defaults to SMS selected matching 07 Password Recovery.pdf)
    @State private var selectedMethod: ShoppeRecoveryMethod = .sms
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Exact Palette matched to 07 Password Recovery.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.89, green: 0.93, blue: 1.00)      // #E3EDFF
    private let smsPillBg = Color(red: 0.90, green: 0.92, blue: 0.99)     // #E5EBFC
    private let emailPillBg = Color(red: 1.00, green: 0.92, blue: 0.92)   // #FFEBEB
    private let emailCircleBg = Color(red: 0.97, green: 0.81, blue: 0.81) // #F8CECE
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)

    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()

            // 1. Decorative Background Bubbles Pinned to Top Edge
            backgroundBubbles

            // 2. Main Foreground Content
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 118)

                // Circular Profile Avatar with White Ring & Soft Shadow
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 108, height: 108)
                        .shadow(color: Color.black.opacity(0.10), radius: 14, x: 0, y: 6)

                    Group {
                        if UIImage(named: avatarImageName) != nil {
                            Image(avatarImageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            ZStack {
                                Color(red: 0.98, green: 0.72, blue: 0.80)
                                Image(systemName: "person.fill")
                                    .font(.system(size: 46))
                                    .foregroundColor(.white.opacity(0.92))
                            }
                        }
                    }
                    .frame(width: 94, height: 94)
                    .clipShape(Circle())
                }

                // Title ("Password Recovery")
                Text("Password Recovery")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(textPrimary)
                    .padding(.top, 22)

                // Subtitle ("How you would like to restore your password?")
                Text("How you would like to restore\nyour password?")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.top, 10)
                    .padding(.horizontal, 28)

                // 3. Recovery Method Option Pills ("SMS" & "Email")
                VStack(spacing: 14) {
                    recoveryOptionPill(for: .sms)
                    recoveryOptionPill(for: .email)
                }
                .padding(.horizontal, 62)
                .padding(.top, 30)

                Spacer()

                // 4. Primary "Next" Button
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
                .padding(.horizontal, 20)

                // 5. Secondary "Cancel" Button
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
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Decorative Background Bubbles (Pinned to Top Edge)
    @ViewBuilder
    private var backgroundBubbles: some View {
        VStack(spacing: 0) {
            if UIImage(named: bubblesImageName) != nil {
                Image(bubblesImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, alignment: .topTrailing)
            } else {
                GeometryReader { proxy in
                    let w = proxy.size.width
                    ZStack {
                        // Top-right soft light-blue outer wave
                        Ellipse()
                            .fill(softBlue)
                            .frame(width: w * 0.96, height: w * 0.86)
                            .rotationEffect(.degrees(-16))
                            .offset(x: w * 0.28, y: -w * 0.16)

                        // Top-right royal-blue inner wave
                        Circle()
                            .fill(brandBlue)
                            .frame(width: w * 0.78, height: w * 0.78)
                            .offset(x: w * 0.36, y: -w * 0.28)
                    }
                    .frame(width: w, alignment: .topTrailing)
                }
                .frame(height: 310)
            }

            Spacer()
        }
        .ignoresSafeArea(edges: .top)
    }

    // MARK: - Recovery Option Pill
    private func recoveryOptionPill(for method: ShoppeRecoveryMethod) -> some View {
        let isSelected = selectedMethod == method
        let pillBackground = method == .sms ? smsPillBg : emailPillBg
        let labelColor: Color = isSelected ? brandBlue : textPrimary
        let indicatorFill: Color = method == .sms
            ? (isSelected ? brandBlue : brandBlue.opacity(0.28))
            : (isSelected ? brandBlue : emailCircleBg)

        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedMethod = method
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            ZStack {
                Capsule()
                    .fill(pillBackground)
                    .frame(height: 46)

                // Centered label ("SMS" / "Email")
                Text(method.rawValue)
                    .font(.system(size: 15.5, weight: isSelected ? .bold : .regular))
                    .foregroundColor(labelColor)

                // Right-aligned circle indicator with checkmark when selected
                HStack {
                    Spacer()

                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 28, height: 28)

                        Circle()
                            .fill(indicatorFill)
                            .frame(width: 22, height: 22)

                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.trailing, 9)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Next Action
    private func handleNext() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onNext {
            onNext(selectedMethod)
        } else {
            let destination = selectedMethod == .sms ? "registered phone number" : "registered email address"
            triggerAlert(
                title: "Code Sent via \(selectedMethod.rawValue)",
                message: "Proceeding to enter the recovery code sent to your \(destination)."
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
        ShoppePasswordRecoveryView()
    }
}
