//
//  ShoppeHelloCardView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

struct ShoppeOnboardingCard: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String
    let fallbackSymbol: String
    let showStartButton: Bool
}

struct ShoppeHelloCardView: View {
    // Optional asset name if you export the hero image from 11 Hello Card.pdf
    var heroImageName: String = "girlss"
    var bubblesImageName: String = "bobleft"

    // Optional callback when user completes onboarding
    var onGetStarted: (() -> Void)? = nil

    // Carousel state (4 dots matching 11 Hello Card.pdf)
    @State private var currentPage: Int = 0

    private var cards: [ShoppeOnboardingCard] {
        [
            ShoppeOnboardingCard(
                title: "Hello",
                subtitle: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.\nSed non consectetur turpis.\nMorbi eu eleifend lacus.",
                imageName: heroImageName,
                fallbackSymbol: "bag.fill",
                showStartButton: false
            ),
            ShoppeOnboardingCard(
                title: "Discover",
                subtitle: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.\nSed non consectetur turpis.\nMorbi eu eleifend lacus.",
                imageName: "gone",
                fallbackSymbol: "sparkles",
                showStartButton: false
            ),
            ShoppeOnboardingCard(
                title: "Shop Easy",
                subtitle: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.\nSed non consectetur turpis.\nMorbi eu eleifend lacus.",
                imageName: heroImageName,
                fallbackSymbol: "creditcard.fill",
                showStartButton: false
            ),
            ShoppeOnboardingCard(
                title: "Ready?",
                subtitle: "Lorem ipsum dolor sit amet,\nconsectetur adipiscing elit.",
                imageName: "gone",
                fallbackSymbol: "checkmark.seal.fill",
                showStartButton: true
            )
        ]
    }

    // Exact Palette matched to 11 Hello Card.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.89, green: 0.93, blue: 1.00)      // #E3EDFF
    private let inactiveDot = Color(red: 0.78, green: 0.84, blue: 0.98)   // #C7D6FA
    private let heroPink = Color(red: 1.00, green: 0.70, blue: 0.77)      // #FFB3C4
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)

    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()

            // 1. Decorative Organic Blue Background Bubbles
            backgroundBubbles

            // 2. Centered Swipeable Onboarding Card + Bottom Page Dots
            VStack(spacing: 0) {
                Spacer()

                TabView(selection: $currentPage) {
                    ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                        onboardingCard(card)
                            .padding(.horizontal, 24)
                            .tag(index)
                           // .frame(height: 500)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 650)

                // 3. 4-Dot Pagination Indicator
                HStack(spacing: 12) {
                    ForEach(0..<cards.count, id: \.self) { index in
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                currentPage = index
                            }
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            Circle()
                                .fill(currentPage == index ? brandBlue : inactiveDot)
                                .frame(width: 12, height: 12)
                                .scaleEffect(currentPage == index ? 1.08 : 1.0)
                                .animation(.easeInOut(duration: 0.2), value: currentPage)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 26)
                .padding(.bottom, 34)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
    }

    // MARK: - Onboarding Card View (Matched to 11 Hello Card.pdf)
    private func onboardingCard(_ card: ShoppeOnboardingCard) -> some View {
        VStack(spacing: 0) {
            // Top Hero Image Area
            Group {
                if UIImage(named: card.imageName) != nil {
                    Image(card.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 350)
                } else {
                    ZStack {
                        LinearGradient(
                            colors: [
                                heroPink,
                                Color(red: 1.00, green: 0.80, blue: 0.85)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                        Image(systemName: card.fallbackSymbol)
                            .font(.system(size: 64, weight: .light))
                            .foregroundColor(.white.opacity(0.92))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            //.frame(height: 315)
            .clipped()

            // Bottom White Content Area
            VStack(spacing: 12) {
                Text(card.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(textPrimary)

                Text(card.subtitle)
                    .font(.system(size: 16.5, weight: .regular))
                    .foregroundColor(textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.horizontal, 22)

                if card.showStartButton {
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        onGetStarted?()
                    } label: {
                        Text("Let's Start")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(.white)
                            .frame(width: 200, height: 50)
                            .background(brandBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: brandBlue.opacity(0.24), radius: 10, x: 0, y: 5)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, 20)
            .background(Color.white)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: Color.black.opacity(0.10), radius: 22, x: 0, y: 10)
        .padding(.vertical, 10)
    }

    // MARK: - Decorative Background Bubbles (Pinned to Top-Left & Bottom-Left)
    @ViewBuilder
    private var backgroundBubbles: some View {
        if UIImage(named: bubblesImageName) != nil {
            VStack(spacing: 0) {
                Image(bubblesImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                Spacer()
            }
            .ignoresSafeArea(edges: .top)
        } else {
            GeometryReader { proxy in
                let w = proxy.size.width
                let h = proxy.size.height

                ZStack {
                    // Top-left royal-blue organic wave
                    Circle()
                        .fill(brandBlue)
                        .frame(width: w * 0.92, height: w * 0.92)
                        .offset(x: -w * 0.34, y: -h * 0.34)

                    // Lower-left soft light-blue organic blob
                    Ellipse()
                        .fill(softBlue)
                        .frame(width: w * 0.78, height: w * 0.68)
                        .rotationEffect(.degrees(28))
                        .offset(x: -w * 0.36, y: h * 0.14)
                }
                .frame(width: w, height: h)
            }
            .ignoresSafeArea()
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ShoppeHelloCardView()
    }
}
