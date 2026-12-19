//
//  ShiftyDashboardView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ShiftyDashboardView: View {
    @State private var selectedOfferTab: String = "Trending"
    @State private var selectedBottomTab: Int = 0
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let offerTabs = ["Trending", "Promotion", "Summer Offer", "New"]
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        // 1. Top Header: Brand + Welcome Greeting
                        headerSection

                        // 2. Primary 3-Column Shifting Cards
                        shiftingServicesRow

                        // 3. Offers & News Section (Chips + Banners)
                        offersSection

                        // 4. Other Services Horizontal Row
                        otherServicesSection
                    }
                    .padding(.top, 12)
                    .padding(.bottom, 120) // Space for custom bottom bar
                }
            }

            // 5. Custom Curved Dark Bottom Tab Bar
            CurvedDashboardTabBar(
                selectedTab: $selectedBottomTab,
                accentOrange: accentOrange,
                barColor: darkBarColor
            )
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .alert("Shifty", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(accentOrange)

                    Text("Shifty")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.primary)
                }

                Spacer()

                Button {
                    triggerAlert("Notifications tapped")
                } label: {
                    Image(systemName: "bell")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundColor(.primary)
                        .frame(width: 40, height: 40)
                        .background(Color.gray.opacity(0.08))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.primary)

                Text("Need a helping hand today?")
                    .font(.system(size: 15.5))
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - 2. Shifting Services 3-Column Row
    private var shiftingServicesRow: some View {
        HStack(spacing: 12) {
            ServiceCategoryCard(
                title: "House\nShifting",
                icon: "house.fill",
                cardBackground: Color(red: 1.00, green: 0.94, blue: 0.94),
                circleColor: Color(red: 1.00, green: 0.72, blue: 0.72),
                iconColor: Color(red: 0.96, green: 0.34, blue: 0.34)
            ) {
                triggerAlert("House Shifting selected")
            }

            ServiceCategoryCard(
                title: "Office\nShifting",
                icon: "building.2.fill",
                cardBackground: Color(red: 1.00, green: 0.95, blue: 0.91),
                circleColor: Color(red: 1.00, green: 0.84, blue: 0.71),
                iconColor: Color(red: 0.98, green: 0.52, blue: 0.19)
            ) {
                triggerAlert("Office Shifting selected")
            }

            ServiceCategoryCard(
                title: "Commercial\nShifting",
                icon: "building.fill",
                cardBackground: Color(red: 0.92, green: 0.97, blue: 1.00),
                circleColor: Color(red: 0.75, green: 0.92, blue: 0.99),
                iconColor: Color(red: 0.28, green: 0.78, blue: 0.96)
            ) {
                triggerAlert("Commercial Shifting selected")
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - 3. Offers & News Section
    private var offersSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Offers & News")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(.primary)
                .padding(.horizontal, 20)

            // Filter Chips Row
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(offerTabs, id: \.self) { tab in
                        let isSelected = selectedOfferTab == tab
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedOfferTab = tab
                            }
                        } label: {
                            Text(tab)
                                .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                                .foregroundColor(isSelected ? .white : .gray)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(isSelected ? accentOrange : Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(isSelected ? Color.clear : Color.gray.opacity(0.35), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }

            // Promotional Banners Carousel
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    // Banner 1: 40% OFF Cleaning
                    PromoOfferBanner(
                        badgeText: "Limited Offer",
                        badgeIcon: "bolt.fill",
                        title: "40% OFF",
                        subtitle: "On First Cleaning Service",
                        gradientColors: [
                            Color(red: 0.72, green: 0.45, blue: 1.00),
                            Color(red: 0.47, green: 0.35, blue: 0.94)
                        ],
                        illustrationIcon: "sparkles"
                    ) {
                        triggerAlert("40% OFF Cleaning Offer tapped")
                    }

                    // Banner 2: 15% OFF Online Payment
                    PromoOfferBanner(
                        badgeText: "New User",
                        badgeIcon: "star.fill",
                        title: "15% OFF",
                        subtitle: "On Online Payment",
                        gradientColors: [
                            Color(red: 0.38, green: 0.74, blue: 0.99),
                            Color(red: 0.14, green: 0.56, blue: 0.87)
                        ],
                        illustrationIcon: "creditcard.fill"
                    ) {
                        triggerAlert("15% OFF New User Offer tapped")
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - 4. Other Services Row
    private var otherServicesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Other Services")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(.primary)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 18) {
                    OtherServiceCircleItem(
                        title: "Cleaning",
                        icon: "bubbles.and.sparkles.fill",
                        circleColor: Color(red: 0.92, green: 0.99, blue: 0.93),
                        iconColor: Color(red: 0.25, green: 0.76, blue: 0.35),
                        badgeText: "New"
                    ) {
                        triggerAlert("Cleaning service selected")
                    }

                    OtherServiceCircleItem(
                        title: "Labour Service",
                        icon: "person.fill.checkmark",
                        circleColor: Color(red: 0.91, green: 0.96, blue: 1.00),
                        iconColor: Color(red: 0.14, green: 0.58, blue: 0.96),
                        badgeText: nil
                    ) {
                        triggerAlert("Labour Service selected")
                    }

                    OtherServiceCircleItem(
                        title: "Vehicle",
                        icon: "box.truck.fill",
                        circleColor: Color(red: 0.96, green: 0.92, blue: 1.00),
                        iconColor: Color(red: 0.76, green: 0.38, blue: 0.96),
                        badgeText: nil
                    ) {
                        triggerAlert("Vehicle service selected")
                    }

                    OtherServiceCircleItem(
                        title: "Painting",
                        icon: "paintbrush.fill",
                        circleColor: Color(red: 1.00, green: 0.92, blue: 0.94),
                        iconColor: Color(red: 0.90, green: 0.10, blue: 0.24),
                        badgeText: nil
                    ) {
                        triggerAlert("Painting service selected")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
            }
        }
    }

    // MARK: - Helper
    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Service Category Card
struct ServiceCategoryCard: View {
    let title: String
    let icon: String
    let cardBackground: Color
    let circleColor: Color
    let iconColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(circleColor)
                        .frame(width: 56, height: 56)

                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(iconColor)
                }

                Text(title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 134)
            .background(cardBackground)
            .cornerRadius(18)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Promo Offer Banner
struct PromoOfferBanner: View {
    let badgeText: String
    let badgeIcon: String
    let title: String
    let subtitle: String
    let gradientColors: [Color]
    let illustrationIcon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .leading) {
                LinearGradient(
                    colors: gradientColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Decorative right-side illustration placeholder
                HStack {
                    Spacer()
                    Image(systemName: illustrationIcon)
                        .font(.system(size: 76))
                        .foregroundColor(.white.opacity(0.22))
                        .padding(.trailing, 18)
                        .offset(y: 12)
                }

                VStack(alignment: .leading, spacing: 0) {
                    // Brand Row
                    HStack(spacing: 6) {
                        Image(systemName: "house.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                        Text("Shifty")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    // Badge Pill
                    HStack(spacing: 5) {
                        Image(systemName: badgeIcon)
                            .font(.system(size: 10))
                        Text(badgeText)
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.24))
                    .clipShape(Capsule())
                    .padding(.bottom, 8)

                    // Discount Title & Subtitle
                    Text(title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)

                    Text(subtitle)
                        .font(.system(size: 12.5))
                        .foregroundColor(.white.opacity(0.92))
                        .padding(.top, 2)
                }
                .padding(18)
            }
            .frame(width: 280, height: 158)
            .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Other Service Circle Item
struct OtherServiceCircleItem: View {
    let title: String
    let icon: String
    let circleColor: Color
    let iconColor: Color
    let badgeText: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(circleColor)
                        .frame(width: 68, height: 68)
                        .overlay(
                            Image(systemName: icon)
                                .font(.system(size: 26, weight: .medium))
                                .foregroundColor(iconColor)
                        )

                    if let badgeText {
                        Text(badgeText)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color(red: 0.25, green: 0.76, blue: 0.35))
                            .clipShape(Capsule())
                            .offset(x: 6, y: -4)
                    }
                }

                Text(title)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
            .frame(width: 82)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Custom Curved Dark Bottom Tab Bar
struct CurvedDashboardTabBar: View {
    @Binding var selectedTab: Int
    let accentOrange: Color
    let barColor: Color

    var body: some View {
        ZStack(alignment: .top) {
            // Dark Bar Body
            RoundedRectangle(cornerRadius: 0)
                .fill(barColor)
                .frame(height: 82)
                .overlay(
                    HStack(spacing: 0) {
                        // Home Placeholder Slot
                        VStack(spacing: 4) {
                            Spacer()
                            Text("Home")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(selectedTab == 0 ? .white : .gray)
                                .padding(.bottom, 18)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedTab = 0
                        }

                        // Orders / Document Tab
                        tabButton(index: 1, icon: "doc.text.fill")

                        // Offers / Ticket Tab
                        tabButton(index: 2, icon: "ticket.fill")

                        // Profile Tab
                        tabButton(index: 3, icon: "person.fill")
                    }
                )

            // Elevated White Home Circle
            HStack(spacing: 0) {
                Button {
                    selectedTab = 0
                } label: {
                    ZStack {
                        Circle()
                            .fill(barColor)
                            .frame(width: 72, height: 72)

                        Circle()
                            .fill(Color.white)
                            .frame(width: 56, height: 56)
                            .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)

                        Image(systemName: "house.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(accentOrange)
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)

                Spacer().frame(maxWidth: .infinity)
                Spacer().frame(maxWidth: .infinity)
                Spacer().frame(maxWidth: .infinity)
            }
            .offset(y: -26)
        }
    }

    private func tabButton(index: Int, icon: String) -> some View {
        Button {
            selectedTab = index
        } label: {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(selectedTab == index ? accentOrange : .white.opacity(0.85))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, 14)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    ShiftyDashboardView()
}
