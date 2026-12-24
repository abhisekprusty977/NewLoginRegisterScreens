//
//  ShoppeProfileView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

struct ShoppeProfileStory: Identifiable {
    let id = UUID()
    let imageName: String
    let isLive: Bool
    let fallbackColor: Color
}

struct ShoppeRecentlyViewedItem: Identifiable {
    let id = UUID()
    let imageName: String
    let fallbackSymbol: String
    let tint: Color
}

struct ShoppeProfileView: View {
    // Configurable user details (defaults match 13 Profile.pdf)
    var userName: String = "Romina"
    var avatarImageName: String = "profss"

    // Optional navigation callbacks
    var onMyActivityTap: (() -> Void)? = nil
    var onAnnouncementTap: (() -> Void)? = nil
    var onOrderStatusTap: ((OrderTab) -> Void)? = nil
    var onStoryTap: ((ShoppeProfileStory) -> Void)? = nil

    // Interactive State
    @State private var selectedOrderTab: OrderTab = .toReceive
    @State private var selectedBottomTab: BottomTab = .profile
    @State private var hasUnreadNotification: Bool = true
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum OrderTab: String, CaseIterable {
        case toPay = "To Pay"
        case toReceive = "To Recieve"
        case toReview = "To Review"
    }

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Mock Data (matches 13 Profile.pdf)
    private let recentlyViewed: [ShoppeRecentlyViewedItem] = [
        ShoppeRecentlyViewedItem(imageName: "t1", fallbackSymbol: "figure.dress.line.vertical.figure", tint: Color(red: 0.98, green: 0.85, blue: 0.88)),
        ShoppeRecentlyViewedItem(imageName: "t2", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.92, green: 0.94, blue: 0.98)),
        ShoppeRecentlyViewedItem(imageName: "t3", fallbackSymbol: "bag.fill", tint: Color(red: 0.90, green: 0.95, blue: 0.92)),
        ShoppeRecentlyViewedItem(imageName: "t4", fallbackSymbol: "figure.walk", tint: Color(red: 0.96, green: 0.91, blue: 0.86)),
        ShoppeRecentlyViewedItem(imageName: "t5", fallbackSymbol: "figure.run", tint: Color(red: 0.91, green: 0.91, blue: 0.93))
    ]

    private let stories: [ShoppeProfileStory] = [
        ShoppeProfileStory(imageName: "story_1", isLive: true, fallbackColor: Color(red: 0.05, green: 0.43, blue: 0.89)),
        ShoppeProfileStory(imageName: "story_2", isLive: false, fallbackColor: Color(red: 0.96, green: 0.68, blue: 0.72)),
        ShoppeProfileStory(imageName: "story_3", isLive: false, fallbackColor: Color(red: 0.42, green: 0.82, blue: 0.91)),
        ShoppeProfileStory(imageName: "story_2", isLive: false, fallbackColor: Color(red: 0.97, green: 0.72, blue: 0.06))
    ]

    // Exact Palette matched to 13 Profile.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let announcementBg = Color(red: 0.97, green: 0.97, blue: 0.97)// #F7F7F7
    private let liveGreen = Color(red: 0.03, green: 0.77, blue: 0.06)     // #08C510
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.35, green: 0.35, blue: 0.35)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Header Bar
                topHeaderBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 12)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Greeting ("Hello, Romina!")
                        Text("Hello, \(userName)!")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 6)

                        // 3. Announcement Card
                        announcementCard
                            .padding(.horizontal, 20)
                            .padding(.top, 16)

                        // 4. Recently Viewed Section
                        Text("Recently viewed")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 22)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(recentlyViewed) { item in
                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        triggerAlert(title: "Recently Viewed", message: "Opening recently viewed item.")
                                    } label: {
                                        ZStack {
                                            Circle()
                                                .fill(Color.white)
                                                .frame(width: 62, height: 62)
                                                .shadow(color: Color.black.opacity(0.09), radius: 7, x: 0, y: 3)

                                            Group {
                                                if UIImage(named: item.imageName) != nil {
                                                    Image(item.imageName)
                                                        .resizable()
                                                        .scaledToFill()
                                                } else {
                                                    ZStack {
                                                        item.tint
                                                        Image(systemName: item.fallbackSymbol)
                                                            .font(.system(size: 22))
                                                            .foregroundColor(textPrimary.opacity(0.65))
                                                    }
                                                }
                                            }
                                            .frame(width: 52, height: 52)
                                            .clipShape(Circle())
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                        }

                        // 5. My Orders Section
                        Text("My Orders")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 14)

                        HStack(spacing: 10) {
                            ForEach(OrderTab.allCases, id: \.self) { tab in
                                orderStatusPill(tab)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)

                        // MARK: - 6. Stories Section (Exact Prototype Match)
                        Text("Stories")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 26)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(stories) { story in
                                    storyCard(story)
                                }
                            }
                            .padding(.leading, 20)
                            .padding(.trailing, 20)
                            .padding(.top, 12)
                            .padding(.bottom, 106)
                        }
                    }
                }
            }

            // 7. Bottom Navigation Bar
            bottomTabBar
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Top Header Bar
    private var topHeaderBar: some View {
        HStack(spacing: 12) {
            // Circular Profile Avatar with White Ring
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 46, height: 46)
                    .shadow(color: Color.black.opacity(0.10), radius: 6, x: 0, y: 2)

                Group {
                    if UIImage(named: avatarImageName) != nil {
                        Image(avatarImageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color(red: 0.98, green: 0.72, blue: 0.80)
                            Image(systemName: "person.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                        }
                    }
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
            }

            // "My Activity" Royal-Blue Pill Button
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                if let onMyActivityTap {
                    onMyActivityTap()
                } else {
                    triggerAlert(title: "My Activity", message: "Viewing your recent activity and stats.")
                }
            } label: {
                Text("My Activity")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .frame(height: 36)
                    .background(brandBlue)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Spacer()

            // Quick Action Icons
            HStack(spacing: 10) {
                headerIconButton(systemName: "slider.vertical.3", hasBadge: false) {
                    triggerAlert(title: "Vouchers", message: "Open your available vouchers and cards.")
                }

                headerIconButton(systemName: "ellipsis.message", hasBadge: hasUnreadNotification) {
                    hasUnreadNotification = false
                    triggerAlert(title: "Notifications", message: "You're all caught up on notifications.")
                }

                headerIconButton(systemName: "gearshape", hasBadge: false) {
                    triggerAlert(title: "Settings", message: "Opening account settings.")
                }
            }
        }
    }

    private func headerIconButton(systemName: String, hasBadge: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(softBlue)
                    .frame(width: 36, height: 36)

                Image(systemName: systemName)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(brandBlue)
                    .frame(width: 36, height: 36)

                if hasBadge {
                    Circle()
                        .fill(brandBlue)
                        .frame(width: 9, height: 9)
                        .offset(x: -1, y: 1)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - 3. Announcement Card
    private var announcementCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Announcement")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(textPrimary)

                Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit.\nMaecenas hendrerit luctus libero ac vulputate.")
                    .font(.system(size: 10.5, weight: .regular))
                    .foregroundColor(textSecondary)
                    .lineSpacing(2)
                    .lineLimit(2)
            }

            Spacer()

            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                if let onAnnouncementTap {
                    onAnnouncementTap()
                } else {
                    triggerAlert(title: "Announcement", message: "Opening full announcement details.")
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(brandBlue)
                        .frame(width: 30, height: 30)

                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(announcementBg)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - 5. Order Status Pill
    private func orderStatusPill(_ tab: OrderTab) -> some View {
        let isSelected = selectedOrderTab == tab
        let showGreenDot = tab == .toReceive

        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedOrderTab = tab
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onOrderStatusTap?(tab)
        } label: {
            ZStack(alignment: .topTrailing) {
                Text(tab.rawValue)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(brandBlue)
                    .padding(.horizontal, 20)
                    .frame(height: 36)
                    .background(isSelected ? softBlue.opacity(0.95) : softBlue.opacity(0.70))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(isSelected ? brandBlue.opacity(0.35) : .clear, lineWidth: 1)
                    )

                if showGreenDot {
                    Circle()
                        .fill(liveGreen)
                        .frame(width: 11, height: 11)
                        .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                        .offset(x: -2, y: -2)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - 6. Story Card (Locked 104×175 Equal Height & Corner Radius)
    private func storyCard(_ story: ShoppeProfileStory) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onStoryTap {
                onStoryTap(story)
            } else {
                triggerAlert(
                    title: story.isLive ? "Live Story" : "Story",
                    message: story.isLive ? "Joining live shopping stream." : "Playing story preview."
                )
            }
        } label: {
            Rectangle()
                .fill(story.fallbackColor)
                .frame(width: 104, height: 175)
                .overlay(alignment: .top) {
                    if UIImage(named: story.imageName) != nil {
                        Image(story.imageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 32, weight: .light))
                            .foregroundColor(.white.opacity(0.35))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .clipped()
                .overlay {
                    // Centered Translucent Play Button
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.45))
                            .frame(width: 30, height: 30)

                        Image(systemName: "play.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                            .offset(x: 1)
                    }
                }
                .overlay(alignment: .topLeading) {
                    // Top-Left "Live" Badge
                    if story.isLive {
                        Text("Live")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(liveGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .padding(6)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 7. Bottom Tab Bar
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
            .background(Color.white)
        }
        .ignoresSafeArea(edges: .bottom)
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
        ShoppeProfileView()
    }
}
