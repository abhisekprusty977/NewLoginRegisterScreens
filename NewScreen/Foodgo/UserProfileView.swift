//
//  UserProfileView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct UserProfileView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional asset name for the profile photo from User profile.pdf
    var avatarAssetName: String = "mine"

    // Optional callbacks for navigation
    var onPaymentDetails: (() -> Void)? = nil
    var onOrderHistory: (() -> Void)? = nil
    var onLogOut: (() -> Void)? = nil

    // Editable Profile State (defaults match User profile.pdf)
    @State private var fullName: String = "Sophia Patel"
    @State private var email: String = "sophiapatel@gmail.com"
    @State private var deliveryAddress: String = "123 Main St Apartment 4A, New York, NY"
    @State private var password: String = "••••••••••"
    @State private var isEditing: Bool = false

    // Alerts & Sheets
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var showLogoutConfirm: Bool = false

    // Design System Colors (Foodgo signature palette)
    private let brandRed = Color(red: 0.94, green: 0.16, blue: 0.22)     // #EF2A39
    private let headerCoral = Color(red: 1.00, green: 0.38, blue: 0.42)
    private let darkCharcoal = Color(red: 0.24, green: 0.18, blue: 0.18) // #3C2F2F
    private let textMuted = Color(red: 0.50, green: 0.50, blue: 0.50)
    private let borderLight = Color(red: 0.88, green: 0.88, blue: 0.88)
    private let dividerColor = Color(red: 0.93, green: 0.93, blue: 0.93)

    var body: some View {
        ZStack(alignment: .top) {
            // 1. Coral-Red Header Background
            LinearGradient(
                colors: [headerCoral, brandRed],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 220)
            .ignoresSafeArea(edges: .top)

            VStack(spacing: 0) {
                // Top Navigation Bar (Back Arrow + Settings)
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40, alignment: .leading)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button {
                        triggerAlert(
                            title: "Settings",
                            message: "App preferences and notification settings."
                        )
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40, alignment: .trailing)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // 2. White Rounded-Top Sheet with Overlapping Avatar
                ZStack(alignment: .top) {
                    UnevenRoundedRectangle(
                        topLeadingRadius: 34,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 34,
                        style: .continuous
                    )
                    .fill(Color.white)
                    .padding(.top, 78)
                    .ignoresSafeArea(edges: .bottom)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            // Profile Avatar Card
                            profileAvatar
                                .padding(.top, 16)

                            // Editable Profile Fields
                            VStack(spacing: 22) {
                                floatingLabelField(
                                    title: "Name",
                                    text: $fullName,
                                    isSecure: false,
                                    keyboard: .default
                                )

                                floatingLabelField(
                                    title: "Email",
                                    text: $email,
                                    isSecure: false,
                                    keyboard: .emailAddress
                                )

                                floatingLabelField(
                                    title: "Delivery address",
                                    text: $deliveryAddress,
                                    isSecure: false,
                                    keyboard: .default
                                )

                                floatingLabelField(
                                    title: "Password",
                                    text: $password,
                                    isSecure: true,
                                    trailingLock: true,
                                    keyboard: .default
                                )
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 30)

                            // Divider
                            Rectangle()
                                .fill(dividerColor)
                                .frame(height: 1)
                                .padding(.horizontal, 36)
                                .padding(.vertical, 26)

                            // Menu Rows ("Payment Details" & "Order history")
                            VStack(spacing: 22) {
                                navigationRow(title: "Payment Details") {
                                    if let onPaymentDetails {
                                        onPaymentDetails()
                                    } else {
                                        triggerAlert(
                                            title: "Payment Details",
                                            message: "Manage your saved cards and billing methods."
                                        )
                                    }
                                }

                                navigationRow(title: "Order history") {
                                    if let onOrderHistory {
                                        onOrderHistory()
                                    } else {
                                        triggerAlert(
                                            title: "Order history",
                                            message: "View your past orders and reorder your favorites."
                                        )
                                    }
                                }
                            }
                            .padding(.horizontal, 34)

                            // Bottom Action Buttons ("Edit Profile" & "Log out")
                            HStack(spacing: 16) {
                                // Edit Profile / Save Profile
                                Button {
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                                        isEditing.toggle()
                                    }
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    if !isEditing {
                                        triggerAlert(
                                            title: "Profile Saved",
                                            message: "Your profile changes have been updated."
                                        )
                                    }
                                } label: {
                                    HStack(spacing: 10) {
                                        Text(isEditing ? "Save Profile" : "Edit Profile")
                                            .font(.system(size: 16, weight: .semibold))
                                        Image(systemName: isEditing ? "checkmark.circle" : "square.and.pencil")
                                            .font(.system(size: 17, weight: .medium))
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 58)
                                    .background(isEditing ? brandRed : darkCharcoal)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .shadow(color: (isEditing ? brandRed : darkCharcoal).opacity(0.24), radius: 8, x: 0, y: 4)
                                }
                                .buttonStyle(.plain)

                                // Log out
                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    showLogoutConfirm = true
                                } label: {
                                    HStack(spacing: 10) {
                                        Text("Log out")
                                            .font(.system(size: 16, weight: .semibold))
                                        Image(systemName: "rectangle.portrait.and.arrow.right")
                                            .font(.system(size: 17, weight: .medium))
                                    }
                                    .foregroundColor(brandRed)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 58)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(brandRed, lineWidth: 2)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 36)
                            .padding(.bottom, 34)
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .alert("Log out", isPresented: $showLogoutConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Log out", role: .destructive) {
                if let onLogOut {
                    onLogOut()
                } else {
                    dismiss()
                }
            }
        } message: {
            Text("Are you sure you want to log out of your Foodgo account?")
        }
    }

    // MARK: - Profile Avatar
    private var profileAvatar: some View {
        Group {
            if UIImage(named: avatarAssetName) != nil {
                Image(avatarAssetName)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color(red: 0.94, green: 0.95, blue: 0.96)
                    Image(systemName: "person.fill")
                        .font(.system(size: 54))
                        .foregroundColor(darkCharcoal.opacity(0.8))
                }
            }
        }
        .frame(width: 126, height: 126)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(brandRed, lineWidth: 3)
        )
        .shadow(color: Color.black.opacity(0.14), radius: 12, x: 0, y: 6)
    }

    // MARK: - Floating Label Input Field
    private func floatingLabelField(
        title: String,
        text: Binding<String>,
        isSecure: Bool,
        trailingLock: Bool = false,
        keyboard: UIKeyboardType
    ) -> some View {
        ZStack(alignment: .topLeading) {
            HStack(spacing: 8) {
                if isSecure {
                    SecureField("", text: text)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(darkCharcoal)
                        .disabled(!isEditing)
                } else {
                    TextField("", text: text)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(darkCharcoal)
                        .keyboardType(keyboard)
                        .textInputAutocapitalization(keyboard == .emailAddress ? .never : .words)
                        .autocorrectionDisabled(keyboard == .emailAddress)
                        .disabled(!isEditing)
                }
            }
            .padding(.horizontal, 20)
            .frame(height: 56)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isEditing ? brandRed.opacity(0.75) : borderLight, lineWidth: 1.5)
            )

            // Floating Label Chip
            HStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundColor(textMuted)

                if trailingLock {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 11))
                        .foregroundColor(textMuted)
                }
            }
            .padding(.horizontal, 6)
            .background(Color.white)
            .offset(x: 16, y: -9)
        }
    }

    // MARK: - Navigation Row ("Payment Details", "Order history")
    private func navigationRow(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(textMuted)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(textMuted)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
        UserProfileView()
    }
}
