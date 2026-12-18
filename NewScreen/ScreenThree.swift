//
//  ScreenThree.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 18/12/26.
//
import SwiftUI
import LocalAuthentication

// MARK: - Main View
struct DiagonalLoginView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var rememberPassword: Bool = true
    @State private var isPasswordVisible: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette derived from the prototype
    private let frameBlue = Color(red: 0.04, green: 0.34, blue: 0.65)
    private let primaryBlue = Color(red: 0.00, green: 0.51, blue: 0.80)
    private let linkBlue = Color(red: 0.00, green: 0.45, blue: 0.75)
    private let facebookBlue = Color(red: 0.23, green: 0.35, blue: 0.60)
    private let instagramBlue = Color(red: 0.16, green: 0.31, blue: 0.56)
    private let pinterestRed = Color(red: 0.80, green: 0.12, blue: 0.15)
    private let linkedinBlue = Color(red: 0.00, green: 0.47, blue: 0.71)

    var body: some View {
        ZStack {
            // Outer Royal Blue Background Frame
            frameBlue
                .ignoresSafeArea()

            // Two Diagonally Split White Cards
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack {
                    // 1. TOP CARD SHAPE
                    TopDiagonalCardShape()
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 3)

                    // 2. BOTTOM CARD SHAPE
                    BottomDiagonalCardShape()
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 3)

                    // 3. TOP CARD CONTENT
                    VStack(spacing: 0) {
                        // Top Illustration Area (Constrained height so inputs stay well above the diagonal cut)
                        Image("Persontwo")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(height: h * 0.20)
                            .padding(.horizontal, 12)
                            .padding(.top, 16)

                        // Welcome Header & Agreement Text
                        VStack(spacing: 6) {
                            Text("Welcome")
                                .font(.system(size: 26, weight: .medium))
                                .foregroundColor(.primary)

                            VStack(spacing: 3) {
                                Text("By signing in you are agreeing our")
                                    .font(.system(size: 14.5))
                                    .foregroundColor(.gray)

                                Button("Term and privacy policy") {
                                    triggerAlert("Opening Terms and Privacy Policy")
                                }
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(linkBlue)
                            }
                        }
                        .padding(.top, 6)

                        // Input Fields (Outlined Rounded Rectangles)
                        VStack(spacing: 14) {
                            OutlinedInputField(
                                placeholder: "Email Address",
                                text: $email,
                                systemIcon: "envelope",
                                isSecure: false
                            )

                            OutlinedInputField(
                                placeholder: "Password",
                                text: $password,
                                systemIcon: isPasswordVisible ? "lock.open" : "lock",
                                isSecure: !isPasswordVisible,
                                onIconTap: {
                                    isPasswordVisible.toggle()
                                }
                            )
                        }
                        .padding(.horizontal, 26)
                        .padding(.top, 18)

                        // Remember Password Checkbox (Centered vertically with text)
                        HStack {
                            Button {
                                rememberPassword.toggle()
                            } label: {
                                HStack(alignment: .center, spacing: 10) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 4)
                                            .stroke(Color.gray.opacity(0.55), lineWidth: 1.4)
                                            .frame(width: 24, height: 24)
                                            .background(Color.white.cornerRadius(4))

                                        if rememberPassword {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundColor(.gray.opacity(0.85))
                                        }
                                    }

                                    Text("Remember password")
                                        .font(.system(size: 15))
                                        .foregroundColor(.primary.opacity(0.75))
                                        .lineLimit(1)
                                }
                            }
                            .buttonStyle(.plain)

                            Spacer()
                        }
                        .padding(.horizontal, 28)
                        .padding(.top, 16)

                        Spacer()
                    }
                    .frame(width: w, height: h)

                    // 4. BOTTOM CARD CONTENT
                    VStack(spacing: 0) {
                        Spacer()

                        // Forget Password Link (Right-aligned just below the diagonal cut)
                        HStack {
                            Spacer()
                            Button("Forget password") {
                                triggerAlert("Password reset link requested.")
                            }
                            .font(.system(size: 15))
                            .foregroundColor(linkBlue)
                        }
                        .padding(.horizontal, 32)
                        .padding(.bottom, 18)

                        // Two Separate Pill Buttons: Login | Register
                        HStack(spacing: 12) {
                            Button {
                                triggerAlert("Logging in as \(email.isEmpty ? "user" : email)")
                            } label: {
                                Text("Login")
                                    .font(.system(size: 16, weight: .regular))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .background(primaryBlue)
                                    .clipShape(Capsule())
                            }

                            Button {
                                triggerAlert("Navigate to Register screen")
                            } label: {
                                Text("Register")
                                    .font(.system(size: 16, weight: .regular))
                                    .foregroundColor(linkBlue)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .background(Color.white)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule()
                                            .stroke(primaryBlue, lineWidth: 1.2)
                                    )
                            }
                        }
                        .padding(.horizontal, 26)

                        // Touch ID Section
                        VStack(spacing: 12) {
                            Text("Login wit touch ID")
                                .font(.system(size: 14))
                                .foregroundColor(.primary.opacity(0.75))

                            Button {
                                authenticateWithBiometrics()
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(primaryBlue)
                                        .frame(width: 64, height: 64)
                                        .shadow(color: primaryBlue.opacity(0.25), radius: 5, x: 0, y: 3)

                                    Image(systemName: "touchid")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 40, height: 40)
                                        .foregroundColor(.white)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, 18)

                        // Social Connect Section
                        VStack(spacing: 12) {
                            Text("or connect with")
                                .font(.system(size: 14))
                                .foregroundColor(.primary.opacity(0.7))

                            HStack(spacing: 16) {
                                SocialCircleIcon(label: "f", color: facebookBlue) {
                                    triggerAlert("Facebook tapped")
                                }
                                SocialCircleIcon(systemIcon: "camera.aperture", color: instagramBlue) {
                                    triggerAlert("Instagram tapped")
                                }
                                SocialCircleIcon(label: "P", color: pinterestRed) {
                                    triggerAlert("Pinterest tapped")
                                }
                                SocialCircleIcon(label: "in", color: linkedinBlue) {
                                    triggerAlert("LinkedIn tapped")
                                }
                            }
                        }
                        .padding(.top, 14)
                        .padding(.bottom, 22)
                    }
                    .frame(width: w, height: h)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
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
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Log in with Touch ID") { success, _ in
                DispatchQueue.main.async {
                    triggerAlert(success ? "Biometric login successful!" : "Authentication failed.")
                }
            }
        } else {
            triggerAlert("Touch ID / Face ID is not available on this device.")
        }
    }
}

