//
//  ShoppePasswordView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

struct ShoppePasswordView: View {
    @Environment(\.dismiss) private var dismiss

    // Configurable user details (defaults match 04 Password.pdf)
    var userName: String = "Romina"
    var avatarImageName: String = "prof"
    var bubblesImageName: String = "bobpass"
    var expectedLength: Int = 4

    // Optional callbacks for navigation flow
    var onSuccess: ((String) -> Void)? = nil
    var onNotYou: (() -> Void)? = nil

    // Password & UI State
    @State private var password: String = ""
    @State private var isErrorShake: Bool = false
    @State private var shakeOffset: CGFloat = 0
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var isInputFocused: Bool

    // Exact Palette matched to 04 Password.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.89, green: 0.93, blue: 1.00)      // #E3EDFF
    private let boxBg = Color(red: 0.97, green: 0.97, blue: 0.97)         // #F7F7F7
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

            // 1. Decorative Organic Background Bubbles
            backgroundBubbles
                .ignoresSafeArea()

            // Hidden text field driving the 4-box PIN/password dots
            TextField("", text: $password)
                .keyboardType(.numberPad)
                .textContentType(.password)
                .focused($isInputFocused)
                .opacity(0.001)
                .frame(width: 1, height: 1)
                .onChange(of: password) { _, newValue in
                    let filtered = String(newValue.filter { $0.isNumber }.prefix(expectedLength))
                    if filtered != newValue {
                        password = filtered
                    }
                    if filtered.count == expectedLength {
                        handleComplete(filtered)
                    }
                }

            // 2. Main Content
            VStack(spacing: 0) {
                Spacer()

                // Circular Avatar with White Ring & Soft Drop Shadow
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 106, height: 106)
                        .shadow(color: Color.black.opacity(0.10), radius: 14, x: 0, y: 6)

                    Group {
                        if UIImage(named: avatarImageName) != nil {
                            Image(avatarImageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            ZStack {
                                Color(red: 0.98, green: 0.78, blue: 0.84)
                                Image(systemName: "person.fill")
                                    .font(.system(size: 46))
                                    .foregroundColor(.white.opacity(0.92))
                            }
                        }
                    }
                    .frame(width: 92, height: 92)
                    .clipShape(Circle())
                }

                // Greeting ("Hello, Romina!!")
                Text("Hello, \(userName)!!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(textPrimary)
                    .padding(.top, 26)

                // Subtitle ("Type your password")
                Text("Type your password")
                    .font(.system(size: 19, weight: .regular))
                    .foregroundColor(textSecondary)
                    .padding(.top, 18)

                // 4 Password Dot Boxes
                HStack(spacing: 12) {
                    ForEach(0..<expectedLength, id: \.self) { index in
                        let isFilled = index < password.count
                        let isActive = index == password.count && isInputFocused

                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(boxBg)
                                .frame(width: 50, height: 50)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(
                                            isErrorShake ? errorRed : (isActive ? brandBlue : .clear),
                                            lineWidth: 1.5
                                        )
                                )

                            if isFilled {
                                Circle()
                                    .fill(textPrimary)
                                    .frame(width: 12, height: 12)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                    }
                }
                .offset(x: shakeOffset)
                .padding(.top, 24)
                .contentShape(Rectangle())
                .onTapGesture {
                    isInputFocused = true
                }

                Spacer()

                // 3. Bottom "Not you?" Action Row
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if let onNotYou {
                        onNotYou()
                    } else {
                        dismiss()
                    }
                } label: {
                    HStack(spacing: 12) {
                        Text("Not you?")
                            .font(.system(size: 15.5, weight: .regular))
                            .foregroundColor(textPrimary.opacity(0.88))

                        ZStack {
                            Circle()
                                .fill(brandBlue)
                                .frame(width: 30, height: 30)

                            Image(systemName: "arrow.right")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                }
                .buttonStyle(.plain)
                .padding(.bottom, 34)
            }
            .padding(.horizontal, 24)
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isInputFocused = true
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {
                password = ""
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
                        .frame(maxWidth: .infinity, alignment: .top)
                } else {
                    // Clean SwiftUI Fallback
                    GeometryReader { proxy in
                        let w = proxy.size.width
                        ZStack {
                            Ellipse()
                                .fill(softBlue)
                                .frame(width: w * 1.05, height: w * 0.92)
                                .rotationEffect(.degrees(18))
                                .offset(x: -w * 0.22, y: -w * 0.28)

                            Circle()
                                .fill(brandBlue)
                                .frame(width: w * 0.96, height: w * 0.96)
                                .offset(x: -w * 0.32, y: -w * 0.38)
                        }
                        .frame(width: w, alignment: .top)
                    }
                    .frame(height: 360)
                }

                Spacer()
            }
            .ignoresSafeArea(edges: .top)
        }

    // MARK: - Completion & Error Shake
    private func handleComplete(_ entered: String) {
        isInputFocused = false
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        if let onSuccess {
            onSuccess(entered)
        } else {
            triggerAlert(
                title: "Welcome Back, \(userName)!",
                message: "Password accepted successfully."
            )
        }
    }

    func triggerErrorShake() {
        isErrorShake = true
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        withAnimation(.default) {
            shakeOffset = 10
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            withAnimation(.default) {
                shakeOffset = -10
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.default) {
                shakeOffset = 6
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            withAnimation(.default) {
                shakeOffset = 0
                isErrorShake = false
                password = ""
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
        ShoppePasswordView()
    }
}
