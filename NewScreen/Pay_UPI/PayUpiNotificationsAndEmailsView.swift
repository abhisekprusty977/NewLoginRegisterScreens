//
//  GPayNotificationsAndEmailsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Main Single-Page View
struct PayUpiNotificationsAndEmailsView: View {
    @Environment(\.dismiss) private var dismiss

    // Persistent Toggle States (all ON by default matching IMG_0385.PNG)
    @AppStorage("gpay_notif_tips") private var notifTipsEnabled: Bool = true
    @AppStorage("gpay_notif_smart_alerts") private var notifSmartAlertsEnabled: Bool = true
    @AppStorage("gpay_notif_offers") private var notifOffersEnabled: Bool = true
    @AppStorage("gpay_notif_chat") private var notifChatEnabled: Bool = true

    @AppStorage("gpay_email_tips") private var emailTipsEnabled: Bool = true
    @AppStorage("gpay_email_offers") private var emailOffersEnabled: Bool = true

    // Interactive UI State
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Design System Colors (Matched strictly to IMG_0385.PNG)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.28, green: 0.30, blue: 0.33)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let dividerGray = Color.gray.opacity(0.22)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar

                // 2. Scrollable Preferences Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Top Intro Line
                        Text("Manage your notification and email preferences")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 22)
                            .padding(.top, 20)
                            .padding(.bottom, 28)

                        // --- Notifications Section ---
                        Text("Notifications")
                            .font(.system(size: 14.5, weight: .regular))
                            .foregroundColor(textSecondary)
                            .padding(.horizontal, 22)
                            .padding(.bottom, 22)

                        VStack(spacing: 30) {
                            preferenceToggleRow(
                                title: "Google Pay tips",
                                subtitle: "Get tips on getting the most out of Google Pay, made just for you",
                                isOn: $notifTipsEnabled
                            )

                            preferenceToggleRow(
                                title: "Smart alerts",
                                subtitle: "Get notified of upcoming bills",
                                isOn: $notifSmartAlertsEnabled
                            )

                            preferenceToggleRow(
                                title: "Offers & rewards",
                                subtitle: "Find out when you earn new rewards, and stay up to date on offers",
                                isOn: $notifOffersEnabled
                            )

                            preferenceToggleRow(
                                title: "Chat messages",
                                subtitle: "Get notified about incoming chat messages",
                                isOn: $notifChatEnabled
                            )
                        }
                        .padding(.horizontal, 22)
                        .padding(.bottom, 28)

                        // Full-Width Section Divider
                        Divider()
                            .background(dividerGray)

                        // --- Emails Section ---
                        Text("Emails")
                            .font(.system(size: 14.5, weight: .regular))
                            .foregroundColor(textSecondary)
                            .padding(.horizontal, 22)
                            .padding(.top, 22)
                            .padding(.bottom, 22)

                        VStack(spacing: 30) {
                            preferenceToggleRow(
                                title: "Google Pay tips",
                                subtitle: "Receive personalised suggestions on how to get the most out of Google Pay",
                                isOn: $emailTipsEnabled
                            )

                            preferenceToggleRow(
                                title: "Offers & rewards",
                                subtitle: "Get notified of offers or rewards through emails",
                                isOn: $emailOffersEnabled
                            )
                        }
                        .padding(.horizontal, 22)
                        .padding(.bottom, 40)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .navigationBarHidden(true)
        .confirmationDialog("Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Turn all on") {
                setAllPreferences(true)
            }
            Button("Turn all off") {
                setAllPreferences(false)
            }
            Button("Get help") {
                triggerAlert(
                    title: "Help & Support",
                    message: "Changes to your notification and email preferences are saved automatically on this device."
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
            Text("Notifications and emails")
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

    // MARK: - 2. Reusable Preference Toggle Row
    private func preferenceToggleRow(
        title: String,
        subtitle: String,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(alignment: .top, spacing: 18) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(textPrimary)

                Text(subtitle)
                    .font(.system(size: 14.5))
                    .foregroundColor(textSecondary)
                    .lineSpacing(2.5)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(primaryBlue)
                .padding(.top, 2)
        }
    }

    // MARK: - Helpers
    private func setAllPreferences(_ enabled: Bool) {
        withAnimation(.easeInOut(duration: 0.2)) {
            notifTipsEnabled = enabled
            notifSmartAlertsEnabled = enabled
            notifOffersEnabled = enabled
            notifChatEnabled = enabled
            emailTipsEnabled = enabled
            emailOffersEnabled = enabled
        }
        triggerAlert(
            title: enabled ? "All Preferences Enabled" : "All Preferences Turned Off",
            message: enabled
                ? "You will receive all Google Pay notifications and email updates."
                : "All promotional notifications and email preferences have been turned off."
        )
    }

    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiNotificationsAndEmailsView()
}
