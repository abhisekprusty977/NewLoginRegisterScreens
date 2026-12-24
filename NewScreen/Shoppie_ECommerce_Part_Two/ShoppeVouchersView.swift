//
//  ShoppeVouchersView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
enum VouchersSegment: String, CaseIterable {
    case activeRewards = "Active Rewards"
    case progress = "Progress"
}

struct ShoppeVoucherItem: Identifiable {
    let id = UUID()
    let header: String
    let title: String
    let subtitle: String
    let iconName: String
    let expiryDate: Date
    let isCollected: Bool

    // MARK: - Dynamic Expiration Logic
    func daysRemaining(from referenceDate: Date = Date()) -> Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: referenceDate)
        let end = calendar.startOfDay(for: expiryDate)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    func isExpired(from referenceDate: Date = Date()) -> Bool {
        daysRemaining(from: referenceDate) < 0
    }

    func isExpiringSoon(from referenceDate: Date = Date()) -> Bool {
        let days = daysRemaining(from: referenceDate)
        return days >= 0 && days <= 3
    }

    func daysLeftText(from referenceDate: Date = Date()) -> String? {
        let days = daysRemaining(from: referenceDate)
        if days < 0 { return "Expired" }
        if days == 0 { return "Expires today" }
        if days == 1 { return "1 day left" }
        if days <= 3 { return "\(days) days left" }
        return nil
    }

    var validUntilLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M.d.yy"
        return "Valid Until \(formatter.string(from: expiryDate))"
    }
}

struct RewardProgressBadge: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let iconName: String
    let progress: Double // 0.0 ... 1.0
}

// MARK: - Main View
struct ShoppeVouchersView: View {
    // Optional navigation callbacks
    var onNotificationsTap: (() -> Void)? = nil
    var onSettingsTap: (() -> Void)? = nil

