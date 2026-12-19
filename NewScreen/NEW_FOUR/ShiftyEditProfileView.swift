//
//  ShiftyEditProfileView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ShiftyEditProfileView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var fullName: String = "Hannah Turin"
    @State private var email: String = "hannah.turin@email.com"
    @State private var phoneNumber: String = "(+1) 999 999 999"
    @State private var currentAddress: String = "907  Valley Drive, Allentown"
    @State private var zipCode: String = "18109"
    @State private var selectedState: String = "Pennsylvania"
    @State private var password: String = "••••••"
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let states = [
        "Pennsylvania", "New York", "California", "Texas",
        "Florida", "Ohio", "Odisha", "Delhi"
    ]

    // Color Palette matched to Edit Profile.pdf & ShiftyProfileView
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let borderGray = Color.gray.opacity(0.24)
    private let labelGray = Color.gray.opacity(0.75)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Avatar with Rounded Square + Dark Overlay + Camera Icon
                        profileAvatarPicker
                            .padding(.top, 28)
                            .padding(.bottom, 10)

                        // Floating-Label Input Fields
                        VStack(spacing: 20) {
                            // Full Name
                            FloatingLabelField(label: "Full Name", borderColor: borderGray, labelColor: labelGray) {
                                TextField("Full Name", text: $fullName)
                                    .font(.system(size: 15.5, weight: .medium))
                                    .foregroundColor(.primary)
                            }

                            // Email Address
                            FloatingLabelField(label: "Email Address", borderColor: borderGray, labelColor: labelGray) {
                                TextField("Email Address", text: $email)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .font(.system(size: 15.5, weight: .medium))
                                    .foregroundColor(.primary)
                            }

                            // Phone Number (with US Flag + Verified Checkmark)
                            FloatingLabelField(label: "Phone Number", borderColor: borderGray, labelColor: labelGray) {
                                HStack(spacing: 12) {
                                    Text("🇺🇸")
                                        .font(.system(size: 22))

                                    TextField("Phone Number", text: $phoneNumber)
                                        .keyboardType(.phonePad)
                                        .font(.system(size: 15.5, weight: .medium))
                                        .foregroundColor(.primary)

                                    Spacer()

                                    Image(systemName: "checkmark")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.primary)
                                }
                            }

                            // Current Address
                            FloatingLabelField(label: "Current Address", borderColor: borderGray, labelColor: labelGray) {
                                TextField("Current Address", text: $currentAddress)
                                    .font(.system(size: 15.5, weight: .medium))
                                    .foregroundColor(.primary)
                            }

                            // Zip Code & State (Side by Side)
                            HStack(spacing: 14) {
                                FloatingLabelField(label: "Zip Code", borderColor: borderGray, labelColor: labelGray) {
                                    TextField("Zip Code", text: $zipCode)
                                        .keyboardType(.numberPad)
                                        .font(.system(size: 15.5, weight: .medium))
                                        .foregroundColor(.primary)
                                }
                                .frame(width: 138)

                                FloatingLabelField(label: "State", borderColor: borderGray, labelColor: labelGray) {
                                    Menu {
                                        ForEach(states, id: \.self) { state in
                                            Button(state) {
                                                selectedState = state
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Text(selectedState)
                                                .font(.system(size: 15.5, weight: .medium))
                                                .foregroundColor(.primary)
                                                .lineLimit(1)

                                            Spacer()

                                            Image(systemName: "arrowtriangle.down.fill")
                                                .font(.system(size: 9))
                                                .foregroundColor(.gray.opacity(0.65))
                                        }
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            // Password
                            FloatingLabelField(label: "Password", borderColor: borderGray, labelColor: labelGray) {
                                SecureField("Password", text: $password)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.primary)
                            }
                        }

                        // Change Password Outlined Button
                        Button {
                            triggerAlert("Navigate to Change Password screen")
                        } label: {
                            HStack(spacing: 10) {
                                Text("Change Password")
                                    .font(.system(size: 15.5, weight: .semibold))
                                    .foregroundColor(.primary)

                                Image(systemName: "arrow.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.white)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(borderGray, lineWidth: 1.2)
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)

                        // Save Changes Primary Orange Button
                        Button {
                            handleSaveChanges()
                        } label: {
                            Text("Save Changes")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(accentOrange)
                                .cornerRadius(16)
                                .shadow(color: accentOrange.opacity(0.28), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                        .padding(.bottom, 30)
                    }
                    .padding(.horizontal, 20)
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert("Edit Profile", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section
    private var headerSection: some View {
        HStack {
            // Left: Back Arrow
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer()

            // Center: Edit Profile Title
            Text("Edit Profile")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right: Bell Icon with Orange Dot
            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)

                    Circle()
                        .fill(accentOrange)
                        .frame(width: 7, height: 7)
                        .offset(x: 3, y: -3)
                }
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .background(darkBarColor)
    }

    // MARK: - 2. Avatar Picker with Camera Overlay
    private var profileAvatarPicker: some View {
        Button {
            triggerAlert("Choose profile photo tapped")
        } label: {
            ZStack {
                // Base Avatar Placeholder
                // Replace with Image("UserAvatar").resizable().scaledToFill() once added to Assets.xcassets
                RoundedRectangle(cornerRadius: 42, style: .continuous)
                    .fill(Color(red: 0.36, green: 0.19, blue: 0.19))
                    .frame(width: 118, height: 118)

                Image(systemName: "person.fill")
                    .font(.system(size: 56))
                    .foregroundColor(Color.white.opacity(0.22))

                // Dark Translucent Overlay
                RoundedRectangle(cornerRadius: 42, style: .continuous)
                    .fill(Color.black.opacity(0.28))
                    .frame(width: 118, height: 118)

                // Centered Camera Icon
                Image(systemName: "camera")
                    .font(.system(size: 26, weight: .medium))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers
    private func handleSaveChanges() {
        if fullName.trimmingCharacters(in: .whitespaces).isEmpty {
            triggerAlert("Please enter your full name.")
        } else if email.trimmingCharacters(in: .whitespaces).isEmpty || !email.contains("@") {
            triggerAlert("Please enter a valid email address.")
        } else {
            triggerAlert("Changes saved successfully for \(fullName)!")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Floating Label Notched Input Container
struct FloatingLabelField<Content: View>: View {
    let label: String
    let borderColor: Color
    let labelColor: Color
    @ViewBuilder let content: Content

    var body: some View {
        ZStack(alignment: .topLeading) {
            content
                .padding(.horizontal, 18)
                .frame(height: 58)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(borderColor, lineWidth: 1.1)
                )

            // Floating Label Sitting Directly on the Top Border
            Text(label)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundColor(labelColor)
                .padding(.horizontal, 6)
                .background(Color.white)
                .offset(x: 18, y: -9)
        }
    }
}

// MARK: - Preview
#Preview {
    ShiftyEditProfileView()
}
