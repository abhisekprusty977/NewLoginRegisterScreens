//
//  ShiftyContactUsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Support Option Model
struct SupportOptionItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let circleColor: Color
    let iconColor: Color
}

// MARK: - Main View
struct ShiftyContactUsView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to Contact Us.pdf & previous Shifty screens
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let borderGray = Color.gray.opacity(0.22)

    private let supportOptions: [SupportOptionItem] = [
        SupportOptionItem(
            title: "Support Chat",
            subtitle: "24x7 Online Support",
            icon: "message.fill",
            circleColor: Color(red: 0.91, green: 0.96, blue: 1.00),
            iconColor: Color(red: 0.14, green: 0.58, blue: 0.96)
        ),
        SupportOptionItem(
            title: "Call Center",
            subtitle: "24x7 Customer Service",
            icon: "phone.fill",
            circleColor: Color(red: 0.92, green: 0.99, blue: 0.93),
            iconColor: Color(red: 0.25, green: 0.76, blue: 0.35)
        ),
        SupportOptionItem(
            title: "Email",
            subtitle: "admin@shifty.com",
            icon: "envelope.fill",
            circleColor: Color(red: 0.95, green: 0.92, blue: 0.99), // Soft lavender
            iconColor: Color(red: 0.62, green: 0.28, blue: 0.92)     // Purple envelope
        ),
        SupportOptionItem(
            title: "FAQ",
            subtitle: "+50 Answers",
            icon: "questionmark.circle.fill",
            circleColor: Color(red: 1.00, green: 0.98, blue: 0.91), // Soft cream yellow
            iconColor: Color(red: 1.00, green: 0.80, blue: 0.16)     // Golden yellow
        )
    ]

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(alignment: .leading, spacing: 0) {
                    // Title & Subtitle
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Contact Us")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)

                        Text("Please choose what types of support do you\nneed and let us know.")
                            .font(.system(size: 15))
                            .foregroundColor(.gray)
                            .lineSpacing(4)
                    }
                    .padding(.top, 28)
                    .padding(.bottom, 30)

                    // 2x2 Support Options Grid
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(supportOptions) { item in
                            ContactSupportCard(
                                item: item,
                                borderColor: borderGray
                            ) {
                                handleOptionTap(item)
                            }
                        }
                    }

                    Spacer()

                    // Full-Width Go to Homepage Button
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
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 20)
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert("Contact Us", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section Matching Mockup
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

            // Center: Contact Us Title
            Text("Contact Us")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right: Bell Icon with Gray Clapper & Orange Notification Dot
            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    VStack(spacing: 0) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }

                    // Orange notification dot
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
    private func handleOptionTap(_ item: SupportOptionItem) {
        if item.title == "Email" {
            UIPasteboard.general.string = "admin@shifty.com"
            triggerAlert("Support email admin@shifty.com copied to clipboard!")
        } else {
            triggerAlert("\(item.title) (\(item.subtitle)) selected")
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

// MARK: - 2x2 Support Card Component
struct ContactSupportCard: View {
    let item: SupportOptionItem
    let borderColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                // Soft Circular Icon Badge
                ZStack {
                    Circle()
                        .fill(item.circleColor)
                        .frame(width: 78, height: 78)

                    Image(systemName: item.icon)
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(item.iconColor)
                }
                .padding(.top, 28)
                .padding(.bottom, 24)

                // Title & Subtitle
                VStack(spacing: 6) {
                    Text(item.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.primary)

                    Text(item.subtitle)
                        .font(.system(size: 13.5))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 24)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 198)
            .background(Color.white)
            .cornerRadius(22)
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(borderColor, lineWidth: 1.1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    ShiftyContactUsView()
}
