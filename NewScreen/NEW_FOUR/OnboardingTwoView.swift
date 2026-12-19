//
//  OnboardingTwoView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct OnboardingTwoView: View {
    @State private var currentPage: Int = 1
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to On boarding 2.pdf
    private let gradientTop = Color(red: 0.45, green: 0.74, blue: 0.99)     // Light sky blue
    private let gradientBottom = Color(red: 0.14, green: 0.56, blue: 0.87)  // Deeper ocean blue
    private let inactiveSliderColor = Color(red: 0.80, green: 0.89, blue: 0.96)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Rounded Blue Gradient Card
                ZStack {
                    RoundedRectangle(cornerRadius: 36, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [gradientTop, gradientBottom],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    // Subtle Decorative Background Circles
                    decorativeCircles

                    VStack(spacing: 0) {
                        // Top-Right Skip Pill Button
                        HStack {
                            Spacer()
                            Button {
                                triggerAlert("Skipped onboarding")
                            } label: {
                                Text("Skip")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 26)
                                    .padding(.vertical, 10)
                                    .background(Color.white.opacity(0.22))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, 20)
                        .padding(.trailing, 20)

                        Spacer()

                        // Hero Delivery Truck Illustration
                        // Replace with Image("OnboardingTruck").resizable().scaledToFit() once added to Assets.xcassets
                        //illustrationPlaceholder
                        Image("Bus").resizable().scaledToFit()
                            .padding(.horizontal, 16)
                            .padding(.bottom, 24)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 460)
                .padding(.horizontal, 12)
                .padding(.top, 8)

                // 2. Title & Description
                VStack(spacing: 14) {
                    Text("Fast Transportation")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.primary)

                    Text("We provide the best transportation service\nand organize your furniture properly to\nprevent any damage.")
                        .font(.system(size: 15.5))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                }
                .padding(.horizontal, 28)
                .padding(.top, 36)

                // 3. Page Indicator Dots (Slider - Page 2 Active)
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { index in
                        if index == currentPage {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [gradientTop, gradientBottom],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: 26, height: 8)
                        } else {
                            Circle()
                                .fill(inactiveSliderColor)
                                .frame(width: 8, height: 8)
                        }
                    }
                }
                .padding(.top, 26)

                Spacer()

                // 4. Primary Next Button (Exact Same Gradient as Top Hero Card)
                Button {
                    triggerAlert("Navigate to Onboarding 3")
                } label: {
                    Text("Next")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            LinearGradient(
                                colors: [gradientTop, gradientBottom],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: gradientBottom.opacity(0.35), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
        }
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Subtle Decorative Background Circles
    private var decorativeCircles: some View {
        ZStack {
            // Large soft center halo behind truck
            Circle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 290, height: 290)
                .offset(y: 45)

            // Top-left circle behind heart badge
            Circle()
                .fill(Color.white.opacity(0.14))
                .frame(width: 68, height: 68)
                .offset(x: -115, y: -110)

            // Top-right circle behind thumbs-up badge
            Circle()
                .fill(Color.white.opacity(0.14))
                .frame(width: 86, height: 86)
                .offset(x: 68, y: -95)

            // Bottom-left circle behind mini car badge
            Circle()
                .fill(Color.white.opacity(0.12))
                .frame(width: 84, height: 84)
                .offset(x: -45, y: 150)

            // Small ambient floating dots
            Circle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 10, height: 10)
                .offset(x: -60, y: -145)

            Circle()
                .fill(Color.white.opacity(0.16))
                .frame(width: 14, height: 14)
                .offset(x: -140, y: -15)

            Circle()
                .fill(Color.white.opacity(0.16))
                .frame(width: 16, height: 16)
                .offset(x: 135, y: 120)
        }
    }

    // MARK: - Illustration Placeholder
    /// Replace with `Image("OnboardingTruck").resizable().scaledToFit()` once exported to Assets.xcassets
    private var illustrationPlaceholder: some View {
        ZStack {
            // Top-left floating heart icon
            Image(systemName: "heart.fill")
                .font(.system(size: 24))
                .foregroundColor(.red)
                .offset(x: -115, y: -110)

            // Top-right floating thumbs-up badge
            Image(systemName: "hand.thumbsup.fill")
                .font(.system(size: 30))
                .foregroundColor(.white.opacity(0.95))
                .offset(x: 68, y: -95)

            // Main moving truck & boxes visual
            HStack(alignment: .bottom, spacing: 6) {
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 46))
                    .foregroundColor(Color(red: 0.94, green: 0.78, blue: 0.56))
                    .padding(.bottom, 12)

                Image(systemName: "truck.box.fill")
                    .font(.system(size: 112))
                    .foregroundColor(.black.opacity(0.92))
            }
            .offset(y: 12)

            // Bottom-left floating car icon
            Image(systemName: "car.side.fill")
                .font(.system(size: 28))
                .foregroundColor(Color(red: 0.12, green: 0.52, blue: 0.95))
                .offset(x: -45, y: 130)
        }
    }

    // MARK: - Helpers
    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    OnboardingTwoView()
}
