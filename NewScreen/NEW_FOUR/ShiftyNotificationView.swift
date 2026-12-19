//
//  ShiftyNotificationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

//
//  ScreenThirtyFour.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Notification Type
enum ShiftyNotificationType {
    case reminder
    case message
    case orderConfirmed
    case summerOffer

    var icon: String {
        switch self {
        case .reminder:
            return "calendar.badge.clock"
        case .message:
            return "person.fill"
        case .orderConfirmed:
            return "checkmark.seal.fill"
        case .summerOffer:
            return "tag.fill"
        }
    }

    var iconColor: Color {
        switch self {
        case .reminder:
            return Color(red: 1.00, green: 0.44, blue: 0.14) // Orange
        case .message:
            return Color(red: 0.36, green: 0.54, blue: 0.88) // Soft Blue
        case .orderConfirmed:
            return Color(red: 0.25, green: 0.76, blue: 0.35) // Green
        case .summerOffer:
            return Color(red: 0.98, green: 0.65, blue: 0.08) // Amber
        }
    }

    var backgroundColor: Color {
        switch self {
        case .reminder:
            return Color(red: 1.00, green: 0.94, blue: 0.90)
        case .message:
            return Color(red: 0.42, green: 0.58, blue: 0.90)
        case .orderConfirmed:
            return Color(red: 0.92, green: 0.99, blue: 0.93)
        case .summerOffer:
            return Color(red: 1.00, green: 0.97, blue: 0.89)
        }
    }
}

// MARK: - Notification Item Model
struct ShiftyNotificationItem: Identifiable {
    let id = UUID()
    let type: ShiftyNotificationType
    let title: String
    let message: String
    let timeAgo: String
    var isUnread: Bool
}

// MARK: - Main View
struct ShiftyNotificationView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var selectedBottomTab: Int = 0 // Home tab active
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Sample notifications matched verbatim to Notification.pdf
    @State private var notifications: [ShiftyNotificationItem] = [
        ShiftyNotificationItem(
            type: .reminder,
            title: "Reminder",
            message: "House Shifting - #2F33J scheduled\nTomorrow.",
            timeAgo: "13min",
            isUnread: true
        ),
        ShiftyNotificationItem(
            type: .message,
            title: "You have a new Message",
            message: "\"Hey! I looked your problem and it's\nfixed now. can you confirm?\"",
            timeAgo: "1 hr",
            isUnread: true
        ),
        ShiftyNotificationItem(
            type: .orderConfirmed,
            title: "Order Confirmed",
            message: "Your Vehicle - Mini Van Order is\nsuccessfully placed.",
            timeAgo: "1 hr",
            isUnread: false
        ),
        ShiftyNotificationItem(
            type: .summerOffer,
            title: "Summer Offer",
            message: "49% off on House Painting service\nuntill November 23rd.",
            timeAgo: "1 hr",
            isUnread: false
        )
    ]

    // Color Palette matched to previous Shifty screens
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.97, green: 0.97, blue: 0.98)

    var body: some View {
        ZStack(alignment: .bottom) {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    // Section Header: "Today" + Mark all read
                    HStack {
                        Text("Today")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundColor(.primary)

                        Spacer()

                        Button {
                            markAllAsRead()
                        } label: {
                            Text("Mark all read")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(accentOrange)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 16)

                    // Notification Cards List
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 14) {
                            ForEach($notifications) { $item in
                                NotificationRowCard(
                                    item: item,
                                    accentOrange: accentOrange
                                ) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        item.isUnread = false
                                    }
                                    triggerAlert("\(item.title): \(item.message.replacingOccurrences(of: "\n", with: " "))")
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 6)
                        .padding(.bottom, 120) // Space for custom curved bottom tab bar
                    }
                    .background(sheetBackground)
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }

            // 3. Custom Curved Dark Bottom Tab Bar (Home Elevated)
            CurvedDashboardTabBar(
                selectedTab: $selectedBottomTab,
                accentOrange: accentOrange,
                barColor: darkBarColor
            )
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .alert("Notification", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section Matching Mockup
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

            // Center: Notification Title
            Text("Notification")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right: Bell Icon with Gray Clapper & Orange Notification Dot
            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    ZStack(alignment: .bottom) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)

                        // Subtle gray clapper matching the screenshot
                        Circle()
                            .fill(Color.gray.opacity(0.75))
                            .frame(width: 5, height: 5)
                            .offset(y: 1)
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
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .background(darkBarColor)
        .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
    }

    // MARK: - Helpers
    private func markAllAsRead() {
        withAnimation(.easeInOut(duration: 0.2)) {
            for index in notifications.indices {
                notifications[index].isUnread = false
            }
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Notification Row Card
struct NotificationRowCard: View {
    let item: ShiftyNotificationItem
    let accentOrange: Color
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 14) {
                // Left Icon / Avatar Badge
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(item.type.backgroundColor)
                        .frame(width: 54, height: 54)

                    // For "You have a new Message", replace with Image("SenderAvatar") once added to Assets.xcassets
                    Image(systemName: item.type.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(item.type == .message ? .white : item.type.iconColor)
                }

                // Title, Message & Timestamp
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .top, spacing: 8) {
                        Text(item.title)
                            .font(.system(size: 15.5, weight: .bold))
                            .foregroundColor(.primary)
                            .lineLimit(1)

                        Spacer()

                        HStack(spacing: 6) {
                            Text(item.timeAgo)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.gray)

                            if item.isUnread {
                                Circle()
                                    .fill(accentOrange)
                                    .frame(width: 7, height: 7)
                            }
                        }
                    }

                    Text(item.message)
                        .font(.system(size: 13.5))
                        .foregroundColor(.gray)
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        item.isUnread ? accentOrange.opacity(0.22) : Color.gray.opacity(0.10),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    ShiftyNotificationView()
}
