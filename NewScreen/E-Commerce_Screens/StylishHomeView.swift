//
//  StylishHomeView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishProduct: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let price: String
    let originalPrice: String
    let discount: String
    let rating: Int
    let reviewCount: String
    let imageName: String
    let fallbackSymbol: String
}

struct StylishHomeView: View {
    // State
    @State private var searchText: String = ""
    @State private var selectedHeroPage: Int = 0
    @State private var selectedTab: Tab = .home
    @State private var selectedCategory: String = "Beauty"
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Exact Palette matched to Home page.pdf
    private let pageBg = Color(red: 0.99, green: 0.99, blue: 0.99)         // #FDFDFD
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)       // #F83758
    private let brandBlue = Color(red: 0.26, green: 0.57, blue: 0.98)      // #4392F9
    private let trendPink = Color(red: 0.99, green: 0.43, blue: 0.53)      // #FD6E87
    private let starGold = Color(red: 0.93, green: 0.70, blue: 0.09)       // #EDB317
    private let discountOrange = Color(red: 1.00, green: 0.45, blue: 0.36) // #FE735C
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.50, green: 0.50, blue: 0.50)
    
    private enum Tab {
        case home, wishlist, cart, search, setting
    }
    
    private let categories: [(name: String, image: String, symbol: String, tint: Color)] = [
        ("Beauty", "beauty", "sparkles", Color(red: 0.98, green: 0.85, blue: 0.88)),
        ("Fashion", "fashion", "tshirt.fill", Color(red: 0.88, green: 0.92, blue: 0.98)),
        ("Kids", "Kids", "figure.child", Color(red: 0.99, green: 0.93, blue: 0.82)),
        ("Mens", "Mens", "person.fill", Color(red: 0.87, green: 0.94, blue: 0.90)),
        ("Womens", "Womens", "handbag.fill", Color(red: 0.95, green: 0.88, blue: 0.96))
    ]
    
    private let dealProducts: [StylishProduct] = [
        StylishProduct(
            title: "Women Printed Kurta",
            subtitle: "Neque porro quisquam est qui dolorem ipsum quia",
            price: "₹1500",
            originalPrice: "₹2499",
            discount: "40%Off",
            rating: 4,
            reviewCount: "56890",
            imageName: "girl",
            fallbackSymbol: "tshirt.fill"
        ),
        StylishProduct(
            title: "HRX by Hrithik Roshan",
            subtitle: "Neque porro quisquam est qui dolorem ipsum quia",
            price: "₹2499",
            originalPrice: "₹4999",
            discount: "50%Off",
            rating: 4,
            reviewCount: "344567",
            imageName: "shoe",
            fallbackSymbol: "shoe.2.fill"
        )
    ]
    
    private let trendingProducts: [StylishProduct] = [
        StylishProduct(
            title: "IWC Schaffhausen",
            subtitle: "2021 Pilot's Watch \"SIHH 2019\" 44mm",
            price: "₹650",
            originalPrice: "₹1599",
            discount: "60% off",
            rating: 4,
            reviewCount: "1240",
            imageName: "watch",
            fallbackSymbol: "applewatch"
        ),
        StylishProduct(
            title: "Labbin White Sneakers",
            subtitle: "For Men and Female",
            price: "₹650",
            originalPrice: "₹1250",
            discount: "70% off",
            rating: 4,
            reviewCount: "2180",
            imageName: "legs",
            fallbackSymbol: "shoe.fill"
        ),
        StylishProduct(
            title: "Mammon Handbag",
            subtitle: "(Set of 3, Beige)",
            price: "₹750",
            originalPrice: "₹1999",
            discount: "62% off",
            rating: 4,
            reviewCount: "980",
            imageName: "handbag",
            fallbackSymbol: "bag.fill"
        )
    ]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            pageBg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Header Bar
                topHeaderBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // 2. Search Bar
                        searchBar
                            .padding(.horizontal, 16)
                        
                        // 3. "All Featured" + Sort / Filter
                        allFeaturedHeader
                            .padding(.horizontal, 16)
                        
                        // 4. Horizontal Category Strip
                        categoryStrip
                        
                        // 5. Hero Banner Carousel ("50-40% OFF")
                        heroBannerSection
                        
                        // 6. Deal of the Day Banner
                        promoBannerHeader(
                            title: "Deal of the Day",
                            subtitle: "22h 55m 20s remaining",
                            subtitleIcon: "clock",
                            background: brandBlue
                        )
                        .padding(.horizontal, 16)
                        
                        // 7. Deal Products Horizontal List with Floating Right Arrow
                        ScrollViewReader { proxy in
                            ZStack(alignment: .trailing) {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(Array(dealProducts.enumerated()), id: \.element.id) { index, product in
                                            dealProductCard(product)
                                                .id(index)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                                
                                // Circular Gray ">" Scroll Button
                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    withAnimation(.easeInOut(duration: 0.35)) {
                                        proxy.scrollTo(dealProducts.count - 1, anchor: .trailing)
                                    }
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        Color(red: 0.91, green: 0.91, blue: 0.91),
                                                        Color(red: 0.78, green: 0.78, blue: 0.78)
                                                    ],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 40, height: 40)
                                            .shadow(color: Color.black.opacity(0.14), radius: 6, x: 0, y: 3)
                                        
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.14))
                                            .offset(x: 1) // Visual optical centering
                                    }
                                }
                                .buttonStyle(.plain)
                                .padding(.trailing, 10)
                            }
                        }
                        
                        // 8. Special Offers Card
                        specialOffersCard
                            .padding(.horizontal, 16)
                        
                        // 9. Flat and Heels Promo Banner
                        flatAndHeelsBanner
                            .padding(.horizontal, 16)
                        
                        // 10. Trending Products Banner
                        promoBannerHeader(
                            title: "Trending Products",
                            subtitle: "Last Date 29/02/22",
                            subtitleIcon: "calendar",
                            background: trendPink
                        )
                        .padding(.horizontal, 16)
                        
                        // 11. Trending Products Horizontal List
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(trendingProducts) { product in
                                    trendingProductCard(product)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        
                        // 12. Hot Summer Sale / New Arrivals Card
                        newArrivalsCard
                            .padding(.horizontal, 16)
                        
                        // 13. Sponsored Banner
                        sponsoredCard
                            .padding(.horizontal, 16)
                            .padding(.bottom, 100)
                    }
                    .padding(.top, 4)
                }
            }
            
            // 14. Bottom Tab Bar with Floating Center Cart Button
            bottomTabBar
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Top Header Bar
    private var topHeaderBar: some View {
        HStack {
            Button {
                triggerAlert(title: "Menu", message: "Open navigation drawer.")
            } label: {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.95, green: 0.95, blue: 0.95))
                        .frame(width: 34, height: 34)
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                }
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            HStack(spacing: 6) {
                if UIImage(named: "stylish_logo") != nil {
                    Image("stylish_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 34, height: 28)
                } else {
                    ZStack {
                        Circle()
                            .stroke(brandRed, lineWidth: 5)
                            .frame(width: 18, height: 18)
                            .offset(x: -5)
                        Circle()
                            .stroke(brandBlue, lineWidth: 5)
                            .frame(width: 18, height: 18)
                            .offset(x: 5)
                    }
                    .frame(width: 32, height: 26)
                }
                
                Text("Stylish")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(brandBlue)
            }
            
            Spacer()
            
            Button {
                triggerAlert(title: "Profile", message: "Open user profile.")
            } label: {
                Group {
                    if UIImage(named: "top") != nil {
                        Image("top")
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color(red: 0.94, green: 0.95, blue: 0.96)
                            Image(systemName: "person.fill")
                                .font(.system(size: 18))
                                .foregroundColor(brandRed)
                        }
                    }
                }
                .frame(width: 38, height: 38)
                .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 2. Search Bar
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16))
                .foregroundColor(textMuted)
            
            TextField("Search any Product..", text: $searchText)
                .font(.system(size: 14))
                .foregroundColor(textPrimary)
            
            Spacer()
            
            Button {
                triggerAlert(title: "Voice Search", message: "Voice search tapped.")
            } label: {
                Image(systemName: "mic")
                    .font(.system(size: 16))
                    .foregroundColor(textMuted)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
    
    // MARK: - 3. All Featured + Sort / Filter
    private var allFeaturedHeader: some View {
        HStack {
            Text("All Featured")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textPrimary)
            
            Spacer()
            
            HStack(spacing: 10) {
                chipActionButton(title: "Sort", icon: "arrow.up.arrow.down") {
                    triggerAlert(title: "Sort", message: "Sort products by price, popularity, or rating.")
                }
                chipActionButton(title: "Filter", icon: "line.3.horizontal.decrease") {
                    triggerAlert(title: "Filter", message: "Filter products by category or discount.")
                }
            }
        }
    }
    
    private func chipActionButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(title)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(textPrimary)
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(textPrimary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 4. Horizontal Category Strip
    private var categoryStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(categories, id: \.name) { item in
                    Button {
                        selectedCategory = item.name
                    } label: {
                        VStack(spacing: 6) {
                            Group {
                                if UIImage(named: item.image) != nil {
                                    Image(item.image)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    ZStack {
                                        item.tint
                                        Image(systemName: item.symbol)
                                            .font(.system(size: 22))
                                            .foregroundColor(brandRed)
                                    }
                                }
                            }
                            .frame(width: 58, height: 58)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(selectedCategory == item.name ? brandRed : .clear, lineWidth: 2)
                            )
                            
                            Text(item.name)
                                .font(.system(size: 11.5, weight: selectedCategory == item.name ? .semibold : .regular))
                                .foregroundColor(textPrimary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
        }
        .background(Color.white)
    }
    
    // MARK: - 5. Hero Banner Carousel
    private let heroBannerImages = ["backiee", "backiee", "backiee"]
    
    private var heroBannerSection: some View {
        VStack(spacing: 10) {
            TabView(selection: $selectedHeroPage) {
                ForEach(0..<heroBannerImages.count, id: \.self) { index in
                    let imageName = heroBannerImages[index]
                    
                    ZStack(alignment: .leading) {
                        if UIImage(named: imageName) != nil {
                            Image(imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .clipped()
                        } else {
                            // Fallback gradient until asset is added
                            LinearGradient(
                                colors: [
                                    Color(red: 1.00, green: 0.62, blue: 0.70),
                                    Color(red: 0.99, green: 0.45, blue: 0.56)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("50-40% OFF")
                                .font(.system(size: 22, weight: .heavy))
                                .foregroundColor(.white)
                            
                            Text("Now in (product)\nAll colours")
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundColor(.white.opacity(0.95))
                            
                            Button {
                                triggerAlert(title: "Shop Now", message: "Exploring 50-40% OFF collection.")
                            } label: {
                                HStack(spacing: 6) {
                                    Text("Shop Now")
                                        .font(.system(size: 12.5, weight: .semibold))
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 11, weight: .bold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .stroke(Color.white, lineWidth: 1.2)
                                )
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 6)
                        }
                        .padding(.leading, 18)
                    }
                    .frame(height: 185)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .padding(.horizontal, 16)
                    .tag(index)
                }
            }
            .frame(height: 185)
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            // Pagination Dots
            HStack(spacing: 6) {
                ForEach(0..<heroBannerImages.count, id: \.self) { index in
                    Circle()
                        .fill(selectedHeroPage == index ? Color(red: 1.00, green: 0.64, blue: 0.71) : Color.gray.opacity(0.32))
                        .frame(width: selectedHeroPage == index ? 9 : 7, height: selectedHeroPage == index ? 9 : 7)
                }
            }
        }
    }
    
    // MARK: - 6 & 10. Colored Promo Banner Header
    private func promoBannerHeader(
        title: String,
        subtitle: String,
        subtitleIcon: String,
        background: Color
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                
                HStack(spacing: 5) {
                    Image(systemName: subtitleIcon)
                        .font(.system(size: 12))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white)
                }
            }
            
            Spacer()
            
            Button {
                triggerAlert(title: title, message: "Viewing all items in \(title).")
            } label: {
                HStack(spacing: 4) {
                    Text("View all")
                        .font(.system(size: 12.5, weight: .semibold))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(Color.white, lineWidth: 1.2)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
    
    // MARK: - 7. Deal Product Card
    private func dealProductCard(_ product: StylishProduct) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            productImage(name: product.imageName, fallback: product.fallbackSymbol, height: 124)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(product.title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
                
                Text(product.subtitle)
                    .font(.system(size: 10.5))
                    .foregroundColor(textMuted)
                    .lineLimit(2)
                
                Text(product.price)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .padding(.top, 2)
                
                HStack(spacing: 6) {
                    Text(product.originalPrice)
                        .font(.system(size: 11.5))
                        .foregroundColor(textMuted)
                        .strikethrough()
                    
                    Text(product.discount)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(discountOrange)
                }
                
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { star in
                        Image(systemName: star < product.rating ? "star.fill" : "star")
                            .font(.system(size: 10))
                            .foregroundColor(star < product.rating ? starGold : .gray.opacity(0.4))
                    }
                    Text(product.reviewCount)
                        .font(.system(size: 10))
                        .foregroundColor(textMuted)
                        .padding(.leading, 3)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 10)
        }
        .frame(width: 170)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - 8. Special Offers Card
    private var specialOffersCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.99, green: 0.90, blue: 0.92))
                    .frame(width: 64, height: 64)
                Image("offer")
                    .resizable()
                    .scaledToFill()
                //.frame(width: 34, height: 34)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Special Offers")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(textPrimary)
                Text("We make sure you get the offer you need at best prices")
                    .font(.system(size: 12))
                    .foregroundColor(textMuted)
                    .lineSpacing(2)
            }
            
            Spacer()
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
    
    // MARK: - 9. Flat and Heels Banner
    private var flatAndHeelsBanner: some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(red: 0.94, green: 0.70, blue: 0.24))
                    .frame(width: 8, height: 140)
                
                Image("ladyshoe")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 125, height: 125)
                    .clipped()
            }
            
            Spacer(minLength: 8)
            
            VStack(alignment: .trailing, spacing: 6) {
                Text("Flat and Heels")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                
                Text("Stand a chance to get rewarded")
                    .font(.system(size: 11))
                    .foregroundColor(textMuted)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
                
                Button {
                    triggerAlert(title: "Flat and Heels", message: "Visiting Flat and Heels collection.")
                } label: {
                    HStack(spacing: 4) {
                        Text("Visit now")
                            .font(.system(size: 12, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(brandRed)
                    .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(.trailing, 14)
        }
        .padding(.vertical, 8)
        .padding(.leading, 8)
        .frame(maxWidth: .infinity)
        .background(Color(red: 0.98, green: 0.98, blue: 0.98))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - 11. Trending Product Card
    private func trendingProductCard(_ product: StylishProduct) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            productImage(name: product.imageName, fallback: product.fallbackSymbol, height: 102)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(product.title)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
                
                Text(product.subtitle)
                    .font(.system(size: 10.5))
                    .foregroundColor(textMuted)
                    .lineLimit(2)
                
                Text(product.price)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .padding(.top, 2)
                
                HStack(spacing: 5) {
                    Text(product.originalPrice)
                        .font(.system(size: 10.5))
                        .foregroundColor(textMuted)
                        .strikethrough()
                    
                    Text(product.discount)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundColor(discountOrange)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 10)
        }
        .frame(width: 142)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - 12. New Arrivals / Summer' 25 Card
    private let newArrivalsImageName = "hot"
    
    private var newArrivalsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top Full-Bleed Banner Image ("hot")
            Group {
                if UIImage(named: newArrivalsImageName) != nil {
                    Image(newArrivalsImageName)
                        .resizable()
                        .scaledToFill()
                } else {
                    LinearGradient(
                        colors: [
                            Color(red: 1.00, green: 0.78, blue: 0.44),
                            Color(red: 0.99, green: 0.56, blue: 0.34)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 210)
            .clipped()
            
            // Bottom White Info Strip
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("New Arrivals")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(textPrimary)
                    
                    Text("Summer’ 25 Collections")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(textPrimary)
                }
                
                Spacer()
                
                Button {
                    triggerAlert(title: "New Arrivals", message: "Exploring Summer’ 25 Collections.")
                } label: {
                    HStack(spacing: 6) {
                        Text("View all")
                            .font(.system(size: 13.5, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(brandRed)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(Color.white)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 3)
    }
    
    // MARK: - 13. Sponsored Banner
    private let newArrivalsImageNamess = "off"
    private var sponsoredCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Sponserd")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(textPrimary)
            
            ZStack {
                Group {
                    if UIImage(named: newArrivalsImageNamess) != nil {
                        Image(newArrivalsImageNamess)
                            .resizable()
                            .scaledToFill()
                    } else {
                        LinearGradient(
                            colors: [
                                Color(red: 1.00, green: 0.78, blue: 0.44),
                                Color(red: 0.99, green: 0.56, blue: 0.34)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .clipped()
            }
            .frame(height: 300)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            
            HStack {
                Text("up to 50% Off")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(textPrimary)
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
    
    // MARK: - Product Image Helper
    @ViewBuilder
    private func productImage(name: String, fallback: String, height: CGFloat) -> some View {
        if UIImage(named: name) != nil {
            Image(name)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .clipped()
        } else {
            ZStack {
                Color(red: 0.96, green: 0.96, blue: 0.97)
                Image(systemName: fallback)
                    .font(.system(size: 36))
                    .foregroundColor(brandRed.opacity(0.75))
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
        }
    }
    
    // MARK: - 14. Bottom Tab Bar with Floating Center Cart Button
    private var bottomTabBar: some View {
        ZStack(alignment: .top) {
            Rectangle()
                .fill(Color.white)
                .frame(height: 78)
                .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: -3)
            
            HStack {
                bottomTabItem(icon: "house", title: "Home", tab: .home)
                Spacer()
                bottomTabItem(icon: "heart", title: "Wishlist", tab: .wishlist)
                Spacer()
                Spacer().frame(width: 64)
                Spacer()
                bottomTabItem(icon: "magnifyingglass", title: "Search", tab: .search)
                Spacer()
                bottomTabItem(icon: "gearshape", title: "Setting", tab: .setting)
            }
            .padding(.horizontal, 22)
            .padding(.top, 12)
            
            // Floating Cart Button
            Button {
                selectedTab = .cart
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                triggerAlert(title: "Cart", message: "Open your shopping cart.")
            } label: {
                ZStack {
                    Circle()
                        .fill(selectedTab == .cart ? brandRed : Color.white)
                        .frame(width: 56, height: 56)
                        .shadow(color: Color.black.opacity(0.14), radius: 8, x: 0, y: 4)
                    
                    Image(systemName: "cart")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(selectedTab == .cart ? .white : .black)
                }
            }
            .buttonStyle(.plain)
            .offset(y: -18)
        }
    }
    
    private func bottomTabItem(icon: String, title: String, tab: Tab) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? brandRed : .black)
                
                Text(title)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? brandRed : .black)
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
        StylishHomeView()
    }
}
