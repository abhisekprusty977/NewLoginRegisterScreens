//
//  StylishShopPageView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct SimilarProductItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let price: String
    let rating: Int
    let reviewCount: String
    let imageName: String
    let fallbackSymbol: String
}

struct StylishShopPageView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Interactive State
    @State private var selectedImageIndex: Int = 0
    @State private var selectedSize: String = "7 UK"
    @State private var isDescriptionExpanded: Bool = false
    @State private var selectedTab: Tab = .home
    @State private var cartCount: Int = 0
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Design System Colors (matched to Shop page.pdf & StylishHomeView)
    private let pageBg = Color(red: 0.99, green: 0.99, blue: 0.99)         // #FDFDFD
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)       // #F83758
    private let chipPink = Color(red: 0.98, green: 0.44, blue: 0.54)       // #FA7189
    private let deliveryPink = Color(red: 1.00, green: 0.80, blue: 0.84)   // #FFCCD5
    private let starGold = Color(red: 0.93, green: 0.70, blue: 0.09)       // #EDB317
    private let discountCoral = Color(red: 1.00, green: 0.45, blue: 0.36)  // #FE735C
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.50, green: 0.50, blue: 0.50)
    
    private enum Tab {
        case home, wishlist, cart, search, setting
    }
    
    private let sizes = ["6 UK", "7 UK", "8 UK", "9 UK", "10 UK"]
    private let productImages = ["nike", "nike", "nike", "nike", "nike"]
    
    private let similarProducts: [SimilarProductItem] = [
        SimilarProductItem(
            title: "Nike Sneakers",
            subtitle: "Nike Air Jordan Retro 1 Low Mystic Black",
            price: "₹1,900",
            rating: 4,
            reviewCount: "2,56,890",
            imageName: "niketwo",
            fallbackSymbol: "shoe.fill"
        ),
        SimilarProductItem(
            title: "Nike Sneakers",
            subtitle: "Mid Peach Mocha Shoes For Man White Black Pink S...",
            price: "₹1,900",
            rating: 4,
            reviewCount: "46,890",
            imageName: "nikethree",
            fallbackSymbol: "shoe.2.fill"
        )
    ]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            pageBg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back + Cart)
                topNavBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 8)
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        // 2. Hero Product Image Carousel
                        imageCarouselSection
                        
                        // 3. Size Selector ("Size: 7UK" + pills)
                        sizeSelectorSection
                            .padding(.horizontal, 16)
                        
                        // 4. Title, Subtitle, Rating & Pricing
                        productInfoSection
                            .padding(.horizontal, 16)
                        
                        // 5. Product Details (Expandable)
                        productDetailsSection
                            .padding(.horizontal, 16)
                        
                        // 6. Info Chips ("Nearest Store", "VIP", "Return policy")
                        infoChipsRow
                            .padding(.horizontal, 16)
                        
                        // 7. Action Buttons ("Go to cart" & "Buy Now")
                        actionButtonsRow
                            .padding(.horizontal, 16)
                        
                        // 8. Delivery Banner ("Delivery in 1 within Hour")
                        deliveryBanner
                            .padding(.horizontal, 16)
                        
                        // 9. View Similar & Add to Compare Row
                        compareAndSimilarRow
                            .padding(.horizontal, 16)
                        
                        // 10. "Similar To" Header + "282+ Iteams" + Sort / Filter
                        similarHeaderSection
                            .padding(.horizontal, 16)
                        
                        // 11. Horizontal Similar Products List
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(similarProducts) { item in
                                    similarProductCard(item)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.bottom, 104)
                    }
                    .padding(.top, 4)
                }
            }
            
            // 12. Bottom Tab Bar with Floating Center Cart Button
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
    
    // MARK: - 1. Top Navigation Bar
    private var topNavBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(textPrimary)
                    .frame(width: 36, height: 36, alignment: .leading)
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Button {
                triggerAlert(title: "Cart", message: "You have \(cartCount) item(s) in your cart.")
            } label: {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(Color(red: 0.95, green: 0.95, blue: 0.95))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "cart")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(textPrimary)
                        )
                    
                    if cartCount > 0 {
                        Circle()
                            .fill(brandRed)
                            .frame(width: 16, height: 16)
                            .overlay(
                                Text("\(cartCount)")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 4, y: -4)
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 2. Image Carousel
    private var imageCarouselSection: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .trailing) {
                TabView(selection: $selectedImageIndex) {
                    ForEach(0..<productImages.count, id: \.self) { index in
                        let name = productImages[index]
                        Group {
                            if UIImage(named: name) != nil {
                                Image(name)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(minWidth: 0, maxWidth: .infinity)
                                    .frame(height: 215)
                                    .clipped()
                            } else {
                                ZStack {
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.16, green: 0.34, blue: 0.38),
                                            Color(red: 0.85, green: 0.89, blue: 0.91)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    Image(systemName: "shoe.fill")
                                        .font(.system(size: 72))
                                        .foregroundColor(.white.opacity(0.85))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 215)
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .padding(.horizontal, 16)
                        .tag(index)
                    }
                }
                .frame(height: 215)
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Floating Right ">" Button
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        selectedImageIndex = (selectedImageIndex + 1) % productImages.count
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.82))
                            .frame(width: 36, height: 36)
                            .shadow(color: Color.black.opacity(0.12), radius: 5, x: 0, y: 2)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(textPrimary)
                            .offset(x: 1)
                    }
                }
                .buttonStyle(.plain)
                .padding(.trailing, 26)
            }
            
            // 5 Pagination Dots
            HStack(spacing: 6) {
                ForEach(0..<productImages.count, id: \.self) { index in
                    Circle()
                        .fill(selectedImageIndex == index ? brandRed : Color.gray.opacity(0.32))
                        .frame(width: selectedImageIndex == index ? 9 : 7, height: selectedImageIndex == index ? 9 : 7)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
    
    // MARK: - 3. Size Selector
    private var sizeSelectorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Size: \(selectedSize.replacingOccurrences(of: " ", with: ""))")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(sizes, id: \.self) { size in
                        let isSelected = selectedSize == size
                        Button {
                            selectedSize = size
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            Text(size)
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(isSelected ? .white : chipPink)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(isSelected ? chipPink : Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .stroke(chipPink, lineWidth: 1.5)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
    // MARK: - 4. Product Info & Pricing
    private var productInfoSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Nike Sneakers")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(textPrimary)
            
            Text("Vision Alta Men’s Shoes Size (All Colours)")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(textPrimary.opacity(0.85))
            
            HStack(spacing: 3) {
                ForEach(0..<5, id: \.self) { star in
                    Image(systemName: star < 4 ? "star.fill" : "star")
                        .font(.system(size: 13))
                        .foregroundColor(star < 4 ? starGold : .gray.opacity(0.4))
                }
                Text("56,890")
                    .font(.system(size: 13))
                    .foregroundColor(textMuted)
                    .padding(.leading, 4)
            }
            .padding(.top, 2)
            
            HStack(spacing: 8) {
                Text("₹2,999")
                    .font(.system(size: 14))
                    .foregroundColor(textMuted)
                    .strikethrough()
                
                Text("₹1,500")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(textPrimary)
                
                Text("50% Off")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(discountCoral)
            }
            .padding(.top, 2)
        }
    }
    
    // MARK: - 5. Product Details (Expandable)
    private var productDetailsSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Product Details")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(textPrimary)
            
            Text("Perhaps the most iconic sneaker of all-time, this original \"Chicago\" colorway is the cornerstone to any sneaker collection. Made famous in 1985 by Michael Jordan, the shoe has stood the test of time, becoming the most famous colorway of the Air Jordan 1. This 2015 release saw the leather upper crafted with classic white, black, and red panels.")
                .font(.system(size: 12.5))
                .foregroundColor(textPrimary.opacity(0.8))
                .lineSpacing(3)
                .lineLimit(isDescriptionExpanded ? nil : 4)
            
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isDescriptionExpanded.toggle()
                }
            } label: {
                Text(isDescriptionExpanded ? "Less" : "More")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(chipPink)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 6. Info Chips Row
    private var infoChipsRow: some View {
        HStack(spacing: 8) {
            infoChip(icon: "mappin.and.ellipse", title: "Nearest Store")
            infoChip(icon: "lock", title: "VIP")
            infoChip(icon: "arrow.uturn.backward", title: "Return policy")
        }
    }
    
    private func infoChip(icon: String, title: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundColor(textMuted)
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(textMuted)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .stroke(Color.gray.opacity(0.45), lineWidth: 1)
        )
    }
    
    // MARK: - 7. "Go to cart" & "Buy Now" Buttons
    private var actionButtonsRow: some View {
        HStack(spacing: 14) {
            pillBadgeButton(
                title: "Go to cart",
                icon: "cart",
                colors: [
                    Color(red: 0.25, green: 0.57, blue: 0.96),
                    Color(red: 0.05, green: 0.29, blue: 0.72)
                ]
            ) {
                cartCount += 1
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                triggerAlert(title: "Added to Cart", message: "Nike Sneakers (\(selectedSize)) added to your cart.")
            }
            
            pillBadgeButton(
                title: "Buy Now",
                icon: "hand.tap.fill",
                colors: [
                    Color(red: 0.44, green: 0.92, blue: 0.62),
                    Color(red: 0.19, green: 0.71, blue: 0.42)
                ]
            ) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                triggerAlert(title: "Checkout", message: "Proceeding to buy Nike Sneakers (\(selectedSize)) for ₹1,500.")
            }
        }
        .padding(.top, 4)
    }
    
    private func pillBadgeButton(
        title: String,
        icon: String,
        colors: [Color],
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                    .frame(height: 40)
                    .padding(.leading, 18)
                
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.leading, 48)
                
                Circle()
                    .fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
                    .frame(width: 44, height: 44)
                    .shadow(color: Color.black.opacity(0.16), radius: 5, x: 0, y: 2)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                    )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 8. Delivery Banner
    private var deliveryBanner: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Delivery in")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(textPrimary)
            Text("1 within Hour")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(deliveryPink)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
    
    // MARK: - 9. View Similar & Add to Compare Row
    private var compareAndSimilarRow: some View {
        HStack(spacing: 12) {
            utilityCardButton(icon: "eye", title: "View Similar") {
                triggerAlert(title: "View Similar", message: "Showing similar sneakers.")
            }
            utilityCardButton(icon: "rectangle.on.rectangle", title: "Add to Compare") {
                triggerAlert(title: "Compare", message: "Added Nike Sneakers to compare list.")
            }
        }
    }
    
    private func utilityCardButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(textPrimary)
                Text(title)
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundColor(textPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.gray.opacity(0.22), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 10. Similar To Header
    private var similarHeaderSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Similar To")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
            
            HStack {
                Text("282+ Iteams")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                HStack(spacing: 10) {
                    chipActionButton(title: "Sort", icon: "arrow.up.arrow.down") {
                        triggerAlert(title: "Sort", message: "Sort similar items.")
                    }
                    chipActionButton(title: "Filter", icon: "line.3.horizontal.decrease") {
                        triggerAlert(title: "Filter", message: "Filter similar items.")
                    }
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
    
    // MARK: - 11. Similar Product Card
    private func similarProductCard(_ item: SimilarProductItem) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Group {
                if UIImage(named: item.imageName) != nil {
                    Image(item.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(minWidth: 0, maxWidth: .infinity)
                        .frame(height: 128)
                        .clipped()
                } else {
                    ZStack {
                        Color(red: 0.96, green: 0.96, blue: 0.97)
                        Image(systemName: item.fallbackSymbol)
                            .font(.system(size: 38))
                            .foregroundColor(brandRed.opacity(0.75))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 128)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
                
                Text(item.subtitle)
                    .font(.system(size: 10.5))
                    .foregroundColor(textMuted)
                    .lineLimit(2)
                
                Text(item.price)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .padding(.top, 2)
                
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { star in
                        Image(systemName: star < item.rating ? "star.fill" : "star")
                            .font(.system(size: 10))
                            .foregroundColor(star < item.rating ? starGold : .gray.opacity(0.35))
                    }
                    Text(item.reviewCount)
                        .font(.system(size: 10))
                        .foregroundColor(textMuted)
                        .padding(.leading, 3)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 10)
        }
        .frame(width: 168)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - 12. Bottom Tab Bar with Floating Center Cart Button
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
                triggerAlert(title: "Cart", message: "You have \(cartCount) item(s) in your cart.")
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
        StylishShopPageView()
    }
}
