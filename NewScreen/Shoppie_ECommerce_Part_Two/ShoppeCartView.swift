//
//  ShoppeCartView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct ShoppeCartItem: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let colorName: String
    let size: String
    let unitPrice: Double
    var quantity: Int
    let fallbackColor: Color
}

struct ShoppeCartWishlistItem: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let colorName: String
    let size: String
    let unitPrice: Double
    let fallbackColor: Color
}

struct ShoppeCartPopularItem: Identifiable {
    let id = UUID()
    let imageName: String
    let likes: String
    let tag: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeCartView: View {
    // Optional navigation callbacks
    var onEditAddressTap: (() -> Void)? = nil
    var onSeeAllPopularTap: (() -> Void)? = nil
    var onCheckoutTap: (([ShoppeCartItem], Double) -> Void)? = nil
    var onProductTap: ((String) -> Void)? = nil
    
    // Interactive State
    @State private var shippingAddress: String = "26, Duong So 2, Thao Dien Ward, An Phu, District 2,\nHo Chi Minh city"
    
    @State private var cartItems: [ShoppeCartItem] = [
        ShoppeCartItem(
            imageName: "cat_cloth_1",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            colorName: "Pink",
            size: "M",
            unitPrice: 17.00,
            quantity: 1,
            fallbackColor: Color(red: 0.85, green: 0.86, blue: 0.88)
        ),
        ShoppeCartItem(
            imageName: "cat_cloth_2",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            colorName: "Pink",
            size: "M",
            unitPrice: 17.00,
            quantity: 1,
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.18)
        )
    ]
    
    @State private var wishlistItems: [ShoppeCartWishlistItem] = [
        ShoppeCartWishlistItem(
            imageName: "cart_wish_1",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            colorName: "Pink",
            size: "M",
            unitPrice: 17.00,
            fallbackColor: Color(red: 0.87, green: 0.65, blue: 0.66)
        ),
        ShoppeCartWishlistItem(
            imageName: "cart_item_2",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            colorName: "Pink",
            size: "M",
            unitPrice: 17.00,
            fallbackColor: Color(red: 0.92, green: 0.92, blue: 0.94)
        )
    ]
    
