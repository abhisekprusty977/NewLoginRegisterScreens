//
//  ShoppeShopView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI
internal import Combine

// MARK: - Models
struct ShopCategoryCard: Identifiable {
    let id = UUID()
    let title: String
    let count: String
    let images: [String]
    let fallbackColors: [Color]
}

struct ShopProductItem: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let price: String
    let badgeText: String?
    let fallbackColor: Color
}

struct ShopTopProduct: Identifiable {
    let id = UUID()
    let imageName: String
    let fallbackSymbol: String
    let tint: Color
}

struct ShopPopularItem: Identifiable {
    let id = UUID()
    let imageName: String
    let likes: String
    let tag: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeShopView: View {
    // Optional Navigation Callbacks
    var onSeeAllTap: ((String) -> Void)? = nil
    var onProductTap: ((ShopProductItem) -> Void)? = nil
    var onCategoryTap: ((ShopCategoryCard) -> Void)? = nil
    var onCameraSearchTap: (() -> Void)? = nil

    // Interactive State
    @State private var searchText: String = ""
    @State private var currentBannerIndex: Int = 0
    @State private var selectedBottomTab: BottomTab = .home
    @State private var flashSaleSeconds: Int = (0 * 3600) + (36 * 60) + 58 // 00:36:58

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var isSearchFocused: Bool

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 15 Shop.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let inactiveDot = Color(red: 0.78, green: 0.84, blue: 0.98)   // #C7D6FA
    private let searchBg = Color(red: 0.97, green: 0.97, blue: 0.97)      // #F7F7F7
    private let bannerGold = Color(red: 0.97, green: 0.73, blue: 0.14)    // #F7BA24
    private let flashPink = Color(red: 0.97, green: 0.07, blue: 0.35)     // #F81159
    private let flashTimerBg = Color(red: 1.00, green: 0.92, blue: 0.93)  // #FFEBEF
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Data Matched to 15 Shop.pdf
    private let bannerColors: [Color] = [
        Color(red: 0.97, green: 0.73, blue: 0.14),
        Color(red: 0.96, green: 0.42, blue: 0.52),
        Color(red: 0.24, green: 0.56, blue: 0.96),
        Color(red: 0.18, green: 0.72, blue: 0.58)
    ]

    private let categories: [ShopCategoryCard] = [
        ShopCategoryCard(
            title: "Clothing", count: "109",
            images: ["cat_cloth_1", "cat_cloth_2", "cat_cloth_3", "cat_cloth_4"],
            fallbackColors: [Color(red: 0.96, green: 0.84, blue: 0.48), Color(red: 0.12, green: 0.62, blue: 0.78), Color(red: 0.64, green: 0.28, blue: 0.78), Color(red: 0.46, green: 0.52, blue: 0.56)]
        ),
        ShopCategoryCard(
            title: "Shoes", count: "530",
            images: ["cat_shoe_1", "cat_shoe_2", "cat_shoe_3", "cat_shoe_4"],
            fallbackColors: [Color(red: 0.98, green: 0.36, blue: 0.28), Color(red: 0.14, green: 0.76, blue: 0.98), Color(red: 0.88, green: 0.92, blue: 0.98), Color(red: 0.92, green: 0.88, blue: 0.84)]
        ),
        ShopCategoryCard(
            title: "Bags", count: "87",
            images: ["cat_bag_1", "cat_bag_2", "cat_bag_3", "cat_bag_4"],
            fallbackColors: [Color(red: 0.98, green: 0.88, blue: 0.78), Color(red: 0.92, green: 0.80, blue: 0.94), Color(red: 0.82, green: 0.52, blue: 0.42), Color(red: 0.92, green: 0.90, blue: 0.90)]
        ),
        ShopCategoryCard(
            title: "Lingerie", count: "218",
            images: ["cat_ling_1", "cat_ling_2", "cat_ling_3", "cat_ling_4"],
            fallbackColors: [Color(red: 0.92, green: 0.88, blue: 0.86), Color(red: 0.98, green: 0.80, blue: 0.84), Color(red: 0.88, green: 0.92, blue: 0.96), Color(red: 0.90, green: 0.94, blue: 0.98)]
        ),
        ShopCategoryCard(
            title: "Watch", count: "218",
            images: ["cat_watch_1", "cat_watch_2", "cat_watch_3", "cat_watch_4"],
            fallbackColors: [Color(red: 0.92, green: 0.92, blue: 0.94), Color(red: 0.86, green: 0.90, blue: 0.96), Color(red: 0.96, green: 0.91, blue: 0.86), Color(red: 0.90, green: 0.93, blue: 0.92)]
        ),
        ShopCategoryCard(
            title: "Hoodies", count: "218",
            images: ["cat_hood_1", "cat_hood_2", "cat_hood_3", "cat_hood_4"],
            fallbackColors: [Color(red: 0.98, green: 0.74, blue: 0.16), Color(red: 0.76, green: 0.78, blue: 0.82), Color(red: 0.88, green: 0.88, blue: 0.88), Color(red: 0.82, green: 0.86, blue: 0.90)]
        )
    ]

    private let topProducts: [ShopTopProduct] = [
        ShopTopProduct(imageName: "top_1", fallbackSymbol: "bag.fill", tint: Color(red: 0.96, green: 0.88, blue: 0.88)),
        ShopTopProduct(imageName: "top_2", fallbackSymbol: "clock.fill", tint: Color(red: 0.90, green: 0.93, blue: 0.98)),
        ShopTopProduct(imageName: "top_3", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.92, green: 0.96, blue: 0.92)),
        ShopTopProduct(imageName: "top_4", fallbackSymbol: "shoeprints.fill", tint: Color(red: 0.98, green: 0.92, blue: 0.82)),
        ShopTopProduct(imageName: "top_5", fallbackSymbol: "eyeglasses", tint: Color(red: 0.94, green: 0.91, blue: 0.96))
    ]

