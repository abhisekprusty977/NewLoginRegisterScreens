//
//  ShiftyAddSocialAccountsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ShiftyAddSocialAccountsView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var isGoogleConnected: Bool = false
    @State private var isFacebookConnected: Bool = false
    @State private var isTwitterConnected: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to Add Social Links.pdf & previous Shifty screens
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let borderGray = Color.gray.opacity(0.24)
    private let softBlueCircle = Color(red: 0.92, green: 0.94, blue: 0.99)
    private let deepIconBlue = Color(red: 0.02, green: 0.25, blue: 0.78)
    private let googleRed = Color(red: 0.92, green: 0.26, blue: 0.21)
    private let facebookBlue = Color(red: 0.09, green: 0.47, blue: 0.95)
    private let twitterBlue = Color(red: 0.11, green: 0.63, blue: 0.95)
    private let successGreen = Color(red: 0.25, green: 0.76, blue: 0.35)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    Spacer(minLength: 24)

                    // Circular Social Group Illustration Badge
                    ZStack {
                        Circle()
                            .fill(softBlueCircle)
                            .frame(width: 148, height: 148)

                        Image(systemName: "person.3.fill")
                            .font(.system(size: 50, weight: .semibold))
                            .foregroundColor(deepIconBlue)
                            .shadow(color: deepIconBlue.opacity(0.35), radius: 14, x: 0, y: 12)
                    }
                    .padding(.bottom, 30)

                    // Title & Subtitle
                    VStack(spacing: 12) {
                        Text("Add Social Accounts")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)

                        Text("Connecting with your friends and family has\nnever been easier. Simply add your social\naccounts to stay connected")
                            .font(.system(size: 14.5))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 34)

                    // 3. Social Account Connection Buttons
                    VStack(spacing: 14) {
                        // Connect with Google
                        SocialConnectButton(
                            title: isGoogleConnected ? "Connected with Google" : "Connect with Google",
                            iconLetter: "G",
                            brandColor: googleRed,
                            isConnected: isGoogleConnected,
                            borderColor: borderGray,
                            successColor: successGreen
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isGoogleConnected.toggle()
                            }
                            triggerAlert(
                                isGoogleConnected
                                ? "Google account connected successfully!"
                                : "Google account disconnected."
                            )
                        }

                        // Connect with Facebook
                        SocialConnectButton(
                            title: isFacebookConnected ? "Connected with Facebook" : "Connect with Facebook",
                            iconLetter: "f",
                            brandColor: facebookBlue,
                            isConnected: isFacebookConnected,
                            borderColor: borderGray,
                            successColor: successGreen
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isFacebookConnected.toggle()
                            }
                            triggerAlert(
                                isFacebookConnected
                                ? "Facebook account connected successfully!"
                                : "Facebook account disconnected."
                            )
                        }

                        // Connect with Twitter
                        SocialConnectButton(
                            title: isTwitterConnected ? "Connected with Twitter" : "Connect with Twitter",
                            iconLetter: "t",
                            brandColor: twitterBlue,
                            isConnected: isTwitterConnected,
                            borderColor: borderGray,
                            successColor: successGreen
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isTwitterConnected.toggle()
                            }
                            triggerAlert(
                                isTwitterConnected
                                ? "Twitter account connected successfully!"
                                : "Twitter account disconnected."
                            )
                        }
                    }

                    Spacer()

                    // 4. Full-Width Orange Go to Homepage Button
                    Button {
                        handleGoToHomepage()
                    } label: {
                        Text("Go to Homepage")
                            .font(.system(size: 16.5, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(accentOrange)
                            .cornerRadius(16)
                            .shadow(color: accentOrange.opacity(0.28), radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 20)
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert("Social Accounts", isPresented: $showAlert) {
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

            // Center: Add Social Accounts Title
            Text("Add Social Accounts")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right: Bell Icon with Orange Notification Dot
            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)

                    Circle()
                        .fill(accentOrange)
                        .frame(width: 6.5, height: 6.5)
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

    // MARK: - Helpers
    private func handleGoToHomepage() {
        // Hook this up to your NavigationPath or root tab state to return to ShiftyDashboardView
        triggerAlert("Navigating to Homepage...")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Reusable Social Connect Button (Centered Text)
struct SocialConnectButton: View {
    let title: String
    let iconLetter: String
    let brandColor: Color
    let isConnected: Bool
    let borderColor: Color
    let successColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                // Centered Title
                Text(title)
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)

                // Left Icon & Right Status Icon
                HStack {
                    ZStack {
                        Circle()
                            .fill(brandColor.opacity(0.12))
                            .frame(width: 34, height: 34)

                        Text(iconLetter)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(brandColor)
                    }

                    Spacer()

                    if isConnected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 19))
                            .foregroundColor(successColor)
                    }
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 58)
            .background(Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isConnected ? successColor.opacity(0.55) : borderColor, lineWidth: 1.2)
            )
        }
        .buttonStyle(.plain)
    }
}
// MARK: - Preview
#Preview {
    ShiftyAddSocialAccountsView()
}
