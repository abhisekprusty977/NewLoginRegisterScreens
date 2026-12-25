//
//  HighFidelityStoreView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 25/12/26.
//

import SwiftUI

// MARK: - Models
struct HFStoreProduct: Identifiable, Equatable {
    let id: UUID
    let title: String
    let subtitle: String
    let price: Double
    let originalPrice: Double?
    let rating: Double
    let reviewCountText: String
    let category: String
    let imageName: String
    let fallbackColors: [Color]
    let availableSizes: [String]
    let description: String
    let imageAspectRatio: CGFloat // width / height for exact masonry stagger on all screens
    let reviews: [HFProductReview]
    
    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        price: Double,
        originalPrice: Double?,
        rating: Double,
        reviewCountText: String,
        category: String,
        imageName: String,
        fallbackColors: [Color],
        availableSizes: [String],
        description: String,
        imageAspectRatio: CGFloat,
        reviews: [HFProductReview]
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.price = price
        self.originalPrice = originalPrice
        self.rating = rating
        self.reviewCountText = reviewCountText
        self.category = category
        self.imageName = imageName
        self.fallbackColors = fallbackColors
        self.availableSizes = availableSizes
        self.description = description
        self.imageAspectRatio = imageAspectRatio
        self.reviews = reviews
    }
}

struct HFProductReview: Identifiable, Equatable {
    let id = UUID()
    let author: String
    let rating: Int
    let dateText: String
    let comment: String
}

struct HFSavedCard: Identifiable, Equatable {
    let id = UUID()
    let brand: String
    let lastFour: String
    let holderName: String
    let expiry: String
}

struct HFCartItem: Identifiable, Equatable {
    let id = UUID()
    let product: HFStoreProduct
    var selectedSize: String
    var selectedColorIndex: Int
    var quantity: Int
    
    var lineTotal: Double {
        product.price * Double(quantity)
    }
}

enum HFCategory: String, CaseIterable, Identifiable {
    case all = "All Items"
    case dress = "Dress"
    case tShirt = "T-Shirt"
    case modern = "Modern"
    
    var id: String { rawValue }
    
    var iconName: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .dress: return "hanger"
        case .tShirt: return "tshirt"
        case .modern: return "tag"
        }
    }
}

enum HFSortOption: String, CaseIterable, Identifiable {
    case featured = "Featured"
    case priceLowToHigh = "Price: Low to High"
    case priceHighToLow = "Price: High to Low"
    case topRated = "Top Rated"
    
    var id: String { rawValue }
}

// MARK: - Strict Bounds Image Helper (Prevents Image Overflow / Grid Distortion)
private struct HFProductImageView: View {
    let imageName: String
    let fallbackColors: [Color]
    var contentAlignment: Alignment = .top
    