    private let newItems: [ShopProductItem] = [
        ShopProductItem(imageName: "new_1", title: "Lorem ipsum dolor sit amet consectetur.", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.95, green: 0.82, blue: 0.85)),
        ShopProductItem(imageName: "new_2", title: "Lorem ipsum dolor sit amet consectetur.", price: "$32,00", badgeText: nil, fallbackColor: Color(red: 0.88, green: 0.92, blue: 0.97)),
        ShopProductItem(imageName: "new_3", title: "Lorem ipsum dolor sit amet consectetur.", price: "$21,00", badgeText: nil, fallbackColor: Color(red: 0.98, green: 0.90, blue: 0.78))
    ]

    private let flashSaleItems: [ShopProductItem] = [
        ShopProductItem(imageName: "flash_1", title: "Flash Item 1", price: "$19,00", badgeText: "-20%", fallbackColor: Color(red: 0.93, green: 0.72, blue: 0.76)),
        ShopProductItem(imageName: "flash_2", title: "Flash Item 2", price: "$24,00", badgeText: "-20%", fallbackColor: Color(red: 1.00, green: 0.75, blue: 0.82)),
        ShopProductItem(imageName: "flash_3", title: "Flash Item 3", price: "$29,00", badgeText: "-20%", fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.22)),
        ShopProductItem(imageName: "flash_4", title: "Flash Item 4", price: "$16,00", badgeText: "-20%", fallbackColor: Color(red: 0.90, green: 0.90, blue: 0.92)),
        ShopProductItem(imageName: "flash_5", title: "Flash Item 5", price: "$22,00", badgeText: "-20%", fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)),
        ShopProductItem(imageName: "flash_6", title: "Flash Item 6", price: "$18,00", badgeText: "-20%", fallbackColor: Color(red: 0.62, green: 0.28, blue: 0.76))
    ]

    private let popularItems: [ShopPopularItem] = [
        ShopPopularItem(imageName: "pop_1", likes: "1780", tag: "New", fallbackColor: Color(red: 0.98, green: 0.84, blue: 0.88)),
        ShopPopularItem(imageName: "pop_2", likes: "1780", tag: "Sale", fallbackColor: Color(red: 0.90, green: 0.94, blue: 0.99)),
        ShopPopularItem(imageName: "pop_3", likes: "1780", tag: "Hot", fallbackColor: Color(red: 0.97, green: 0.88, blue: 0.78)),
        ShopPopularItem(imageName: "pop_4", likes: "1780", tag: "New", fallbackColor: Color(red: 0.89, green: 0.96, blue: 0.91))
    ]

    private let justForYouItems: [ShopProductItem] = [
        ShopProductItem(imageName: "jfy_1", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.95, green: 0.86, blue: 0.88)),
        ShopProductItem(imageName: "jfy_2", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.96, green: 0.90, blue: 0.84)),
        ShopProductItem(imageName: "jfy_3", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.88, green: 0.93, blue: 0.98)),
        ShopProductItem(imageName: "jfy_4", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.92, green: 0.88, blue: 0.96)),
        ShopProductItem(imageName: "jfy_5", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.88, green: 0.93, blue: 0.98)),
        ShopProductItem(imageName: "jfy_6", title: "Lorem ipsum dolor sit amet consectetur", price: "$17,00", badgeText: nil, fallbackColor: Color(red: 0.92, green: 0.88, blue: 0.96))
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
                .onTapGesture {
                    isSearchFocused = false
                }

            VStack(spacing: 0) {
                // 1. Fixed Top Header ("Shop" + Search Pill)
                topSearchBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 12)

                // 2. Main Scrollable Shop Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Big Sale Banner Carousel
                        bigSaleCarousel
                            .padding(.top, 6)

                        // Categories (2×3 Grid)
                        sectionHeader(title: "Categories", showSeeAll: true)
                            .padding(.top, 22)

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

                        // Top Products
                        Text("Top Products")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 26)

                        topProductsRow
                            .padding(.top, 10)

                        // New Items
                        sectionHeader(title: "New Items", showSeeAll: true)
                            .padding(.top, 24)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(newItems) { item in
                                    newItemCard(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                        }

                        // Flash Sale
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
                        .padding(.top, 26)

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

    // MARK: - 1. Top Search Bar ("Shop" + Pill Search Field)
    private var topSearchBar: some View {
        HStack(spacing: 14) {
            Text("Shop")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(textPrimary)

            HStack(spacing: 8) {
                TextField("Search", text: $searchText)
                    .font(.system(size: 15))
                    .foregroundColor(textPrimary)
                    .focused($isSearchFocused)
                    .submitLabel(.search)
                    .onSubmit {
                        if !searchText.trimmingCharacters(in: .whitespaces).isEmpty {
                            triggerAlert(title: "Search", message: "Searching for \"\(searchText)\"")
                        }
                    }

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if let onCameraSearchTap {
                        onCameraSearchTap()
                    } else {
                        triggerAlert(title: "Visual Search", message: "Open camera to search by photo.")
                    }
                } label: {
                    Image(systemName: "camera")
                        .font(.system(size: 17))
                        .foregroundColor(brandBlue)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .frame(height: 38)
            .background(searchBg)
            .clipShape(Capsule())
        }
    }

    // MARK: - 2. Big Sale Banner Carousel
    private var bigSaleCarousel: some View {
        VStack(spacing: 12) {
            TabView(selection: $currentBannerIndex) {
                ForEach(0..<bannerColors.count, id: \.self) { index in
                    bigSaleBanner(color: bannerColors[index])
                        .padding(.horizontal, 20)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 136)

            // Pagination Dots
            HStack(spacing: 8) {
                ForEach(0..<bannerColors.count, id: \.self) { index in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            currentBannerIndex = index
                        }
                    } label: {
                        Capsule()
                            .fill(currentBannerIndex == index ? brandBlue : inactiveDot)
                            .frame(width: currentBannerIndex == index ? 28 : 9, height: 9)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func bigSaleBanner(color: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(color)

            // Subtle Decorative Shapes
            Circle()
                .fill(Color.white.opacity(0.16))
                .frame(width: 140, height: 140)
                .offset(x: 110, y: 10)

            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Big Sale")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("Up to 50%")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.95))

                    Spacer()

                    Text("Happening\nNow")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .lineSpacing(2)
                }
                .padding(.vertical, 16)
                .padding(.leading, 18)

                Spacer()

                Group {
                    if UIImage(named: "big_sale_banner") != nil {
                        Image("big_sale_banner")
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 56, weight: .light))
                            .foregroundColor(.white.opacity(0.85))
                            .padding(.trailing, 24)
                    }
                }
                .frame(width: 140, height: 136)
                .clipped()
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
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

    // MARK: - Category Collage Card (2×2 Grid)
    private func categoryCard(_ category: ShopCategoryCard) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onCategoryTap {
                onCategoryTap(category)
            } else {
                triggerAlert(title: category.title, message: "\(category.count) items available.")
            }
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
                                        .foregroundColor(.white.opacity(0.75))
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

    // MARK: - Top Products Row
    private var topProductsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(topProducts) { item in
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        triggerAlert(title: "Top Product", message: "Opening top product details.")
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
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
        }
    }

    // MARK: - New Item Card
    private func newItemCard(_ item: ShopProductItem) -> some View {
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

    // MARK: - Flash Sale Card (Locked Square + "-20%" Badge)
    private func flashSaleCard(_ item: ShopProductItem) -> some View {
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

    // MARK: - Most Popular Card
    private func popularCard(_ item: ShopPopularItem) -> some View {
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

    // MARK: - Just For You Card
    private func justForYouCard(_ item: ShopProductItem) -> some View {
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
        ShoppeShopView()
    }
}
