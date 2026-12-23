//
//  FoodgoSplashView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct FoodgoSplashView: View {
    // Optional asset names if you export the burger photos from Splash screen.pdf into Assets.xcassets
    var backBurgerAsset: String = "Burger"
    var frontBurgerAsset: String = "Burgerfront"

    // Automatic splash duration (in seconds) and completion callback
    var splashDuration: Double = 2.5
    var onFinished: (() -> Void)? = nil

    // Animation & Navigation State
    @State private var logoScale: CGFloat = 0.85
    @State private var logoOpacity: Double = 0.0
    @State private var burgersOffset: CGFloat = 80
    @State private var burgersOpacity: Double = 0.0
    @State private var showFinishedAlert: Bool = false

    // Foodgo Signature Palette
    private let topCoral = Color(red: 1.00, green: 0.58, blue: 0.61)     // #FF939B
    private let bottomRed = Color(red: 0.94, green: 0.16, blue: 0.22)    // #EF2A39

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // 1. Full-bleed Coral-Red Vertical Gradient Background
                LinearGradient(
                    colors: [topCoral, bottomRed],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // 2. Centered "Foodgo" Wordmark
                VStack(spacing: 0) {
                    Spacer()

                    Text("Foodgo")
                        .font(.system(size: 62, weight: .bold, design: .serif))
                        .italic()
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.14), radius: 10, x: 0, y: 6)
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)

                    Spacer()
                    Spacer()
                }
                .frame(width: w, height: h)

                // 3. Bottom Layered Burger Imagery
                ZStack(alignment: .bottomLeading) {
                    // Back-left larger burger
                    burgerArtwork(
                        assetName: backBurgerAsset,
                        fallbackSize: w * 0.58,
                        tint: Color.white.opacity(0.18)
                    )
                    .offset(x: -w * 0.08, y: 24)

                    // Front-right overlapping burger
                    burgerArtwork(
                        assetName: frontBurgerAsset,
                        fallbackSize: w * 0.44,
                        tint: Color.white.opacity(0.28)
                    )
                    .offset(x: w * 0.28, y: 34)
                }
                .frame(width: w, height: h, alignment: .bottomLeading)
                .offset(y: burgersOffset)
                .opacity(burgersOpacity)
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .onAppear {
            startSplashSequence()
        }
        .alert("Splash Complete", isPresented: $showFinishedAlert) {
            Button("Replay") {
                resetAndReplay()
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Pass an `onFinished` closure to route straight into your Home or Login screen.")
        }
    }

    // MARK: - Burger Image Helper (Asset with SwiftUI Fallback)
    @ViewBuilder
    private func burgerArtwork(assetName: String, fallbackSize: CGFloat, tint: Color) -> some View {
        if UIImage(named: assetName) != nil {
            Image(assetName)
                .resizable()
                .scaledToFit()
                .frame(width: fallbackSize)
                .shadow(color: .black.opacity(0.22), radius: 16, x: 0, y: 8)
        } else {
            ZStack {
                Circle()
                    .fill(tint)
                    .frame(width: fallbackSize, height: fallbackSize)

                Image(systemName: "takeoutbag.and.cup.and.straw.fill")
                    .font(.system(size: fallbackSize * 0.38, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
            }
        }
    }

    // MARK: - Animation & Auto-Transition
    private func startSplashSequence() {
        withAnimation(.spring(response: 0.65, dampingFraction: 0.72)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }

        withAnimation(.easeOut(duration: 0.75).delay(0.15)) {
            burgersOffset = 0
            burgersOpacity = 1.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + splashDuration) {
            if let onFinished {
                onFinished()
            } else {
                showFinishedAlert = true
            }
        }
    }

    private func resetAndReplay() {
        logoScale = 0.85
        logoOpacity = 0.0
        burgersOffset = 80
        burgersOpacity = 0.0
        startSplashSequence()
    }
}

// MARK: - Preview
#Preview {
    FoodgoSplashView()
}
