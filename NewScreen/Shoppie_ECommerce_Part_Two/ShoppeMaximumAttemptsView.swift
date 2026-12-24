//
//  ShoppeMaximumAttemptsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

struct ShoppeMaximumAttemptsView: View {
    @Environment(\.dismiss) private var dismiss

    // Configurable user details (defaults match 10 Maximum Attempts.pdf)
    var maskedPhoneNumber: String = "+98*******00"
    var avatarImageName: String = "prof"
    var bubblesImageName: String = "bobright"
    var codeLength: Int = 4
    var maxAttempts: Int = 3

    // Show the popup immediately to match the prototype state
    @State private var showMaxAttemptsPopup: Bool = true

    // Optional callbacks for navigation flow
    var onOkay: (() -> Void)? = nil
    var onSendAgain: (() -> Void)? = nil
    var onCancel: (() -> Void)? = nil

    // Code & Attempts State
    @State private var code: String = ""
    @State private var attemptsUsed: Int = 3
    @State private var isErrorShake: Bool = false
    @State private var shakeOffset: CGFloat = 0
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var isInputFocused: Bool

    // Exact Palette matched to 10 Maximum Attempts.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.89, green: 0.93, blue: 1.00)      // #E3EDFF
    private let resendCoral = Color(red: 1.00, green: 0.34, blue: 0.56)   // #FF5790
    private let boxBg = Color(red: 0.96, green: 0.97, blue: 0.99)         // #F5F7FC
    private let borderIdle = Color(red: 0.86, green: 0.89, blue: 0.95)
    private let errorRed = Color(red: 0.97, green: 0.22, blue: 0.35)      // #F83758
    private let alertPinkOuter = Color(red: 1.00, green: 0.92, blue: 0.92)// #FFEBEB
    private let alertPinkInner = Color(red: 0.95, green: 0.67, blue: 0.67)// #F2ABAB
    private let darkButtonBg = Color(red: 0.13, green: 0.13, blue: 0.13)  // #202020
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
                        handleCodeEntered(filtered)
                    }
                }

            // 2. Underlying Password Recovery Screen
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

                // 4 Rectangular Code Input Boxes
                HStack(spacing: 14) {
                    ForEach(0..<codeLength, id: \.self) { index in
                        let digit = digitAt(index)
                        let isActive = index == code.count && isInputFocused && !showMaxAttemptsPopup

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
                    if attemptsUsed >= maxAttempts {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            showMaxAttemptsPopup = true
                        }
                    } else {
                        isInputFocused = true
                    }
                }

                Spacer()

                // Primary "Send Again" Button
                Button {
                    handleSendAgain()
                } label: {
                    Text("Send Again")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.white)
                        .frame(width: 210, height: 52)
                        .background(resendCoral)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .shadow(color: resendCoral.opacity(0.26), radius: 10, x: 0, y: 5)
                }
                .buttonStyle(.plain)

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
                .padding(.top, 14)
                .padding(.bottom, 26)
            }
            .disabled(showMaxAttemptsPopup)

            // 3. Dimmed Backdrop & Maximum Attempts Popup Card
            if showMaxAttemptsPopup {
                maximumAttemptsOverlay
                    .transition(.opacity)
                    .zIndex(10)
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

    // MARK: - Maximum Attempts Popup Overlay (Matched to 10 Maximum Attempts.pdf)
    private var maximumAttemptsOverlay: some View {
        ZStack {
            // Semi-transparent dark backdrop
            Color.black.opacity(0.62)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissPopup()
                }

            VStack {
                Spacer()

                ZStack(alignment: .top) {
                    // White Rounded Bottom Card
                    VStack(spacing: 0) {
                        Spacer()
                            .frame(height: 54)

                        Text("You reached out maximum\namount of attempts.\nPlease, try later.")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(textPrimary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(6)
                            .padding(.horizontal, 24)

                        Button {
                            handleOkay()
                        } label: {
                            Text("Okay")
                                .font(.system(size: 18, weight: .regular))
                                .foregroundColor(.white)
                                .frame(width: 210, height: 50)
                                .background(darkButtonBg)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 26)
                        .padding(.bottom, 34)
                    }
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .clipShape(
                        RoundedCornerShape(radius: 26, corners: [.topLeft, .topRight])
                    )
                    .shadow(color: Color.black.opacity(0.18), radius: 20, x: 0, y: -4)

                    // Overlapping Circular Warning Icon Badge
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 78, height: 78)
                            .shadow(color: Color.black.opacity(0.10), radius: 10, x: 0, y: 4)

                        Circle()
                            .fill(alertPinkOuter)
                            .frame(width: 58, height: 58)

                        Circle()
                            .fill(alertPinkInner)
                            .frame(width: 26, height: 26)
                            .overlay(
                                Text("!")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.white)
                            )
                    }
                    .offset(y: -39)
                }
            }
            .ignoresSafeArea(edges: .bottom)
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

    // MARK: - Actions & Helpers
    private func digitAt(_ index: Int) -> String {
        guard index < code.count else { return "" }
        let stringIndex = code.index(code.startIndex, offsetBy: index)
        return String(code[stringIndex])
    }

    private func handleCodeEntered(_ enteredCode: String) {
        isInputFocused = false
        attemptsUsed += 1

        if attemptsUsed >= maxAttempts {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            triggerErrorShake()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                showMaxAttemptsPopup = true
            }
        } else {
            triggerErrorShake()
            triggerAlert(
                title: "Incorrect Code",
                message: "You have \(maxAttempts - attemptsUsed) attempt(s) remaining."
            )
        }
    }

    private func handleSendAgain() {
        if attemptsUsed >= maxAttempts {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                showMaxAttemptsPopup = true
            }
            return
        }

        code = ""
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

    private func handleOkay() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if let onOkay {
            onOkay()
        } else {
            dismissPopup()
        }
    }

    private func dismissPopup() {
        withAnimation(.easeInOut(duration: 0.2)) {
            showMaxAttemptsPopup = false
        }
    }

    private func triggerErrorShake() {
        isErrorShake = true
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

// MARK: - Helper Shape for Top Rounded Popup Corners
private struct RoundedCornerShape: Shape {
    var radius: CGFloat = 24
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ShoppeMaximumAttemptsView()
    }
}
