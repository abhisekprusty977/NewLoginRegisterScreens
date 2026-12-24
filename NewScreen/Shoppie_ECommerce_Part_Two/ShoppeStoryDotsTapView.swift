//
//  ShoppeStoryDotsTapView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct StoryTapHotspot: Identifiable {
    let id = UUID()
    /// Normalized position inside the card (0.0 ... 1.0)
    let xRatio: CGFloat
    let yRatio: CGFloat
    let isPrimaryBlue: Bool
    let productTitle: String
    let productPrice: String
    let previewImageName: String
    let fallbackColor: Color
}

struct ShoppeTapStory: Identifiable {
    let id = UUID()
    let imageName: String
    let fallbackColor: Color
    let hotspots: [StoryTapHotspot]
}

// MARK: - Main View
struct ShoppeStoryDotsTapView: View {
    // Optional navigation callback when user taps "Shop" on the popup card
    var onShopTap: ((StoryTapHotspot) -> Void)? = nil

    // Interactive State (index 1 matches the active progress pill in 21 Story Dots Tap.pdf)
    @State private var currentPage: Int = 1
    @State private var activeHotspotID: UUID? = nil
    @State private var hasInitializedDefaultPopup: Bool = false
    @State private var selectedBottomTab: BottomTab = .profile
    @State private var isDotPulsing: Bool = false

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 21 Story Dots Tap.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let inactiveDot = Color(red: 0.78, green: 0.84, blue: 0.98)   // #C7D6FA
    private let storyPurple = Color(red: 0.56, green: 0.16, blue: 0.56)   // #8F298F
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // 7 Story Slides matching the 7 dots in 21 Story Dots Tap.pdf
    private let stories: [ShoppeTapStory] = [
        ShoppeTapStory(
            imageName: "story_1",
            fallbackColor: Color(red: 0.12, green: 0.50, blue: 0.90),
            hotspots: [
                StoryTapHotspot(
                    xRatio: 0.44, yRatio: 0.48,
                    isPrimaryBlue: true,
                    productTitle: "Blue Summer Dress",
                    productPrice: "$29,00",
                    previewImageName: "story_1",
                    fallbackColor: Color(red: 0.12, green: 0.50, blue: 0.90)
                )
            ]
        ),
        ShoppeTapStory(
            imageName: "story_dots_hero",
            fallbackColor: Color(red: 0.56, green: 0.16, blue: 0.56),
            hotspots: [
                StoryTapHotspot(
                    xRatio: 0.10, yRatio: 0.36,
                    isPrimaryBlue: true,
                    productTitle: "Glossy Shopping Tote Set",
                    productPrice: "$24,00",
                    previewImageName: "story_dots_hero",
                    fallbackColor: Color(red: 0.78, green: 0.12, blue: 0.22)
                ),
                StoryTapHotspot(
                    xRatio: 0.66, yRatio: 0.50,
                    isPrimaryBlue: false,
                    productTitle: "Quilted Black Mini Skirt & Knit",
                    productPrice: "$32,00",
                    previewImageName: "story_popup_preview",
                    fallbackColor: Color(red: 0.88, green: 0.82, blue: 0.78)
                )
            ]
        ),
        ShoppeTapStory(
            imageName: "story_2",
            fallbackColor: Color(red: 0.96, green: 0.68, blue: 0.72),
            hotspots: [
                StoryTapHotspot(
                    xRatio: 0.55, yRatio: 0.44,
                    isPrimaryBlue: true,
                    productTitle: "Ruffled Party Dress",
                    productPrice: "$45,00",
                    previewImageName: "story_2",
                    fallbackColor: Color(red: 0.96, green: 0.68, blue: 0.72)
                )
            ]
        ),
        ShoppeTapStory(
            imageName: "story_3",
            fallbackColor: Color(red: 0.42, green: 0.82, blue: 0.91),
            hotspots: [
                StoryTapHotspot(
                    xRatio: 0.48, yRatio: 0.52,
                    isPrimaryBlue: false,
                    productTitle: "Pink Casual Knit Top",
                    productPrice: "$21,00",
                    previewImageName: "story_3",
                    fallbackColor: Color(red: 0.42, green: 0.82, blue: 0.91)
                )
            ]
        ),
        ShoppeTapStory(
            imageName: "story_dots_hero",
            fallbackColor: Color(red: 0.97, green: 0.72, blue: 0.06),
            hotspots: [
                StoryTapHotspot(
                    xRatio: 0.66, yRatio: 0.50,
                    isPrimaryBlue: false,
                    productTitle: "Quilted Black Mini Skirt & Knit",
                    productPrice: "$32,00",
                    previewImageName: "story_popup_preview",
                    fallbackColor: Color(red: 0.88, green: 0.82, blue: 0.78)
                )
            ]
        ),
        ShoppeTapStory(
            imageName: "story_1",
            fallbackColor: Color(red: 0.24, green: 0.56, blue: 0.96),
            hotspots: [
                StoryTapHotspot(
                    xRatio: 0.60, yRatio: 0.56,
                    isPrimaryBlue: true,
                    productTitle: "Essential Tote",
                    productPrice: "$19,00",
                    previewImageName: "story_1",
                    fallbackColor: Color(red: 0.24, green: 0.56, blue: 0.96)
                )
            ]
        ),
        ShoppeTapStory(
            imageName: "story_2",
            fallbackColor: Color(red: 0.93, green: 0.55, blue: 0.65),
            hotspots: [
                StoryTapHotspot(
                    xRatio: 0.40, yRatio: 0.62,
                    isPrimaryBlue: false,
                    productTitle: "Strappy Heels",
                    productPrice: "$48,00",
                    previewImageName: "story_2",
                    fallbackColor: Color(red: 0.93, green: 0.55, blue: 0.65)
                )
            ]
        )
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Swipeable Tall Rounded Story Card with Interactive Dots & Product Popup
                TabView(selection: $currentPage) {
                    ForEach(Array(stories.enumerated()), id: \.element.id) { index, story in
                        storyCard(story)
                            .padding(.horizontal, 12)
                            .padding(.top, 4)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .onChange(of: currentPage) { _, _ in
                    // Clear open popup when swiping to another story
                    withAnimation(.easeInOut(duration: 0.2)) {
                        activeHotspotID = nil
                    }
                }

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
        .onAppear {
            if !hasInitializedDefaultPopup {
                hasInitializedDefaultPopup = true
                // Default to showing the skirt/knit popup to match 21 Story Dots Tap.pdf
                if stories.indices.contains(1), stories[1].hotspots.indices.contains(1) {
                    activeHotspotID = stories[1].hotspots[1].id
                }
            }
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                isDotPulsing = true
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Story Card with Locked Bounds, Dots & Floating Popup Card
    private func storyCard(_ story: ShoppeTapStory) -> some View {
        GeometryReader { proxy in
            let cardWidth = proxy.size.width
            let cardHeight = proxy.size.height

            ZStack {
                // Hero Image
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(story.fallbackColor)
                    .frame(width: cardWidth, height: cardHeight)
                    .overlay(alignment: .top) {
                        if UIImage(named: story.imageName) != nil {
                            Image(story.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            ZStack {
                                LinearGradient(
                                    colors: [
                                        story.fallbackColor,
                                        storyPurple.opacity(0.85)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                Image(systemName: "bag.fill")
                                    .font(.system(size: 64, weight: .light))
                                    .foregroundColor(.white.opacity(0.45))
                            }
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .onTapGesture {
                        if activeHotspotID != nil {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                activeHotspotID = nil
                            }
                        }
                    }

                // Floating White Product Popup Card (Anchored to the Active Hotspot Dot)
                if let activeHotspot = story.hotspots.first(where: { $0.id == activeHotspotID }) {
                    let dotX = cardWidth * activeHotspot.xRatio
                    let dotY = cardHeight * activeHotspot.yRatio
                    let popupWidth: CGFloat = 172
                    let popupHeight: CGFloat = 216

                    // Anchor popup cleanly to bottom-left of right-side dot, or bottom-right of left-side dot
                    let popupCenterX = activeHotspot.xRatio > 0.5
                        ? max(popupWidth / 2 + 12, dotX - popupWidth / 2)
                        : min(cardWidth - popupWidth / 2 - 12, dotX + popupWidth / 2)
                    let popupCenterY = min(
                        cardHeight - popupHeight / 2 - 16,
                        dotY + popupHeight / 2 + 4
                    )

                    productPopupCard(activeHotspot, width: popupWidth)
                        .position(x: popupCenterX, y: popupCenterY)
                        .transition(.scale(scale: 0.85, anchor: activeHotspot.xRatio > 0.5 ? .topTrailing : .topLeading).combined(with: .opacity))
                        .zIndex(5)
                }

                // Interactive Hotspot Dots
                ForEach(story.hotspots) { hotspot in
                    hotspotDot(hotspot)
                        .position(
                            x: cardWidth * hotspot.xRatio,
                            y: cardHeight * hotspot.yRatio
                        )
                        .zIndex(10)
                }
            }
        }
    }

    // MARK: - Product Popup Card (Matched to 21 Story Dots Tap.pdf)
    private func productPopupCard(_ hotspot: StoryTapHotspot, width: CGFloat) -> some View {
        VStack(spacing: 10) {
            // Product Preview Image
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(hotspot.fallbackColor)
                .frame(width: width - 16, height: 146)
                .overlay(alignment: .center) {
                    if UIImage(named: hotspot.previewImageName) != nil {
                        Image(hotspot.previewImageName)
                            .resizable()
                            .scaledToFill()
                    } else if UIImage(named: "story_dots_hero") != nil {
                        Image("story_dots_hero")
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "tshirt.fill")
                            .font(.system(size: 40, weight: .light))
                            .foregroundColor(.white.opacity(0.75))
                    }
                }
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            // Royal-Blue "Shop" Button
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                if let onShopTap {
                    onShopTap(hotspot)
                } else {
                    triggerAlert(
                        title: hotspot.productTitle,
                        message: "Price: \(hotspot.productPrice) • Opening product details."
                    )
                }
            } label: {
                Text("Shop")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(8)
        .frame(width: width)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: Color.black.opacity(0.18), radius: 14, x: 0, y: 6)
    }

    // MARK: - Interactive Hotspot Dot
    private func hotspotDot(_ hotspot: StoryTapHotspot) -> some View {
        let isActive = activeHotspotID == hotspot.id

        return Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                activeHotspotID = isActive ? nil : hotspot.id
            }
        } label: {
            ZStack {
                if !isActive {
                    Circle()
                        .fill((hotspot.isPrimaryBlue ? brandBlue : Color.white).opacity(0.28))
                        .frame(width: isDotPulsing ? 42 : 34, height: isDotPulsing ? 42 : 34)
                }

                // Outer border ring
                Circle()
                    .fill(hotspot.isPrimaryBlue ? Color.white : brandBlue)
                    .frame(width: 28, height: 28)
                    .shadow(color: Color.black.opacity(0.20), radius: 5, x: 0, y: 2)

                // Inner dot fill
                Circle()
                    .fill(hotspot.isPrimaryBlue ? brandBlue : Color.white)
                    .frame(width: 20, height: 20)
            }
            .scaleEffect(isActive ? 1.12 : 1.0)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 2. 7-Dot Pagination Bar (Matched to 21 Story Dots Tap.pdf)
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
        ShoppeStoryDotsTapView()
    }
}
