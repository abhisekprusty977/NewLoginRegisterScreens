//
//  ShoppeStoryDotsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct StoryHotspot: Identifiable {
    let id = UUID()
    /// Normalized position inside the card (0.0 ... 1.0)
    let xRatio: CGFloat
    let yRatio: CGFloat
    let isPrimaryBlue: Bool
    let productTitle: String
    let productPrice: String
}

struct ShoppeDotStory: Identifiable {
    let id = UUID()
    let imageName: String
    let fallbackColor: Color
    let hotspots: [StoryHotspot]
}

// MARK: - Main View
struct ShoppeStoryDotsView: View {
    // Optional navigation callback when user taps a hotspot product
    var onHotspotTap: ((StoryHotspot) -> Void)? = nil

    // Interactive State (index 1 matches the active progress pill in 20 Story + Dots.pdf)
    @State private var currentPage: Int = 1
    @State private var selectedHotspotID: UUID? = nil
    @State private var selectedBottomTab: BottomTab = .profile
    @State private var isDotPulsing: Bool = false

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 20 Story + Dots.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let inactiveDot = Color(red: 0.78, green: 0.84, blue: 0.98)   // #C7D6FA
    private let storyPurple = Color(red: 0.56, green: 0.16, blue: 0.56)   // #8F298F
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // 7 Story Slides matching the 7 dots in 20 Story + Dots.pdf
    private let stories: [ShoppeDotStory] = [
        ShoppeDotStory(
            imageName: "story_1",
            fallbackColor: Color(red: 0.12, green: 0.50, blue: 0.90),
            hotspots: [
                StoryHotspot(xRatio: 0.42, yRatio: 0.48, isPrimaryBlue: true, productTitle: "Blue Summer Dress", productPrice: "$29,00")
            ]
        ),
        ShoppeDotStory(
            imageName: "story_dots_hero",
            fallbackColor: Color(red: 0.56, green: 0.16, blue: 0.56),
            hotspots: [
                StoryHotspot(xRatio: 0.25, yRatio: 0.36, isPrimaryBlue: true, productTitle: "Glossy Shopping Tote Set", productPrice: "$24,00"),
                StoryHotspot(xRatio: 0.68, yRatio: 0.60, isPrimaryBlue: false, productTitle: "Quilted Black Mini Skirt", productPrice: "$32,00")
            ]
        ),
        ShoppeDotStory(
            imageName: "story_2",
            fallbackColor: Color(red: 0.96, green: 0.68, blue: 0.72),
            hotspots: [
                StoryHotspot(xRatio: 0.55, yRatio: 0.44, isPrimaryBlue: true, productTitle: "Ruffled Party Dress", productPrice: "$45,00")
            ]
        ),
        ShoppeDotStory(
            imageName: "story_3",
            fallbackColor: Color(red: 0.42, green: 0.82, blue: 0.91),
            hotspots: [
                StoryHotspot(xRatio: 0.48, yRatio: 0.52, isPrimaryBlue: false, productTitle: "Pink Casual Knit Top", productPrice: "$21,00")
            ]
        ),
        ShoppeDotStory(
            imageName: "story_4",
            fallbackColor: Color(red: 0.97, green: 0.72, blue: 0.06),
            hotspots: [
                StoryHotspot(xRatio: 0.52, yRatio: 0.38, isPrimaryBlue: true, productTitle: "Golden Statement Bag", productPrice: "$39,00")
            ]
        ),
        ShoppeDotStory(
            imageName: "story_1",
            fallbackColor: Color(red: 0.24, green: 0.56, blue: 0.96),
            hotspots: [
                StoryHotspot(xRatio: 0.60, yRatio: 0.56, isPrimaryBlue: true, productTitle: "Essential Tote", productPrice: "$19,00")
            ]
        ),
        ShoppeDotStory(
            imageName: "story_2",
            fallbackColor: Color(red: 0.93, green: 0.55, blue: 0.65),
            hotspots: [
                StoryHotspot(xRatio: 0.40, yRatio: 0.62, isPrimaryBlue: false, productTitle: "Strappy Heels", productPrice: "$48,00")
            ]
        )
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Swipeable Tall Rounded Story Card with Interactive Hotspot Dots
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
        .onAppear {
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

    // MARK: - 1. Story Card with Locked Bounds & Hotspot Dots
    private func storyCard(_ story: ShoppeDotStory) -> some View {
        GeometryReader { proxy in
            let cardWidth = proxy.size.width
            let cardHeight = proxy.size.height

            ZStack {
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

                // Interactive Hotspot Dots positioned proportionally on the image
                ForEach(story.hotspots) { hotspot in
                    hotspotDot(hotspot)
                        .position(
                            x: cardWidth * hotspot.xRatio,
                            y: cardHeight * hotspot.yRatio
                        )
                }
            }
        }
    }

    private func hotspotDot(_ hotspot: StoryHotspot) -> some View {
        let isSelected = selectedHotspotID == hotspot.id

        return Button {
            selectedHotspotID = hotspot.id
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            if let onHotspotTap {
                onHotspotTap(hotspot)
            } else {
                triggerAlert(
                    title: hotspot.productTitle,
                    message: "Price: \(hotspot.productPrice) • Tap to view product details."
                )
            }
        } label: {
            ZStack {
                // Subtle outer pulse ring
                Circle()
                    .fill((hotspot.isPrimaryBlue ? brandBlue : Color.white).opacity(0.28))
                    .frame(width: isDotPulsing ? 42 : 34, height: isDotPulsing ? 42 : 34)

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
            .scaleEffect(isSelected ? 1.15 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 2. 7-Dot Pagination Bar (Matches 20 Story + Dots.pdf)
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
                        // Track capsule with royal-blue active fill on the left (matching prototype)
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
        ShoppeStoryDotsView()
    }
}
