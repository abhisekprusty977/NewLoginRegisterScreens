//
//  ShoppeNewPasswordView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

struct ShoppeNewPasswordView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional asset names (reuses romina_avatar & recovery_bubbles)
    var avatarImageName: String = "prof"
    var bubblesImageName: String = "bobright"

    // Optional callbacks for navigation flow
    var onSaveSuccess: ((String) -> Void)? = nil
    var onCancel: (() -> Void)? = nil

    // Form State
    @State private var newPassword: String = ""
    @State private var repeatPassword: String = ""
    @State private var isNewPasswordVisible: Bool = false
    @State private var isRepeatPasswordVisible: Bool = false

    // Alert & Focus State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var focusedField: Field?

    private enum Field {
        case newPassword, repeatPassword
    }

    // Exact Palette matched to 09 New Password.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.89, green: 0.93, blue: 1.00)      // #E3EDFF
    private let fieldBg = Color(red: 0.96, green: 0.97, blue: 0.99)       // #F5F7FC
    private let borderIdle = Color(red: 0.86, green: 0.89, blue: 0.95)
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)

    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()
                .onTapGesture {
                    focusedField = nil
                }

            // 1. Decorative Background Bubbles Pinned to Top Edge
            backgroundBubbles

            // 2. Main Foreground Content
            ScrollView(showsIndicators: false) {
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

                    // Title ("Setup New Password")
                    Text("Setup New Password")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(textPrimary)
                        .padding(.top, 22)

                    // Subtitle ("Please, setup a new password for your account")
                    Text("Please, setup a new password for\nyour account")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .padding(.top, 10)
                        .padding(.horizontal, 28)

                    // 3. Rectangular Password Input Fields
                    VStack(spacing: 14) {
                        rectangularPasswordField(
                            placeholder: "New Password",
                            text: $newPassword,
                            isVisible: $isNewPasswordVisible,
                            field: .newPassword,
                            submitLabel: .next
                        ) {
                            focusedField = .repeatPassword
                        }

                        rectangularPasswordField(
                            placeholder: "Repeat Password",
                            text: $repeatPassword,
                            isVisible: $isRepeatPasswordVisible,
                            field: .repeatPassword,
                            submitLabel: .done
                        ) {
                            handleSave()
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 30)

                    Spacer(minLength: 88)

                    // 4. Primary "Save" Button
                    Button {
                        handleSave()
                    } label: {
                        Text("Save")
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

    // MARK: - Rectangular Password Field Helper
    private func rectangularPasswordField(
        placeholder: String,
        text: Binding<String>,
        isVisible: Binding<Bool>,
        field: Field,
        submitLabel: SubmitLabel,
        onSubmit: @escaping () -> Void
    ) -> some View {
        let isFocused = focusedField == field

        return HStack(spacing: 10) {
            Group {
                if isVisible.wrappedValue {
                    TextField(placeholder, text: text)
                } else {
                    SecureField(placeholder, text: text)
                }
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(textPrimary)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled(true)
            .focused($focusedField, equals: field)
            .submitLabel(submitLabel)
            .onSubmit(onSubmit)

            Button {
                isVisible.wrappedValue.toggle()
            } label: {
                Image(systemName: isVisible.wrappedValue ? "eye" : "eye.slash")
                    .font(.system(size: 17))
                    .foregroundColor(textPrimary.opacity(0.75))
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .background(fieldBg)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(isFocused ? brandBlue : borderIdle, lineWidth: isFocused ? 1.6 : 1.0)
        )
    }

    // MARK: - Validation & Save Action
    private func handleSave() {
        focusedField = nil

        guard newPassword.count >= 6 else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(
                title: "Weak Password",
                message: "Your new password must be at least 6 characters long."
            )
            return
        }

        guard newPassword == repeatPassword else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(
                title: "Passwords Don't Match",
                message: "Please make sure both passwords match exactly."
            )
            return
        }

        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onSaveSuccess {
            onSaveSuccess(newPassword)
        } else {
            triggerAlert(
                title: "Password Updated",
                message: "Your new password has been saved successfully."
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
        ShoppeNewPasswordView()
    }
}
