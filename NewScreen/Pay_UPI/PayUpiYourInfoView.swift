//
//  GPayYourInfoView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI
import PhotosUI

// MARK: - Main Single-Page View
struct PayUpiYourInfoView: View {
    @Environment(\.dismiss) private var dismiss

    // Editable Profile State (Matched verbatim to IMG_0384.PNG)
    @State private var mobileNumber: String = "+91 7978456780"
    @State private var emailAddress: String = "abhisekprusty877@gmail.com"
    @State private var profileFullName: String = "Abhisek Prusty"
    @State private var workTitle: String = "iOS Developer"
    @State private var avatarImageName: String = "profile_avatar"

    // PhotosPicker State
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedAvatarImage: Image? = nil

    // Interactive Sheets & Alerts
    @State private var showMenuSheet: Bool = false
    @State private var showEditMobileSheet: Bool = false
    @State private var showEditProfileSheet: Bool = false
    @State private var tempMobileNumber: String = ""
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Design System Colors (Matched strictly to IMG_0384.PNG)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.28, green: 0.30, blue: 0.33)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let softCardBg = Color(red: 0.95, green: 0.97, blue: 1.00)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar

                // 2. Scrollable Profile Content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Centered Circular Avatar + Edit Pencil Button
                        profileAvatarSection
                            .padding(.top, 42)
                            .padding(.bottom, 44)

                        // Info Rows List
                        VStack(spacing: 30) {
                            // Mobile Number Row
                            infoRow(
                                icon: "iphone",
                                iconColor: linkBlue,
                                title: "Mobile number",
                                subtitle: mobileNumber,
                                actionTitle: "Edit"
                            ) {
                                tempMobileNumber = mobileNumber
                                showEditMobileSheet = true
                            }

                            // Email Row (no Edit button, matching IMG_0384.PNG)
                            infoRow(
                                icon: "envelope",
                                iconColor: textPrimary.opacity(0.85),
                                title: "Email",
                                subtitle: emailAddress,
                                actionTitle: nil
                            ) {
                                triggerAlert(
                                    title: "Google Account Email",
                                    message: "Your email (\(emailAddress)) is managed through your Google Account settings."
                                )
                            }

                            // Google Pay Profile Row
                            infoRow(
                                icon: "person.circle",
                                iconColor: linkBlue,
                                title: "Google Pay Profile",
                                subtitle: "Personal and work details",
                                actionTitle: "Edit"
                            ) {
                                showEditProfileSheet = true
                            }
                        }
                        .padding(.horizontal, 22)
                        .padding(.bottom, 40)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationBarHidden(true)
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    selectedAvatarImage = Image(uiImage: uiImage)
                }
            }
        }
        .sheet(isPresented: $showEditMobileSheet) {
            editMobileNumberSheet
                .presentationDetents([.height(270)])
                .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showEditProfileSheet) {
            editProfileSheet
                .presentationDetents([.height(320)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Send feedback") {
                triggerAlert(
                    title: "Send Feedback",
                    message: "Share feedback about your Google Pay profile."
                )
            }
            Button("Get help") {
                triggerAlert(
                    title: "Help & Support",
                    message: "Need help updating your mobile number or profile details?"
                )
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Sticky Top Navigation Bar
    private var headerBar: some View {
        ZStack {
            Text("Your info")
                .font(.system(size: 19, weight: .regular))
                .foregroundColor(textPrimary)

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .frame(width: 36, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    showMenuSheet = true
                } label: {
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .frame(width: 36, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white)
    }

    // MARK: - 2. Profile Avatar + Edit Pencil Button
    private var profileAvatarSection: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if let pickedImage = selectedAvatarImage {
                    pickedImage
                        .resizable()
                        .scaledToFill()
                } else if UIImage(named: avatarImageName) != nil {
                    Image(avatarImageName)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Color(red: 0.88, green: 0.93, blue: 0.99)
                        Text(String(profileFullName.prefix(1)).uppercased())
                            .font(.system(size: 46, weight: .semibold))
                            .foregroundColor(primaryBlue)
                    }
                }
            }
            .frame(width: 118, height: 118)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color.gray.opacity(0.22), lineWidth: 1)
            )

            // Blue Circular Edit Pencil Badge (opens PhotosPicker)
            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                ZStack {
                    Circle()
                        .fill(primaryBlue)
                        .frame(width: 34, height: 34)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: 2.5)
                        )
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .offset(x: 2, y: 2)
        }
    }

    // MARK: - 3. Reusable Info Row
    private func infoRow(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        actionTitle: String?,
        action: @escaping () -> Void
    ) -> some View {
        HStack(alignment: .top, spacing: 18) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(iconColor)
                .frame(width: 26, alignment: .center)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(textPrimary)

                Text(subtitle)
                    .font(.system(size: 15))
                    .foregroundColor(textSecondary)
            }

            Spacer()

            if let actionTitle = actionTitle {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.system(size: 14.5, weight: .medium))
                        .foregroundColor(linkBlue)
                        .padding(.top, 2)
                }
                .buttonStyle(.plain)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if actionTitle == nil {
                action()
            }
        }
    }

    // MARK: - Edit Mobile Number Sheet
    private var editMobileNumberSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Edit mobile number")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)

            TextField("Mobile number", text: $tempMobileNumber)
                .font(.system(size: 15.5))
                .keyboardType(.phonePad)
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(softCardBg)
                .cornerRadius(12)

            Spacer()

            Button {
                let trimmed = tempMobileNumber.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    mobileNumber = trimmed
                }
                showEditMobileSheet = false
                triggerAlert(
                    title: "Mobile Number Updated",
                    message: "Your Google Pay mobile number is now \(mobileNumber)."
                )
            } label: {
                Text("Save")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 22)
    }

    // MARK: - Edit Google Pay Profile Sheet
    private var editProfileSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Google Pay Profile")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)

            TextField("Full name", text: $profileFullName)
                .font(.system(size: 15.5))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(softCardBg)
                .cornerRadius(12)

            TextField("Work title", text: $workTitle)
                .font(.system(size: 15.5))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(softCardBg)
                .cornerRadius(12)

            Spacer()

            Button {
                showEditProfileSheet = false
                triggerAlert(
                    title: "Profile Saved",
                    message: "Updated personal and work details for \(profileFullName)."
                )
            } label: {
                Text("Save")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 22)
    }

    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiYourInfoView()
}
