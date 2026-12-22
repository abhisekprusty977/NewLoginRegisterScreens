//
//  GPayPrivacyAndSecurityView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Privacy Row Model
struct GPayPrivacyRowItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let iconType: PrivacyIconType

    enum PrivacyIconType {
        case dataAndPersonalisation
        case blockedPeople
        case howPeopleFindYou
    }
}

// MARK: - Main Single-Page View
struct PayUpiPrivacyAndSecurityView: View {
    @Environment(\.dismiss) private var dismiss

    // Interactive UI State
    @State private var showMenuSheet: Bool = false
    @State private var showBlockedPeopleSheet: Bool = false
    @State private var blockedUsers: [String] = []
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Rows (Matched verbatim to IMG_0386.PNG)
    private let rows: [GPayPrivacyRowItem] = [
        GPayPrivacyRowItem(
            title: "Data and personalisation",
            subtitle: "Manage how your info is saved and used",
            iconType: .dataAndPersonalisation
        ),
        GPayPrivacyRowItem(
            title: "Blocked people",
            subtitle: "See and edit people you’ve blocked",
            iconType: .blockedPeople
        ),
        GPayPrivacyRowItem(
            title: "How people find you on Google Pay",
            subtitle: "Manage your profile preferences",
            iconType: .howPeopleFindYou
        )
    ]

    // Design System Colors (Matched strictly to IMG_0386.PNG)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.30, green: 0.32, blue: 0.35)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let softCardBg = Color(red: 0.95, green: 0.97, blue: 1.00)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar

                // 2. Scrollable Privacy & Security List
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(rows) { item in
                            privacyRow(item)
                        }
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 36)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showBlockedPeopleSheet) {
            blockedPeopleSheet
                .presentationDetents([.height(280)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Send feedback") {
                triggerAlert(
                    title: "Send Feedback",
                    message: "Share feedback about Google Pay privacy and security settings."
                )
            }
            Button("Get help") {
                triggerAlert(
                    title: "Help & Support",
                    message: "Visit the Google Pay Help Centre for privacy and safety guidance."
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
            Text("Privacy & security")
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

    // MARK: - 2. Privacy Row
    private func privacyRow(_ item: GPayPrivacyRowItem) -> some View {
        Button {
            handleTap(for: item)
        } label: {
            HStack(alignment: .top, spacing: 18) {
                privacyIconView(for: item.iconType)
                    .frame(width: 24, height: 24, alignment: .center)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 5) {
                    Text(item.title)
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)

                    Text(item.subtitle)
                        .font(.system(size: 14.5))
                        .foregroundColor(textSecondary)
                }

                Spacer()
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Row Icons (Matched to IMG_0386.PNG)
    @ViewBuilder
    private func privacyIconView(for type: GPayPrivacyRowItem.PrivacyIconType) -> some View {
        switch type {
        case .dataAndPersonalisation:
            // Shield with two mini toggle switches inside matching IMG_0386.PNG
            ZStack {
                Image(systemName: "shield")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(linkBlue)
                VStack(spacing: 1.8) {
                    HStack(spacing: 1.5) {
                        Capsule().fill(linkBlue).frame(width: 7, height: 2.5)
                    }
                    HStack(spacing: 1.5) {
                        Capsule().fill(linkBlue).frame(width: 7, height: 2.5)
                    }
                }
                .offset(y: -0.5)
            }

        case .blockedPeople:
            Image(systemName: "nosign")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(linkBlue)

        case .howPeopleFindYou:
            Image(systemName: "magnifyingglass")
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(linkBlue)
        }
    }

    // MARK: - Blocked People Sheet
    private var blockedPeopleSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Blocked people")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)

            if blockedUsers.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "person.2.slash")
                        .font(.system(size: 32, weight: .light))
                        .foregroundColor(.gray.opacity(0.6))
                    Text("You haven't blocked anyone yet")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(softCardBg)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            Spacer()

            Button {
                showBlockedPeopleSheet = false
            } label: {
                Text("Done")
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

    // MARK: - Actions
    private func handleTap(for item: GPayPrivacyRowItem) {
        switch item.iconType {
        case .dataAndPersonalisation:
            triggerAlert(
                title: "Data and personalisation",
                message: "Navigate to GPayDataAndPersonalisationView to manage how your info is saved and used."
            )
        case .blockedPeople:
            showBlockedPeopleSheet = true
        case .howPeopleFindYou:
            triggerAlert(
                title: "How people find you",
                message: "Navigate to GPayHowPeopleFindYouView to manage your profile preferences."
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
    PayUpiPrivacyAndSecurityView()
}
