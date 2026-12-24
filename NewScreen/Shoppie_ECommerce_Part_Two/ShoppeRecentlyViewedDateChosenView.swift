//
//  ShoppeRecentlyViewedDateChosenView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Model
struct RecentlyViewedChosenProduct: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let price: String
    let dateLabel: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeRecentlyViewedDateChosenView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional navigation callbacks
    var onProductTap: ((RecentlyViewedChosenProduct) -> Void)? = nil
    var onOpenCalendarTap: (() -> Void)? = nil

    // Interactive State (Defaults to "April, 18" active to match 44 Recently Viewed Date Chosen.pdf)
    @State private var selectedDateChip: DateChip = .chosenDate
    @State private var chosenDateLabel: String = "April, 18"
    @State private var selectedBottomTab: BottomTab = .wishlist

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum DateChip {
        case today
        case chosenDate
    }

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 44 Recently Viewed Date Chosen.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let pillBg = Color(red: 0.96, green: 0.96, blue: 0.98)        // #F5F5FA
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Sample Dates for quick dropdown switching
    private let availableDates = ["April, 18", "April, 17", "April, 16", "April, 15"]

    // Sample Products matched to 44 Recently Viewed Date Chosen.pdf
    private let allProducts: [RecentlyViewedChosenProduct] = [
        // April, 18
        RecentlyViewedChosenProduct(
            imageName: "rv_chosen_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "April, 18",
            fallbackColor: Color(red: 0.85, green: 0.86, blue: 0.88)
        ),
        RecentlyViewedChosenProduct(
            imageName: "rv_chosen_2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "April, 18",
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.18)
        ),
        RecentlyViewedChosenProduct(
            imageName: "rv_chosen_3",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "April, 18",
            fallbackColor: Color(red: 0.87, green: 0.65, blue: 0.66)
        ),
        RecentlyViewedChosenProduct(
            imageName: "rv_chosen_4",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "April, 18",
            fallbackColor: Color(red: 0.98, green: 0.72, blue: 0.76)
        ),
        RecentlyViewedChosenProduct(
            imageName: "rv_chosen_5",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "April, 18",
            fallbackColor: Color(red: 0.96, green: 0.58, blue: 0.10)
        ),
        RecentlyViewedChosenProduct(
            imageName: "rv_chosen_6",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "April, 18",
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        ),
        // Today
        RecentlyViewedChosenProduct(
            imageName: "rv_item_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "Today",
            fallbackColor: Color(red: 0.72, green: 0.16, blue: 0.28)
        ),
        RecentlyViewedChosenProduct(
            imageName: "rv_item_2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "Today",
            fallbackColor: Color(red: 0.85, green: 0.86, blue: 0.88)
        ),
        RecentlyViewedChosenProduct(
            imageName: "rv_chosen_2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "Today",
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.18)
        ),
        RecentlyViewedChosenProduct(
            imageName: "rv_chosen_4",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            dateLabel: "Today",
            fallbackColor: Color(red: 0.98, green: 0.72, blue: 0.76)
        )
    ]

    private var filteredProducts: [RecentlyViewedChosenProduct] {
        let target = selectedDateChip == .today ? "Today" : chosenDateLabel
        let matches = allProducts.filter { $0.dateLabel == target }
        return matches.isEmpty ? Array(allProducts.prefix(6)) : matches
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

                // 2. Date Filter Bar ("Today", "April, 18" ✓, Dropdown Circle)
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

    // MARK: - 2. Date Filter Bar ("Today", "April, 18" Active)
    private var dateFilterBar: some View {
        HStack(spacing: 10) {
            // "Today" Pill
            dateChipButton(title: "Today", isSelected: selectedDateChip == .today) {
                withAnimation(.easeInOut(duration: 0.18)) {
                    selectedDateChip = .today
                }
            }

            // Chosen Date Pill ("April, 18")
            dateChipButton(title: chosenDateLabel, isSelected: selectedDateChip == .chosenDate) {
                withAnimation(.easeInOut(duration: 0.18)) {
                    selectedDateChip = .chosenDate
                }
            }

            // Dropdown Chevron Circle
            Menu {
                ForEach(availableDates, id: \.self) { date in
                    Button(date) {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            chosenDateLabel = date
                            selectedDateChip = .chosenDate
                        }
                    }
                }
                if let onOpenCalendarTap {
                    Divider()
                    Button("Open Calendar") {
                        onOpenCalendarTap()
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

    private func dateChipButton(
        title: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            HStack(spacing: 6) {
                Spacer(minLength: 4)

                Text(title)
                    .font(.system(size: 15, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? brandBlue : textPrimary)
                    .lineLimit(1)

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

    // MARK: - 3. Product Card (Locked Equal Square Height)
    private func productCard(_ item: RecentlyViewedChosenProduct) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(title: item.price, message: "\(item.dateLabel) • \(item.title)")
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
        ShoppeRecentlyViewedDateChosenView()
    }
}
