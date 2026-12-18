//
//  ContentView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 18/12/26.
//

import SwiftUI
import LocalAuthentication

// MARK: - Main Login View
struct KlokLoginView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var rememberPassword: Bool = true
    @State private var isPasswordVisible: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette derived from the prototype
    private let amberTop = Color(red: 0.98, green: 0.65, blue: 0.05)
    private let amberBottom = Color(red: 0.93, green: 0.56, blue: 0.02)
    private let coralOrange = Color(red: 0.95, green: 0.44, blue: 0.25)
    private let linkBlue = Color(red: 0.09, green: 0.49, blue: 0.85)
    private let facebookBlue = Color(red: 0.23, green: 0.35, blue: 0.60)
    private let instagramBlue = Color(red: 0.16, green: 0.31, blue: 0.56)
    private let linkedinBlue = Color(red: 0.00, green: 0.47, blue: 0.71)

    var body: some View {
        ZStack {
            // Outer Yellow/Amber Gradient Background
            LinearGradient(
                colors: [amberTop, amberBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Inner Pinched-Waist Card
            KlokCardShape()
                .fill(Color(red: 0.98, green: 0.98, blue: 0.98))
                .overlay(
                    KlokCardShape()
                        .stroke(Color(red: 0.88, green: 0.52, blue: 0.02), lineWidth: 2)
                )
                .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 4)
                .padding(.horizontal, 6)
                .padding(.vertical, 8)
                .overlay(
                    cardContent
                        .padding(.horizontal, 28)
                        .padding(.vertical, 24)
                )
        }
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Card Inner Content
    private var cardContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // 1. Top Illustration Area
                topIllustrationView
                    .frame(height: 145)
                    .padding(.top, 4)

                // 2. Header Row: Login Title + KLOK Logo
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Login")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(coralOrange)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("By signing in you are agreeing")
                                .font(.system(size: 14))
                                .foregroundColor(.primary.opacity(0.85))

                            HStack(spacing: 4) {
                                Text("our")
                                    .font(.system(size: 14))
                                    .foregroundColor(.primary.opacity(0.85))
                                Button("Term and privacy policy") {
                                    triggerAlert("Opening Terms and Privacy Policy")
                                }
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(linkBlue)
                            }
                        }
                    }

                    Spacer()

                    // KLOK Brand Logo Mark
                    KlokBrandLogo()
                }
                .padding(.top, 6)
                .padding(.bottom, 22)

                // 3. Input Fields
                VStack(spacing: 16) {
                    CustomShadowTextField(
                        placeholder: "Email Address",
                        text: $email,
                        systemIcon: "envelope",
                        isSecure: false
                    )

                    CustomShadowTextField(
                        placeholder: "Password",
                        text: $password,
                        systemIcon: isPasswordVisible ? "lock.open" : "lock",
                        isSecure: !isPasswordVisible,
                        onIconTap: {
                            isPasswordVisible.toggle()
                        }
                    )
                }

                // 4. Remember Password & Forget Password
                HStack(alignment: .center, spacing: 6) {
                    Button {
                        rememberPassword.toggle()
                    } label: {
                        HStack(spacing: 6) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color.gray.opacity(0.6), lineWidth: 1.5)
                                    .frame(width: 19, height: 19)
                                    .background(Color.white.cornerRadius(4))

                                if rememberPassword {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.gray)
                                }
                            }

                            Text("Remember password")
                                .font(.system(size: 12.5))
                                .foregroundColor(.primary.opacity(0.8))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer(minLength: 10)

                    Button {
                        triggerAlert("Password reset link requested.")
                    } label: {
                        Text("Forget password")
                            .font(.system(size: 12.5))
                            .foregroundColor(linkBlue)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 20)
                .padding(.horizontal, 24) // Moves both items inward away from the pinched curve

                // 5. Primary Action Buttons (Login / Register)
                HStack(spacing: 14) {
                    Button {
                        triggerAlert("Logging in as \(email.isEmpty ? "user" : email)")
                    } label: {
                        Text("Login")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(
                                LinearGradient(
                                    colors: [amberTop, Color(red: 0.94, green: 0.63, blue: 0.06)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(Capsule())
                            .shadow(color: amberTop.opacity(0.35), radius: 5, x: 0, y: 3)
                    }

                    Button {
                        triggerAlert("Navigate to Register screen")
                    } label: {
                        Text("Register")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(coralOrange)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(Color.white)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(coralOrange.opacity(0.85), lineWidth: 1.2)
                            )
                    }
                }
                .padding(.top, 28)

                // 6. Touch ID Section
                VStack(spacing: 14) {
                    Text("Login with touch ID")
                        .font(.system(size: 14))
                        .foregroundColor(.primary.opacity(0.75))

                    Button {
                        authenticateWithBiometrics()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white)
                                .frame(width: 68, height: 68)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(amberTop.opacity(0.75), lineWidth: 1.2)
                                )
                                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)

                            Image(systemName: "touchid")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 44, height: 44)
                                .foregroundColor(Color.gray.opacity(0.45))
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 24)

                // 7. Social Login Section
                VStack(spacing: 12) {
                    Text("or connect with")
                        .font(.system(size: 13.5))
                        .foregroundColor(.primary.opacity(0.7))
                        .padding(.top, 16)
                        .padding(.bottom, 4)

                    SocialLoginButton(
                        title: "Login with facebook",
                        iconText: "f",
                        badgeColor: facebookBlue,
                        action: { triggerAlert("Facebook Login tapped") }
                    )

                    SocialLoginButton(
                        title: "Login with Instagram",
                        systemIcon: "camera.aperture",
                        badgeColor: instagramBlue,
                        action: { triggerAlert("Instagram Login tapped") }
                    )

                    SocialLoginButton(
                        title: "Login with Linkedin",
                        iconText: "in",
                        badgeColor: linkedinBlue,
                        action: { triggerAlert("LinkedIn Login tapped") }
                    )
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
        }
    }

    // MARK: - Top Illustration Placeholder
    private var topIllustrationView: some View {
        Image("Person")
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(height: 145)
    }

    // MARK: - Helpers
    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }

    private func authenticateWithBiometrics() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Log in to KLOK") { success, _ in
                DispatchQueue.main.async {
                    triggerAlert(success ? "Biometric login successful!" : "Authentication failed.")
                }
            }
        } else {
            triggerAlert("Touch ID / Face ID is not available on this device.")
        }
    }
}

