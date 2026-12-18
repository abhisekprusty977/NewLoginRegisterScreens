//
//  ScreenTwo.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 18/12/26.
//

import SwiftUI
import LocalAuthentication

// MARK: - Main View
struct LoginPrototypeView: View {
    enum AuthTab {
        case login, register
    }

    @State private var selectedTab: AuthTab = .login
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var rememberPassword: Bool = true
    @State private var isPasswordVisible: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette
    private let primaryBlue = Color(red: 0.01, green: 0.53, blue: 0.82)
    private let linkBlue = Color(red: 0.09, green: 0.49, blue: 0.85)
    private let facebookBlue = Color(red: 0.23, green: 0.35, blue: 0.60)
    private let instagramBlue = Color(red: 0.16, green: 0.31, blue: 0.56)
    private let pinterestRed = Color(red: 0.80, green: 0.12, blue: 0.15)
    private let linkedinBlue = Color(red: 0.00, green: 0.47, blue: 0.71)

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // 1. Header Title & Subtitle
                        VStack(spacing: 8) {
                            Text("Login")
                                .font(.system(size: 30, weight: .regular))
                                .foregroundColor(.primary)

                            VStack(spacing: 3) {
                                Text("By signing in you are agreeing")
                                    .font(.system(size: 15))
                                    .foregroundColor(.gray)

                                HStack(spacing: 4) {
                                    Text("our")
                                        .font(.system(size: 15))
                                        .foregroundColor(.gray)
                                    Button("Term and privacy policy") {
                                        triggerAlert("Opening Terms and Privacy Policy")
                                    }
                                    .font(.system(size: 15))
                                    .foregroundColor(linkBlue)
                                }
                            }
                        }
                        .padding(.top, 36)

                        // 2. Login / Register Tab Switcher
                        HStack(spacing: 32) {
                            TabItemButton(
                                title: "Login",
                                isSelected: selectedTab == .login,
                                activeColor: primaryBlue
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedTab = .login
                                }
                            }

                            TabItemButton(
                                title: "Register",
                                isSelected: selectedTab == .register,
                                activeColor: primaryBlue
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedTab = .register
                                }
                            }
                        }
                        .padding(.top, 28)

                        // 3. Underlined Text Fields
                        VStack(spacing: 24) {
                            UnderlinedInputField(
                                placeholder: "Email Address",
                                text: $email,
                                leadingIcon: "envelope",
                                isSecure: false
                            )

                            UnderlinedInputField(
                                placeholder: "Password",
                                text: $password,
                                leadingIcon: "lock",
                                trailingIcon: isPasswordVisible ? "eye" : "eye.slash",
                                isSecure: !isPasswordVisible,
                                onTrailingTap: {
                                    isPasswordVisible.toggle()
                                }
                            )
                        }
                        .padding(.horizontal, 32)
                        .padding(.top, 36)

                        // 4. Remember Password & Forget Password
                        HStack(alignment: .center) {
                            Button {
                                rememberPassword.toggle()
                            } label: {
                                HStack(spacing: 8) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 3)
                                            .stroke(Color.gray.opacity(0.6), lineWidth: 1.4)
                                            .frame(width: 20, height: 20)
                                            .background(Color.white.cornerRadius(3))

                                        if rememberPassword {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(.gray)
                                        }
                                    }

                                    Text("Remember password")
                                        .font(.system(size: 13.5))
                                        .foregroundColor(.gray)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                }
                            }
                            .buttonStyle(.plain)

                            Spacer(minLength: 12)

                            Button {
                                triggerAlert("Password reset link requested.")
                            } label: {
                                Text("Forget password")
                                    .font(.system(size: 13.5))
                                    .foregroundColor(linkBlue)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 32)
                        .padding(.top, 24)

                        // 5. Primary Login Button
                        Button {
                            triggerAlert(
                                selectedTab == .login
                                    ? "Logging in as \(email.isEmpty ? "user" : email)"
                                    : "Registering account..."
                            )
                        } label: {
                            Text(selectedTab == .login ? "Login" : "Register")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(primaryBlue)
                                .cornerRadius(8)
                                .shadow(color: primaryBlue.opacity(0.3), radius: 6, x: 0, y: 3)
                        }
                        .padding(.horizontal, 32)
                        .padding(.top, 30)

                        // 6. Social Login Section
                        VStack(spacing: 18) {
                            Text("or connect with")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)

                            HStack(spacing: 22) {
                                SocialCircleButton(
                                    label: "f",
                                    color: facebookBlue,
                                    action: { triggerAlert("Facebook tapped") }
                                )

                                SocialCircleButton(
                                    systemIcon: "camera.aperture",
                                    color: instagramBlue,
                                    action: { triggerAlert("Instagram tapped") }
                                )

                                SocialCircleButton(
                                    label: "P",
                                    color: pinterestRed,
                                    action: { triggerAlert("Pinterest tapped") }
                                )

                                SocialCircleButton(
                                    label: "in",
                                    color: linkedinBlue,
                                    action: { triggerAlert("LinkedIn tapped") }
                                )
                            }
                        }
                        .padding(.top, 26)
                        .padding(.bottom, 220) // Space for bottom curved footer
                    }
                }
            }

            // 7. Bottom Concave Blue Touch ID Footer
            ZStack(alignment: .bottom) {
                // Illustration image behind the wave
                // Replace "BottomIllustration" with the exact name in your Assets.xcassets
                Image("BottomIllustration")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 16)
                    .offset(y: -75)

                // Concave Blue Wave + Touch ID Button + Label
                ZStack(alignment: .top) {
                    BottomConcaveWaveShape()
                        .fill(Color(red: 0.01, green: 0.53, blue: 0.82))
                        .frame(height: 175)

                    VStack(spacing: 16) {
                        // Solid Blue Rounded-Square Touch ID Button with White Border
                        Button {
                            authenticateWithBiometrics()
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(red: 0.01, green: 0.53, blue: 0.82))
                                    .frame(width: 72, height: 72)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.white, lineWidth: 2)
                                    )
                                    .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)

                                Image(systemName: "touchid")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 46, height: 46)
                                    .foregroundColor(.white)
                            }
                        }
                        .buttonStyle(.plain)
                        .offset(y: 26) // Sits right over the dip of the curve

                        Text("Login wit touch")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(.white)
                            .offset(y: 24)
                    }
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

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

