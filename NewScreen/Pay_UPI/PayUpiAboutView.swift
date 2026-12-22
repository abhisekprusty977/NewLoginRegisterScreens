//
//  PayUpiAboutView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - About Row Model
struct PayUpiAboutRowItem: Identifiable {
    let id = UUID()
    let title: String
    let iconType: AboutIconType
    let isInteractive: Bool

    enum AboutIconType {
        case termsOfService
        case privacyPolicy
        case softwareLicences
        case version
    }
}

// MARK: - Main Single-Page View
struct PayUpiAboutView: View {
    @Environment(\.dismiss) private var dismiss

    // App Version (Matched verbatim to IMG_0390.PNG)
    var appVersion: String = "361.1.1"

    // Interactive UI State
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Design System Colors (Matched strictly to IMG_0390.PNG)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let versionGray = Color(red: 0.24, green: 0.26, blue: 0.29)

    private var rows: [PayUpiAboutRowItem] {
        [
            PayUpiAboutRowItem(title: "Terms of service", iconType: .termsOfService, isInteractive: true),
            PayUpiAboutRowItem(title: "Privacy policy", iconType: .privacyPolicy, isInteractive: true),
            PayUpiAboutRowItem(title: "Software licences", iconType: .softwareLicences, isInteractive: true),
            PayUpiAboutRowItem(title: "Version \(appVersion)", iconType: .version, isInteractive: false)
        ]
    }

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar

                // 2. Scrollable About List
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(rows) { item in
                            aboutRow(item)
                        }
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 36)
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
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Sticky Top Navigation Bar
    private var headerBar: some View {
        ZStack {
            Text("About")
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

    // MARK: - 2. About Row
    private func aboutRow(_ item: PayUpiAboutRowItem) -> some View {
        Button {
            handleTap(for: item)
        } label: {
            HStack(spacing: 18) {
                aboutIconView(for: item.iconType)
                    .frame(width: 24, height: 24, alignment: .center)

                Text(item.title)
                    .font(.system(size: 16.5, weight: .regular))
                    .foregroundColor(textPrimary)

                Spacer()
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Row Icons (Matched to IMG_0390.PNG)
    @ViewBuilder
    private func aboutIconView(for type: PayUpiAboutRowItem.AboutIconType) -> some View {
        switch type {
        case .termsOfService:
            Image(systemName: "doc.text")
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(linkBlue)

        case .privacyPolicy:
            Image(systemName: "lock")
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(linkBlue)

        case .softwareLicences:
            Image(systemName: "iphone")
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(linkBlue)
                .overlay(
                    Text("i")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(linkBlue)
                        .offset(y: -0.5)
                )

        case .version:
            Image(systemName: "info.circle")
                .font(.system(size: 20, weight: .regular))
                .foregroundColor(versionGray)
        }
    }

    // MARK: - Actions
    private func handleTap(for item: PayUpiAboutRowItem) {
        switch item.iconType {
        case .termsOfService:
            triggerAlert(
                title: "Terms of service",
                message: "Navigate to PayUpiTermsOfServiceView to read the Google Pay Terms of Service for India Residents."
            )
        case .privacyPolicy:
            triggerAlert(
                title: "Privacy policy",
                message: "Opening the Google Privacy Policy."
            )
        case .softwareLicences:
            triggerAlert(
                title: "Software licences",
                message: "Viewing open source software licences and attributions used in this app."
            )
        case .version:
            UIPasteboard.general.string = "Version \(appVersion)"
            triggerAlert(
                title: "Version Copied",
                message: "Version \(appVersion) has been copied to your clipboard."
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
    PayUpiAboutView()
}
