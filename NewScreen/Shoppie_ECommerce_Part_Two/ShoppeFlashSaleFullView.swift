//
//  ShoppeFlashSaleFullView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI
internal import Combine

// MARK: - Models
struct FlashSaleFullProduct: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let discountedPrice: String
    let originalPrice: String
    let discountPercent: Int
    let fallbackColor: Color
}

struct FlashSalePopularItem: Identifiable {
    let id = UUID()
    let imageName: String
    let likes: String
    let tag: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeFlashSaleFullView: View {
    // Optional asset name for top-right background bubbles
    var bubblesImageName: String = "bobright"
    
    // Optional navigation callbacks
    var onFilterTap: (() -> Void)? = nil
    var onBannerTap: (() -> Void)? = nil
    var onSeeAllPopularTap: (() -> Void)? = nil
    var onProductTap: ((FlashSaleFullProduct) -> Void)? = nil
    
    // Interactive State
    @State private var selectedDiscount: String = "20%"
    @State private var selectedBottomTab: BottomTab = .home
    @State private var flashSaleSeconds: Int = (0 * 3600) + (36 * 60) + 58 // 00:36:58
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let discountOptions = ["All", "10%", "20%", "30%", "40%", "50%"]
    
    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }
    
    // Exact Palette matched to 18 Flash Sale Full.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)      // #004CFF
    private let softBlue = Color(red: 0.89, green: 0.93, blue: 1.00)       // #E3EDFF
    private let pillBg = Color(red: 0.96, green: 0.96, blue: 0.97)         // #F5F5F7
    private let flashPink = Color(red: 0.97, green: 0.07, blue: 0.35)      // #F81159
    private let strikeRed = Color(red: 0.95, green: 0.65, blue: 0.68)      // #F2A6AD
    private let bannerGold = Color(red: 0.97, green: 0.73, blue: 0.14)     // #F7BA24
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)    // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)
    
    // Sample Products matched to 18 Flash Sale Full.pdf
    private let primaryProducts: [FlashSaleFullProduct] = [
        FlashSaleFullProduct(
            imageName: "flash_live_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            discountedPrice: "$16,00",
            originalPrice: "$20,00",
            discountPercent: 20,
            fallbackColor: Color(red: 0.90, green: 0.92, blue: 0.98)
        ),
        FlashSaleFullProduct(
            imageName: "jfy_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            discountedPrice: "$16,00",
            originalPrice: "$20,00",
            discountPercent: 20,
            fallbackColor: Color(red: 0.72, green: 0.16, blue: 0.28)
        ),
        FlashSaleFullProduct(
            imageName: "jfy_2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            discountedPrice: "$16,00",
            originalPrice: "$20,00",
            discountPercent: 20,
            fallbackColor: Color(red: 0.85, green: 0.86, blue: 0.88)
        ),
        FlashSaleFullProduct(
            imageName: "jfy_3",
            title: "Lorem ipsum dolor sit\namet consectetur",
            discountedPrice: "$16,00",
            originalPrice: "$20,00",
            discountPercent: 20,
            fallbackColor: Color(red: 0.62, green: 0.28, blue: 0.76)
        ),
        FlashSaleFullProduct(
            imageName: "jfy_4",
            title: "Lorem ipsum dolor sit\namet consectetur",
            discountedPrice: "$16,00",
            originalPrice: "$20,00",
            discountPercent: 20,
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.22)
        ),
        FlashSaleFullProduct(
            imageName: "jfy_5",
            title: "Lorem ipsum dolor sit\namet consectetur",
            discountedPrice: "$16,00",
            originalPrice: "$20,00",
            discountPercent: 20,
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        )
    ]
    
    private let secondaryProducts: [FlashSaleFullProduct] = [
        FlashSaleFullProduct(
            imageName: "pop_3",
            title: "Lorem ipsum dolor sit\namet consectetur",
            discountedPrice: "$16,00",
            originalPrice: "$20,00",
            discountPercent: 20,
            fallbackColor: Color(red: 0.98, green: 0.80, blue: 0.84)
        ),
        FlashSaleFullProduct(
            imageName: "pop_4",
            title: "Lorem ipsum dolor sit\namet consectetur",
            discountedPrice: "$16,00",
            originalPrice: "$20,00",
            discountPercent: 20,
            fallbackColor: Color(red: 0.84, green: 0.91, blue: 0.98)
        )
    ]
    
    private let popularItems: [FlashSalePopularItem] = [
        FlashSalePopularItem(imageName: "pop_1", likes: "1780", tag: "New", fallbackColor: Color(red: 0.98, green: 0.84, blue: 0.88)),
        FlashSalePopularItem(imageName: "pop_2", likes: "1780", tag: "Sale", fallbackColor: Color(red: 0.90, green: 0.94, blue: 0.99)),
        FlashSalePopularItem(imageName: "pop_3", likes: "1780", tag: "Hot", fallbackColor: Color(red: 0.97, green: 0.88, blue: 0.78)),
        FlashSalePopularItem(imageName: "pop_4", likes: "178", tag: "New", fallbackColor: Color(red: 0.89, green: 0.96, blue: 0.91))
    ]
    
    private var activeDiscountPercent: Int {
        if selectedDiscount == "All" { return 20 }
        return Int(selectedDiscount.replacingOccurrences(of: "%", with: "")) ?? 20
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            // 1. Decorative Top-Right Blue Background Bubbles
            backgroundBubbles
            
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Header ("Flash Sale" + "Choose Your Discount" + Live Timer)
                        headerSection
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                        
                        // 3. Discount Filter Pills ("All", "10%", "20%", "30%", "40%", "50%")
                        discountFilterBar
                            .padding(.horizontal, 20)
                            .padding(.top, 18)
                        
                        // 4. Section Header ("20% Discount" + Filter Icon)
                        HStack {
                            Text(selectedDiscount == "All" ? "All Discounts" : "\(selectedDiscount) Discount")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)
                            
                            Spacer()
                            
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                if let onFilterTap {
                                    onFilterTap()
                                } else {
                                    triggerAlert(title: "Filter", message: "Sorting and filtering flash sale items.")
                                }
                            } label: {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(textPrimary)
                                    .frame(width: 34, height: 34)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 22)
                        
                        // 5. Primary 2-Column Product Grid (6 items)
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 10),
                                GridItem(.flexible(), spacing: 10)
                            ],
                            spacing: 18
                        ) {
                            ForEach(primaryProducts) { item in
                                flashSaleProductCard(item)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                        
                        // 6. Mid-Page Promo Banner ("Big Sale / Up to 50% / Happening Now" + "SALE")
                        bigSaleBannerCard
                            .padding(.horizontal, 20)
                            .padding(.top, 26)
                        
                        // 7. Secondary 2-Column Product Row (2 items)
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 10),
                                GridItem(.flexible(), spacing: 10)
                            ],
                            spacing: 18
                        ) {
                            ForEach(secondaryProducts) { item in
                                flashSaleProductCard(item)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 22)
                        
                        // 8. Most Popular Section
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
                        .padding(.top, 28)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(popularItems) { item in
                                    popularCard(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                            .padding(.bottom, 108)
                        }
                    }
                }
            }
            
            // 9. Fixed Bottom Navigation Bar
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
    
    // MARK: - 1. Top-Right Decorative Bubbles
    @ViewBuilder
    private var backgroundBubbles: some View {
        VStack(spacing: 0) {
            if UIImage(named: bubblesImageName) != nil {
                Image(bubblesImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, alignment: .topTrailing)
            } else {
                GeometryReader { proxy in
                    let w = proxy.size.width
                    ZStack {
                        Ellipse()
                            .fill(softBlue)
                            .frame(width: w * 0.96, height: w * 0.72)
                            .rotationEffect(.degrees(-14))
                            .offset(x: w * 0.24, y: -w * 0.24)
                        
                        Circle()
                            .fill(brandBlue)
                            .frame(width: w * 0.76, height: w * 0.76)
                            .offset(x: w * 0.36, y: -w * 0.36)
                    }
                    .frame(width: w, alignment: .topTrailing)
                }
                .frame(height: 220)
            }
            Spacer()
        }
        .ignoresSafeArea(edges: .top)
    }
    
    // MARK: - 2. Header & Live Countdown Timer
    private var headerSection: some View {
        let hours = flashSaleSeconds / 3600
        let minutes = (flashSaleSeconds % 3600) / 60
        let seconds = flashSaleSeconds % 60
        
        return HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Flash Sale")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Text("Choose Your Discount")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(textSecondary)
            }
            
            Spacer()
            
            HStack(spacing: 5) {
                Image(systemName: "clock")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                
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
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 1)
    }
    
    // MARK: - 3. Discount Filter Bar
    private var discountFilterBar: some View {
        HStack(spacing: 0) {
            ForEach(discountOptions, id: \.self) { option in
                let isSelected = selectedDiscount == option
                
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedDiscount = option
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Text(option)
                        .font(.system(size: 13.5, weight: isSelected ? .bold : .semibold))
                        .foregroundColor(isSelected ? brandBlue : textPrimary)
                        .padding(.horizontal, isSelected ? 12 : 6)
                        .frame(height: 30)
                        .background(isSelected ? Color.white : Color.clear)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(isSelected ? brandBlue : Color.clear, lineWidth: 1.5)
                        )
                }
                .buttonStyle(.plain)
                
                if option != discountOptions.last {
                    Spacer(minLength: 4)
                }
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 38)
        .background(pillBg)
        .clipShape(Capsule())
    }
    
    // MARK: - 5. Flash Sale Product Card (Equal Square Height + Discount Badge)
    private func flashSaleProductCard(_ item: FlashSaleFullProduct) -> some View {
        let badgePercent = selectedDiscount == "All" ? item.discountPercent : activeDiscountPercent
        let computedPrice = selectedDiscount == "All"
        ? item.discountedPrice
        : String(format: "$%.2f", 20.0 * (1.0 - Double(badgePercent) / 100.0)).replacingOccurrences(of: ".", with: ",")
        
        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(
                    title: "Flash Sale",
                    message: "\(computedPrice) (was \(item.originalPrice)) • -\(badgePercent)%"
                )
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(item.fallbackColor)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(alignment: .top) {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "bag.fill")
                                .font(.system(size: 36, weight: .light))
                                .foregroundColor(.white.opacity(0.65))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
                    .overlay(alignment: .topTrailing) {
                        Text("-\(badgePercent)%")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(flashPink)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .padding(6)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .padding(4)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
                
                Text(item.title)
                    .font(.system(size: 12))
                    .foregroundColor(textPrimary)
                    .lineLimit(2)
                    .padding(.top, 2)
                
                HStack(spacing: 6) {
                    Text(computedPrice)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(textPrimary)
                    
                    Text(item.originalPrice)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(strikeRed)
                        .strikethrough(true, color: strikeRed)
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 6. Mid-Page Big Sale Banner Card
    private var bigSaleBannerCard: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onBannerTap {
                onBannerTap()
            } else {
                triggerAlert(title: "Big Sale", message: "Up to 50% off — Happening Now!")
            }
        } label: {
            Group {
                if UIImage(named: "banner") != nil {
                    Image("banner")
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 136)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(bannerGold)
                        
                        Circle()
                            .fill(Color.white.opacity(0.18))
                            .frame(width: 150, height: 150)
                            .offset(x: 115, y: 12)
                        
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
                            
                            VStack(spacing: 4) {
                                Text("SALE")
                                    .font(.system(size: 32, weight: .black))
                                    .foregroundColor(.white.opacity(0.92))
                                Image(systemName: "tag.fill")
                                    .font(.system(size: 28, weight: .light))
                                    .foregroundColor(.white.opacity(0.85))
                            }
                            .padding(.trailing, 22)
                        }
                    }
                    .frame(height: 136)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
    // MARK: - 8. Most Popular Card
    private func popularCard(_ item: FlashSalePopularItem) -> some View {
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
    
    // MARK: - 9. Bottom Tab Bar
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
        ShoppeFlashSaleFullView()
    }
}
