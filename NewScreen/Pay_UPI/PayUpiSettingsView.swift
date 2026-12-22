//
//  GPaySettingsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Settings Row Model
struct GPaySettingsRowItem: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let actionType: SettingsActionType

    enum SettingsActionType {
        case yourInfo
        case notificationsAndEmails
        case privacyAndSecurity
        case about
        case helpAndFeedback
        case signOut
    }
}

// MARK: - Main Single-Page View
struct PayUpiSettingsView: View {
    @Environment(\.dismiss) private var dismiss

    // Interactive UI State
    @State private var showMenuSheet: Bool = false
    @State private var showSignOutConfirmation: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Top Section Items (Matched verbatim to IMG_0383.PNG)
    private let primaryItems: [GPaySettingsRowItem] = [
        GPaySettingsRowItem(icon: "person.circle", title: "Your info", actionType: .yourInfo),
        GPaySettingsRowItem(icon: "bell", title: "Notifications & emails", actionType: .notificationsAndEmails),
        GPaySettingsRowItem(icon: "checkmark.shield", title: "Privacy & security", actionType: .privacyAndSecurity)
    ]

    // Bottom Section Items (Matched verbatim to IMG_0383.PNG)
    private let secondaryItems: [GPaySettingsRowItem] = [
        GPaySettingsRowItem(icon: "info.circle", title: "About", actionType: .about),
        GPaySettingsRowItem(icon: "questionmark.circle", title: "Help & feedback", actionType: .helpAndFeedback),
        GPaySettingsRowItem(icon: "power", title: "Sign out", actionType: .signOut)
    ]

    // Design System Colors (Matched strictly to IMG_0383.PNG)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let dividerGray = Color.gray.opacity(0.24)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar (< and ⋮)
                headerBar

                // 2. Scrollable Settings List
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Large "Settings" Title
                        Text("Settings")
                            .font(.system(size: 28, weight: .regular))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 22)
                            .padding(.top, 10)
                            .padding(.bottom, 22)

                        // Top Group: Your info, Notifications & emails, Privacy & security
                        VStack(spacing: 0) {
                            ForEach(primaryItems) { item in
                                settingsRow(item)
                            }
                        }
                        .padding(.bottom, 10)

                        // Full-Width Divider
                        Divider()
                            .background(dividerGray)
                            .padding(.vertical, 8)

                        // Bottom Group: About, Help & feedback, Sign out
                        VStack(spacing: 0) {
                            ForEach(secondaryItems) { item in
                                settingsRow(item)
                            }
                        }
                        .padding(.top, 6)
                        .padding(.bottom, 32)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .navigationBarHidden(true)
        .confirmationDialog("Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Send feedback") {
                triggerAlert(
                    title: "Send Feedback",
                    message: "Share your thoughts or report an issue with Google Pay."
                )
            }
            Button("Get help") {
                triggerAlert(
                    title: "Help & Support",
                    message: "Visit the Google Pay Help Centre for assistance."
                )
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog(
            "Sign out of Google Pay?",
            isPresented: $showSignOutConfirmation,
            titleVisibility: .visible
        ) {
            Button("Sign out", role: .destructive) {
                triggerAlert(
                    title: "Signed Out",
                    message: "You have been signed out of your Google Pay account on this device."
                )
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("You will need to verify your phone number and bank account the next time you sign in.")
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Sticky Top Navigation Bar
    private var headerBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 40, height: 40)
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
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.white)
    }

    // MARK: - 2. Settings Row
    private func settingsRow(_ item: GPaySettingsRowItem) -> some View {
        Button {
            handleSelection(item.actionType)
        } label: {
            HStack(spacing: 18) {
                Group {
                    if item.actionType == .privacyAndSecurity {
                        // Shield with crisp "G" matching IMG_0383.PNG
                        ZStack {
                            Image(systemName: "shield")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(linkBlue)
                            Text("G")
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundColor(linkBlue)
                                .offset(y: -0.5)
                        }
                    } else {
                        Image(systemName: item.icon)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(linkBlue)
                    }
                }
                .frame(width: 26, height: 26, alignment: .center)

                Text(item.title)
                    .font(.system(size: 16.5, weight: .regular))
                    .foregroundColor(textPrimary)

                Spacer()
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 17)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Row Actions
    private func handleSelection(_ action: GPaySettingsRowItem.SettingsActionType) {
        switch action {
        case .yourInfo:
            triggerAlert(
                title: "Your info",
                message: "Manage your name, phone number, email address, and UPI ID."
            )
        case .notificationsAndEmails:
            triggerAlert(
                title: "Notifications & emails",
                message: "Navigate to GPayNotificationsAndEmailsView to manage preferences."
            )
        case .privacyAndSecurity:
            triggerAlert(
                title: "Privacy & security",
                message: "Navigate to GPayHowPeopleFindYouView and GPayDataAndPersonalisationView."
            )
        case .about:
            triggerAlert(
                title: "About Google Pay",
                message: "Version 2026.12 • Terms of service, Privacy Policy, and open source licences."
            )
        case .helpAndFeedback:
            triggerAlert(
                title: "Help & feedback",
                message: "Get help with payments, bank accounts, or report an issue."
            )
        case .signOut:
            showSignOutConfirmation = true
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
    PayUpiSettingsView()
}
