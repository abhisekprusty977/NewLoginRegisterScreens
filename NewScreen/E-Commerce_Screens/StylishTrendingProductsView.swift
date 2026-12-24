//
//  StylishTrendingProductsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct TrendingGridProduct: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let price: String
    let numericPrice: Int
    let rating: Int
    let reviewCount: String
    let imageName: String
    let fallbackSymbol: String
    let imageHeight: CGFloat
}

struct StylishTrendingProductsView: View {
    @Environment(\.dismiss) private var dismiss
    
    // State
    @State private var searchText: String = ""
    @State private var selectedTab: Tab = .home
    @State private var sortOption: SortOption = .featured
    @State private var showSortSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Exact Palette matched to Trending Products.pdf & StylishHomeView
    private let pageBg = Color(red: 0.99, green: 0.99, blue: 0.99)   // #FDFDFD
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35) // #F83758
    private let brandBlue = Color(red: 0.26, green: 0.57, blue: 0.98)// #4392F9
    private let starGold = Color(red: 0.93, green: 0.70, blue: 0.09) // #EDB317
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.50, green: 0.50, blue: 0.50)
    
    private enum Tab {
        case home, wishlist, cart, search, setting
    }
    
    private enum SortOption: String, CaseIterable {
        case featured = "Featured"
        case priceLowToHigh = "Price: Low to High"
        case priceHighToLow = "Price: High to Low"
    }
    
    // Left column items (matched to Trending Products.pdf staggered masonry layout)
    private let leftColumnProducts: [TrendingGridProduct] = [
        TrendingGridProduct(
            title: "Black Winter...",
            subtitle: "Autumn And Winter Casual cotton-padded jacket...",
            price: "₹499",
            numericPrice: 499,
            rating: 4,
            reviewCount: "6,890",
            imageName: "blackwin",
            fallbackSymbol: "tshirt.fill",
            imageHeight: 140
        ),
        TrendingGridProduct(
            title: "Black Dress",
            subtitle: "Solid Black Dress for Women, Sexy Chain Shorts Ladi...",
            price: "₹2,000",
            numericPrice: 2000,
            rating: 4,
            reviewCount: "5,23,456",
            imageName: "dress",
            fallbackSymbol: "figure.dress.line.vertical.figure",
            imageHeight: 196
        ),
        TrendingGridProduct(
            title: "Flare Dress",
            subtitle: "Antheaa Black & Rust Orange Floral Print Tiered Midi F...",
            price: "₹1,990",
            numericPrice: 1990,
            rating: 4,
            reviewCount: "3,35,566",
            imageName: "Flare",
            fallbackSymbol: "sparkles",
            imageHeight: 190
        ),
        TrendingGridProduct(
            title: "Jordan Stay",
            subtitle: "The classic Air Jordan 12 to create a shoe that's fres...",
            price: "₹4,999",
            numericPrice: 4999,
            rating: 4,
            reviewCount: "10,23,456",
            imageName: "Stay",
            fallbackSymbol: "shoe.fill",
            imageHeight: 136
        ),
        TrendingGridProduct(
            title: "Sony PS4",
            subtitle: "Sony PS4 Console, 1TB Slim with 3 Games: Gran Turis...",
            price: "₹1,999",
            numericPrice: 1999,
            rating: 4,
            reviewCount: "8,35,566",
            imageName: "sony",
            fallbackSymbol: "gamecontroller.fill",
            imageHeight: 146
        ),
        TrendingGridProduct(
            title: "D7200 Digital Camera",
            subtitle: "D7200 Digital Camera (Nikon) In New Area...",
            price: "₹26,999",
            numericPrice: 26999,
            rating: 4,
            reviewCount: "67,456",
            imageName: "camera",
            fallbackSymbol: "camera.fill",
            imageHeight: 144
        )
    ]
    
    // Right column items (matched to Trending Products.pdf staggered masonry layout)
    private let rightColumnProducts: [TrendingGridProduct] = [
        TrendingGridProduct(
            title: "Mens Starry",
            subtitle: "Mens Starry Sky Printed Shirt 100% Cotton Fabric",
            price: "₹399",
            numericPrice: 399,
            rating: 4,
            reviewCount: "1,52,344",
            imageName: "mens 1",
            fallbackSymbol: "tshirt.fill",
            imageHeight: 204
        ),
        TrendingGridProduct(
            title: "Pink Embroide...",
            subtitle: "EARTHEN Rose Pink Embroidered Tiered Max...",
            price: "₹1,900",
            numericPrice: 1900,
            rating: 4,
            reviewCount: "45,678",
            imageName: "pink",
            fallbackSymbol: "sparkles",
            imageHeight: 146
        ),
        TrendingGridProduct(
            title: "denim dress",
            subtitle: "Blue cotton denim dress Look 2 Printed cotton dr...",
            price: "₹999",
            numericPrice: 999,
            rating: 4,
            reviewCount: "27,344",
            imageName: "denim",
            fallbackSymbol: "bag.fill",
            imageHeight: 192
        ),
        TrendingGridProduct(
            title: "Realme 7",
            subtitle: "6 GB RAM | 64 GB ROM | Expandable Upto 256...",
            price: "₹3,499",
            numericPrice: 3499,
            rating: 4,
            reviewCount: "3,44,567",
            imageName: "realme",
            fallbackSymbol: "iphone",
            imageHeight: 174
        ),
        TrendingGridProduct(
            title: "Black Jacket 12...",
            subtitle: "This warm and comfortable jacket is great for learni...",
            price: "₹2,999",
            numericPrice: 2999,
            rating: 4,
            reviewCount: "2,23,569",
            imageName: "jacket",
            fallbackSymbol: "tshirt.fill",
            imageHeight: 190
        ),
        TrendingGridProduct(
            title: "men's & boys shoe",
            subtitle: "George Walker Derby Brown Formal Shoes",
            price: "₹999",
            numericPrice: 999,
            rating: 4,
            reviewCount: "13,45,678",
            imageName: "menshoe",
            fallbackSymbol: "shoe.2.fill",
            imageHeight: 146
        )
    ]
    
    private var filteredLeft: [TrendingGridProduct] {
        filterAndSort(leftColumnProducts)
    }
    
    private var filteredRight: [TrendingGridProduct] {
        filterAndSort(rightColumnProducts)
    }
    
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
                        
                        // 3. "52,082+ Iteams" + Sort / Filter Header
                        itemsCountHeader
                            .padding(.horizontal, 16)
                        
                        // 4. Staggered 2-Column Masonry Product Grid
                        HStack(alignment: .top, spacing: 14) {
                            LazyVStack(spacing: 14) {
                                ForEach(filteredLeft) { product in
                                    productCard(product)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            
                            LazyVStack(spacing: 14) {
                                ForEach(filteredRight) { product in
                                    productCard(product)
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 104)
                    }
                    .padding(.top, 4)
                }
            }
            
            // 5. Bottom Tab Bar with Floating Center Cart Button
            bottomTabBar
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationBarHidden(true)
        .confirmationDialog("Sort By", isPresented: $showSortSheet, titleVisibility: .visible) {
            ForEach(SortOption.allCases, id: \.self) { option in
                Button(option.rawValue) {
                    sortOption = option
                }
            }
            Button("Cancel", role: .cancel) {}
        }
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
                    if UIImage(named: "stylish_avatar") != nil {
                        Image("stylish_avatar")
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
    
    // MARK: - 3. Items Count Header ("52,082+ Iteams") + Sort / Filter
    private var itemsCountHeader: some View {
        HStack {
            Text("52,082+ Iteams")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textPrimary)
            
            Spacer()
            
            HStack(spacing: 10) {
                chipActionButton(title: "Sort", icon: "arrow.up.arrow.down") {
                    showSortSheet = true
                }
                chipActionButton(title: "Filter", icon: "line.3.horizontal.decrease") {
                    triggerAlert(title: "Filter", message: "Filter products by category, brand, or price range.")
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
    
    // MARK: - 4. Product Card
    private func productCard(_ product: TrendingGridProduct) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            triggerAlert(
                title: product.title,
                message: "\(product.subtitle)\nPrice: \(product.price)"
            )
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                // Product Image
                Group {
                    if UIImage(named: product.imageName) != nil {
                        Image(product.imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(minWidth: 0, maxWidth: .infinity)
                            .frame(height: product.imageHeight)
                            .clipped()
                    } else {
                        ZStack {
                            Color(red: 0.96, green: 0.96, blue: 0.97)
                            Image(systemName: product.fallbackSymbol)
                                .font(.system(size: 38))
                                .foregroundColor(brandRed.opacity(0.75))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: product.imageHeight)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                
                // Product Details
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .lineLimit(1)
                    
                    Text(product.subtitle)
                        .font(.system(size: 10.5))
                        .foregroundColor(textPrimary.opacity(0.75))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    Text(product.price)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .padding(.top, 2)
                    
                    HStack(spacing: 2) {
                        ForEach(0..<5, id: \.self) { star in
                            Image(systemName: star < product.rating ? "star.fill" : "star")
                                .font(.system(size: 10))
                                .foregroundColor(star < product.rating ? starGold : .gray.opacity(0.35))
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
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 5. Bottom Tab Bar with Floating Center Cart Button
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
    
    // MARK: - Search & Sort Helper
    private func filterAndSort(_ list: [TrendingGridProduct]) -> [TrendingGridProduct] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let filtered = trimmed.isEmpty
        ? list
        : list.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed)
            || $0.subtitle.localizedCaseInsensitiveContains(trimmed)
        }
        
        switch sortOption {
        case .featured:
            return filtered
        case .priceLowToHigh:
            return filtered.sorted { $0.numericPrice < $1.numericPrice }
        case .priceHighToLow:
            return filtered.sorted { $0.numericPrice > $1.numericPrice }
        }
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
        StylishTrendingProductsView()
    }
}
