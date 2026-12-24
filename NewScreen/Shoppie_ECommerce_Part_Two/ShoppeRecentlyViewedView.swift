//
//  ShoppeRecentlyViewedView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Model
struct RecentlyViewedProduct: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let price: String
    let dateGroup: DateFilter
    let fallbackColor: Color

    enum DateFilter: String, CaseIterable {
        case today = "Today"
        case yesterday = "Yesterday"
    }
}

// MARK: - Main View
struct ShoppeRecentlyViewedView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional navigation callbacks
    var onProductTap: ((RecentlyViewedProduct) -> Void)? = nil

    // Interactive State
    @State private var selectedFilter: RecentlyViewedProduct.DateFilter = .today
    @State private var selectedBottomTab: BottomTab = .wishlist

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 42 Recently Viewed.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let pillBg = Color(red: 0.96, green: 0.96, blue: 0.98)        // #F5F5FA
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Sample Products matched to 42 Recently Viewed.pdf
    private let allProducts: [RecentlyViewedProduct] = [
        // Today
        RecentlyViewedProduct(
            imageName: "garliee",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .today,
            fallbackColor: Color(red: 0.72, green: 0.16, blue: 0.28)
        ),
        RecentlyViewedProduct(
            imageName: "jfy_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .today,
            fallbackColor: Color(red: 0.85, green: 0.86, blue: 0.88)
        ),
        RecentlyViewedProduct(
            imageName: "jfy_2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .today,
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.18)
        ),
        RecentlyViewedProduct(
            imageName: "jfy_3",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .today,
            fallbackColor: Color(red: 0.92, green: 0.92, blue: 0.94)
        ),
        RecentlyViewedProduct(
            imageName: "jfy_4",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .today,
            fallbackColor: Color(red: 0.98, green: 0.72, blue: 0.76)
        ),
        RecentlyViewedProduct(
            imageName: "jfy_5",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .today,
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        ),
        // Yesterday
        RecentlyViewedProduct(
            imageName: "pop_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .yesterday,
            fallbackColor: Color(red: 0.98, green: 0.72, blue: 0.76)
        ),
        RecentlyViewedProduct(
            imageName: "pop_2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .yesterday,
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        ),
        RecentlyViewedProduct(
            imageName: "pop_3",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .yesterday,
            fallbackColor: Color(red: 0.85, green: 0.86, blue: 0.88)
        ),
        RecentlyViewedProduct(
            imageName: "pop_4",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateGroup: .yesterday,
            fallbackColor: Color(red: 0.72, green: 0.16, blue: 0.28)
        )
    ]

    private var filteredProducts: [RecentlyViewedProduct] {
        allProducts.filter { $0.dateGroup == selectedFilter }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // 1. Fixed Top Header ("Recently viewed")
                HStack {
                    Text("Recently viewed")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(textPrimary)

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 16)

                // 2. Date Filter Bar ("Today", "Yesterday" + Dropdown Chevron)
                dateFilterBar
                    .padding(.horizontal, 20)
                    .padding(.bottom, 18)

                // 3. Scrollable 2-Column Product Grid
                ScrollView(showsIndicators: false) {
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
                    .padding(.top, 2)
                    .padding(.bottom, 108)
                }
            }

            // 4. Fixed Bottom Navigation Bar (Heart Active)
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

    // MARK: - 2. Date Filter Bar
    private var dateFilterBar: some View {
        HStack(spacing: 10) {
            ForEach(RecentlyViewedProduct.DateFilter.allCases, id: \.self) { filter in
                let isSelected = selectedFilter == filter

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedFilter = filter
                    }
                } label: {
                    HStack(spacing: 8) {
                        Spacer(minLength: 4)

                        Text(filter.rawValue)
                            .font(.system(size: 15, weight: isSelected ? .semibold : .medium))
                            .foregroundColor(isSelected ? brandBlue : textPrimary)

                        Spacer(minLength: 4)

                        if isSelected {
                            ZStack {
                                Circle()
                                    .fill(brandBlue)
                                    .frame(width: 22, height: 22)

                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .padding(.trailing, 6)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(isSelected ? softBlue : pillBg)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            // Dropdown Chevron Circle
            Menu {
                ForEach(RecentlyViewedProduct.DateFilter.allCases, id: \.self) { filter in
                    Button(filter.rawValue) {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedFilter = filter
                        }
                    }
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(brandBlue)
                        .frame(width: 28, height: 28)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - 3. Product Card (Locked Equal Square Height)
    private func productCard(_ item: RecentlyViewedProduct) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(title: item.price, message: "\(item.dateGroup.rawValue) • \(item.title)")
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

    // MARK: - 4. Bottom Tab Bar (Heart Active)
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
        ShoppeRecentlyViewedView()
    }
}
