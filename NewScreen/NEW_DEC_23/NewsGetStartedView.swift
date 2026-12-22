//
//  NewsGetStartedView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct NewsGetStartedView: View {
    // Drop the red/black fluid artwork into Assets.xcassets with this name
    var backgroundImageName: String = "Started"
    
    // Interactive State
    @State private var currentPage: Int = 3 // 4th dot active white as in screenshot
    @State private var dragOffset: CGFloat = 0
    @State private var hasUnlocked: Bool = false
    @State private var showDestinationAlert: Bool = false
    
    // Exact Colors matched to Screenshot 2026-12-23 at 1.46.11 AM.jpg
    private let buttonRed = Color(red: 0.84, green: 0.02, blue: 0.02)
    private let fluidRed = Color(red: 0.72, green: 0.04, blue: 0.04)
    private let fluidOrange = Color(red: 0.96, green: 0.36, blue: 0.02)
    private let grabberGray = Color(red: 0.85, green: 0.85, blue: 0.88)
    private let subtitleGray = Color.white.opacity(0.68)
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cardWidth = w * 0.74
            let cardHeight = cardWidth * 1.12
            
            ZStack(alignment: .top) {
                // Base pure black background (status bar + lower half)
                Color.black
                    .ignoresSafeArea()
                
                // 1. White upper rounded sheet stopping cleanly midway behind the artwork card
                VStack(spacing: 0) {
                    UnevenRoundedRectangle(
                        topLeadingRadius: 34,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 34,
                        style: .continuous
                    )
                    .fill(Color.white)
                    .frame(height: h * 0.385)
                    .overlay(alignment: .top) {
                        // Top sheet grabber handle
                        Capsule()
                            .fill(grabberGray)
                            .frame(width: 46, height: 4.5)
                            .padding(.top, 18)
                    }
                    
                    Spacer(minLength: 0)
                }
                .padding(.top, max(geo.safeAreaInsets.top, 8))
                .ignoresSafeArea(edges: .bottom)
                
                // 2. Main Centered Content
                VStack(spacing: 0) {
                    Spacer(minLength: max(geo.safeAreaInsets.top + 66, 98))
                    
                    // Centered Rounded-Rectangle Artwork Card straddling white & black split
                    artworkCard(width: cardWidth, height: cardHeight)
                    
                    // 4 Pagination Dots (4th dot active white by default)
                    HStack(spacing: 9) {
                        ForEach(0..<4, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? Color.white : Color.white.opacity(0.26))
                                .frame(width: 7.5, height: 7.5)
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        currentPage = index
                                    }
                                }
                        }
                    }
                    .padding(.top, 30)
                    
                    // Centered Headline
                    Text("Grow your insight\nwith inspiring news")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)
                        .padding(.top, 30)
                    
                    // Centered 3-Line Subtitle
                    Text("Explore the world of analyzing news\nand sports where you will be\nsubmerged to games!")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(subtitleGray)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.top, 16)
                    
                    Spacer(minLength: 24)
                    
                    // Solid Red "GET STARTED  >" Button with working drag-to-slide & tap
                    getStartedButton(totalWidth: w * 0.66)
                        .padding(.bottom, max(geo.safeAreaInsets.bottom + 24, 42))
                }
                .frame(width: w, height: h)
            }
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .alert("Welcome!", isPresented: $showDestinationAlert) {
            Button("Reset") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                    dragOffset = 0
                    hasUnlocked = false
                }
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text("You unlocked the news & sports feed.")
        }
    }
    
    // MARK: - Centered Rounded Artwork Card
    @ViewBuilder
    private func artworkCard(width: CGFloat, height: CGFloat) -> some View {
        Group {
            if UIImage(named: backgroundImageName) != nil {
                Image(backgroundImageName)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color.black
                    
                    RadialGradient(
                        colors: [fluidOrange.opacity(0.92), fluidRed.opacity(0.78), Color.clear],
                        center: .init(x: 0.58, y: 0.76),
                        startRadius: 12,
                        endRadius: width * 0.65
                    )
                    .blur(radius: 22)
                    
                    RadialGradient(
                        colors: [fluidRed.opacity(0.95), Color(red: 0.25, green: 0.0, blue: 0.0), Color.clear],
                        center: .init(x: 0.24, y: 0.30),
                        startRadius: 8,
                        endRadius: width * 0.72
                    )
                    .blur(radius: 26)
                    
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: [fluidRed, fluidOrange.opacity(0.7), Color.black.opacity(0.15)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: width * 1.15, height: height * 0.44)
                        .rotationEffect(.degrees(-28))
                        .offset(x: width * 0.14, y: -height * 0.06)
                        .blur(radius: 22)
                }
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 46, style: .continuous))
    }
    
    // MARK: - Red "GET STARTED  >" Button (Tap + Slide-to-Start)
    private func getStartedButton(totalWidth: CGFloat) -> some View {
        let maxDrag = max(totalWidth - 110, 1)
        let progress = min(max(dragOffset / maxDrag, 0), 1)
        
        return ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(buttonRed)
            
            // Label + Right Chevron
            HStack {
                Text(hasUnlocked ? "STARTING..." : "GET STARTED")
                    .font(.system(size: 16, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(.white.opacity(Double(max(1.0 - progress * 0.6, 0.35))))
                    .padding(.leading, 22)
                
                Spacer()
                
                Image(systemName: hasUnlocked ? "checkmark" : "chevron.right")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.trailing, 22)
                    .offset(x: dragOffset)
            }
        }
        .frame(width: totalWidth, height: 60)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onTapGesture {
            triggerUnlock()
        }
        .gesture(
            DragGesture(minimumDistance: 5)
                .onChanged { value in
                    guard !hasUnlocked else { return }
                    dragOffset = min(max(value.translation.width, 0), maxDrag)
                }
                .onEnded { _ in
                    guard !hasUnlocked else { return }
                    if dragOffset >= maxDrag * 0.55 {
                        triggerUnlock()
                    } else {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                            dragOffset = 0
                        }
                    }
                }
        )
    }
    
    private func triggerUnlock() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
            hasUnlocked = true
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            showDestinationAlert = true
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        NewsGetStartedView()
    }
}
