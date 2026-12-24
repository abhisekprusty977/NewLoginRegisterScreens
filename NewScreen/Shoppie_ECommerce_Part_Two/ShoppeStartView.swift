//
//  ShoppeStartView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

struct ShoppeStartView: View {
    // Optional asset name if you export the logo from 01 Start.pdf into Assets.xcassets
    var logoAssetName: String = "Shoppe"

    // Optional navigation callbacks
    var onGetStarted: (() -> Void)? = nil
    var onAlreadyHaveAccount: (() -> Void)? = nil

    // Animation & Alert State
    @State private var animateContent: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Exact Palette matched to 01 Start.pdf
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)

    var body: some View {
        ZStack {
            // Pure white full-screen background
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // 1. Center Logo Badge, Title & Subtitle
                VStack(spacing: 20) {
                    // Elevated Circular Logo Container
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 134, height: 134)
                            .shadow(color: Color.black.opacity(0.10), radius: 18, x: 0, y: 8)

                        if UIImage(named: logoAssetName) != nil {
                            Image(logoAssetName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 78, height: 78)
                        } else {
                            // Clean SwiftUI Fallback Icon
                            shoppeBagFallback
                        }
                    }
                    .scaleEffect(animateContent ? 1.0 : 0.88)
                    .opacity(animateContent ? 1.0 : 0.0)

                    // App Name ("Shoppe")
                    Text("Shoppe")
                        .font(.system(size: 50, weight: .bold, design: .rounded))
                        .foregroundColor(textPrimary)
                        .opacity(animateContent ? 1.0 : 0.0)

                    // Tagline
                    Text("Beautiful eCommerce UI Kit\nfor your online store")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(.horizontal, 24)
                        .opacity(animateContent ? 1.0 : 0.0)
                }

                Spacer()

                // 2. Bottom Actions ("Let's get started" + "I already have an account")
                VStack(spacing: 22) {
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        if let onGetStarted {
                            onGetStarted()
                        } else {
                            triggerAlert(
                                title: "Let's get started",
                                message: "Navigating to the Create Account screen."
                            )
                        }
                    } label: {
                        Text("Let's get started")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(brandBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: brandBlue.opacity(0.26), radius: 12, x: 0, y: 6)
                    }
                    .buttonStyle(.plain)

                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        if let onAlreadyHaveAccount {
                            onAlreadyHaveAccount()
                        } else {
                            triggerAlert(
                                title: "Sign In",
                                message: "Navigating to the Login screen."
                            )
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text("I already have an account")
                                .font(.system(size: 15.5, weight: .regular))
                                .foregroundColor(textPrimary.opacity(0.88))

                            ZStack {
                                Circle()
                                    .fill(brandBlue)
                                    .frame(width: 30, height: 30)

                                Image(systemName: "arrow.right")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 34)
                .offset(y: animateContent ? 0 : 16)
                .opacity(animateContent ? 1.0 : 0.0)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.78)) {
                animateContent = true
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Shopping Bag Logo Fallback
    private var shoppeBagFallback: some View {
        ZStack {
            // Bag Handle
            Circle()
                .trim(from: 0.5, to: 1.0)
                .stroke(
                    LinearGradient(
                        colors: [brandBlue, Color(red: 0.25, green: 0.62, blue: 1.00)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .frame(width: 34, height: 34)
                .offset(y: -18)

            // Bag Body
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            brandBlue,
                            Color(red: 0.16, green: 0.48, blue: 1.00)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 62, height: 52)
                .offset(y: 8)

            // Subtle inner highlight
            Image(systemName: "sparkles")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white.opacity(0.9))
                .offset(y: 8)
        }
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
        ShoppeStartView()
    }
}
