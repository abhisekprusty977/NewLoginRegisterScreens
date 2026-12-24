//
//  ShoppeShopClothingView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct ShopClothingSubcategory: Identifiable {
    let id = UUID()
    let name: String
    let imageName: String
    let fallbackSymbol: String
    let tint: Color
}

struct ShopClothingProduct: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let price: String
    let category: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeShopClothingView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional navigation callbacks
    var onRemoveCategoryChip: (() -> Void)? = nil
    var onFilterTap: (() -> Void)? = nil
    var onProductTap: ((ShopClothingProduct) -> Void)? = nil

    // Interactive State
    @State private var selectedSubcategory: String? = nil
    @State private var showClothingChip: Bool = true
    @State private var selectedBottomTab: BottomTab = .home

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 25 Shop — Clothing.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let chipBg = Color(red: 0.90, green: 0.93, blue: 1.00)        // #E5EDFF
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Subcategory Rows (Matched to 25 Shop — Clothing.pdf)
    private let topRowCategories: [ShopClothingSubcategory] = [
        ShopClothingSubcategory(name: "Dresses", imageName: "sub_dresses", fallbackSymbol: "figure.dress.line.vertical.figure", tint: Color(red: 0.98, green: 0.85, blue: 0.88)),
        ShopClothingSubcategory(name: "Pants", imageName: "sub_pants", fallbackSymbol: "figure.walk", tint: Color(red: 0.92, green: 0.94, blue: 0.98)),
        ShopClothingSubcategory(name: "Skirts", imageName: "sub_skirts", fallbackSymbol: "figure.stand.dress", tint: Color(red: 0.96, green: 0.89, blue: 0.84)),
        ShopClothingSubcategory(name: "Shorts", imageName: "sub_shorts", fallbackSymbol: "figure.run", tint: Color(red: 0.90, green: 0.95, blue: 0.92)),
        ShopClothingSubcategory(name: "Jackets", imageName: "sub_jackets", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.91, green: 0.91, blue: 0.94))
    ]

    private let bottomRowCategories: [ShopClothingSubcategory] = [
        ShopClothingSubcategory(name: "Hoodies", imageName: "sub_hoodies", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.94, green: 0.90, blue: 0.96)),
        ShopClothingSubcategory(name: "Shirts", imageName: "sub_shirts", fallbackSymbol: "tshirt", tint: Color(red: 0.88, green: 0.94, blue: 0.98)),
        ShopClothingSubcategory(name: "Polo", imageName: "sub_polo", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.98, green: 0.93, blue: 0.84)),
        ShopClothingSubcategory(name: "T-shirts", imageName: "sub_tshirts", fallbackSymbol: "tshirt", tint: Color(red: 0.95, green: 0.88, blue: 0.88)),
        ShopClothingSubcategory(name: "Tunics", imageName: "sub_tunics", fallbackSymbol: "figure.dress.line.vertical.figure", tint: Color(red: 0.90, green: 0.93, blue: 0.96))
    ]

    // Product Grid Data (Matched to 25 Shop — Clothing.pdf)
    private let allProducts: [ShopClothingProduct] = [
        ShopClothingProduct(
            imageName: "flash_live_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            category: "Shirts",
            fallbackColor: Color(red: 0.92, green: 0.92, blue: 0.94)
        ),
        ShopClothingProduct(
            imageName: "jfy_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            category: "Jackets",
            fallbackColor: Color(red: 0.96, green: 0.78, blue: 0.14)
        ),
        ShopClothingProduct(
            imageName: "jfy_2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            category: "Dresses",
            fallbackColor: Color(red: 0.98, green: 0.82, blue: 0.86)
        ),
        ShopClothingProduct(
            imageName: "jfy_3",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            category: "Pants",
            fallbackColor: Color(red: 0.86, green: 0.91, blue: 0.98)
        ),
        ShopClothingProduct(
            imageName: "jfy_4",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            category: "Hoodies",
            fallbackColor: Color(red: 0.90, green: 0.94, blue: 0.92)
        ),
        ShopClothingProduct(
            imageName: "jfy_5",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            category: "T-shirts",
            fallbackColor: Color(red: 0.96, green: 0.88, blue: 0.84)
        )
    ]

    private var filteredProducts: [ShopClothingProduct] {
        guard let selectedSubcategory else { return allProducts }
        let matches = allProducts.filter { $0.category == selectedSubcategory }
        return matches.isEmpty ? allProducts : matches
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Fixed Top Header ("Shop" + "Clothing ×" Chip)
                topHeaderBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 14)

                // 2. Main Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Subcategories Row 1
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(topRowCategories) { item in
                                    subcategoryAvatar(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 4)
                        }

                        // Subcategories Row 2
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(bottomRowCategories) { item in
                                    subcategoryAvatar(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                        }

                        // "All Items" Header + Filter Button
                        HStack {
                            Text(selectedSubcategory ?? "All Items")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)

                            Spacer()

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                if let onFilterTap {
                                    onFilterTap()
                                } else {
                                    triggerAlert(title: "Filter", message: "Sorting and filtering clothing items.")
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
                        .padding(.top, 26)

                        // 2-Column Product Grid
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 10),
                                GridItem(.flexible(), spacing: 10)
                            ],
                            spacing: 18
                        ) {
                            ForEach(filteredProducts) { item in
                                productCard(item)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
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

    // MARK: - 1. Top Header Bar (Exact Prototype Match)
        private var topHeaderBar: some View {
            HStack(spacing: 14) {
                Text("Shop")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(textPrimary)

                HStack(spacing: 8) {
                    if showClothingChip {
                        HStack(spacing: 6) {
                            Text("Clothing")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(brandBlue)

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    showClothingChip = false
                                    selectedSubcategory = nil
                                }
                                if let onRemoveCategoryChip {
                                    onRemoveCategoryChip()
                                } else {
                                    dismiss()
                                }
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(brandBlue.opacity(0.55))
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        Text("Search")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(textPrimary.opacity(0.45))
                    }

                    Spacer()

                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        triggerAlert(title: "Visual Search", message: "Open camera to search by photo.")
                    } label: {
                        Image(systemName: "camera")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(brandBlue)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 18)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(Color(red: 0.90, green: 0.92, blue: 0.99)) // #E5EBFC
                .clipShape(Capsule())
            }
        }

    // MARK: - 2. Subcategory Circular Avatar
    private func subcategoryAvatar(_ item: ShopClothingSubcategory) -> some View {
        let isSelected = selectedSubcategory == item.name

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedSubcategory = isSelected ? nil : item.name
            }
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 62, height: 62)
                        .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
                        .overlay(
                            Circle()
                                .stroke(isSelected ? brandBlue : .clear, lineWidth: 2)
                        )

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

                Text(item.name)
                    .font(.system(size: 12.5, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? brandBlue : textPrimary)
                    .lineLimit(1)
            }
            .frame(width: 64)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 3. Product Card (Locked Equal Square Height)
    private func productCard(_ item: ShopClothingProduct) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(title: item.price, message: "\(item.category) • \(item.title)")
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
                            Image(systemName: "tshirt.fill")
                                .font(.system(size: 36, weight: .light))
                                .foregroundColor(.white.opacity(0.65))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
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

                Text(item.price)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(textPrimary)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - 4. Bottom Tab Bar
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
        ShoppeShopClothingView()
    }
}
