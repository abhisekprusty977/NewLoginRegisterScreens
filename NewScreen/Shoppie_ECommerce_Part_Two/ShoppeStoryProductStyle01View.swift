//
//  ShoppeStoryProductStyle01View.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Model
struct ShoppeStoryProduct01Item: Identifiable {
    let id = UUID()
    let heroImageName: String
    let thumbImageName: String
    let title: String
    let price: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeStoryProductStyle01View: View {
    // Optional navigation callback when user taps "Shop"
    var onShopTap: ((ShoppeStoryProduct01Item) -> Void)? = nil

    // Interactive State (index 1 matches the active progress pill in the story series)
    @State private var currentPage: Int = 1
    @State private var selectedBottomTab: BottomTab = .profile

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 22 Story + Product Style 01.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let inactiveDot = Color(red: 0.78, green: 0.84, blue: 0.98)   // #C7D6FA
    private let storyGold = Color(red: 0.96, green: 0.76, blue: 0.06)     // #F5C20F
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // 7 Story Slides
    private let stories: [ShoppeStoryProduct01Item] = [
        ShoppeStoryProduct01Item(
            heroImageName: "story_1",
            thumbImageName: "story_1",
            title: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.",
            price: "$29,00",
            fallbackColor: Color(red: 0.12, green: 0.50, blue: 0.90)
        ),
        ShoppeStoryProduct01Item(
            heroImageName: "story_product_01_hero",
            thumbImageName: "story_product_01_hero",
            title: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.",
            price: "$32,00",
            fallbackColor: Color(red: 0.96, green: 0.76, blue: 0.06)
        ),
        ShoppeStoryProduct01Item(
            heroImageName: "story_2",
            thumbImageName: "story_2",
            title: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.",
            price: "$45,00",
            fallbackColor: Color(red: 0.96, green: 0.68, blue: 0.72)
        ),
        ShoppeStoryProduct01Item(
            heroImageName: "story_3",
            thumbImageName: "story_3",
            title: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.",
            price: "$21,00",
            fallbackColor: Color(red: 0.42, green: 0.82, blue: 0.91)
        ),
        ShoppeStoryProduct01Item(
            heroImageName: "story_dots_hero 1",
            thumbImageName: "story_4",
            title: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.",
            price: "$39,00",
            fallbackColor: Color(red: 0.97, green: 0.72, blue: 0.06)
        ),
        ShoppeStoryProduct01Item(
            heroImageName: "story_dots_hero 2",
            thumbImageName: "story_dots_hero",
            title: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.",
            price: "$24,00",
            fallbackColor: Color(red: 0.56, green: 0.16, blue: 0.56)
        ),
        ShoppeStoryProduct01Item(
            heroImageName: "story_2",
            thumbImageName: "story_2",
            title: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.",
            price: "$48,00",
            fallbackColor: Color(red: 0.93, green: 0.55, blue: 0.65)
        )
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Swipeable Tall Rounded Story Card with Overlay Product Bar
                TabView(selection: $currentPage) {
                    ForEach(Array(stories.enumerated()), id: \.element.id) { index, story in
                        storyCard(story)
                            .padding(.horizontal, 12)
                            .padding(.top, 4)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // 2. 7-Dot Pagination Indicator with Active Royal-Blue Progress Pill
                paginationBar
                    .padding(.top, 16)
                    .padding(.bottom, 18)

                // Space for the fixed bottom navigation bar
                Spacer()
                    .frame(height: 68)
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

    // MARK: - 1. Story Card with Bottom Floating Product Card (Matched to 22 Story + Product Style 01.pdf)
    private func storyCard(_ story: ShoppeStoryProduct01Item) -> some View {
        GeometryReader { proxy in
            let cardWidth = proxy.size.width
            let cardHeight = proxy.size.height

            ZStack(alignment: .bottom) {
                // Hero Image
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(story.fallbackColor)
                    .frame(width: cardWidth, height: cardHeight)
                    .overlay(alignment: .top) {
                        if UIImage(named: story.heroImageName) != nil {
                            Image(story.heroImageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            ZStack {
                                LinearGradient(
                                    colors: [
                                        story.fallbackColor,
                                        storyGold.opacity(0.88)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                Image(systemName: "shoeprints.fill")
                                    .font(.system(size: 64, weight: .light))
                                    .foregroundColor(.white.opacity(0.45))
                            }
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                // Bottom White Product Card Overlay
                productOverlayCard(story)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 14)
            }
        }
    }

    // MARK: - Floating Product Overlay Card
    private func productOverlayCard(_ story: ShoppeStoryProduct01Item) -> some View {
        HStack(spacing: 12) {
            // Product Thumbnail
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(story.fallbackColor.opacity(0.3))
                .frame(width: 58, height: 58)
                .overlay(alignment: .top) {
                    if UIImage(named: story.thumbImageName) != nil {
                        Image(story.thumbImageName)
                            .resizable()
                            .scaledToFill()
                    } else if UIImage(named: story.heroImageName) != nil {
                        Image(story.heroImageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 22))
                            .foregroundColor(textPrimary.opacity(0.55))
                    }
                }
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            // Description Text
            Text(story.title)
                .font(.system(size: 12.5, weight: .regular))
                .foregroundColor(textPrimary)
                .lineSpacing(2)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Royal-Blue "Shop" Button
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                if let onShopTap {
                    onShopTap(story)
                } else {
                    triggerAlert(
                        title: "Shop Item",
                        message: "Price: \(story.price) • Opening product details."
                    )
                }
            } label: {
                Text("Shop")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 92, height: 40)
                    .background(brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(8)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: Color.black.opacity(0.14), radius: 12, x: 0, y: 4)
    }

    // MARK: - 2. 7-Dot Pagination Bar
    private var paginationBar: some View {
        HStack(spacing: 12) {
            ForEach(0..<stories.count, id: \.self) { index in
                let isActive = currentPage == index

                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        currentPage = index
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    if isActive {
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(inactiveDot)
                                .frame(width: 44, height: 11)

                            Capsule()
                                .fill(brandBlue)
                                .frame(width: 28, height: 11)
                        }
                    } else {
                        Circle()
                            .fill(inactiveDot)
                            .frame(width: 11, height: 11)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 3. Bottom Tab Bar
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
        ShoppeStoryProductStyle01View()
    }
}
