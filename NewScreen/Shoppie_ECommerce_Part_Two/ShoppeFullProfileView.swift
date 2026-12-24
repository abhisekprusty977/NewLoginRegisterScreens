//
//  ShoppeFullProfileView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI
internal import Combine

// MARK: - Models
struct ShoppeFullRecentlyViewed: Identifiable {
    let id = UUID()
    let imageName: String
    let fallbackSymbol: String
    let tint: Color
}

struct ShoppeFullStory: Identifiable {
    let id = UUID()
    let imageName: String
    let isLive: Bool
    let fallbackColor: Color
}

struct ShoppeProductItem: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let price: String
    let badgeText: String?
    let fallbackColor: Color
}

struct ShoppePopularItem: Identifiable {
    let id = UUID()
    let imageName: String
    let likes: String
    let tag: String
    let fallbackColor: Color
}

struct ShoppeCategoryCard: Identifiable {
    let id = UUID()
    let title: String
    let count: String
    let images: [String]
    let fallbackColors: [Color]
}

// MARK: - Main View
struct ShoppeFullProfileView: View {
    // Configurable user details
    var userName: String = "Romina"
    var avatarImageName: String = "profss"

    // Optional Navigation Callbacks
    var onMyActivityTap: (() -> Void)? = nil
    var onAnnouncementTap: (() -> Void)? = nil
    var onSeeAllTap: ((String) -> Void)? = nil
    var onProductTap: ((ShoppeProductItem) -> Void)? = nil
    var onOrderStatusTap: ((OrderTab) -> Void)? = nil

