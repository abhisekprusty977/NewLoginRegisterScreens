//
//  LoginSuccessfulView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct LoginSuccessfulView: View {
    // Optional callback to route straight to your Home screen
    var onExplore: (() -> Void)? = nil
    
    // Subtle entrance animation state
    @State private var animateIllustration: Bool = false
    @State private var showHomeAlert: Bool = false
    
    // Exact Colors matched to Login Successfull.pdf
    private let brandRed = Color(red: 0.84, green: 0.02, blue: 0.02)
    private let grabberGray = Color(red: 0.88, green: 0.89, blue: 0.92)
    private let circleBg = Color(red: 0.94, green: 0.95, blue: 0.97)
    private let successGreen = Color(red: 0.36, green: 0.78, blue: 0.22)
    private let successGreenHalo = Color(red: 0.90, green: 0.96, blue: 0.88)
    private let barDark = Color(red: 0.36, green: 0.40, blue: 0.48)
    private let barLight = Color(red: 0.94, green: 0.95, blue: 0.97)
    private let confettiBlue = Color(red: 0.40, green: 0.70, blue: 0.98)
    private let confettiPink = Color(red: 0.96, green: 0.24, blue: 0.46)
    private let confettiOrange = Color(red: 0.98, green: 0.62, blue: 0.20)
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.56, green: 0.59, blue: 0.64)
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                // Pure black status bar backdrop
                Color.black
                    .ignoresSafeArea()
                
                // Rounded-top white sheet matching the prototype
                VStack(spacing: 0) {
                    Spacer(minLength: max(geo.safeAreaInsets.top, 12))
                    
                    UnevenRoundedRectangle(
                        topLeadingRadius: 34,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 34,
                        style: .continuous
                    )
                    .fill(Color.white)
                    .overlay(alignment: .top) {
                        // Top sheet grabber handle
                        Capsule()
                            .fill(grabberGray)
                            .frame(width: 58, height: 5)
                            .padding(.top, 16)
                    }
                    .overlay(
                        VStack(spacing: 0) {
                            Spacer(minLength: 44)
                            
                            // 1. Central Success Illustration with Confetti
                            successIllustration
                                .scaleEffect(animateIllustration ? 1.0 : 0.90)
                                .opacity(animateIllustration ? 1.0 : 0.0)
                            
                            Spacer(minLength: 28)
                            
                            // 2. Headline & Subtitle
                            VStack(spacing: 12) {
                                Text("Yey! Login Successfull")
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundColor(textPrimary)
                                    .multilineTextAlignment(.center)
                                
                                Text("You will be moved to home screen right now.\nEnjoy the features!")
                                    .font(.system(size: 15, weight: .regular))
                                    .foregroundColor(textMuted)
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(4)
                            }
                            .padding(.horizontal, 28)
                            
                            Spacer(minLength: 36)
                            
                            // 3. Solid Red "Lets Explore" Button
                            Button {
                                if let onExplore {
                                    onExplore()
                                } else {
                                    showHomeAlert = true
                                }
                            } label: {
                                Text("Lets Explore")
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(brandRed)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, 26)
                            .padding(.bottom, max(geo.safeAreaInsets.bottom + 24, 42))
                        }
                    )
                    .ignoresSafeArea(edges: .bottom)
                }
            }
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.72)) {
                animateIllustration = true
            }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        .alert("Welcome Home!", isPresented: $showHomeAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Pass an `onExplore` closure to navigate straight to your Home screen.")
        }
    }
    
    // MARK: - Central Success Illustration (Matched to Login Successfull.pdf)
    private var successIllustration: some View {
        ZStack {
            // Soft outer circular halo
            Circle()
                .fill(circleBg)
                .frame(width: 244, height: 244)
            
            // Inner white floating card
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white)
                .frame(width: 176, height: 196)
                .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 8)
                .overlay(
                    VStack(spacing: 16) {
                        Spacer()
                        
                        // Green checkmark badge with soft outer halo
                        ZStack {
                            Circle()
                                .fill(successGreenHalo)
                                .frame(width: 84, height: 84)
                            
                            Circle()
                                .fill(successGreen)
                                .frame(width: 48, height: 48)
                                .overlay(
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                )
                        }
                        
                        // Dark rounded placeholder bar
                        Capsule()
                            .fill(barDark)
                            .frame(width: 112, height: 9)
                            .padding(.top, 2)
                        
                        // Light rounded bottom block
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(barLight)
                            .frame(width: 132, height: 34)
                        
                        Spacer(minLength: 10)
                    }
                )
                .offset(y: 12)
            
            // Top-right floating arrow/exit circle badge
            Circle()
                .fill(Color.white)
                .frame(width: 42, height: 42)
                .shadow(color: Color.black.opacity(0.07), radius: 8, x: 0, y: 4)
                .overlay(
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(barDark)
                )
                .offset(x: 92, y: -74)
            
            // --- Decorative Confetti Elements ---
            // Top blue arc
            BlueArcRibbon()
                .stroke(confettiBlue, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: 30, height: 12)
                .offset(x: 62, y: -116)
            
            // Left pink squiggle ribbon
            PinkRibbon()
                .stroke(confettiPink, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                .frame(width: 24, height: 28)
                .offset(x: -118, y: 26)
            
            // Bottom-right orange loop ribbon
            OrangeLoopRibbon()
                .stroke(confettiOrange, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                .frame(width: 26, height: 28)
                .offset(x: 116, y: 68)
            
            // Small blue "×" marks
            Image(systemName: "xmark")
                .font(.system(size: 8, weight: .bold))
                .foregroundColor(confettiBlue)
                .offset(x: -118, y: -62)
            
            Image(systemName: "xmark")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(confettiBlue)
                .offset(x: -106, y: 84)
            
            // Subtle scattered dots
            Circle()
                .fill(Color.gray.opacity(0.28))
                .frame(width: 6, height: 6)
                .offset(x: -88, y: -106)
            
            Circle()
                .fill(Color.gray.opacity(0.18))
                .frame(width: 5, height: 5)
                .offset(x: -112, y: -100)
            
            Circle()
                .fill(Color.gray.opacity(0.26))
                .frame(width: 5, height: 5)
                .offset(x: -84, y: 98)
        }
        .frame(width: 290, height: 270)
    }
}

// MARK: - Confetti Ribbon Shapes
private struct BlueArcRibbon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.65),
            control: CGPoint(x: rect.width * 0.45, y: -rect.height * 0.4)
        )
        return path
    }
}

private struct PinkRibbon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.15, y: 0))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.85, y: rect.height),
            control1: CGPoint(x: rect.width * 0.95, y: rect.height * 0.3),
            control2: CGPoint(x: -rect.width * 0.1, y: rect.height * 0.7)
        )
        return path
    }
}

private struct OrangeLoopRibbon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.25))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.95, y: rect.height * 0.85),
            control1: CGPoint(x: rect.width * 0.9, y: -rect.height * 0.2),
            control2: CGPoint(x: rect.width * 0.1, y: rect.height * 1.15)
        )
        return path
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        LoginSuccessfulView()
    }
}
