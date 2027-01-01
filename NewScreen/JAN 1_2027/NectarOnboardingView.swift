//
//  NectarOnboardingView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 01/01/27.
//

import SwiftUI

// MARK: - Custom Carrot Logo Shapes (Matches Nectar Brand Mark)
private struct NectarOnboardingCarrotBody: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        path.move(to: CGPoint(x: w * 0.50, y: h * 0.30))
        path.addCurve(
            to: CGPoint(x: w * 0.78, y: h * 0.56),
            control1: CGPoint(x: w * 0.68, y: h * 0.28),
            control2: CGPoint(x: w * 0.80, y: h * 0.42)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.22, y: h * 0.90),
            control1: CGPoint(x: w * 0.72, y: h * 0.74),
            control2: CGPoint(x: w * 0.38, y: h * 0.92)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.14, y: h * 0.82),
            control1: CGPoint(x: w * 0.16, y: h * 0.90),
            control2: CGPoint(x: w * 0.13, y: h * 0.86)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.50, y: h * 0.30),
            control1: CGPoint(x: w * 0.16, y: h * 0.62),
            control2: CGPoint(x: w * 0.32, y: h * 0.32)
        )
        path.closeSubpath()

        return path
    }
}

private struct NectarOnboardingCarrotLeaves: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        path.move(to: CGPoint(x: w * 0.56, y: h * 0.28))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.76, y: h * 0.10),
            control: CGPoint(x: w * 0.60, y: h * 0.12)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.56, y: h * 0.28),
            control: CGPoint(x: w * 0.74, y: h * 0.26)
        )

        path.move(to: CGPoint(x: w * 0.54, y: h * 0.28))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.44, y: h * 0.12),
            control: CGPoint(x: w * 0.46, y: h * 0.20)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.54, y: h * 0.28),
            control: CGPoint(x: w * 0.56, y: h * 0.18)
        )

        return path
    }
}

// MARK: - Main View
struct NectarOnboardingView: View {
    /// Optional navigation callback when the user taps "Get Started"
    var onGetStarted: (() -> Void)? = nil

    @State private var contentOpacity: Double = 0.0
    @State private var contentOffsetY: CGFloat = 18
    @State private var isPressed: Bool = false
    @State private var showNextAlert: Bool = false

    // Exact Nectar brand green (#53B175)
    private let nectarGreen = Color(red: 83 / 255, green: 177 / 255, blue: 117 / 255)

    var body: some View {
        ZStack(alignment: .bottom) {
            // 1. Full-bleed Background Image (uses asset "nectar_onboarding_bg" if present)
            GeometryReader { geo in
                Group {
                    if UIImage(named: "b1") != nil {
                        Image("b1")
                            .resizable()
                            .scaledToFill()
                    } else {
                        // Clean fallback backdrop until you add the exported photo to Assets.xcassets
                        LinearGradient(
                            colors: [
                                Color(red: 0.16, green: 0.20, blue: 0.18),
                                Color(red: 0.26, green: 0.30, blue: 0.24),
                                Color(red: 0.12, green: 0.14, blue: 0.12)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
            }
            .ignoresSafeArea()

            // 2. Subtle Bottom Gradient Scrim for Crisp White Text Readability
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.0),
                    .init(color: .black.opacity(0.18), location: 0.45),
                    .init(color: .black.opacity(0.58), location: 0.72),
                    .init(color: .black.opacity(0.78), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // 3. Foreground Content Stack
            VStack(spacing: 0) {
                Spacer()

                // Carrot Brand Icon
                Group {
                    if UIImage(named: "c2") != nil {
                        Image("c2")
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            NectarOnboardingCarrotBody()
                                .fill(Color.white)
                            NectarOnboardingCarrotLeaves()
                                .fill(Color.white)
                        }
                    }
                }
                .frame(width: 48, height: 56)
                .padding(.bottom, 22)

                // Headline
                Text("Welcome\nto our store")
                    .font(.system(size: 46, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.bottom, 12)

                // Subtitle (note: prototype spells "Ger" — corrected to "Get")
                Text("Get your groceries in as fast as one hour")
                    .font(.system(size: 15.5, weight: .regular))
                    .foregroundColor(.white.opacity(0.82))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 38)

                // Primary CTA Button ("Get Started")
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    if let onGetStarted {
                        onGetStarted()
                    } else {
                        showNextAlert = true
                    }
                } label: {
                    Text("Get Started")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 64)
                        .background(nectarGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                        .scaleEffect(isPressed ? 0.98 : 1.0)
                }
                .buttonStyle(.plain)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            withAnimation(.easeInOut(duration: 0.1)) { isPressed = true }
                        }
                        .onEnded { _ in
                            withAnimation(.easeInOut(duration: 0.12)) { isPressed = false }
                        }
                )
                .padding(.horizontal, 30)
                .padding(.bottom, 58)
            }
            .opacity(contentOpacity)
            .offset(y: contentOffsetY)
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                contentOpacity = 1.0
                contentOffsetY = 0
            }
        }
        .alert("Get Started", isPresented: $showNextAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Connect the `onGetStarted` closure to navigate to Sign In or Home.")
        }
    }
}

// MARK: - Preview
#Preview {
    NectarOnboardingView()
}
