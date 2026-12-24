//
//  StylishSplashView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishSplashView: View {
    // Optional asset name if you export the logo from Splash Screen.pdf into Assets.xcassets
    var logoAssetName: String = "log"
    
    // Automatic splash duration (in seconds) and completion callback
    var splashDuration: Double = 2.5
    var onFinished: (() -> Void)? = nil
    
    // Entrance Animation & Alert State
    @State private var animateLogo: Bool = false
    @State private var showFinishedAlert: Bool = false
    
    // Exact Palette matched to Splash Screen.pdf
    private let brandRed = Color(red: 0.96, green: 0.22, blue: 0.34)     // #F53857
    private let brandPinkLight = Color(red: 0.99, green: 0.68, blue: 0.72)
    private let brandBlue = Color(red: 0.25, green: 0.56, blue: 0.98)    // #408FFA
    private let brandBlueLight = Color(red: 0.65, green: 0.82, blue: 1.00)
    
    var body: some View {
        ZStack {
            // Pure white full-screen background
            Color.white
                .ignoresSafeArea()
            
            // Centered Logo Mark + "Stylish" Wordmark
            HStack(spacing: 14) {
                if UIImage(named: logoAssetName) != nil {
                    Image(logoAssetName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 92, height: 78)
                } else {
                    stylishLogoFallback
                        .frame(width: 92, height: 78)
                }
                
                //                Text("Stylish")
                //                    .font(.system(size: 40, weight: .bold, design: .rounded))
                //                    .foregroundColor(brandRed)
            }
            .scaleEffect(animateLogo ? 1.0 : 0.86)
            .opacity(animateLogo ? 1.0 : 0.0)
            .padding(.horizontal, 24)
        }
        .preferredColorScheme(.light)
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
            Text("Pass an `onFinished` closure to navigate straight to your Onboarding or Home screen.")
        }
    }
    
    // MARK: - Interlocking Pink & Blue Logo Fallback (Matched to Splash Screen.pdf)
    private var stylishLogoFallback: some View {
        ZStack {
            // Left Coral-Pink Ring
            Circle()
                .trim(from: 0.0, to: 1.0)
                .stroke(
                    LinearGradient(
                        colors: [brandRed, brandPinkLight],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 16
                )
                .frame(width: 52, height: 52)
                .offset(x: -11)
            
            // Right Blue Ring (overlapping)
            Circle()
                .trim(from: 0.0, to: 1.0)
                .stroke(
                    LinearGradient(
                        colors: [brandBlueLight, brandBlue],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 16
                )
                .frame(width: 52, height: 52)
                .offset(x: 11)
            
            // Top-left red arc weave over blue ring for interlocking look
            Circle()
                .trim(from: 0.50, to: 0.78)
                .stroke(brandRed, lineWidth: 16)
                .frame(width: 52, height: 52)
                .offset(x: -11)
        }
    }
    
    // MARK: - Animation & Auto-Transition
    private func startSplashSequence() {
        withAnimation(.spring(response: 0.65, dampingFraction: 0.72)) {
            animateLogo = true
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
        animateLogo = false
        startSplashSequence()
    }
}

// MARK: - Preview
#Preview {
    StylishSplashView()
}