// MARK: - Tab Switcher Button
struct TabItemButton: View {
    let title: String
    let isSelected: Bool
    let activeColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 18, weight: isSelected ? .medium : .regular))
                    .foregroundColor(isSelected ? activeColor : .gray)

                Rectangle()
                    .fill(isSelected ? activeColor : .clear)
                    .frame(width: 52, height: 2)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Underlined Input Field
struct UnderlinedInputField: View {
    let placeholder: String
    @Binding var text: String
    let leadingIcon: String
    var trailingIcon: String? = nil
    let isSecure: Bool
    var onTrailingTap: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                // Left Icon (Envelope / Lock)
                Image(systemName: leadingIcon)
                    .font(.system(size: 18))
                    .foregroundColor(.gray)
                    .frame(width: 24)

                // Text / Secure Field
                Group {
                    if isSecure {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                    }
                }
                .font(.system(size: 16))
                .foregroundColor(.primary)

                // Optional Right Icon (Eye toggle for password)
                if let trailingIcon = trailingIcon {
                    Button {
                        onTrailingTap?()
                    } label: {
                        Image(systemName: trailingIcon)
                            .font(.system(size: 18))
                            .foregroundColor(.gray)
                    }
                    .buttonStyle(.plain)
                }
            }

            Divider()
                .background(Color.gray.opacity(0.45))
        }
    }
}

// MARK: - Circular Social Button
struct SocialCircleButton: View {
    var label: String? = nil
    var systemIcon: String? = nil
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 40, height: 40)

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

// MARK: - Bottom Curved Arch Shape
// MARK: - Bottom Concave Wave Shape
struct BottomConcaveWaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        // Start high on the left edge
        path.move(to: CGPoint(x: 0, y: 0))

        // Dip down into the center, then rise back up on the right
        path.addQuadCurve(
            to: CGPoint(x: w, y: 0),
            control: CGPoint(x: w / 2, y: 125)
        )

        // Close along bottom edges
        path.addLine(to: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: 0, y: h))
        path.closeSubpath()
        return path
    }
}

// MARK: - Preview
#Preview {
    LoginPrototypeView()
}
