//
//  ShoppeWishlistView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct WishlistRecentlyViewedItem: Identifiable {
    let id = UUID()
    let imageName: String
    let fallbackSymbol: String
    let tint: Color
}

struct ShoppeWishlistItem: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let price: String
    let originalPrice: String?
    let colorName: String
    let size: String
    let fallbackColor: Color
}

struct WishlistPopularItem: Identifiable {
    let id = UUID()
    let imageName: String
    let likes: String
    let tag: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeWishlistView: View {
    // Optional navigation callbacks
    var onRecentlyViewedArrowTap: (() -> Void)? = nil
    var onSeeAllPopularTap: (() -> Void)? = nil
    var onProductTap: ((ShoppeWishlistItem) -> Void)? = nil
    var onAddToCartTap: ((ShoppeWishlistItem) -> Void)? = nil

    // Interactive State
    @State private var wishlistItems: [ShoppeWishlistItem] = [
        ShoppeWishlistItem(
            imageName: "wishlist_1",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            price: "$17,00",
            originalPrice: nil,
            colorName: "Pink",
            size: "M",
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        ),
        ShoppeWishlistItem(
            imageName: "wishlist_2",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            price: "$12,00",
            originalPrice: "$17,00",
            colorName: "Pink",
            size: "M",
            fallbackColor: Color(red: 0.90, green: 0.90, blue: 0.92)
        ),
        ShoppeWishlistItem(
            imageName: "wishlist_3",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            price: "$27,00",
            originalPrice: nil,
            colorName: "Pink",
            size: "M",
            fallbackColor: Color(red: 0.98, green: 0.62, blue: 0.72)
        ),
        ShoppeWishlistItem(
            imageName: "wishlist_4",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            price: "$19,00",
            originalPrice: nil,
            colorName: "Pink",
            size: "M",
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.22)
        )
    ]

