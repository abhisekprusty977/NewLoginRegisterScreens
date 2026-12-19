//
//  ShiftyProfileView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ShiftyProfileView: View {
    @State private var selectedBottomTab: Int = 3 // Profile tab active
    @State private var pushNotificationsEnabled: Bool = true
    @State private var promotionalNotificationsEnabled: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.97, green: 0.97, blue: 0.98)

    var body: some View {
        ZStack(alignment: .bottom) {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Header (Matches ShiftyOffersView)
                headerSection

                // 2. White Rounded Content Sheet
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        // User Profile Header Card
                        profileUserCard
                            .padding(.top, 20)

                        // GENERAL Section
                        generalSection

                        // NOTIFICATIONS Section
                        notificationsSection

                        // MORE Section
                        moreSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 120) // Space for custom bottom tab bar
                }
                .background(sheetBackground)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }

            // 3. Custom Curved Dark Bottom Tab Bar (Profile Elevated)
            CurvedProfileTabBar(
                selectedTab: $selectedBottomTab,
                accentOrange: accentOrange,
                barColor: darkBarColor
            )
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .alert("Profile", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section
    private var headerSection: some View {
        HStack {
            // Left: 2x2 Grid Icon (Top-right square dimmed gray)
            Button {
                triggerAlert("Menu grid tapped")
            } label: {
                VStack(spacing: 4) {
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white)
                            .frame(width: 9, height: 9)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.45))
                            .frame(width: 9, height: 9)
                    }
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white)
                            .frame(width: 9, height: 9)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white)
                            .frame(width: 9, height: 9)
                    }
                }
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer()

            // Center: Profile Title
            Text("Profile")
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
                        .frame(width: 7, height: 7)
                        .offset(x: 3, y: -3)
                }
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .background(darkBarColor)
    }

    // MARK: - 2. User Profile Card
    private var profileUserCard: some View {
        HStack(spacing: 14) {
            // Avatar Placeholder (Replace with Image("UserAvatar") if added to Assets.xcassets)
            ZStack {
                Circle()
                    .fill(accentOrange.opacity(0.14))
                    .frame(width: 58, height: 58)

                Text("HT")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(accentOrange)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Hannah Turin")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.primary)

                Text("hannae.thurin@email.com")
                    .font(.system(size: 13.5))
                    .foregroundColor(.gray)
            }

            Spacer()

            Button {
                triggerAlert("Edit profile tapped")
            } label: {
                Text("Edit")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(accentOrange)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(accentOrange.opacity(0.12))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
    }

    // MARK: - 3. GENERAL Section
    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeaderTitle("GENERAL")

            VStack(spacing: 0) {
                ProfileNavigationRow(
                    icon: "creditcard.fill",
                    iconBackground: Color(red: 1.00, green: 0.94, blue: 0.90),
                    iconColor: accentOrange,
                    title: "Payment Methods",
                    subtitle: "Add your credit & debit cards"
                ) {
                    triggerAlert("Payment Methods tapped")
                }

                rowDivider

                ProfileNavigationRow(
                    icon: "mappin.and.ellipse",
                    iconBackground: Color(red: 0.91, green: 0.96, blue: 1.00),
                    iconColor: Color(red: 0.14, green: 0.58, blue: 0.96),
                    title: "Locations",
                    subtitle: "Add your home & work locations"
                ) {
                    triggerAlert("Locations tapped")
                }

                rowDivider

                ProfileNavigationRow(
                    icon: "person.2.fill",
                    iconBackground: Color(red: 0.95, green: 0.92, blue: 1.00),
                    iconColor: Color(red: 0.56, green: 0.36, blue: 0.96),
                    title: "Add Social Account",
                    subtitle: "Add Facebook, Instagram, Twitter etc"
                ) {
                    triggerAlert("Add Social Account tapped")
                }

                rowDivider

                ProfileNavigationRow(
                    icon: "gift.fill",
                    iconBackground: Color(red: 0.92, green: 0.99, blue: 0.93),
                    iconColor: Color(red: 0.25, green: 0.76, blue: 0.35),
                    title: "Refer to Friends",
                    subtitle: "Get $10 for reffering friends"
                ) {
                    triggerAlert("Refer to Friends tapped")
                }
            }
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
        }
    }

    // MARK: - 4. NOTIFICATIONS Section
    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeaderTitle("NOTIFICATIONS")

            VStack(spacing: 0) {
                ProfileToggleRow(
                    icon: "bell.badge.fill",
                    iconBackground: Color(red: 1.00, green: 0.94, blue: 0.90),
                    iconColor: accentOrange,
                    title: "Push Notifications",
                    subtitle: "For daily update and others.",
                    isOn: $pushNotificationsEnabled,
                    tintColor: accentOrange
                )

                rowDivider

                ProfileToggleRow(
                    icon: "megaphone.fill",
                    iconBackground: Color(red: 0.91, green: 0.96, blue: 1.00),
                    iconColor: Color(red: 0.14, green: 0.58, blue: 0.96),
                    title: "Promotional Notifications",
                    subtitle: "New Campaign & Offers",
                    isOn: $promotionalNotificationsEnabled,
                    tintColor: accentOrange
                )
            }
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
        }
    }

    // MARK: - 5. MORE Section
    private var moreSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeaderTitle("MORE")

            VStack(spacing: 0) {
                ProfileNavigationRow(
                    icon: "phone.fill",
                    iconBackground: Color(red: 0.92, green: 0.99, blue: 0.93),
                    iconColor: Color(red: 0.25, green: 0.76, blue: 0.35),
                    title: "Contact Us",
                    subtitle: "For more information"
                ) {
                    triggerAlert("Contact Us tapped")
                }

                rowDivider

                Button {
                    triggerAlert("Logged out successfully")
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(red: 1.00, green: 0.92, blue: 0.92))
                                .frame(width: 42, height: 42)

                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(Color(red: 0.92, green: 0.26, blue: 0.21))
                        }

                        Text("Logout")
                            .font(.system(size: 15.5, weight: .semibold))
                            .foregroundColor(Color(red: 0.92, green: 0.26, blue: 0.21))

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.gray.opacity(0.6))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
        }
    }

    // MARK: - Helpers
    private func sectionHeaderTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12.5, weight: .bold))
            .foregroundColor(.gray)
            .tracking(0.8)
            .padding(.leading, 6)
    }

    private var rowDivider: some View {
        Divider()
            .background(Color.gray.opacity(0.16))
            .padding(.leading, 72)
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Reusable Navigation Row
struct ProfileNavigationRow: View {
    let icon: String
    let iconBackground: Color
    let iconColor: Color
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(iconBackground)
                        .frame(width: 42, height: 42)

                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(iconColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15.5, weight: .semibold))
                        .foregroundColor(.primary)

                    Text(subtitle)
                        .font(.system(size: 12.5))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.gray.opacity(0.6))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Reusable Toggle Row
