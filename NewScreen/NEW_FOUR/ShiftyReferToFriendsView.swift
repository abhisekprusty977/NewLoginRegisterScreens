//
//  ShiftyReferToFriendsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ShiftyReferToFriendsView: View {
    @Environment(\.dismiss) private var dismiss

    private let referralLink: String = "https://ui8.net/76738b"
    @State private var copied: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to Refer to Friends.pdf & previous Shifty screens
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let softPeachBlob = Color(red: 1.00, green: 0.93, blue: 0.89)
    private let borderGray = Color.gray.opacity(0.24)
    private let linkBackground = Color(red: 0.97, green: 0.97, blue: 0.98)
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
                    Spacer(minLength: 28)

                    // Gift Box Illustration with Soft Peach Blob
                    ZStack {
                        // Organic Peach Background Shape
//                        Ellipse()
//                            .fill(softPeachBlob)
//                            .frame(width: 158, height: 172)
//                            .rotationEffect(.degrees(-18))
//                            .offset(x: -14, y: -4)

                        // Soft Orange Glow Under Gift Box
//                        Ellipse()
//                            .fill(accentOrange.opacity(0.28))
//                            .frame(width: 96, height: 28)
//                            .blur(radius: 14)
//                            .offset(x: 6, y: 54)

                        // Orange Gift Box Icon
//                        Image(systemName: "gift.fill")
//                            .font(.system(size: 86, weight: .semibold))
//                            .foregroundColor(accentOrange)
//                            .offset(x: 6, y: -2)
                        // Gift Box Illustration from Assets.xcassets (icon.png)
                        Image("Gift")
                            .resizable()
                                .scaledToFit()
                                .frame(width: 190, height: 190)
                                .offset(x: -20) // Adjust value (e.g., -8 to -14) to fine-tune
                                .padding(.bottom, 26)
                    }
                    .frame(height: 185)
                    .padding(.bottom, 26)

                    // Title & Subtitle
                    VStack(spacing: 12) {
                        Text("Refer to Friends")
                            .font(.system(size: 27, weight: .bold))
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)

                        Text("Get $10 Coupon Code when someone\nsign up using your refer link")
                            .font(.system(size: 14.5))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 34)

                    // Referral Link Copy Card
                    Button {
                        copyReferralLink()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "link")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(accentOrange)

                            Text(referralLink)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.primary)
                                .lineLimit(1)

                            Spacer()

                            HStack(spacing: 5) {
                                Image(systemName: copied ? "checkmark" : "doc.on.doc")
                                    .font(.system(size: 14, weight: .semibold))
                                Text(copied ? "Copied" : "Copy")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundColor(copied ? successGreen : accentOrange)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background((copied ? successGreen : accentOrange).opacity(0.12))
                            .clipShape(Capsule())
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 58)
                        .background(linkBackground)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(copied ? successGreen.opacity(0.55) : borderGray, lineWidth: 1.2)
                        )
                    }
                    .buttonStyle(.plain)

                    // ShareLink (Native iOS Share Sheet)
                    ShareLink(item: referralLink) {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Share Link")
                                .font(.system(size: 14.5, weight: .semibold))
                        }
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(borderGray, lineWidth: 1.1)
                        )
                    }
                    .padding(.top, 14)

                    Spacer()

                    // Full-Width Orange Go to Homepage Button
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
        .alert("Refer to Friends", isPresented: $showAlert) {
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

            // Center: Refer to Friends Title
            Text("Refer to Friends")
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

    // MARK: - Actions
    private func copyReferralLink() {
        UIPasteboard.general.string = referralLink
        withAnimation(.easeInOut(duration: 0.2)) {
            copied = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeInOut(duration: 0.2)) {
                copied = false
            }
        }
    }

    private func handleGoToHomepage() {
        // Hook this up to your NavigationPath or root tab state to return to ShiftyDashboardView
        triggerAlert("Navigating to Homepage...")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyReferToFriendsView()
}
