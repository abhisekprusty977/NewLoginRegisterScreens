//
//  ShoppeRecentlyViewedDateView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Model
struct RecentlyViewedDateProduct: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let price: String
    let month: String
    let day: Int
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeRecentlyViewedDateView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional navigation callbacks
    var onProductTap: ((RecentlyViewedDateProduct) -> Void)? = nil
    var onCollapseCalendar: (() -> Void)? = nil

    // Interactive State
    @State private var currentMonthIndex: Int = 3 // Index 3 = "April"
    @State private var selectedDay: Int = 18
    @State private var isCalendarExpanded: Bool = true
    @State private var selectedBottomTab: BottomTab = .wishlist

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 43 Recently Viewed Date.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let dayPillBg = Color(red: 0.98, green: 0.98, blue: 0.99)     // #FAFAFC
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    private let months = [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]

    private var currentMonthName: String {
        months[currentMonthIndex]
    }

    // 7-column grid days (01–31 as shown in 43 Recently Viewed Date.pdf)
    private let calendarDays = Array(1...31)

    // Sample Products matched to 43 Recently Viewed Date.pdf
    private let allProducts: [RecentlyViewedDateProduct] = [
        RecentlyViewedDateProduct(
            imageName: "yess",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            month: "April",
            day: 18,
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.18)
        ),
        RecentlyViewedDateProduct(
            imageName: "story_dots_hero 1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            month: "April",
            day: 18,
            fallbackColor: Color(red: 0.87, green: 0.65, blue: 0.66)
        ),
        RecentlyViewedDateProduct(
            imageName: "story_dots_hero 2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            month: "April",
            day: 17,
            fallbackColor: Color(red: 0.72, green: 0.16, blue: 0.28)
        ),
        RecentlyViewedDateProduct(
            imageName: "story_product_01_hero",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            month: "April",
            day: 17,
            fallbackColor: Color(red: 0.85, green: 0.86, blue: 0.88)
        ),
        RecentlyViewedDateProduct(
            imageName: "story_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            month: "April",
            day: 19,
            fallbackColor: Color(red: 0.98, green: 0.72, blue: 0.76)
        ),
        RecentlyViewedDateProduct(
            imageName: "story_dots_hero 2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            month: "April",
            day: 19,
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        )
    ]

    private var filteredProducts: [RecentlyViewedDateProduct] {
        let exact = allProducts.filter { $0.month == currentMonthName && $0.day == selectedDay }
        return exact.isEmpty ? Array(allProducts.prefix(2)) : exact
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
                .padding(.bottom, 14)

                // 2. Scrollable Content (Calendar Card + 2-Column Product Grid)
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Calendar Card
                        if isCalendarExpanded {
                            calendarCard
                                .padding(.horizontal, 20)
                                .padding(.top, 4)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        } else {
                            collapsedDateBar
                                .padding(.horizontal, 20)
                                .padding(.top, 4)
                                .transition(.opacity)
                        }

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
                        .padding(.top, 26)
                        .padding(.bottom, 108)
                    }
                }
            }

            // 3. Fixed Bottom Navigation Bar (Heart Active)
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

    // MARK: - Calendar Card (Matched to 43 Recently Viewed Date.pdf)
    private var calendarCard: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 16) {
                // Month Header ("<"  [April]  ">")
                HStack {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.easeInOut(duration: 0.18)) {
                            currentMonthIndex = (currentMonthIndex - 1 + months.count) % months.count
                        }
                    } label: {
                        Circle()
                            .fill(softBlue)
                            .frame(width: 34, height: 34)
                            .overlay(
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(brandBlue)
                            )
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(currentMonthName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(brandBlue)
                        .padding(.horizontal, 44)
                        .frame(height: 32)
                        .background(softBlue)
                        .clipShape(Capsule())

                    Spacer()

                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.easeInOut(duration: 0.18)) {
                            currentMonthIndex = (currentMonthIndex + 1) % months.count
                        }
                    } label: {
                        Circle()
                            .fill(softBlue)
                            .frame(width: 34, height: 34)
                            .overlay(
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(brandBlue)
                            )
                    }
                    .buttonStyle(.plain)
                }

                // 7-Column Days Grid (01–31)
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7),
                    spacing: 10
                ) {
                    ForEach(calendarDays, id: \.self) { day in
                        let isSelected = selectedDay == day

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.easeInOut(duration: 0.16)) {
                                selectedDay = day
                            }
                        } label: {
                            Text(String(format: "%02d", day))
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(isSelected ? brandBlue : textPrimary)
                                .monospacedDigit()
                                .frame(maxWidth: .infinity)
                                .frame(height: 34)
                                .background(isSelected ? softBlue : dayPillBg)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 16)
            .padding(.bottom, 26)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
            .padding(.bottom, 14)

            // Bottom-Center Floating Collapse Button ("^")
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.easeInOut(duration: 0.22)) {
                    isCalendarExpanded = false
                }
                onCollapseCalendar?()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 38, height: 38)
                        .shadow(color: Color.black.opacity(0.10), radius: 6, x: 0, y: 2)

                    Image(systemName: "chevron.up")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(brandBlue)
                }
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Collapsed Date Bar (When User Taps "^")
    private var collapsedDateBar: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.easeInOut(duration: 0.22)) {
                isCalendarExpanded = true
            }
        } label: {
            HStack {
                Text("\(currentMonthName) \(String(format: "%02d", selectedDay))")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(brandBlue)

                Spacer()

                ZStack {
                    Circle()
                        .fill(softBlue)
                        .frame(width: 28, height: 28)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(brandBlue)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Product Card (Locked Equal Square Height)
    private func productCard(_ item: RecentlyViewedDateProduct) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(
                    title: item.price,
                    message: "\(currentMonthName) \(String(format: "%02d", selectedDay)) • \(item.title)"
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

    // MARK: - Bottom Tab Bar (Heart Active)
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
        ShoppeRecentlyViewedDateView()
    }
}