// MARK: - Top Diagonal Card Shape
struct TopDiagonalCardShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let r: CGFloat = 34
        let cornerR: CGFloat = 20

        // Top-left corner
        path.move(to: CGPoint(x: 0, y: r))
        path.addQuadCurve(to: CGPoint(x: r, y: 0), control: CGPoint(x: 0, y: 0))

        // Top edge to top-right corner
        path.addLine(to: CGPoint(x: w - r, y: 0))
        path.addQuadCurve(to: CGPoint(x: w, y: r), control: CGPoint(x: w, y: 0))

        // Right edge down to diagonal start (lowered to clear Password field)
        path.addLine(to: CGPoint(x: w, y: h * 0.49 - cornerR))
        path.addQuadCurve(
            to: CGPoint(x: w - cornerR, y: h * 0.49 + 10),
            control: CGPoint(x: w, y: h * 0.49 + 2)
        )

        // Straight diagonal cut down to left edge (lowered to clear Remember password)
        path.addLine(to: CGPoint(x: 0, y: h * 0.65))
        path.closeSubpath()
        return path
    }
}

// MARK: - Bottom Diagonal Card Shape
struct BottomDiagonalCardShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let r: CGFloat = 34
        let cornerR: CGFloat = 22

        // Start on right edge just below the diagonal gap
        path.move(to: CGPoint(x: w, y: h * 0.54))

        // Parallel diagonal sloping down to left edge
        path.addLine(to: CGPoint(x: cornerR, y: h * 0.70 - 10))
        path.addQuadCurve(
            to: CGPoint(x: 0, y: h * 0.70 + cornerR),
            control: CGPoint(x: 0, y: h * 0.70)
        )

        // Left edge down to bottom-left corner
        path.addLine(to: CGPoint(x: 0, y: h - r))
        path.addQuadCurve(to: CGPoint(x: r, y: h), control: CGPoint(x: 0, y: h))

        // Bottom edge to bottom-right corner
        path.addLine(to: CGPoint(x: w - r, y: h))
        path.addQuadCurve(to: CGPoint(x: w, y: h - r), control: CGPoint(x: w, y: h))

        path.closeSubpath()
        return path
    }
}

// MARK: - Outlined Rounded Input Field
struct OutlinedInputField: View {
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
                    .foregroundColor(.gray.opacity(0.65))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .frame(height: 46)
        .background(Color.white)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.35), lineWidth: 1)
        )
    }
}

// MARK: - Circular Social Button
struct SocialCircleIcon: View {
    var label: String? = nil
    var systemIcon: String? = nil
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 38, height: 38)

                if let label = label {
                    Text(label)
                        .font(.system(size: label == "in" ? 16 : 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                } else if let systemIcon = systemIcon {
                    Image(systemName: systemIcon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    DiagonalLoginView()
}