// MARK: - Custom Pinched-Waist Card Shape
struct KlokCardShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let topRadius: CGFloat = 54
        let pinchDepth: CGFloat = w * 0.085
        let pinchY: CGFloat = h * 0.545

        // Start top-left curve
        path.move(to: CGPoint(x: 0, y: topRadius))
        path.addQuadCurve(to: CGPoint(x: topRadius, y: 0), control: CGPoint(x: 0, y: 0))

        // Top edge
        path.addLine(to: CGPoint(x: w - topRadius, y: 0))
        path.addQuadCurve(to: CGPoint(x: w, y: topRadius), control: CGPoint(x: w, y: 0))

        // Right edge curving inward to the pinch waist
        path.addCurve(
            to: CGPoint(x: w - pinchDepth, y: pinchY),
            control1: CGPoint(x: w, y: h * 0.30),
            control2: CGPoint(x: w, y: pinchY - h * 0.07)
        )
        // Right edge curving outward down to bottom-right
        path.addCurve(
            to: CGPoint(x: w, y: h - topRadius),
            control1: CGPoint(x: w, y: pinchY + h * 0.07),
            control2: CGPoint(x: w, y: h * 0.78)
        )

        // Bottom-right corner
        path.addQuadCurve(to: CGPoint(x: w - topRadius, y: h), control: CGPoint(x: w, y: h))

        // Bottom edge
        path.addLine(to: CGPoint(x: topRadius, y: h))
        path.addQuadCurve(to: CGPoint(x: 0, y: h - topRadius), control: CGPoint(x: 0, y: h))

        // Left edge curving inward to the pinch waist
        path.addCurve(
            to: CGPoint(x: pinchDepth, y: pinchY),
            control1: CGPoint(x: 0, y: h * 0.78),
            control2: CGPoint(x: 0, y: pinchY + h * 0.07)
        )
        // Left edge curving outward back up to top-left
        path.addCurve(
            to: CGPoint(x: 0, y: topRadius),
            control1: CGPoint(x: 0, y: pinchY - h * 0.07),
            control2: CGPoint(x: 0, y: h * 0.30)
        )

        path.closeSubpath()
        return path
    }
}

// MARK: - Custom KLOK Brand Logo
struct KlokBrandLogo: View {
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // Stylized "K/Z" Ribbon Mark
                Path { path in
                    path.move(to: CGPoint(x: 42, y: 10))
                    path.addLine(to: CGPoint(x: 10, y: 40))
                    path.addLine(to: CGPoint(x: 44, y: 40))
                }
                .stroke(
                    LinearGradient(
                        colors: [Color.orange, Color(red: 1.0, green: 0.75, blue: 0.0), Color(red: 1.0, green: 0.38, blue: 0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round, lineJoin: .round)
                )

                // Top-left Dot
                Circle()
                    .fill(Color(red: 1.0, green: 0.68, blue: 0.05))
                    .frame(width: 12, height: 12)
                    .offset(x: -20, y: -18)
            }
            .frame(width: 56, height: 50)

            Text("KLOK")
                .font(.system(size: 16, weight: .bold))
                .tracking(3.5)
                .foregroundColor(Color(red: 0.06, green: 0.32, blue: 0.96))
        }
    }
}

// MARK: - Shadowed Capsule Text Field
struct CustomShadowTextField: View {
    let placeholder: String
    @Binding var text: String
    let systemIcon: String
    let isSecure: Bool
    var onIconTap: (() -> Void)? = nil

    var body: some View {
        HStack {
            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                }
            }
            .font(.system(size: 15))
            .foregroundColor(.primary)

            Button {
                onIconTap?()
            } label: {
                Image(systemName: systemIcon)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(Color(red: 0.95, green: 0.68, blue: 0.14))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 22)
        .frame(height: 50)
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: Color.black.opacity(0.08), radius: 7, x: 0, y: 3)
    }
}

// MARK: - Social Login Button (Centered Text)
struct SocialLoginButton: View {
    let title: String
    var iconText: String? = nil
    var systemIcon: String? = nil
    let badgeColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                // Centered Text
                Text(title)
                    .font(.system(size: 14.5))
                    .foregroundColor(.gray.opacity(0.95))
                    .frame(maxWidth: .infinity, alignment: .center)

                // Left-Aligned Icon Badge
                HStack {
                    ZStack {
                        Circle()
                            .fill(badgeColor)
                            .frame(width: 28, height: 28)

                        if let iconText = iconText {
                            Text(iconText)
                                .font(.system(size: iconText == "in" ? 13 : 17, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        } else if let systemIcon = systemIcon {
                            Image(systemName: systemIcon)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.leading, 8)

                    Spacer()
                }
            }
            .frame(height: 44)
            .background(Color.white)
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    KlokLoginView()
}

