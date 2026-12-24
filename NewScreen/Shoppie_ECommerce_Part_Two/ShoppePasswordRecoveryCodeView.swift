//
//  ShoppePasswordRecoveryCodeView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI
internal import Combine

struct ShoppePasswordRecoveryCodeView: View {
    @Environment(\.dismiss) private var dismiss

    // Configurable user details (defaults match 08 Password Recovery — Code.pdf)
    var maskedPhoneNumber: String = "+98*******00"
    var avatarImageName: String = "prof"
    var bubblesImageName: String = "bobright"
    var codeLength: Int = 4

    // Optional callbacks for navigation flow
    var onVerifySuccess: ((String) -> Void)? = nil
    var onSendAgain: (() -> Void)? = nil
    var onCancel: (() -> Void)? = nil

    // Code & UI State
    @State private var code: String = ""
    @State private var isErrorShake: Bool = false
    @State private var shakeOffset: CGFloat = 0
    @State private var resendCooldown: Int = 0
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var isInputFocused: Bool

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    // Exact Palette matched to 08 Password Recovery — Code.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.89, green: 0.93, blue: 1.00)      // #E3EDFF
    private let resendCoral = Color(red: 1.00, green: 0.34, blue: 0.56)   // #FF5790
    private let boxBg = Color(red: 0.96, green: 0.97, blue: 0.99)         // #F5F7FC
    private let borderIdle = Color(red: 0.86, green: 0.89, blue: 0.95)
    private let errorRed = Color(red: 0.97, green: 0.22, blue: 0.35)      // #F83758
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)

    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()
                .onTapGesture {
                    isInputFocused = false
                }

            // 1. Decorative Background Bubbles Pinned to Top Edge
            backgroundBubbles

            // Hidden text field driving the 4 rectangular code boxes
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isInputFocused)
                .opacity(0.001)
                .frame(width: 1, height: 1)
                .onChange(of: code) { _, newValue in
                    let filtered = String(newValue.filter { $0.isNumber }.prefix(codeLength))
                    if filtered != newValue {
                        code = filtered
                    }
                    if filtered.count == codeLength {
                        handleVerify(filtered)
                    }
                }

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

                // Subtitle ("Enter 4-digits code we sent you on your phone number")
                Text("Enter 4-digits code we sent you\non your phone number")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.top, 10)
                    .padding(.horizontal, 28)

                // Masked Phone Number
                Text(maskedPhoneNumber)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .tracking(1.2)
                    .padding(.top, 14)

                // 3. 4 Rectangular Code Input Boxes
                HStack(spacing: 14) {
                    ForEach(0..<codeLength, id: \.self) { index in
                        let digit = digitAt(index)
                        let isActive = index == code.count && isInputFocused

                        ZStack {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(boxBg)
                                .frame(width: 56, height: 56)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(
                                            isErrorShake
                                                ? errorRed
                                                : (isActive ? brandBlue : (digit.isEmpty ? borderIdle : brandBlue.opacity(0.45))),
                                            lineWidth: isActive || isErrorShake ? 1.8 : 1.0
                                        )
                                )

                            Text(digit)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(textPrimary)
                        }
                    }
                }
                .offset(x: shakeOffset)
                .padding(.top, 28)
                .contentShape(Rectangle())
                .onTapGesture {
                    isInputFocused = true
                }

                Spacer()

                // 4. Primary "Send Again" Button
                Button {
                    handleSendAgain()
                } label: {
                    Text(resendCooldown > 0 ? "Send Again (\(resendCooldown)s)" : "Send Again")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.white)
                        .frame(width: 210, height: 52)
                        .background(resendCooldown > 0 ? resendCoral.opacity(0.55) : resendCoral)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .shadow(color: resendCoral.opacity(0.26), radius: 10, x: 0, y: 5)
                }
                .buttonStyle(.plain)
                .disabled(resendCooldown > 0)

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
                .padding(.top, 14)
                .padding(.bottom, 26)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isInputFocused = true
            }
        }
        .onReceive(timer) { _ in
            if resendCooldown > 0 {
                resendCooldown -= 1
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {
                code = ""
                isInputFocused = true
            }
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

    // MARK: - Helpers & Actions
    private func digitAt(_ index: Int) -> String {
        guard index < code.count else { return "" }
        let stringIndex = code.index(code.startIndex, offsetBy: index)
        return String(code[stringIndex])
    }

    private func handleVerify(_ enteredCode: String) {
        isInputFocused = false
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onVerifySuccess {
            onVerifySuccess(enteredCode)
        } else {
            triggerAlert(
                title: "Code Verified",
                message: "Entered code \(enteredCode). Proceeding to create a new password."
            )
        }
    }

    private func handleSendAgain() {
        code = ""
        resendCooldown = 30
        isInputFocused = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if let onSendAgain {
            onSendAgain()
        } else {
            triggerAlert(
                title: "Code Sent",
                message: "A new 4-digit recovery code has been sent to \(maskedPhoneNumber)."
            )
        }
    }

    func triggerErrorShake() {
        isErrorShake = true
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        withAnimation(.default) { shakeOffset = 10 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            withAnimation(.default) { shakeOffset = -10 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.default) { shakeOffset = 6 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            withAnimation(.default) {
                shakeOffset = 0
                isErrorShake = false
                code = ""
            }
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
        ShoppePasswordRecoveryCodeView()
    }
}