    @State private var selectedBottomTab: BottomTab = .wishlist

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 40 Wishlist.pdf & Screenshot
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let trashPink = Color(red: 0.95, green: 0.36, blue: 0.48)     // #F25C7A
    private let strikeRed = Color(red: 0.95, green: 0.65, blue: 0.68)     // #F2A6AD
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Recently Viewed Circular Avatars
    private let recentlyViewed: [WishlistRecentlyViewedItem] = [
        WishlistRecentlyViewedItem(imageName: "recent_1", fallbackSymbol: "bag.fill", tint: Color(red: 0.96, green: 0.88, blue: 0.88)),
        WishlistRecentlyViewedItem(imageName: "recent_2", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.90, green: 0.93, blue: 0.98)),
        WishlistRecentlyViewedItem(imageName: "recent_3", fallbackSymbol: "sparkles", tint: Color(red: 0.98, green: 0.92, blue: 0.82)),
        WishlistRecentlyViewedItem(imageName: "recent_4", fallbackSymbol: "eyeglasses", tint: Color(red: 0.94, green: 0.91, blue: 0.96)),
        WishlistRecentlyViewedItem(imageName: "recent_5", fallbackSymbol: "shoeprints.fill", tint: Color(red: 0.92, green: 0.96, blue: 0.92))
    ]

    // Most Popular Items matched to screenshot
    private let popularItems: [WishlistPopularItem] = [
        WishlistPopularItem(imageName: "pop_1", likes: "1780", tag: "New", fallbackColor: Color(red: 0.98, green: 0.72, blue: 0.76)),
        WishlistPopularItem(imageName: "pop_2", likes: "1780", tag: "Sale", fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.18)),
        WishlistPopularItem(imageName: "pop_3", likes: "1780", tag: "Hot", fallbackColor: Color(red: 0.90, green: 0.90, blue: 0.92)),
        WishlistPopularItem(imageName: "pop_4", likes: "178", tag: "New", fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44))
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // 1. Fixed Top Header ("Wishlist")
                HStack {
                    Text("Wishlist")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(textPrimary)

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 14)

                // 2. Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Recently Viewed Header + Blue Arrow →
                        HStack {
                            Text("Recently viewed")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)

                            Spacer()

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                if let onRecentlyViewedArrowTap {
                                    onRecentlyViewedArrowTap()
                                } else {
                                    triggerAlert(title: "Recently Viewed", message: "Showing all recently viewed products.")
                                }
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(brandBlue)
                                        .frame(width: 28, height: 28)

                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)

                        // Recently Viewed Circular Row
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(recentlyViewed) { item in
                                    recentlyViewedCircle(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                            .padding(.bottom, 6)
                        }

                        // Wishlist Items List
                        if wishlistItems.isEmpty {
                            emptyWishlistState
                                .padding(.top, 40)
                                .padding(.horizontal, 20)
                        } else {
                            LazyVStack(spacing: 18) {
                                ForEach(wishlistItems) { item in
                                    wishlistRow(item)
                                        .transition(.opacity.combined(with: .move(edge: .leading)))
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                        }

                        // Most Popular Section
                        mostPopularSection
                            .padding(.top, 28)
                            .padding(.bottom, 108)
                    }
                }
            }

            // 3. Fixed Bottom Navigation Bar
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

    // MARK: - Recently Viewed Circle Avatar
    private func recentlyViewedCircle(_ item: WishlistRecentlyViewedItem) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            triggerAlert(title: "Recently Viewed", message: "Opening product details.")
        } label: {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 60, height: 60)
                    .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)

                Group {
                    if UIImage(named: item.imageName) != nil {
                        Image(item.imageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            item.tint
                            Image(systemName: item.fallbackSymbol)
                                .font(.system(size: 19))
                                .foregroundColor(textPrimary.opacity(0.65))
                        }
                    }
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Wishlist Item Row
    private func wishlistRow(_ item: ShoppeWishlistItem) -> some View {
        HStack(alignment: .center, spacing: 14) {
            // Left Product Thumbnail Card with Floating Pink Trash Button
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(item.fallbackColor)
                    .frame(width: 112, height: 104)
                    .overlay(alignment: .top) {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "bag.fill")
                                .font(.system(size: 28, weight: .light))
                                .foregroundColor(.white.opacity(0.75))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .padding(4)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
                    .onTapGesture {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onProductTap?(item)
                    }

                // Floating White Circle with Pink Trash Icon
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.22)) {
                        wishlistItems.removeAll { $0.id == item.id }
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 34, height: 34)
                            .shadow(color: Color.black.opacity(0.12), radius: 4, x: 0, y: 2)

                        Image(systemName: "trash")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(trashPink)
                    }
                }
                .buttonStyle(.plain)
                .padding(10)
            }

            // Right Product Details
            VStack(alignment: .leading, spacing: 8) {
                Text(item.title)
                    .font(.system(size: 12.5, weight: .regular))
                    .foregroundColor(textSecondary)
                    .lineSpacing(2)
                    .lineLimit(2)

                // Price Row
                HStack(spacing: 6) {
                    if let original = item.originalPrice {
                        Text(original)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(strikeRed)
                            .strikethrough(true, color: strikeRed)
                    }

                    Text(item.price)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(textPrimary)
                }

                // Variation Chips + Bag+ Icon
                HStack(spacing: 8) {
                    variationChip(item.colorName)
                    variationChip(item.size)

                    Spacer()

                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        if let onAddToCartTap {
                            onAddToCartTap(item)
                        } else {
                            triggerAlert(
                                title: "Added to Cart",
                                message: "\(item.colorName) • Size \(item.size) (\(item.price))"
                            )
                        }
                    } label: {
                        Image(systemName: "bag.badge.plus")
                            .font(.system(size: 21, weight: .regular))
                            .foregroundColor(brandBlue)
                            .frame(width: 34, height: 30)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func variationChip(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(textPrimary)
            .padding(.horizontal, 12)
            .frame(height: 26)
            .background(softBlue)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    // MARK: - Most Popular Section
    private var mostPopularSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Most Popular")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)

                Spacer()

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if let onSeeAllPopularTap {
                        onSeeAllPopularTap()
                    } else {
                        triggerAlert(title: "Most Popular", message: "Showing all popular items.")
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
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(popularItems) { item in
                        popularCard(item)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 6)
            }
        }
    }

    private func popularCard(_ item: WishlistPopularItem) -> some View {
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
                                .foregroundColor(.white.opacity(0.75))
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
                        .foregroundColor(textPrimary.opacity(0.85))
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

    // MARK: - Empty Wishlist State
    private var emptyWishlistState: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(softBlue)
                    .frame(width: 96, height: 96)

                Image("wishlist")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                    .foregroundColor(brandBlue)
            }

            Text("Your wishlist is empty")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textPrimary)

            Text("Tap the heart icon on any product to save it here.")
                .font(.system(size: 14))
                .foregroundColor(textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 3. Bottom Tab Bar (Heart Active)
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
        ShoppeWishlistView()
    }
}