    var body: some View {
        GeometryReader { proxy in
            Group {
                if UIImage(named: imageName) != nil {
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                } else {
                    LinearGradient(
                        colors: fallbackColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .overlay(
                        Image(systemName: "tshirt.fill")
                            .font(.system(size: min(proxy.size.width, proxy.size.height) * 0.24, weight: .light))
                            .foregroundColor(.white.opacity(0.85))
                    )
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: contentAlignment)
            .clipped()
        }
    }
}

// MARK: - Main Single-Page View (Home + Detail + Checkout)
struct HighFidelityStoreView: View {
    enum Tab {
        case home, bag, wishlist, profile
    }
    
    enum Page: Equatable {
        case home
        case detail(HFStoreProduct)
        case checkout
    }
    
    enum PaymentFlowState: Equatable {
        case idle
        case processing
        case success
    }
    
    // Navigation & Tab State
    @State private var activeTab: Tab = .home
    @State private var currentPage: Page = .home
    @State private var returnTabFromDetail: Tab = .home
    
    // Search & Filter State
    @State private var searchText: String = ""
    @State private var selectedCategory: HFCategory = .all
    @State private var showFilterSheet: Bool = false
    @State private var selectedSort: HFSortOption = .featured
    @State private var maxPriceFilter: Double = 300.0
    @State private var minRatingFilter: Double = 0.0
    
    // Favorites & Cart State
    @State private var favoriteIds: Set<UUID> = []
    @State private var cartItems: [HFCartItem] = []
    
    // Detail Screen State
    @State private var detailQuantity: Int = 1
    @State private var detailSelectedSize: String = "L"
    @State private var detailSelectedColorIndex: Int = 2
    @State private var isDescriptionExpanded: Bool = false
    @State private var showReviewsSheet: Bool = false
    @State private var showAddedToast: Bool = false
    
    // Checkout State
    @State private var savedCards: [HFSavedCard] = [
        HFSavedCard(brand: "VISA", lastFour: "2143", holderName: "Albert Stevano", expiry: "08/27"),
        HFSavedCard(brand: "Mastercard", lastFour: "1579", holderName: "Albert Stevano", expiry: "12/26")
    ]
    @State private var selectedCardId: UUID? = nil
    @State private var shippingAddress: String = "26, Duong So 2, Thao Dien Ward, An Phu, District 2"
    @State private var showShippingSheet: Bool = false
    @State private var showPromoSheet: Bool = false
    @State private var promoInput: String = ""
    @State private var appliedPromoCode: String? = nil
    @State private var discountAmount: Double = 0.0
    @State private var promoErrorText: String? = nil
    @State private var paymentFlowState: PaymentFlowState = .idle
    @State private var paidAmountSnapshot: Double = 0.0
    
    // Shared Grid Metrics
    private let screenMargin: CGFloat = 20
    private let gridGutter: CGFloat = 17
    private let gridRowSpacing: CGFloat = 24
    
    // Palette matched to High-Fidelity (Home / Detail / Checkout) PDFs
    private let charcoal = Color(red: 0.16, green: 0.15, blue: 0.15)        // #292526
    private let surfaceGray = Color(red: 0.96, green: 0.96, blue: 0.96)     // #F5F5F5
    private let cardBorder = Color(red: 0.89, green: 0.89, blue: 0.89)      // #E3E3E3
    private let textPrimary = Color(red: 0.11, green: 0.10, blue: 0.10)     // #1C1A1A
    private let textSecondary = Color(red: 0.47, green: 0.46, blue: 0.46)   // #787676
    private let starGold = Color(red: 0.99, green: 0.83, blue: 0.22)        // #FCD338
    private let badgeRed = Color(red: 0.94, green: 0.26, blue: 0.34)        // #F04257
    private let visaNavy = Color(red: 0.08, green: 0.21, blue: 0.56)        // #14368F
    
    // Detail Color Swatches (matched to prototype neutral palette)
    private let detailSwatches: [(name: String, color: Color)] = [
        ("Stone", Color(red: 0.48, green: 0.46, blue: 0.46)),
        ("Slate", Color(red: 0.26, green: 0.25, blue: 0.25)),
        ("Black", Color(red: 0.07, green: 0.07, blue: 0.07))
    ]
    
    // Product Catalog (proportional aspect ratios matched to prototype masonry stagger)
    private let products: [HFStoreProduct] = [
        HFStoreProduct(
            title: "Modern Light Clothes",
            subtitle: "T-Shirt",
            price: 212.99,
            originalPrice: 245.99,
            rating: 5.0,
            reviewCountText: "4.120 reviews",
            category: HFCategory.tShirt.rawValue,
            imageName: "a2",
            fallbackColors: [Color(red: 0.58, green: 0.74, blue: 0.90), Color(red: 0.78, green: 0.20, blue: 0.22)],
            availableSizes: ["S", "M", "L", "XL"],
            description: "Relaxed streetwear silhouette paired with lightweight cotton blend fabric for clean everyday comfort and movement.",
            imageAspectRatio: 0.72, // Left 1: shorter card
            reviews: [
                HFProductReview(author: "Priya N.", rating: 5, dateText: "Dec 18, 2026", comment: "Soft fabric and great oversized drape."),
                HFProductReview(author: "Rohan K.", rating: 5, dateText: "Dec 11, 2026", comment: "Color holds up well after washing.")
            ]
        ),
        HFStoreProduct(
            title: "Light Dress Bless",
            subtitle: "Dress modern",
            price: 162.99,
            originalPrice: 190.99,
            rating: 5.0,
            reviewCountText: "7.932 reviews",
            category: HFCategory.dress.rawValue,
            imageName: "a1",
            fallbackColors: [Color(red: 0.16, green: 0.16, blue: 0.18), Color(red: 0.85, green: 0.77, blue: 0.78)],
            availableSizes: ["S", "M", "L", "XL"],
            description: "Its simple and elegant shape makes it perfect for those of you who want minimalist clothes with tailored structure and effortless poise for day or evening wear.",
            imageAspectRatio: 0.61, // Right 1: taller card
            reviews: [
                HFProductReview(author: "Amanda M.", rating: 5, dateText: "Dec 20, 2026", comment: "Minimalist cut fits cleanly on the shoulders."),
                HFProductReview(author: "Neha S.", rating: 5, dateText: "Dec 14, 2026", comment: "Exactly as shown in the photos, feels premium."),
                HFProductReview(author: "Claire D.", rating: 5, dateText: "Dec 02, 2026", comment: "Easy to dress up or wear casually.")
            ]
        ),
        HFStoreProduct(
            title: "Urban Satin Layer",
            subtitle: "Modern",
            price: 184.50,
            originalPrice: 215.00,
            rating: 4.9,
            reviewCountText: "2.481 reviews",
            category: HFCategory.modern.rawValue,
            imageName: "a3",
            fallbackColors: [Color(red: 0.78, green: 0.75, blue: 0.71), Color(red: 0.36, green: 0.34, blue: 0.31)],
            availableSizes: ["S", "M", "L", "XL"],
            description: "Structured neutral outerwear finished with matte satin sheen for cool transitional days.",
            imageAspectRatio: 0.66, // Left 2: taller card balancing Right 1
            reviews: [
                HFProductReview(author: "Kiran P.", rating: 5, dateText: "Dec 15, 2026", comment: "Lightweight and looks sharp layered over basics.")
            ]
        ),
        HFStoreProduct(
            title: "Minimal Warm Knit",
            subtitle: "Dress modern",
            price: 149.99,
            originalPrice: 179.99,
            rating: 4.8,
            reviewCountText: "1.904 reviews",
            category: HFCategory.dress.rawValue,
            imageName: "a4",
            fallbackColors: [Color(red: 0.84, green: 0.78, blue: 0.70), Color(red: 0.56, green: 0.50, blue: 0.44)],
            availableSizes: ["S", "M", "L", "XL"],
            description: "Fine-gauge warm knit cut with a clean neckline that pairs naturally with monochrome looks.",
            imageAspectRatio: 0.76, // Right 2: shorter card balancing Left 2
            reviews: [
                HFProductReview(author: "Sanya R.", rating: 5, dateText: "Dec 10, 2026", comment: "Really comfortable knit with neat stitching.")
            ]
        ),
        HFStoreProduct(
            title: "Modern Light Clothes",
            subtitle: "T-Shirt",
            price: 255.99,
            originalPrice: 275.99,
            rating: 5.0,
            reviewCountText: "4.120 reviews",
            category: HFCategory.tShirt.rawValue,
            imageName: "jfy_1",
            fallbackColors: [Color(red: 0.58, green: 0.74, blue: 0.90), Color(red: 0.78, green: 0.20, blue: 0.22)],
            availableSizes: ["S", "M", "L", "XL"],
            description: "Relaxed streetwear silhouette paired with lightweight cotton blend fabric for clean everyday comfort and movement.",
            imageAspectRatio: 0.72, // Left 1: shorter card
            reviews: [
                HFProductReview(author: "Priya N.", rating: 5, dateText: "Dec 18, 2026", comment: "Soft fabric and great oversized drape."),
                HFProductReview(author: "Rohan K.", rating: 5, dateText: "Dec 11, 2026", comment: "Color holds up well after washing.")
            ]
        ),
        HFStoreProduct(
            title: "Light Dress Bless",
            subtitle: "Dress modern",
            price: 155.99,
            originalPrice: 175.99,
            rating: 5.0,
            reviewCountText: "7.932 reviews",
            category: HFCategory.dress.rawValue,
            imageName: "jfy_2",
            fallbackColors: [Color(red: 0.16, green: 0.16, blue: 0.18), Color(red: 0.85, green: 0.77, blue: 0.78)],
            availableSizes: ["S", "M", "L", "XL"],
            description: "Its simple and elegant shape makes it perfect for those of you who want minimalist clothes with tailored structure and effortless poise for day or evening wear.",
            imageAspectRatio: 0.61, // Right 1: taller card
            reviews: [
                HFProductReview(author: "Amanda M.", rating: 5, dateText: "Dec 20, 2026", comment: "Minimalist cut fits cleanly on the shoulders."),
                HFProductReview(author: "Neha S.", rating: 5, dateText: "Dec 14, 2026", comment: "Exactly as shown in the photos, feels premium."),
                HFProductReview(author: "Claire D.", rating: 5, dateText: "Dec 02, 2026", comment: "Easy to dress up or wear casually.")
            ]
        ),
        HFStoreProduct(
            title: "Urban Satin Layer",
            subtitle: "Modern",
            price: 180.50,
            originalPrice: 200.00,
            rating: 4.9,
            reviewCountText: "2.481 reviews",
            category: HFCategory.modern.rawValue,
            imageName: "jfy_3",
            fallbackColors: [Color(red: 0.78, green: 0.75, blue: 0.71), Color(red: 0.36, green: 0.34, blue: 0.31)],
            availableSizes: ["S", "M", "L", "XL"],
            description: "Structured neutral outerwear finished with matte satin sheen for cool transitional days.",
            imageAspectRatio: 0.66, // Left 2: taller card balancing Right 1
            reviews: [
                HFProductReview(author: "Kiran P.", rating: 5, dateText: "Dec 15, 2026", comment: "Lightweight and looks sharp layered over basics.")
            ]
        ),
        HFStoreProduct(
            title: "Minimal Warm Knit",
            subtitle: "Dress modern",
            price: 125.99,
            originalPrice: 155.99,
            rating: 4.8,
            reviewCountText: "1.904 reviews",
            category: HFCategory.dress.rawValue,
            imageName: "jfy_4",
            fallbackColors: [Color(red: 0.84, green: 0.78, blue: 0.70), Color(red: 0.56, green: 0.50, blue: 0.44)],
            availableSizes: ["S", "M", "L", "XL"],
            description: "Fine-gauge warm knit cut with a clean neckline that pairs naturally with monochrome looks.",
            imageAspectRatio: 0.76, // Right 2: shorter card balancing Left 2
            reviews: [
                HFProductReview(author: "Sanya R.", rating: 5, dateText: "Dec 10, 2026", comment: "Really comfortable knit with neat stitching.")
            ]
        ),
        HFStoreProduct(
            title: "Mono Essential Tee",
            subtitle: "T-Shirt",
            price: 120.00,
            originalPrice: 145.00,
            rating: 4.9,
            reviewCountText: "1.125 reviews",
            category: HFCategory.tShirt.rawValue,
            imageName: "jfy_5",
            fallbackColors: [Color(red: 0.74, green: 0.76, blue: 0.79), Color(red: 0.28, green: 0.30, blue: 0.34)],
            availableSizes: ["S", "M", "L", "XL"],
            description: "Breathable heavyweight tee tailored with dropped shoulders and minimal branding.",
            imageAspectRatio: 0.74,
            reviews: [
                HFProductReview(author: "Dev M.", rating: 5, dateText: "Dec 06, 2026", comment: "Great daily staple.")
            ]
        )
    ]
    
    // Computed Properties
    private var selectedCard: HFSavedCard {
        savedCards.first(where: { $0.id == selectedCardId }) ?? savedCards[0]
    }
    
    private var filteredProducts: [HFStoreProduct] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        let list = products.filter { product in
            let matchesCategory = selectedCategory == .all || product.category == selectedCategory.rawValue
            let matchesTab = activeTab != .wishlist || favoriteIds.contains(product.id)
            let matchesPrice = product.price <= maxPriceFilter
            let matchesRating = product.rating >= minRatingFilter
            let matchesQuery = query.isEmpty
            || product.title.lowercased().contains(query)
            || product.subtitle.lowercased().contains(query)
            || product.category.lowercased().contains(query)
            return matchesCategory && matchesTab && matchesPrice && matchesRating && matchesQuery
        }
        
        switch selectedSort {
        case .featured:
            return list
        case .priceLowToHigh:
            return list.sorted { $0.price < $1.price }
        case .priceHighToLow:
            return list.sorted { $0.price > $1.price }
        case .topRated:
            return list.sorted { $0.rating > $1.rating }
        }
    }
    
    private var totalCartCount: Int {
        cartItems.reduce(0) { $0 + $1.quantity }
    }
    
    private var cartSubtotal: Double {
        cartItems.reduce(0) { $0 + $1.lineTotal }
    }
    
    private var shippingFee: Double {
        0.0
    }
    
    private var finalPayableTotal: Double {
        max(0, cartSubtotal + shippingFee - discountAmount)
    }
    
    private var activeFilterCount: Int {
        var count = 0
        if selectedSort != .featured { count += 1 }
        if maxPriceFilter < 300.0 { count += 1 }
        if minRatingFilter > 0.0 { count += 1 }
        return count
    }
    
    // MARK: - Body
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            switch currentPage {
            case .home:
                if activeTab == .profile {
                    profileScreen
                } else {
                    homeScreen
                }
            case .detail(let product):
                detailScreen(product: product)
            case .checkout:
                checkoutScreen
            }
            
            // Floating Dark Pill Tab Bar (Home / Wishlist / Profile)
            if case .home = currentPage {
                floatingTabBar
                    .padding(.horizontal, screenMargin)
                    .padding(.bottom, 12)
            }
            
            // Toast notification when adding from Detail
            if showAddedToast {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Added to your bag")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(charcoal)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
                .padding(.bottom, 86)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            // Checkout Processing / Confirmation Overlay
            if paymentFlowState != .idle {
                paymentStatusOverlay
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onAppear {
            if selectedCardId == nil {
                selectedCardId = savedCards.first?.id
            }
            if favoriteIds.isEmpty, products.count >= 2 {
                favoriteIds.insert(products[1].id)
            }
            if cartItems.isEmpty, products.count >= 2 {
                cartItems = [
                    HFCartItem(product: products[0], selectedSize: "L", selectedColorIndex: 2, quantity: 4),
                    HFCartItem(product: products[1], selectedSize: "M", selectedColorIndex: 2, quantity: 1)
                ]
            }
        }
        .sheet(isPresented: $showFilterSheet) {
            filterBottomSheet
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showShippingSheet) {
            shippingCardSheet
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showPromoSheet) {
            promoCodeSheet
                .presentationDetents([.height(260)])
        }
        .sheet(isPresented: $showReviewsSheet) {
            if case .detail(let product) = currentPage {
                reviewsBottomSheet(for: product)
                    .presentationDetents([.medium])
            }
        }
    }
    
    // MARK: - 1. Home Screen (Aligned 50/50 Staggered Masonry Grid)
    private var homeScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                // Header: Greeting + Name + Circular User Avatar
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(activeTab == .wishlist ? "Saved Items" : "Hello, Welcome 👋")
                            .font(.system(size: 13))
                            .foregroundColor(textSecondary)
                        
                        Text(activeTab == .wishlist ? "My Wishlist" : "Albert Stevano")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                    }
                    
                    Spacer()
                    
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.snappy) {
                            activeTab = .profile
                        }
                    } label: {
                        HFProductImageView(
                            imageName: "jfy_1",
                            fallbackColors: [surfaceGray, surfaceGray],
                            contentAlignment: .top
                        )
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, screenMargin)
                .padding(.top, 10)
                
                // Search Bar + Dark Rounded-Square Filter Button
                HStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(textSecondary)
                        
                        TextField("Search clothes...", text: $searchText)
                            .font(.system(size: 14.5))
                            .foregroundColor(textPrimary)
                            .submitLabel(.search)
                        
                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 15))
                                    .foregroundColor(textSecondary.opacity(0.75))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(cardBorder, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        showFilterSheet = true
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(charcoal)
                                .frame(width: 48, height: 48)
                                .overlay(
                                    Image(systemName: "slider.horizontal.3")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.white)
                                )
                            
                            if activeFilterCount > 0 {
                                Circle()
                                    .fill(badgeRed)
                                    .frame(width: 10, height: 10)
                                    .offset(x: 2, y: -2)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, screenMargin)
                
                // Edge-to-Edge Category Chips with Icons
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(HFCategory.allCases) { category in
                            let isSelected = selectedCategory == category
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.snappy(duration: 0.22)) {
                                    selectedCategory = category
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: category.iconName)
                                        .font(.system(size: 13.5, weight: .medium))
                                    Text(category.rawValue)
                                        .font(.system(size: 13, weight: .medium))
                                }
                                .foregroundColor(isSelected ? .white : textPrimary)
                                .padding(.horizontal, 14)
                                .frame(height: 36)
                                .background(isSelected ? charcoal : Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(isSelected ? charcoal : cardBorder, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, screenMargin)
                }
                
                // Staggered 2-Column Masonry Grid (Strict Equal 50/50 Widths)
                let items = filteredProducts
                if items.isEmpty {
                    emptyStateView
                        .padding(.horizontal, screenMargin)
                } else {
                    let leftColumn = items.enumerated().filter { $0.offset.isMultiple(of: 2) }.map(\.element)
                    let rightColumn = items.enumerated().filter { !$0.offset.isMultiple(of: 2) }.map(\.element)
                    
                    HStack(alignment: .top, spacing: gridGutter) {
                        LazyVStack(alignment: .leading, spacing: gridRowSpacing) {
                            ForEach(leftColumn) { product in
                                masonryProductCard(product)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .top)
                        
                        LazyVStack(alignment: .leading, spacing: gridRowSpacing) {
                            ForEach(rightColumn) { product in
                                masonryProductCard(product)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .top)
                    }
                    .padding(.horizontal, screenMargin)
                    .padding(.top, 2)
                }
            }
            .padding(.bottom, 112)
        }
        .scrollDismissesKeyboard(.interactively)
    }
    
    private func masonryProductCard(_ product: HFStoreProduct) -> some View {
        let isFav = favoriteIds.contains(product.id)
        
        return VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .topTrailing) {
                Color.clear
                    .frame(maxWidth: .infinity)
                    .aspectRatio(product.imageAspectRatio, contentMode: .fit)
                    .overlay {
                        HFProductImageView(
                            imageName: product.imageName,
                            fallbackColors: product.fallbackColors,
                            contentAlignment: .top
                        )
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .onTapGesture {
                        openDetail(product)
                    }
                
                Button {
                    toggleFavorite(product.id)
                } label: {
                    Circle()
                        .fill(charcoal.opacity(0.92))
                        .frame(width: 28, height: 28)
                        .overlay(
                            Image(systemName: isFav ? "heart.fill" : "heart")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white)
                        )
                }
                .buttonStyle(.plain)
                .padding(10)
            }
            
            Text(product.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(textPrimary)
                .lineLimit(1)
                .padding(.top, 2)
            
            Text(product.subtitle)
                .font(.system(size: 11.5))
                .foregroundColor(textSecondary)
                .lineLimit(1)
            
            HStack(spacing: 20) {
                Text(formatCurrency(product.price))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .monospacedDigit()
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(starGold)
                    
                    Text(String(format: "%.1f", product.rating))
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .monospacedDigit()
                }
                
                Spacer(minLength: 0)
            }
            .padding(.top, 1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture {
            openDetail(product)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: activeTab == .wishlist ? "heart.slash" : "magnifyingglass")
                .font(.system(size: 32, weight: .light))
                .foregroundColor(textSecondary)
            
            Text(activeTab == .wishlist ? "No favorites yet" : "No clothes match your search")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(textPrimary)
            
            Button {
                withAnimation(.snappy) {
                    searchText = ""
                    selectedCategory = .all
                    maxPriceFilter = 300.0
                    minRatingFilter = 0.0
                    selectedSort = .featured
                    activeTab = .home
                }
            } label: {
                Text("Explore All Items")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .frame(height: 38)
                    .background(charcoal)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 64)
    }
    
    // MARK: - 2. Detail Screen (Matched to High-Fidelity ( Detail )_3.pdf)
    private func detailScreen(product: HFStoreProduct) -> some View {
        ZStack(alignment: .bottom) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Hero Image with Back & Favorite Circles
                    ZStack(alignment: .top) {
                        Color.clear
                            .frame(maxWidth: .infinity)
                            .aspectRatio(0.89, contentMode: .fit)
                            .overlay {
                                HFProductImageView(
                                    imageName: product.imageName,
                                    fallbackColors: product.fallbackColors,
                                    contentAlignment: .top
                                )
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        
                        HStack {
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.snappy(duration: 0.24)) {
                                    activeTab = returnTabFromDetail
                                    currentPage = .home
                                }
                            } label: {
                                Circle()
                                    .fill(Color.white.opacity(0.95))
                                    .frame(width: 40, height: 40)
                                    .shadow(color: .black.opacity(0.10), radius: 8, y: 3)
                                    .overlay(
                                        Image(systemName: "chevron.left")
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(textPrimary)
                                    )
                            }
                            .buttonStyle(.plain)
                            
                            Spacer()
                            
                            let isFav = favoriteIds.contains(product.id)
                            Button {
                                toggleFavorite(product.id)
                            } label: {
                                Circle()
                                    .fill(Color.white.opacity(0.95))
                                    .frame(width: 40, height: 40)
                                    .shadow(color: .black.opacity(0.10), radius: 8, y: 3)
                                    .overlay(
                                        Image(systemName: isFav ? "heart.fill" : "heart")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(textPrimary)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 14)
                    }
                    
                    // Title + Rating (Left) & Quantity Stepper (Right)
                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(product.title)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(textPrimary)
                                .lineLimit(2)
                            
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                showReviewsSheet = true
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 13))
                                        .foregroundColor(starGold)
                                    
                                    Text(String(format: "%.1f", product.rating))
                                        .font(.system(size: 12.5, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                    
                                    Text("(\(product.reviewCountText))")
                                        .font(.system(size: 12.5))
                                        .foregroundColor(Color(red: 0.25, green: 0.45, blue: 0.85))
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        
                        Spacer()
                        
                        // Quantity Stepper (- 1 +)
                        HStack(spacing: 12) {
                            Button {
                                if detailQuantity > 1 {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    detailQuantity -= 1
                                }
                            } label: {
                                Circle()
                                    .stroke(cardBorder, lineWidth: 1)
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        Image(systemName: "minus")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(detailQuantity > 1 ? textPrimary : textSecondary.opacity(0.45))
                                    )
                            }
                            .buttonStyle(.plain)
                            
                            Text("\(detailQuantity)")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(textPrimary)
                                .monospacedDigit()
                                .frame(minWidth: 16)
                            
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                detailQuantity += 1
                            } label: {
                                Circle()
                                    .stroke(cardBorder, lineWidth: 1)
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        Image(systemName: "plus")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(textPrimary)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    // Inline Expandable Description ("... Read More...")
                    Button {
                        withAnimation(.snappy(duration: 0.2)) {
                            isDescriptionExpanded.toggle()
                        }
                    } label: {
                        Group {
                            if isDescriptionExpanded || product.description.count <= 92 {
                                Text(product.description)
                                    .foregroundColor(textSecondary)
                                + Text(product.description.count > 92 ? " Read Less" : "")
                                    .fontWeight(.bold)
                                    .foregroundColor(textPrimary)
                            } else {
                                Text(truncatedDescription(product.description, limit: 92))
                                    .foregroundColor(textSecondary)
                                + Text(" Read More...")
                                    .fontWeight(.bold)
                                    .foregroundColor(textPrimary)
                            }
                        }
                        .font(.system(size: 13.5))
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    
                    Rectangle()
                        .fill(surfaceGray)
                        .frame(height: 1)
                    
                    // Aligned 2-Column Choose Size & Color Row
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Choose Size")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(textPrimary)
                            
                            HStack(spacing: 8) {
                                ForEach(product.availableSizes, id: \.self) { size in
                                    let isSelected = detailSelectedSize == size
                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        detailSelectedSize = size
                                    } label: {
                                        Text(size)
                                            .font(.system(size: 12.5, weight: isSelected ? .bold : .medium))
                                            .foregroundColor(isSelected ? .white : textPrimary)
                                            .frame(width: 30, height: 30)
                                            .background(isSelected ? charcoal : Color.white)
                                            .overlay(
                                                Circle()
                                                    .stroke(isSelected ? charcoal : cardBorder, lineWidth: 1)
                                            )
                                            .clipShape(Circle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Color")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(textPrimary)
                            
                            HStack(spacing: 10) {
                                ForEach(detailSwatches.indices, id: \.self) { idx in
                                    let isSelected = detailSelectedColorIndex == idx
                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        detailSelectedColorIndex = idx
                                    } label: {
                                        Circle()
                                            .fill(detailSwatches[idx].color)
                                            .frame(width: 26, height: 26)
                                            .overlay(
                                                Circle()
                                                    .stroke(charcoal, lineWidth: isSelected ? 2 : 0)
                                                    .padding(-3)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.trailing, 3)
                        }
                    }
                }
                .padding(.horizontal, screenMargin)
                .padding(.top, 8)
                .padding(.bottom, 108)
            }
            
            // Bottom Fixed CTA: Add to Cart | $162.99 $190.99
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [Color.white.opacity(0), Color.white],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 18)
                
                Button {
                    addDetailItemToCart(product)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "cart")
                            .font(.system(size: 16, weight: .semibold))
                        
                        Text("Add to Cart")
                            .font(.system(size: 14.5, weight: .bold))
                        
                        Text("|")
                            .font(.system(size: 14))
                            .opacity(0.45)
                        
                        Text(formatCurrency(product.price * Double(detailQuantity)))
                            .font(.system(size: 14.5, weight: .bold))
                            .monospacedDigit()
                        
                        if let original = product.originalPrice {
                            Text(formatCurrency(original * Double(detailQuantity)))
                                .font(.system(size: 11.5))
                                .strikethrough()
                                .opacity(0.70)
                                .monospacedDigit()
                        }
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(charcoal)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, screenMargin)
                .padding(.bottom, 16)
                .background(Color.white.ignoresSafeArea(edges: .bottom))
            }
        }
    }
    
    // MARK: - 3. Checkout Screen (High-Fidelity ( Chekout )_2.pdf)
    private var checkoutScreen: some View {
        VStack(spacing: 0) {
            // Top Bar: Back Circle + "Checkout" + 2-Line Menu Circle
            HStack {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.snappy(duration: 0.24)) {
                        activeTab = .home
                        currentPage = .home
                    }
                } label: {
                    Circle()
                        .stroke(cardBorder, lineWidth: 1)
                        .background(Circle().fill(Color.white))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "chevron.left")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(textPrimary)
                        )
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text("Checkout")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Menu {
                    Button {
                        promoErrorText = nil
                        promoInput = appliedPromoCode ?? ""
                        showPromoSheet = true
                    } label: {
                        Label("Apply Promo Code", systemImage: "tag")
                    }
                    
                    Button {
                        showShippingSheet = true
                    } label: {
                        Label("Edit Shipping & Card", systemImage: "creditcard")
                    }
                    
                    if !cartItems.isEmpty {
                        Button(role: .destructive) {
                            withAnimation(.snappy) {
                                cartItems.removeAll()
                                discountAmount = 0
                                appliedPromoCode = nil
                            }
                        } label: {
                            Label("Clear Bag", systemImage: "trash")
                        }
                    }
                } label: {
                    Circle()
                        .stroke(cardBorder, lineWidth: 1)
                        .background(Circle().fill(Color.white))
                        .frame(width: 40, height: 40)
                        .overlay(
                            VStack(spacing: 4) {
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(textPrimary)
                                    .frame(width: 14, height: 1.6)
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(textPrimary)
                                    .frame(width: 14, height: 1.6)
                            }
                        )
                }
            }
            .padding(.horizontal, screenMargin)
            .padding(.top, 10)
            .padding(.bottom, 16)
            
            if cartItems.isEmpty {
                Spacer()
                VStack(spacing: 14) {
                    Image(systemName: "bag")
                        .font(.system(size: 40, weight: .light))
                        .foregroundColor(textSecondary)
                    Text("Your bag is empty")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(textPrimary)
                    Button {
                        withAnimation(.snappy) {
                            activeTab = .home
                            currentPage = .home
                        }
                    } label: {
                        Text("Continue Shopping")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 22)
                            .frame(height: 44)
                            .background(charcoal)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(cartItems.enumerated()), id: \.element.id) { index, item in
                            checkoutItemRow(item)
                            
                            if index < cartItems.count - 1 {
                                Rectangle()
                                    .fill(surfaceGray)
                                    .frame(height: 1)
                                    .padding(.vertical, 16)
                            }
                        }
                        
                        Text("Shipping Information")
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.top, 26)
                            .padding(.bottom, 12)
                        
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            showShippingSheet = true
                        } label: {
                            HStack(spacing: 12) {
                                cardBrandBadge(for: selectedCard)
                                
                                Text("**** **** **** \(selectedCard.lastFour)")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(textPrimary)
                                    .monospacedDigit()
                                
                                Spacer()
                                
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(textPrimary)
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 60)
                            .background(surfaceGray)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        
                        VStack(spacing: 12) {
                            checkoutSummaryRow(
                                label: "Total (\(totalCartCount) \(totalCartCount == 1 ? "item" : "items"))",
                                value: formatCurrency(cartSubtotal)
                            )
                            checkoutSummaryRow(
                                label: "Shipping Fee",
                                value: formatCurrency(shippingFee)
                            )
                            checkoutSummaryRow(
                                label: appliedPromoCode != nil ? "Discount (\(appliedPromoCode!))" : "Discount",
                                value: discountAmount > 0 ? "-\(formatCurrency(discountAmount))" : "$0.00"
                            )
                            
                            Rectangle()
                                .fill(surfaceGray)
                                .frame(height: 1)
                                .padding(.vertical, 2)
                            
                            checkoutSummaryRow(
                                label: "Sub Total",
                                value: formatCurrency(finalPayableTotal),
                                isBold: true
                            )
                        }
                        .padding(.top, 24)
                        .padding(.bottom, 28)
                    }
                    .padding(.horizontal, screenMargin)
                }
                
                Button {
                    startPaymentFlow()
                } label: {
                    Text("Pay")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(charcoal)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, screenMargin)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .background(Color.white.ignoresSafeArea(edges: .bottom))
            }
        }
    }
    
    private func checkoutItemRow(_ item: HFCartItem) -> some View {
        HStack(alignment: .center, spacing: 14) {
            HFProductImageView(
                imageName: item.product.imageName,
                fallbackColors: item.product.fallbackColors,
                contentAlignment: .top
            )
            .frame(width: 74, height: 74)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .onTapGesture {
                openDetail(item.product)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.product.title)
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(textPrimary)
                            .lineLimit(1)
                        
                        Text(item.product.subtitle)
                            .font(.system(size: 11.5))
                            .foregroundColor(textSecondary)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    Menu {
                        Button {
                            favoriteIds.insert(item.product.id)
                        } label: {
                            Label("Save to Wishlist", systemImage: "heart")
                        }
                        Button(role: .destructive) {
                            removeCartItem(id: item.id)
                        } label: {
                            Label("Remove Item", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .frame(width: 28, height: 24)
                            .contentShape(Rectangle())
                    }
                }
                
                Spacer(minLength: 6)
                
                HStack {
                    Text(formatCurrency(item.product.price))
                        .font(.system(size: 14.5, weight: .bold))
                        .foregroundColor(textPrimary)
                        .monospacedDigit()
                    
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Button {
                            updateCartQuantity(id: item.id, delta: -1)
                        } label: {
                            Circle()
                                .stroke(cardBorder, lineWidth: 1)
                                .frame(width: 26, height: 26)
                                .overlay(
                                    Image(systemName: "minus")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                )
                        }
                        .buttonStyle(.plain)
                        
                        Text("\(item.quantity)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(textPrimary)
                            .monospacedDigit()
                            .frame(minWidth: 14)
                        
                        Button {
                            updateCartQuantity(id: item.id, delta: 1)
                        } label: {
                            Circle()
                                .stroke(cardBorder, lineWidth: 1)
                                .frame(width: 26, height: 26)
                                .overlay(
                                    Image(systemName: "plus")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .frame(height: 74)
        }
    }
    
    private func cardBrandBadge(for card: HFSavedCard) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color.white)
                .frame(width: 48, height: 30)
            
            if card.brand == "VISA" {
                Text("VISA")
                    .font(.system(size: 13, weight: .black, design: .default))
                    .italic()
                    .foregroundColor(visaNavy)
            } else {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.92, green: 0.14, blue: 0.16))
                        .frame(width: 16, height: 16)
                        .offset(x: -5)
                    Circle()
                        .fill(Color(red: 0.97, green: 0.62, blue: 0.11).opacity(0.92))
                        .frame(width: 16, height: 16)
                        .offset(x: 5)
                }
            }
        }
    }
    
    private func checkoutSummaryRow(label: String, value: String, isBold: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: isBold ? .bold : .regular))
                .foregroundColor(textPrimary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(textPrimary)
                .monospacedDigit()
        }
    }
    
    // MARK: - 4. Lightweight Profile Tab
    private var profileScreen: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 14) {
                HFProductImageView(
                    imageName: "a1",
                    fallbackColors: [surfaceGray, surfaceGray],
                    contentAlignment: .top
                )
                .frame(width: 64, height: 64)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Albert Stevano")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(textPrimary)
                    Text("albert.stevano@example.com")
                        .font(.system(size: 13))
                        .foregroundColor(textSecondary)
                }
            }
            .padding(.top, 20)
            
            VStack(spacing: 12) {
                profileRow(icon: "bag", title: "Shopping Bag", value: "\(totalCartCount) items") {
                    withAnimation(.snappy) { currentPage = .checkout }
                }
                profileRow(icon: "heart", title: "Saved Favorites", value: "\(favoriteIds.count) items") {
                    withAnimation(.snappy) { activeTab = .wishlist }
                }
                profileRow(icon: "creditcard", title: "Payment Card", value: "\(selectedCard.brand) •••• \(selectedCard.lastFour)") {
                    showShippingSheet = true
                }
                profileRow(icon: "mappin.and.ellipse", title: "Shipping Address", value: "Edit") {
                    showShippingSheet = true
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, screenMargin)
        .padding(.bottom, 108)
    }
    
    private func profileRow(icon: String, title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Circle()
                    .fill(surfaceGray)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(textPrimary)
                    )
                
                Text(title)
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Text(value)
                    .font(.system(size: 13))
                    .foregroundColor(textSecondary)
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(textSecondary)
            }
            .padding(.horizontal, 14)
            .frame(height: 60)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(cardBorder, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 5. Floating Dark Pill Tab Bar
    private var floatingTabBar: some View {
        HStack {
            tabBarItem(icon: activeTab == .home ? "house.fill" : "house", tab: .home, showBadge: false)
            Spacer()
            tabBarItem(icon: "bag", tab: .bag, showBadge: totalCartCount > 0)
            Spacer()
            tabBarItem(icon: activeTab == .wishlist ? "heart.fill" : "heart", tab: .wishlist, showBadge: false)
            Spacer()
            tabBarItem(icon: activeTab == .profile ? "person.fill" : "person", tab: .profile, showBadge: false)
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
        .background(charcoal)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.20), radius: 14, y: 6)
    }
    
    private func tabBarItem(icon: String, tab: Tab, showBadge: Bool) -> some View {
        let isSelected = activeTab == tab
        
        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if tab == .bag {
                withAnimation(.snappy(duration: 0.24)) {
                    currentPage = .checkout
                }
            } else {
                withAnimation(.snappy(duration: 0.22)) {
                    activeTab = tab
                    currentPage = .home
                }
            }
        } label: {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(isSelected ? 0.12 : 0.06))
                    .frame(width: 44, height: 44)
                
                VStack(spacing: 3) {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                        
                        if showBadge {
                            Circle()
                                .fill(badgeRed)
                                .frame(width: 8, height: 8)
                                .offset(x: 3, y: -2)
                        }
                    }
                    
                    Circle()
                        .fill(isSelected ? Color.white : Color.clear)
                        .frame(width: 4, height: 4)
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Sheets & Overlays
    private var filterBottomSheet: some View {
        NavigationStack {
            Form {
                Section("Sort By") {
                    Picker("Sort", selection: $selectedSort) {
                        ForEach(HFSortOption.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                
                Section("Max Price: \(formatCurrency(maxPriceFilter))") {
                    Slider(value: $maxPriceFilter, in: 100...300, step: 10)
                        .tint(charcoal)
                }
                
                Section("Minimum Rating") {
                    Picker("Rating", selection: $minRatingFilter) {
                        Text("Any").tag(0.0)
                        Text("4.8+").tag(4.8)
                        Text("4.9+").tag(4.9)
                        Text("5.0 only").tag(5.0)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Filter Clothes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") {
                        selectedSort = .featured
                        maxPriceFilter = 300.0
                        minRatingFilter = 0.0
                        selectedCategory = .all
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        showFilterSheet = false
                    }
                }
            }
        }
    }
    
    private var shippingCardSheet: some View {
        NavigationStack {
            Form {
                Section("Select Payment Method") {
                    ForEach(savedCards) { card in
                        Button {
                            selectedCardId = card.id
                        } label: {
                            HStack(spacing: 12) {
                                cardBrandBadge(for: card)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(card.brand) •••• \(card.lastFour)")
                                        .font(.system(size: 14.5, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                    Text("Expires \(card.expiry)")
                                        .font(.system(size: 12))
                                        .foregroundColor(textSecondary)
                                }
                                Spacer()
                                if selectedCard.id == card.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(charcoal)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                Section("Shipping Address") {
                    TextField("Enter shipping address", text: $shippingAddress, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Shipping Information")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showShippingSheet = false }
                }
            }
        }
    }
    
    private var promoCodeSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("Try SHOP10 for 10% off your order.")
                    .font(.system(size: 13))
                    .foregroundColor(textSecondary)
                
                TextField("Enter promo code", text: $promoInput)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 14)
                    .frame(height: 46)
                    .background(surfaceGray)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                
                if let promoErrorText {
                    Text(promoErrorText)
                        .font(.system(size: 12.5))
                        .foregroundColor(badgeRed)
                }
                
                Button {
                    applyPromoCode()
                } label: {
                    Text("Apply Code")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(charcoal)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            .padding(20)
            .navigationTitle("Promo Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { showPromoSheet = false }
                }
            }
        }
    }
    
    private func reviewsBottomSheet(for product: HFStoreProduct) -> some View {
        NavigationStack {
            List(product.reviews) { review in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(review.author)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(textPrimary)
                        Spacer()
                        Text(review.dateText)
                            .font(.system(size: 12))
                            .foregroundColor(textSecondary)
                    }
                    
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= review.rating ? "star.fill" : "star")
                                .font(.system(size: 11))
                                .foregroundColor(starGold)
                        }
                    }
                    
                    Text(review.comment)
                        .font(.system(size: 13.5))
                        .foregroundColor(textSecondary)
                }
                .padding(.vertical, 4)
            }
            .navigationTitle("\(product.title) Reviews")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showReviewsSheet = false }
                }
            }
        }
    }
    
    private var paymentStatusOverlay: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
            
            VStack(spacing: 14) {
                if paymentFlowState == .processing {
                    ProgressView()
                        .scaleEffect(1.25)
                        .tint(charcoal)
                        .padding(.top, 8)
                    
                    Text("Processing payment...")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(textPrimary)
                    
                    Text("Charging \(selectedCard.brand) •••• \(selectedCard.lastFour)")
                        .font(.system(size: 13))
                        .foregroundColor(textSecondary)
                } else {
                    ZStack {
                        Circle()
                            .fill(charcoal)
                            .frame(width: 56, height: 56)
                        Image(systemName: "checkmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Text("Payment Successful!")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(textPrimary)
                    
                    Text("Paid \(formatCurrency(paidAmountSnapshot)) with \(selectedCard.brand) •••• \(selectedCard.lastFour).")
                        .font(.system(size: 13.5))
                        .foregroundColor(textSecondary)
                        .multilineTextAlignment(.center)
                    
                    Button {
                        withAnimation(.snappy) {
                            paymentFlowState = .idle
                            cartItems.removeAll()
                            discountAmount = 0.0
                            appliedPromoCode = nil
                            activeTab = .home
                            currentPage = .home
                        }
                    } label: {
                        Text("Back to Home")
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(charcoal)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 6)
                }
            }
            .padding(24)
            .frame(maxWidth: 310)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.14), radius: 18, y: 8)
        }
    }
    
    // MARK: - Helpers & Actions
    private func truncatedDescription(_ text: String, limit: Int) -> String {
        guard text.count > limit else { return text }
        let prefix = text.prefix(limit)
        if let lastSpace = prefix.lastIndex(of: " ") {
            return String(prefix[..<lastSpace]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return String(prefix).trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func openDetail(_ product: HFStoreProduct) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        returnTabFromDetail = activeTab
        detailQuantity = 1
        detailSelectedSize = product.availableSizes.contains("L") ? "L" : (product.availableSizes.first ?? "M")
        detailSelectedColorIndex = 2
        isDescriptionExpanded = false
        withAnimation(.snappy(duration: 0.24)) {
            currentPage = .detail(product)
        }
    }
    
    private func toggleFavorite(_ productId: UUID) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.snappy(duration: 0.18)) {
            if favoriteIds.contains(productId) {
                favoriteIds.remove(productId)
            } else {
                favoriteIds.insert(productId)
            }
        }
    }
    
    private func addDetailItemToCart(_ product: HFStoreProduct) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if let index = cartItems.firstIndex(where: {
            $0.product.id == product.id
            && $0.selectedSize == detailSelectedSize
            && $0.selectedColorIndex == detailSelectedColorIndex
        }) {
            cartItems[index].quantity += detailQuantity
        } else {
            cartItems.append(
                HFCartItem(
                    product: product,
                    selectedSize: detailSelectedSize,
                    selectedColorIndex: detailSelectedColorIndex,
                    quantity: detailQuantity
                )
            )
        }
        recalculatePromoIfNeeded()
        
        withAnimation(.snappy) {
            showAddedToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeOut(duration: 0.2)) {
                showAddedToast = false
            }
        }
    }
    
    private func updateCartQuantity(id: UUID, delta: Int) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        guard let index = cartItems.firstIndex(where: { $0.id == id }) else { return }
        let newQty = cartItems[index].quantity + delta
        if newQty <= 0 {
            withAnimation(.snappy) {
                cartItems.remove(at: index)
            }
        } else {
            cartItems[index].quantity = newQty
        }
        recalculatePromoIfNeeded()
    }
    
    private func removeCartItem(id: UUID) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        withAnimation(.snappy) {
            cartItems.removeAll { $0.id == id }
        }
        recalculatePromoIfNeeded()
    }
    
    private func applyPromoCode() {
        let code = promoInput.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if code == "SHOP10" {
            appliedPromoCode = code
            promoErrorText = nil
            recalculatePromoIfNeeded()
            showPromoSheet = false
        } else {
            promoErrorText = "Invalid code. Try SHOP10 for 10% off."
        }
    }
    
    private func recalculatePromoIfNeeded() {
        if appliedPromoCode == "SHOP10" {
            discountAmount = (cartSubtotal * 0.10 * 100).rounded() / 100
        } else {
            discountAmount = 0.0
        }
    }
    
    private func startPaymentFlow() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        paidAmountSnapshot = finalPayableTotal
        withAnimation(.easeInOut(duration: 0.2)) {
            paymentFlowState = .processing
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                paymentFlowState = .success
            }
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.currencySymbol = "$"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "$%.2f", value)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        HighFidelityStoreView()
    }
}