    // Most Popular Items matched to screenshot
    private let popularItems: [ShoppeCartPopularItem] = [
        ShoppeCartPopularItem(imageName: "cart_wish_1", likes: "1780", tag: "New", fallbackColor: Color(red: 0.87, green: 0.65, blue: 0.66)),
        ShoppeCartPopularItem(imageName: "pop_1", likes: "1780", tag: "Sale", fallbackColor: Color(red: 0.98, green: 0.72, blue: 0.76)),
        ShoppeCartPopularItem(imageName: "jfy_2", likes: "1780", tag: "Hot", fallbackColor: Color(red: 0.96, green: 0.58, blue: 0.10)),
        ShoppeCartPopularItem(imageName: "cart_item_2", likes: "178", tag: "New", fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.18))
    ]
    
    @State private var selectedBottomTab: BottomTab = .cart
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }
    
    // Exact Palette matched to 45 Cart.pdf & Screenshot
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let cardBg = Color(red: 0.98, green: 0.98, blue: 0.99)        // #FAFAFC
    private let trashPink = Color(red: 0.95, green: 0.44, blue: 0.48)     // #F2707A
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.32, green: 0.32, blue: 0.35)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)
    
    // Computed Totals
    private var totalItemCount: Int {
        cartItems.reduce(0) { $0 + $1.quantity }
    }
    
    private var totalPrice: Double {
        cartItems.reduce(0) { $0 + ($1.unitPrice * Double($1.quantity)) }
    }
    
    private func formatPrice(_ value: Double) -> String {
        String(format: "$%.2f", value).replacingOccurrences(of: ".", with: ",")
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // 1. Fixed Top Header ("Cart" + Count Badge)
                HStack(spacing: 10) {
                    Text("Cart")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(textPrimary)
                    
                    Text("\(totalItemCount)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(textPrimary)
                        .frame(width: 30, height: 30)
                        .background(softBlue)
                        .clipShape(Circle())
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 14)
                
                // 2. Scrollable Cart Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Shipping Address Card
                        shippingAddressCard
                            .padding(.horizontal, 20)
                            .padding(.top, 4)
                        
                        // Cart Items List
                        if cartItems.isEmpty {
                            emptyCartState
                                .padding(.top, 36)
                                .padding(.horizontal, 20)
                        } else {
                            LazyVStack(spacing: 18) {
                                ForEach(Array(cartItems.enumerated()), id: \.element.id) { index, item in
                                    cartItemRow(item: item, index: index)
                                        .transition(.opacity.combined(with: .move(edge: .leading)))
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                        }
                        
                        // From Your Wishlist Section (Hides automatically when empty)
                        if !wishlistItems.isEmpty {
                            Text("From Your Wishlist")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)
                                .padding(.horizontal, 20)
                                .padding(.top, 28)
                                .transition(.opacity)
                            
                            LazyVStack(spacing: 18) {
                                ForEach(wishlistItems) { item in
                                    wishlistRow(item)
                                        .transition(.opacity)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 14)
                            .transition(.opacity)
                        }
                        
                        // Most Popular Section
                        mostPopularSection
                            .padding(.top, 28)
                            .padding(.bottom, 152) // Space for sticky Total/Checkout bar + TabBar
                    }
                }
            }
            
            // 3. Sticky Total & Checkout Bar + Bottom Tab Bar (Pure White Edge-to-Edge)
            VStack(spacing: 0) {
                checkoutBar
                bottomTabBar
            }
            .background(Color.white.ignoresSafeArea(edges: .bottom))
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Shipping Address Card
    private var shippingAddressCard: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Shipping Address")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Text(shippingAddress)
                    .font(.system(size: 12))
                    .foregroundColor(textSecondary)
                    .lineSpacing(2)
            }
            
            Spacer()
            
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                if let onEditAddressTap {
                    onEditAddressTap()
                } else {
                    triggerAlert(title: "Shipping Address", message: "Open address editor.")
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(brandBlue)
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
    
    // MARK: - Cart Item Row
    private func cartItemRow(item: ShoppeCartItem, index: Int) -> some View {
        HStack(alignment: .center, spacing: 14) {
            // Left Image Thumbnail with Floating Trash Button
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
                        onProductTap?(item.title)
                    }
                
                // Floating White Circle with Trash Icon
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.22)) {
                        cartItems.removeAll { $0.id == item.id }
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
            
            // Right Details + Stepper
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.system(size: 12.5))
                    .foregroundColor(textPrimary)
                    .lineLimit(2)
                
                Text("\(item.colorName), Size \(item.size)")
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundColor(textSecondary)
                
                Spacer(minLength: 4)
                
                HStack {
                    Text(formatPrice(item.unitPrice))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(textPrimary)
                    
                    Spacer()
                    
                    // Quantity Stepper ("−"  [1]  "+")
                    HStack(spacing: 6) {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if cartItems[index].quantity > 1 {
                                cartItems[index].quantity -= 1
                            } else {
                                withAnimation(.easeInOut(duration: 0.22)) {
                                    cartItems.remove(at: index)
                                }
                            }
                        } label: {
                            Circle()
                                .stroke(brandBlue, lineWidth: 1.4)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Image(systemName: "minus")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(brandBlue)
                                )
                        }
                        .buttonStyle(.plain)
                        
                        Text("\(item.quantity)")
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(textPrimary)
                            .monospacedDigit()
                            .frame(width: 34, height: 28)
                            .background(softBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            cartItems[index].quantity += 1
                        } label: {
                            Circle()
                                .stroke(brandBlue, lineWidth: 1.4)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Image(systemName: "plus")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(brandBlue)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .frame(height: 100)
        }
    }
    
    // MARK: - From Your Wishlist Row
    private func wishlistRow(_ item: ShoppeCartWishlistItem) -> some View {
        HStack(alignment: .center, spacing: 14) {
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
                            Image(systemName: "heart.fill")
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
            
            VStack(alignment: .leading, spacing: 8) {
                Text(item.title)
                    .font(.system(size: 12.5))
                    .foregroundColor(textPrimary)
                    .lineLimit(2)
                
                Text(formatPrice(item.unitPrice))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(textPrimary)
                
                HStack(spacing: 8) {
                    variationChip(item.colorName)
                    variationChip(item.size)
                    
                    Spacer()
                    
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        withAnimation(.easeInOut(duration: 0.22)) {
                            cartItems.append(
                                ShoppeCartItem(
                                    imageName: item.imageName,
                                    title: item.title,
                                    colorName: item.colorName,
                                    size: item.size,
                                    unitPrice: item.unitPrice,
                                    quantity: 1,
                                    fallbackColor: item.fallbackColor
                                )
                            )
                            wishlistItems.removeAll { $0.id == item.id }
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
    
    private func popularCard(_ item: ShoppeCartPopularItem) -> some View {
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
    
    // MARK: - Empty Cart State
    private var emptyCartState: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(softBlue)
                    .frame(width: 88, height: 88)
                
                Image(systemName: "bag")
                    .font(.system(size: 36, weight: .light))
                    .foregroundColor(brandBlue)
            }
            
            Text("Your cart is empty")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(textPrimary)
            
            Text("Add items from your wishlist below to get started.")
                .font(.system(size: 13.5))
                .foregroundColor(textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Sticky Checkout Bar ("Total $34,00" + "Checkout")
    private var checkoutBar: some View {
        HStack {
            HStack(spacing: 6) {
                Text("Total")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Text(formatPrice(totalPrice))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)
                    .monospacedDigit()
            }
            
            Spacer()
            
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                if let onCheckoutTap {
                    onCheckoutTap(cartItems, totalPrice)
                } else {
                    triggerAlert(
                        title: "Checkout",
                        message: "Proceeding with \(totalItemCount) item(s) • Total \(formatPrice(totalPrice))."
                    )
                }
            } label: {
                Text("Checkout")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 132, height: 42)
                    .background(cartItems.isEmpty ? brandBlue.opacity(0.45) : brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(cartItems.isEmpty)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color(red: 0.97, green: 0.97, blue: 0.98))
    }
    
    // MARK: - Fixed Bottom Tab Bar (Cart Active)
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
        ShoppeCartView()
    }
}