struct ProfileToggleRow: View {
    let icon: String
    let iconBackground: Color
    let iconColor: Color
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    let tintColor: Color

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(iconBackground)
                    .frame(width: 42, height: 42)

                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(iconColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(.primary)

                Text(subtitle)
                    .font(.system(size: 12.5))
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(tintColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Custom Curved Dark Bottom Tab Bar (Profile Elevated)
struct CurvedProfileTabBar: View {
    @Binding var selectedTab: Int
    let accentOrange: Color
    let barColor: Color

    var body: some View {
        ZStack(alignment: .top) {
            // Dark Bar Body
            Rectangle()
                .fill(barColor)
                .frame(height: 82)
                .overlay(
                    HStack(spacing: 0) {
                        // Home Tab
                        tabButton(index: 0, icon: "house.fill")

                        // History Tab
                        tabButton(index: 1, icon: "doc.text.fill")

                        // Offers / Ticket Tab
                        tabButton(index: 2, icon: "ticket.fill")

                        // Profile Elevated Placeholder Slot
                        VStack(spacing: 4) {
                            Spacer()
                            Text("Profile")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(selectedTab == 3 ? .white : .gray)
                                .padding(.bottom, 18)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedTab = 3
                        }
                    }
                )

            // Elevated White Profile Circle
            HStack(spacing: 0) {
                Spacer().frame(maxWidth: .infinity)
                Spacer().frame(maxWidth: .infinity)
                Spacer().frame(maxWidth: .infinity)

                Button {
                    selectedTab = 3
                } label: {
                    ZStack {
                        Circle()
                            .fill(barColor)
                            .frame(width: 72, height: 72)

                        Circle()
                            .fill(Color.white)
                            .frame(width: 56, height: 56)
                            .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)

                        Image(systemName: "person.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(accentOrange)
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
            .offset(y: -26)
        }
    }

    private func tabButton(index: Int, icon: String) -> some View {
        Button {
            selectedTab = index
        } label: {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(selectedTab == index ? accentOrange : .white.opacity(0.85))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, 14)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    ShiftyProfileView()
}
