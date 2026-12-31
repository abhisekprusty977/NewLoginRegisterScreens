//
//  NectarSplashScreenView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 31/12/26.
//

import SwiftUI

// MARK: - Custom Carrot Logo Shape (Matches splash Screen.pdf)
//private struct NectarCarrotShape: Shape {
//    func path(in rect: CGRect) -> Path {
//        let w = rect.width
//        let h = rect.height
//        var path = Path()
//
//        // Main tapered carrot body angled slightly down-left like the prototype
//        path.move(to: CGPoint(x: w * 0.50, y: h * 0.30))
//        path.addCurve(
//            to: CGPoint(x: w * 0.78, y: h * 0.56),
//            control1: CGPoint(x: w * 0.68, y: h * 0.28),
//            control2: CGPoint(x: w * 0.80, y: h * 0.42)
//        )
//        path.addCurve(
//            to: CGPoint(x: w * 0.22, y: h * 0.90),
//            control1: CGPoint(x: w * 0.72, y: h * 0.74),
//            control2: CGPoint(x: w * 0.38, y: h * 0.92)
//        )
//        path.addCurve(
//            to: CGPoint(x: w * 0.14, y: h * 0.82),
//            control1: CGPoint(x: w * 0.16, y: h * 0.90),
//            control2: CGPoint(x: w * 0.13, y: h * 0.86)
//        )
//        path.addCurve(
//            to: CGPoint(x: w * 0.50, y: h * 0.30),
//            control1: CGPoint(x: w * 0.16, y: h * 0.62),
//            control2: CGPoint(x: w * 0.32, y: h * 0.32)
//        )
//        path.closeSubpath()
//
//        return path
//    }
//}

private struct NectarCarrotLeafShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        // Top right leaf stem
        path.move(to: CGPoint(x: w * 0.56, y: h * 0.28))
        path.addQuadCurve(
            to: CGPoint(x: w * 0.76, y: h * 0.10),
            control: CGPoint(x: w * 0.60, y: h * 0.12)
        )
        path.addQuadCurve(
            to: CGPoint(x: w * 0.56, y: h * 0.28),
            control: CGPoint(x: w * 0.74, y: h * 0.26)
        )

        // Small upper left leaf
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
struct NectarSplashScreenView: View {
    /// Duration before automatically triggering `onFinish`
    var splashDuration: TimeInterval = 2.5
    /// Optional navigation callback when the splash finishes (e.g., open Onboarding / Home)
    var onFinish: (() -> Void)? = nil

    @State private var logoScale: CGFloat = 0.86
    @State private var logoOpacity: Double = 0.0
    @State private var isCompleted: Bool = false

    // Exact Nectar brand green (#53B175)
    private let nectarGreen = Color(red: 83 / 255, green: 177 / 255, blue: 117 / 255)

    var body: some View {
        ZStack {
            // Full-bleed edge-to-edge green background
            nectarGreen
                .ignoresSafeArea()

            // Centered Brand Lockup (Carrot Icon + "nectar" + "online groceriet")
            HStack(alignment: .center, spacing: 14) {
                // Carrot Icon (uses asset if provided, else custom vector shape)
                Group {
                    if UIImage(named: "c1") != nil {
                        Image("c1")
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                           // NectarCarrotShape()
                                //.fill(Color.white)
                            //NectarCarrotLeafShape()
                                //.fill(Color.white)
                        }
                    }
                }
                .frame(width: 48, height: 58)

                // Brand Name + Subtitle
                VStack(alignment: .leading, spacing: -4) {
//                    Text("nectar")
//                        .font(.system(size: 46, weight: .semibold, design: .rounded))
//                        .foregroundColor(.white)
//                        .tracking(-0.8)
//
//                    Text("online groceriet")
//                        .font(.system(size: 13.5, weight: .medium, design: .default))
//                        .foregroundColor(.white.opacity(0.92))
//                        .tracking(4.2)
//                        .padding(.leading, 3)
                }
            }
            .scaleEffect(logoScale)
            .opacity(logoOpacity)
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.65)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }

            // Auto-transition after splash duration
            DispatchQueue.main.asyncAfter(deadline: .now() + splashDuration) {
                guard !isCompleted else { return }
                isCompleted = true
                onFinish?()
            }
        }
        .onTapGesture {
            // Allow tapping to skip splash immediately if wired to a next screen
            guard !isCompleted, let onFinish else { return }
            isCompleted = true
            onFinish()
        }
    }
}

// MARK: - Preview
#Preview {
    NectarSplashScreenView()
}
