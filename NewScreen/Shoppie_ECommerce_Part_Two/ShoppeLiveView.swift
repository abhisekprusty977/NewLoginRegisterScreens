//
//  ShoppeLiveView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI
internal import Combine

// MARK: - Live Stream Model
struct ShoppeLiveStream: Identifiable {
    let id = UUID()
    let imageName: String
    let viewerCount: Int
    let title: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeLiveView: View {
    // Optional navigation callbacks
    var onShopTap: ((ShoppeLiveStream) -> Void)? = nil
    var onForwardTap: ((ShoppeLiveStream) -> Void)? = nil

    // Interactive State
    @State private var currentStreamIndex: Int = 0
    @State private var viewerCount: Int = 2530
    @State private var isLivePulsing: Bool = false
    @State private var selectedBottomTab: BottomTab = .profile

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Subtle live viewer fluctuation timer
    private let viewerTimer = Timer.publish(every: 3.5, on: .main, in: .common).autoconnect()

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 19 Live.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let liveGreen = Color(red: 0.03, green: 0.77, blue: 0.06)     // #08C510
    private let heroPink = Color(red: 0.99, green: 0.74, blue: 0.78)      // #FDBDC7
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Sample live streams (default matches 19 Live.pdf: 2,530 viewers)
    private let streams: [ShoppeLiveStream] = [
        ShoppeLiveStream(
            imageName: "live_stream_hero",
            viewerCount: 2530,
            title: "Autumn Knit & Stripe Collection",
            fallbackColor: Color(red: 0.99, green: 0.74, blue: 0.78)
        ),
        ShoppeLiveStream(
            imageName: "story_1",
            viewerCount: 1842,
            title: "Weekend Shopping Bags Live",
            fallbackColor: Color(red: 0.12, green: 0.50, blue: 0.90)
        ),
        ShoppeLiveStream(
            imageName: "story_2",
            viewerCount: 3120,
            title: "Party Wear & Heels Spotlight",
            fallbackColor: Color(red: 0.96, green: 0.68, blue: 0.72)
        )
    ]

    private var currentStream: ShoppeLiveStream {
        streams[currentStreamIndex]
    }

    private var formattedViewerCount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: viewerCount)) ?? "\(viewerCount)"
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Tall Rounded Live Stream Hero Card
                GeometryReader { proxy in
                    let cardWidth = proxy.size.width
                    let cardHeight = proxy.size.height

                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(currentStream.fallbackColor)
                        .frame(width: cardWidth, height: cardHeight)
                        .overlay(alignment: .top) {
                            if UIImage(named: currentStream.imageName) != nil {
                                Image(currentStream.imageName)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                ZStack {
                                    LinearGradient(
                                        colors: [
                                            currentStream.fallbackColor,
                                            heroPink.opacity(0.85)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                    Image(systemName: "play.rectangle.fill")
                                        .font(.system(size: 64, weight: .light))
                                        .foregroundColor(.white.opacity(0.55))
                                }
                            }
                        }
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)

                // 2. Live Controls Row (Eye + Count, Live Pill, Forward Arrows, Shop Button)
                liveControlsBar
                    .padding(.horizontal, 14)
                    .padding(.top, 14)
                    .padding(.bottom, 16)

                // Spacer to keep controls sitting cleanly above the fixed bottom tab bar
                Spacer()
                    .frame(height: 68)
            }

            // 3. Fixed Bottom Navigation Bar
            bottomTabBar
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onAppear {
            viewerCount = currentStream.viewerCount
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                isLivePulsing = true
            }
        }
        .onReceive(viewerTimer) { _ in
            // Gentle realistic viewer fluctuation while live
            let delta = Int.random(in: -3...6)
            viewerCount = max(100, viewerCount + delta)
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 2. Live Controls Bar (Matched to 19 Live.pdf)
    private var liveControlsBar: some View {
        HStack(spacing: 12) {
            // Eye Icon + Viewer Count ("2,530")
            HStack(spacing: 6) {
                Image(systemName: "eye")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(textPrimary)

                Text(formattedViewerCount)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .monospacedDigit()
            }

            // Green "• Live" Pill Badge
            HStack(spacing: 5) {
                Circle()
                    .fill(Color.white)
                    .frame(width: 6, height: 6)
                    .opacity(isLivePulsing ? 0.45 : 1.0)

                Text("Live")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 10)
            .frame(height: 24)
            .background(liveGreen)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            // Royal-Blue Double-Arrow Forward Button
            Button {
                switchToNextStream()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(brandBlue)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)

            Spacer()

            // Primary Royal-Blue "Shop" Button
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                if let onShopTap {
                    onShopTap(currentStream)
                } else {
                    triggerAlert(
                        title: "Shop Live",
                        message: "Opening featured items from \(currentStream.title)."
                    )
                }
            } label: {
                Text("Shop")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 128, height: 42)
                    .background(brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Switch Stream Action
    private func switchToNextStream() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.easeInOut(duration: 0.25)) {
            currentStreamIndex = (currentStreamIndex + 1) % streams.count
            viewerCount = currentStream.viewerCount
        }
        onForwardTap?(currentStream)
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
        ShoppeLiveView()
    }
}