    // Interactive State
    @State private var selectedOrderTab: OrderTab = .toReceive
    @State private var selectedBottomTab: BottomTab = .profile
    @State private var hasUnreadNotification: Bool = true
    @State private var flashSaleSeconds: Int = (0 * 3600) + (36 * 60) + 58 // 00:36:58

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    enum OrderTab: String, CaseIterable {
        case toPay = "To Pay"
        case toReceive = "To Recieve"
        case toReview = "To Review"
    }

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 14 Full Profile.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let announcementBg = Color(red: 0.97, green: 0.97, blue: 0.97)// #F7F7F7
    private let liveGreen = Color(red: 0.03, green: 0.77, blue: 0.06)     // #08C510
    private let flashPink = Color(red: 0.97, green: 0.07, blue: 0.35)     // #F81159
    private let flashTimerBg = Color(red: 1.00, green: 0.92, blue: 0.93)  // #FFEBEF
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.35, green: 0.35, blue: 0.35)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Mock Data
    private let recentlyViewed: [ShoppeFullRecentlyViewed] = [
        ShoppeFullRecentlyViewed(imageName: "t1", fallbackSymbol: "figure.dress.line.vertical.figure", tint: Color(red: 0.98, green: 0.85, blue: 0.88)),
        ShoppeFullRecentlyViewed(imageName: "t2", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.92, green: 0.94, blue: 0.98)),
        ShoppeFullRecentlyViewed(imageName: "t3", fallbackSymbol: "bag.fill", tint: Color(red: 0.90, green: 0.95, blue: 0.92)),
        ShoppeFullRecentlyViewed(imageName: "t4", fallbackSymbol: "figure.walk", tint: Color(red: 0.96, green: 0.91, blue: 0.86)),
        ShoppeFullRecentlyViewed(imageName: "t5", fallbackSymbol: "figure.run", tint: Color(red: 0.91, green: 0.91, blue: 0.93))
    ]

    private let stories: [ShoppeFullStory] = [
        ShoppeFullStory(imageName: "story_1", isLive: true, fallbackColor: Color(red: 0.05, green: 0.43, blue: 0.89)),
        ShoppeFullStory(imageName: "story_2", isLive: false, fallbackColor: Color(red: 0.96, green: 0.68, blue: 0.72)),
        ShoppeFullStory(imageName: "story_3", isLive: false, fallbackColor: Color(red: 0.42, green: 0.82, blue: 0.91)),
        ShoppeFullStory(imageName: "story_2", isLive: false, fallbackColor: Color(red: 0.97, green: 0.72, blue: 0.06))
    ]

    private let newItems: [ShoppeProductItem] = [
        ShoppeProductItem(imageName: "new_1", title: "Lorem ipsum dolor sit amet consectetur.", price: "$32,00", badgeText: nil, fallbackColor: Color(red: 0.95, green: 0.82, blue: 0.85)),
        ShoppeProductItem(imageName: "new_2", title: "Lorem ipsum dolor sit amet consectetur.", price: "$21,00", badgeText: nil, fallbackColor: Color(red: 0.88, green: 0.92, blue: 0.97)),
        ShoppeProductItem(imageName: "new_3", title: "Lorem ipsum dolor sit amet consectetur.", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.98, green: 0.90, blue: 0.78))
    ]

    private let popularItems: [ShoppePopularItem] = [
        ShoppePopularItem(imageName: "pop_1", likes: "1780", tag: "New", fallbackColor: Color(red: 0.98, green: 0.84, blue: 0.88)),
        ShoppePopularItem(imageName: "pop_2", likes: "1780", tag: "Sale", fallbackColor: Color(red: 0.90, green: 0.94, blue: 0.99)),
        ShoppePopularItem(imageName: "pop_1", likes: "1780", tag: "Hot", fallbackColor: Color(red: 0.97, green: 0.88, blue: 0.78)),
        ShoppePopularItem(imageName: "new_3", likes: "1780", tag: "New", fallbackColor: Color(red: 0.89, green: 0.96, blue: 0.91))
    ]

    private let categories: [ShoppeCategoryCard] = [
        ShoppeCategoryCard(
            title: "Clothing", count: "109",
            images: ["cat_cloth_1", "cat_cloth_2", "cat_cloth_3", "cat_cloth_4"],
            fallbackColors: [Color(red: 0.96, green: 0.86, blue: 0.88), Color(red: 0.88, green: 0.92, blue: 0.98), Color(red: 0.98, green: 0.91, blue: 0.82), Color(red: 0.90, green: 0.96, blue: 0.92)]
        ),
        ShoppeCategoryCard(
            title: "Shoes", count: "530",
            images: ["cat_shoe_1", "cat_shoe_2", "cat_shoe_3", "cat_shoe_4"],
            fallbackColors: [Color(red: 0.92, green: 0.92, blue: 0.96), Color(red: 0.98, green: 0.88, blue: 0.86), Color(red: 0.88, green: 0.94, blue: 0.96), Color(red: 0.96, green: 0.93, blue: 0.86)]
        ),
        ShoppeCategoryCard(
            title: "Bags", count: "87",
            images: ["cat_bag_1", "cat_bag_2", "cat_bag_3", "cat_bag_4"],
            fallbackColors: [Color(red: 0.98, green: 0.86, blue: 0.84), Color(red: 0.90, green: 0.91, blue: 0.97), Color(red: 0.94, green: 0.96, blue: 0.88), Color(red: 0.96, green: 0.88, blue: 0.94)]
        ),
        ShoppeCategoryCard(
            title: "Lingerie", count: "218",
            images: ["cat_ling_1", "cat_ling_2", "cat_ling_3", "cat_ling_4"],
            fallbackColors: [Color(red: 0.99, green: 0.86, blue: 0.90), Color(red: 0.93, green: 0.90, blue: 0.98), Color(red: 0.98, green: 0.90, blue: 0.86), Color(red: 0.91, green: 0.95, blue: 0.96)]
        )
    ]

    private let flashSaleItems: [ShoppeProductItem] = [
        ShoppeProductItem(imageName: "flash_1", title: "Flash Item 1", price: "$19,00", badgeText: "-20%", fallbackColor: Color(red: 0.93, green: 0.72, blue: 0.76)),
        ShoppeProductItem(imageName: "flash_2", title: "Flash Item 2", price: "$24,00", badgeText: "-20%", fallbackColor: Color(red: 1.00, green: 0.75, blue: 0.82)),
        ShoppeProductItem(imageName: "flash_3", title: "Flash Item 3", price: "$29,00", badgeText: "-20%", fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.22)),
        ShoppeProductItem(imageName: "flash_4", title: "Flash Item 4", price: "$16,00", badgeText: "-20%", fallbackColor: Color(red: 0.90, green: 0.90, blue: 0.92)),
        ShoppeProductItem(imageName: "flash_5", title: "Flash Item 5", price: "$22,00", badgeText: "-20%", fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)),
        ShoppeProductItem(imageName: "flash_6", title: "Flash Item 6", price: "$18,00", badgeText: "-20%", fallbackColor: Color(red: 0.62, green: 0.28, blue: 0.76))
    ]

    private let topProducts: [ShoppeFullRecentlyViewed] = [
        ShoppeFullRecentlyViewed(imageName: "top_1", fallbackSymbol: "bag.fill", tint: Color(red: 0.96, green: 0.88, blue: 0.88)),
        ShoppeFullRecentlyViewed(imageName: "top_2", fallbackSymbol: "clock.fill", tint: Color(red: 0.90, green: 0.93, blue: 0.98)),
        ShoppeFullRecentlyViewed(imageName: "top_3", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.92, green: 0.96, blue: 0.92)),
        ShoppeFullRecentlyViewed(imageName: "top_4", fallbackSymbol: "shoeprints.fill", tint: Color(red: 0.98, green: 0.92, blue: 0.82)),
        ShoppeFullRecentlyViewed(imageName: "top_5", fallbackSymbol: "eyeglasses", tint: Color(red: 0.94, green: 0.91, blue: 0.96))
    ]

    private let justForYouItems: [ShoppeProductItem] = [
        ShoppeProductItem(imageName: "jfy_1", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.95, green: 0.86, blue: 0.88)),
        ShoppeProductItem(imageName: "jfy_2", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.96, green: 0.90, blue: 0.84)),
        ShoppeProductItem(imageName: "jfy_3", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.88, green: 0.93, blue: 0.98)),
        ShoppeProductItem(imageName: "jfy_4", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.92, green: 0.88, blue: 0.96)),
        ShoppeProductItem(imageName: "jfy_5", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.88, green: 0.93, blue: 0.98)),
        ShoppeProductItem(imageName: "jfy_6", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.92, green: 0.88, blue: 0.96))
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Fixed Top Header Bar
                topHeaderBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 12)

                // 2. Full Scrollable Profile Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Greeting
                        Text("Hello, \(userName)!")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 6)

                        // Announcement
                        announcementCard
                            .padding(.horizontal, 20)
                            .padding(.top, 16)

                        // Recently Viewed
                        Text("Recently viewed")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 22)

                        recentlyViewedRow
                            .padding(.top, 8)

                        // My Orders
                        Text("My Orders")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 18)

                        HStack(spacing: 10) {
                            ForEach(OrderTab.allCases, id: \.self) { tab in
                                orderStatusPill(tab)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)

                        // Stories (Locked 104×175 Equal Height)
                        Text("Stories")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 24)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(stories) { story in
                                    storyCard(story)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                        }

                        // New Items
                        sectionHeader(title: "New Items", showSeeAll: true)
                            .padding(.top, 26)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(newItems) { item in
                                    newItemCard(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                        }

                        // Most Popular
                        sectionHeader(title: "Most Popular", showSeeAll: true)
                            .padding(.top, 26)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(popularItems) { item in
                                    popularCard(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                        }

                        // Categories (2×2 Grid of 2×2 Collage Cards)
                        sectionHeader(title: "Categories", showSeeAll: true)
                            .padding(.top, 26)

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 10),
                                GridItem(.flexible(), spacing: 10)
                            ],
                            spacing: 10
                        ) {
                            ForEach(categories) { category in
                                categoryCard(category)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)

                        // Flash Sale (With Live Countdown Timer)
                        flashSaleHeader
                            .padding(.horizontal, 20)
                            .padding(.top, 26)

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 8),
                                GridItem(.flexible(), spacing: 8),
                                GridItem(.flexible(), spacing: 8)
                            ],
                            spacing: 8
                        ) {
                            ForEach(flashSaleItems) { item in
                                flashSaleCard(item)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)

                        // Top Products
                        Text("Top Products")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 26)

                        topProductsRow
                            .padding(.top, 10)

                        // Just For You ★
                        HStack(spacing: 6) {
                            Text("Just For You")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)

                            Image(systemName: "star.fill")
                                .font(.system(size: 16))
                                .foregroundColor(brandBlue)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 10),
                                GridItem(.flexible(), spacing: 10)
                            ],
                            spacing: 16
                        ) {
                            ForEach(justForYouItems) { item in
                                justForYouCard(item)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 108)
                    }
                }
            }

            // 3. Fixed Bottom Navigation Bar
            bottomTabBar
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onReceive(timer) { _ in
            if flashSaleSeconds > 0 {
                flashSaleSeconds -= 1
            } else {
                flashSaleSeconds = (0 * 3600) + (36 * 60) + 58
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Top Header Bar
    private var topHeaderBar: some View {
        HStack(spacing: 12) {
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

            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                if let onMyActivityTap {
                    onMyActivityTap()
                } else {
                    triggerAlert(title: "My Activity", message: "Viewing your activity summary.")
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

            HStack(spacing: 10) {
                headerIconButton(systemName: "slider.vertical.3", hasBadge: false) {
                    triggerAlert(title: "Vouchers", message: "Open available vouchers.")
                }
                headerIconButton(systemName: "ellipsis.message", hasBadge: hasUnreadNotification) {
                    hasUnreadNotification = false
                    triggerAlert(title: "Notifications", message: "All notifications marked as read.")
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

    // MARK: - Announcement Card
    private var announcementCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Announcement")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(textPrimary)

                Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit.\nMaecenas hendrerit luctus libero ac vulputate.")
                    .font(.system(size: 10.5))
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
                    triggerAlert(title: "Announcement", message: "Viewing full announcement details.")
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

    // MARK: - Recently Viewed Row
    private var recentlyViewedRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(recentlyViewed) { item in
                    circularThumbnail(item) {
                        triggerAlert(title: "Recently Viewed", message: "Opening item details.")
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
        }
    }

    // MARK: - Top Products Row
    private var topProductsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(topProducts) { item in
                    circularThumbnail(item) {
                        triggerAlert(title: "Top Product", message: "Opening top product details.")
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
        }
    }

    private func circularThumbnail(_ item: ShoppeFullRecentlyViewed, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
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
                                .font(.system(size: 20))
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

    // MARK: - Order Status Pill
    private func orderStatusPill(_ tab: OrderTab) -> some View {
        let isSelected = selectedOrderTab == tab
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
                    .padding(.horizontal, 18)
                    .frame(height: 36)
                    .background(isSelected ? softBlue : softBlue.opacity(0.70))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(isSelected ? brandBlue.opacity(0.35) : .clear, lineWidth: 1)
                    )

                if tab == .toReceive {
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

    // MARK: - Story Card (Locked 104×175 Equal Height)
    private func storyCard(_ story: ShoppeFullStory) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            triggerAlert(
                title: story.isLive ? "Live Story" : "Story",
                message: story.isLive ? "Joining live shopping stream." : "Playing story preview."
            )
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
                            .font(.system(size: 30, weight: .light))
                            .foregroundColor(.white.opacity(0.35))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .clipped()
                .overlay {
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

    // MARK: - Section Header
    private func sectionHeader(title: String, showSeeAll: Bool) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)

            Spacer()

            if showSeeAll {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if let onSeeAllTap {
                        onSeeAllTap(title)
                    } else {
                        triggerAlert(title: title, message: "Showing all \(title.lowercased()).")
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text("See All")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(textPrimary)

                        ZStack {
                            Circle()
                                .fill(brandBlue)
                                .frame(width: 28, height: 28)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - New Item Card
    private func newItemCard(_ item: ShoppeProductItem) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(title: item.price, message: item.title)
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(item.fallbackColor)
                    .frame(width: 136, height: 136)
                    .overlay(alignment: .top) {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "bag.fill")
                                .font(.system(size: 32, weight: .light))
                                .foregroundColor(.white.opacity(0.6))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .padding(4)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)

                Text(item.title)
                    .font(.system(size: 11.5))
                    .foregroundColor(textPrimary)
                    .lineLimit(2)
                    .frame(width: 140, alignment: .leading)

                Text(item.price)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(textPrimary)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Most Popular Card
    private func popularCard(_ item: ShoppePopularItem) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            triggerAlert(title: "Most Popular", message: "\(item.likes) likes • \(item.tag)")
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(item.fallbackColor)
                    .frame(width: 102, height: 108)
                    .overlay(alignment: .top) {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "sparkles")
                                .font(.system(size: 28, weight: .light))
                                .foregroundColor(.white.opacity(0.7))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                HStack(spacing: 4) {
                    Text(item.likes)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(textPrimary)

                    Image(systemName: "heart.fill")
                        .font(.system(size: 11))
                        .foregroundColor(brandBlue)

                    Spacer()

                    Text(item.tag)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(textPrimary.opacity(0.8))
                }
                .padding(.horizontal, 2)
            }
            .padding(5)
            .frame(width: 112)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Category Collage Card (2×2 Grid)
    private func categoryCard(_ category: ShoppeCategoryCard) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            triggerAlert(title: category.title, message: "\(category.count) items available.")
        } label: {
            VStack(spacing: 8) {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 4),
                        GridItem(.flexible(), spacing: 4)
                    ],
                    spacing: 4
                ) {
                    ForEach(0..<4, id: \.self) { idx in
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(category.fallbackColors[idx])
                            .frame(height: 68)
                            .overlay(alignment: .top) {
                                if UIImage(named: category.images[idx]) != nil {
                                    Image(category.images[idx])
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    Image(systemName: "bag")
                                        .font(.system(size: 16))
                                        .foregroundColor(.white.opacity(0.7))
                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                }
                            }
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    }
                }

                HStack {
                    Text(category.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(textPrimary)

                    Spacer()

                    Text(category.count)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(softBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .padding(.horizontal, 2)
            }
            .padding(6)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Flash Sale Header with Live Countdown
    private var flashSaleHeader: some View {
        let hours = flashSaleSeconds / 3600
        let minutes = (flashSaleSeconds % 3600) / 60
        let seconds = flashSaleSeconds % 60

        return HStack {
            Text("Flash Sale")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)

            Spacer()

            HStack(spacing: 5) {
                Image(systemName: "clock")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(brandBlue)

                timerBox(String(format: "%02d", hours))
                timerBox(String(format: "%02d", minutes))
                timerBox(String(format: "%02d", seconds))
            }
        }
    }

    private func timerBox(_ value: String) -> some View {
        Text(value)
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(textPrimary)
            .frame(width: 28, height: 26)
            .background(flashTimerBg)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    // MARK: - Flash Sale Card (Equal Square Height + "-20%" Badge)
    private func flashSaleCard(_ item: ShoppeProductItem) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(title: "Flash Sale", message: "\(item.title) — \(item.price) (\(item.badgeText ?? ""))")
            }
        } label: {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(item.fallbackColor)
                .aspectRatio(1, contentMode: .fit)
                .overlay(alignment: .top) {
                    if UIImage(named: item.imageName) != nil {
                        Image(item.imageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 26, weight: .light))
                            .foregroundColor(.white.opacity(0.65))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .clipped()
                .overlay(alignment: .topTrailing) {
                    if let badge = item.badgeText {
                        Text(badge)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(flashPink)
                            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                            .padding(4)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .padding(4)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Just For You Card
    private func justForYouCard(_ item: ShoppeProductItem) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(title: item.price, message: item.title)
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(item.fallbackColor)
                    .aspectRatio(0.95, contentMode: .fit)
                    .overlay(alignment: .top) {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "sparkles")
                                .font(.system(size: 32, weight: .light))
                                .foregroundColor(.white.opacity(0.65))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .padding(4)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)

                Text(item.title)
                    .font(.system(size: 12))
                    .foregroundColor(textPrimary)
                    .lineLimit(2)

                Text(item.price)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(textPrimary)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Bottom Tab Bar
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
        ShoppeFullProfileView()
    }
}