    // Interactive State
    @State private var selectedSegment: VouchersSegment = .activeRewards
    @State private var showExpiringOnly: Bool = false
    @State private var hasUnreadNotification: Bool = true
    @State private var selectedBottomTab: BottomTab = .profile
    @State private var now: Date = Date()

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 82, 83 & 84 PDFs & video
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)        // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)         // #E5EDFF
    private let pillGray = Color(red: 0.96, green: 0.96, blue: 0.98)         // #F5F5FA
    private let expiringRed = Color(red: 0.89, green: 0.56, blue: 0.56)      // Soft coral border/text
    private let expiringPillBg = Color(red: 0.99, green: 0.83, blue: 0.83)   // Light pink badge bg
    private let expiredGray = Color(red: 0.65, green: 0.66, blue: 0.70)      // Muted expired state
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)      // #202020
    private let textSecondary = Color(red: 0.35, green: 0.35, blue: 0.38)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Sample Vouchers with real relative expiration dates
    @State private var vouchers: [ShoppeVoucherItem] = {
        let cal = Calendar.current
        let today = Date()
        return [
            ShoppeVoucherItem(
                header: "Voucher",
                title: "First Purchase",
                subtitle: "5% off for your next order",
                iconName: "bag.fill",
                expiryDate: cal.date(byAdding: .day, value: 3, to: today) ?? today, // Expiring soon (3 days left)
                isCollected: true
            ),
            ShoppeVoucherItem(
                header: "Voucher",
                title: "Gift From Customer Care",
                subtitle: "15% off your next purchase",
                iconName: "gift.fill",
                expiryDate: cal.date(byAdding: .day, value: 45, to: today) ?? today, // Active
                isCollected: true
            ),
            ShoppeVoucherItem(
                header: "Voucher",
                title: "Loyal Customer",
                subtitle: "10% off your next purchase",
                iconName: "heart.fill",
                expiryDate: cal.date(byAdding: .day, value: 30, to: today) ?? today, // Active
                isCollected: true
            ),
            ShoppeVoucherItem(
                header: "Voucher",
                title: "Holiday Special",
                subtitle: "20% off selected items",
                iconName: "sparkles",
                expiryDate: cal.date(byAdding: .day, value: -2, to: today) ?? today, // Expired
                isCollected: true
            )
        ]
    }()

    // Data: 84 Rewards Progress.pdf
    private let progressBadges: [RewardProgressBadge] = [
        RewardProgressBadge(
            title: "First Purchase",
            description: "Lorem ipsum dolor sit amet,\nconsetetur sadipscing elitr,\nsed diam nonumy eirmod\ntempor invidunt ut labore",
            iconName: "bag.fill",
            progress: 1.0
        ),
        RewardProgressBadge(
            title: "Loyal Customer",
            description: "Lorem ipsum dolor sit amet,\nconsetetur sadipscing elitr,\nsed diam nonumy eirmod\ntempor invidunt ut labore",
            iconName: "heart.fill",
            progress: 0.72
        ),
        RewardProgressBadge(
            title: "Review Maker",
            description: "Lorem ipsum dolor sit amet,\nconsetetur sadipscing elitr,\nsed diam nonumy eirmod\ntempor invidunt ut labore",
            iconName: "star.fill",
            progress: 0.50
        ),
        RewardProgressBadge(
            title: "Big Soul",
            description: "Lorem ipsum dolor sit amet,\nconsetetur sadipscing elitr,\nsed diam nonumy eirmod\ntempor invidunt ut labore",
            iconName: "cloud.fill",
            progress: 0.0
        ),
        RewardProgressBadge(
            title: "T-Shirt Collector",
            description: "Lorem ipsum dolor sit amet,\nconsetetur sadipscing elitr,\nsed diam nonumy eirmod\ntempor invidunt ut labore",
            iconName: "tshirt.fill",
            progress: 0.0
        ),
        RewardProgressBadge(
            title: "10+ Orders",
            description: "Lorem ipsum dolor sit amet,\nconsetetur sadipscing elitr,\nsed diam nonumy eirmod\ntempor invidunt ut labore",
            iconName: "face.smiling.fill",
            progress: 0.25
        )
    ]

    private let progressColumns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    private var displayedVouchers: [ShoppeVoucherItem] {
        if showExpiringOnly {
            return vouchers.filter { $0.isExpiringSoon(from: now) }
        }
        return vouchers
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // 1. Fixed Top Header (Avatar + "Vouchers" + 3 Action Icon Buttons)
                headerBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 16)

                // 2. Segmented Pill Toggle ("Active Rewards" / "Progress")
                segmentedControl
                    .padding(.horizontal, 20)
                    .padding(.bottom, 18)

                // 3. Scrollable Content
                ScrollView(showsIndicators: false) {
                    if selectedSegment == .activeRewards {
                        LazyVStack(spacing: 16) {
                            ForEach(displayedVouchers) { voucher in
                                voucherCard(voucher)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 4)
                        .padding(.bottom, 108)
                    } else {
                        LazyVGrid(columns: progressColumns, spacing: 26) {
                            ForEach(progressBadges) { badge in
                                progressBadgeCell(badge)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 108)
                    }
                }
            }

            // 4. Fixed Bottom Navigation Bar
            bottomTabBar
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onAppear {
            now = Date()
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Top Header Bar
    private var headerBar: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 48, height: 48)
                    .shadow(color: Color.black.opacity(0.10), radius: 5, x: 0, y: 2)

                Group {
                    if UIImage(named: "jfy_1") != nil {
                        Image("jfy_1")
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color(red: 0.90, green: 0.93, blue: 1.00)
                            Image(systemName: "person.fill")
                                .font(.system(size: 20))
                                .foregroundColor(brandBlue)
                        }
                    }
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
            }

            Text("Vouchers")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(textPrimary)

            Spacer()

            HStack(spacing: 10) {
                // Tap voucher icon to filter expiring-soon vouchers
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.22)) {
                        selectedSegment = .activeRewards
                        showExpiringOnly.toggle()
                    }
                } label: {
                    Circle()
                        .fill(showExpiringOnly ? expiringRed : brandBlue)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "ticket")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                        )
                }
                .buttonStyle(.plain)

                // Filter / Notifications Button with blue unread dot
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    hasUnreadNotification = false
                    if let onNotificationsTap {
                        onNotificationsTap()
                    } else {
                        triggerAlert(title: "Notifications", message: "All voucher notifications marked as read.")
                    }
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Circle()
                            .fill(softBlue)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Image(systemName: "line.3.horizontal.decrease")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(brandBlue)
                            )

                        if hasUnreadNotification {
                            Circle()
                                .fill(brandBlue)
                                .frame(width: 9, height: 9)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: 1.5)
                                )
                                .offset(x: 1, y: -1)
                        }
                    }
                }
                .buttonStyle(.plain)

                // Settings Gear Button
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if let onSettingsTap {
                        onSettingsTap()
                    } else {
                        triggerAlert(title: "Settings", message: "Opening voucher preferences.")
                    }
                } label: {
                    Circle()
                        .fill(softBlue)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "gearshape")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(brandBlue)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 2. Segmented Pill Control ("Active Rewards" / "Progress")
    private var segmentedControl: some View {
        HStack(spacing: 12) {
            ForEach(VouchersSegment.allCases, id: \.self) { segment in
                let isSelected = selectedSegment == segment
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedSegment = segment
                    }
                } label: {
                    Text(segment.rawValue)
                        .font(.system(size: 15, weight: isSelected ? .semibold : .medium))
                        .foregroundColor(isSelected ? brandBlue : textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .background(isSelected ? softBlue : pillGray)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 3A. Ticket-Style Voucher Card with Real Expiration States
    private func voucherCard(_ voucher: ShoppeVoucherItem) -> some View {
        let isExpired = voucher.isExpired(from: now)
        let isExpiring = voucher.isExpiringSoon(from: now)

        let accentColor: Color = isExpired ? expiredGray : (isExpiring ? expiringRed : brandBlue)
        let badgeBg: Color = isExpired ? pillGray : (isExpiring ? expiringPillBg : pillGray)
        let iconColor: Color = isExpired ? expiredGray : brandBlue
        let titleColor: Color = isExpired ? expiredGray : textPrimary

        return VStack(spacing: 0) {
            // Top Row: "Voucher" + optional "3 days left" + Date Pill
            HStack(spacing: 8) {
                Text(voucher.header)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(accentColor)

                Spacer()

                if let statusText = voucher.daysLeftText(from: now) {
                    Text(statusText)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(isExpired ? expiredGray : expiringRed)
                }

                Text(voucher.validUntilLabel)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(isExpired ? expiredGray : textPrimary)
                    .padding(.horizontal, 10)
                    .frame(height: 24)
                    .background(badgeBg)
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 10)

            // Middle Notched Perforation Divider
            HStack(spacing: 0) {
                Circle()
                    .fill(Color.white)
                    .frame(width: 16, height: 16)
                    .overlay(
                        Circle()
                            .stroke(accentColor, lineWidth: 1.2)
                    )
                    .offset(x: -8)

                Rectangle()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .foregroundColor(accentColor.opacity(0.6))
                    .frame(height: 1)

                Circle()
                    .fill(Color.white)
                    .frame(width: 16, height: 16)
                    .overlay(
                        Circle()
                            .stroke(accentColor, lineWidth: 1.2)
                    )
                    .offset(x: 8)
            }

            // Bottom Row: Icon + Title + Subtitle + Action Button
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: voucher.iconName)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(iconColor)

                        Text(voucher.title)
                            .font(.system(size: 16.5, weight: .bold))
                            .foregroundColor(titleColor)
                            .lineLimit(1)
                    }

                    Text(voucher.subtitle)
                        .font(.system(size: 12.5))
                        .foregroundColor(titleColor)
                }

                Spacer()

                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    triggerAlert(
                        title: voucher.title,
                        message: "\(voucher.subtitle) — ready to apply at checkout."
                    )
                } label: {
                    Text(isExpired ? "Expired" : "Collected")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 88, height: 32)
                        .background(isExpired ? expiredGray : brandBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .disabled(isExpired)
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 14)
        }
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(accentColor, lineWidth: 1.2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .opacity(isExpired ? 0.78 : 1.0)
    }

    // MARK: - 3B. Circular Progress Badge Cell (84 Rewards Progress.pdf)
    private func progressBadgeCell(_ badge: RewardProgressBadge) -> some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 72, height: 72)
                    .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)

                Circle()
                    .stroke(softBlue, lineWidth: 5)
                    .frame(width: 64, height: 64)

                Circle()
                    .trim(from: 0, to: badge.progress)
                    .stroke(brandBlue, style: StrokeStyle(lineWidth: 5, lineCap: .butt))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 64, height: 64)

                Circle()
                    .fill(Color.white)
                    .frame(width: 52, height: 52)
                    .overlay(
                        Circle()
                            .stroke(brandBlue.opacity(0.85), lineWidth: 1.2)
                    )

                Image(systemName: badge.iconName)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(brandBlue)
            }

            Text(badge.title)
                .font(.system(size: 14.5, weight: .bold))
                .foregroundColor(textPrimary)
                .multilineTextAlignment(.center)

            Text(badge.description)
                .font(.system(size: 10.5))
                .foregroundColor(textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
        }
    }

    // MARK: - 4. Bottom Tab Bar
    private var bottomTabBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(dividerColor)
                .frame(height: 0.8)

            HStack {
                tabBarItem(icon: "house", tab: .home)
                Spacer()
                tabBarItem(icon: "heart", tab: .wishlist)
                Spacer()
                tabBarItem(icon: "list.bullet.rectangle.portrait", tab: .orders)
                Spacer()
                tabBarItem(icon: "bag", tab: .cart)
                Spacer()
                tabBarItem(icon: "person", tab: .profile)
            }
            .padding(.horizontal, 28)
            .padding(.top, 12)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity)
            .background(Color.white)
        }
        .background(Color.white.ignoresSafeArea(edges: .bottom))
    }

    private func tabBarItem(icon: String, tab: BottomTab) -> some View {
        let isSelected = selectedBottomTab == tab
        return Button {
            selectedBottomTab = tab
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? textPrimary : brandBlue)

                Capsule()
                    .fill(isSelected ? textPrimary : .clear)
                    .frame(width: 10, height: 3)
            }
        }
        .buttonStyle(.plain)
    }

    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ShoppeVouchersView()
    }
}
