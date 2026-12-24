//
//  StylishGetStartedView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishGetStartedView: View {
    // Optional asset name if you export the background photo from Get Started.pdf into Assets.xcassets
    var backgroundImageName: String = "backi"
    
    // Optional callback to route to Home or Onboarding
    var onGetStarted: (() -> Void)? = nil
    
    // Animation & Alert State
    @State private var animateContent: Bool = false
    @State private var showAlert: Bool = false
    
    // Exact Palette matched to Get Started.pdf & Stylish design system
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35) // #F83758
    private let subtitleLight = Color(red: 0.95, green: 0.95, blue: 0.95)
    
    var body: some View {
        ZStack {
            // 1. Full-Bleed Background Image (Asset with Clean SwiftUI Fallback)
            backgroundArtwork
                .ignoresSafeArea()
            
            // 2. Smooth Bottom Dark Gradient Overlay (Matches Get Started.pdf scrim)
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.0),
                    .init(color: .black.opacity(0.05), location: 0.45),
                    .init(color: .black.opacity(0.62), location: 0.72),
                    .init(color: .black.opacity(0.84), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // 3. Bottom-Aligned Copy & Primary Action Button
            VStack(spacing: 0) {
                Spacer()
                
                // Headline ("You want Authentic, here you go!")
                Text("You want\nAuthentic, here\nyou go!")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 28)
                    .offset(y: animateContent ? 0 : 18)
                    .opacity(animateContent ? 1.0 : 0.0)
                
                // Subtitle ("Find it here, buy it now!")
                Text("Find it here, buy it now!")
                    .font(.system(size: 14.5, weight: .regular))
                    .foregroundColor(subtitleLight.opacity(0.92))
                    .multilineTextAlignment(.center)
                    .padding(.top, 14)
                    .offset(y: animateContent ? 0 : 14)
                    .opacity(animateContent ? 1.0 : 0.0)
                
                // Primary "Get Started" Button
                Button {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    if let onGetStarted {
                        onGetStarted()
                    } else {
                        showAlert = true
                    }
                } label: {
                    Text("Get Started")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(brandRed)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                        .shadow(color: brandRed.opacity(0.32), radius: 10, x: 0, y: 5)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 55)
                .padding(.top, 42)
                .padding(.bottom, 34)
                .offset(y: animateContent ? 0 : 12)
                .opacity(animateContent ? 1.0 : 0.0)
            }
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.65)) {
                animateContent = true
            }
        }
        .alert("Get Started", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Pass an `onGetStarted` closure to navigate straight to your Home screen.")
        }
    }
    
    // MARK: - Background Image Helper
    @ViewBuilder
    private var backgroundArtwork: some View {
        if UIImage(named: backgroundImageName) != nil {
            Image(backgroundImageName)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.22, green: 0.19, blue: 0.18),
                        Color(red: 0.10, green: 0.10, blue: 0.12)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                Image(systemName: "bag.fill")
                    .font(.system(size: 160))
                    .foregroundColor(.white.opacity(0.06))
                    .offset(y: -80)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        StylishGetStartedView()
    }
}
