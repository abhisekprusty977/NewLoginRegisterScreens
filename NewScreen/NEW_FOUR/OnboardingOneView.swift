//
//  OnboardingOneView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct OnboardingOneView: View {
    @State private var currentPage: Int = 0
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to On boarding 1.pdf
    private let gradientTop = Color(red: 0.72, green: 0.45, blue: 1.00)     // Soft lavender-purple
    private let gradientBottom = Color(red: 0.48, green: 0.45, blue: 0.96)  // Deep violet-indigo
    private let activeSliderColor = Color(red: 0.56, green: 0.44, blue: 0.98)
    private let inactiveSliderColor = Color(red: 0.85, green: 0.82, blue: 0.96)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Rounded Purple Gradient Card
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

                        // Hero Moving Boxes Illustration
                        // Replace with Image("OnboardingBoxes").resizable().scaledToFit() once added to Assets.xcassets
                        //illustrationPlaceholder
                        Image("Doll").resizable().scaledToFit()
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
                    Text("Easy Process")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.primary)

                    Text("Find all your house needs in one place.\nWe provide every service to make your\nhome experience smooth.")
                        .font(.system(size: 15.5))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                }
                .padding(.horizontal, 28)
                .padding(.top, 36)

                // 3. Page Indicator Dots (Matched Gradient & Soft Lavender Inactive Dots)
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
                    triggerAlert("Navigate to Onboarding 2")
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
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 280, height: 280)
                .offset(y: 45)

            Circle()
                .fill(Color.white.opacity(0.14))
                .frame(width: 96, height: 96)
                .offset(x: 95, y: -55)

            Circle()
                .fill(Color.white.opacity(0.12))
                .frame(width: 82, height: 82)
                .offset(x: -115, y: 120)

            Circle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 14, height: 14)
                .offset(x: -110, y: -90)

            Circle()
                .fill(Color.white.opacity(0.15))
                .frame(width: 20, height: 20)
                .offset(x: 115, y: 160)
        }
    }

    // MARK: - Illustration Placeholder
    /// Replace with `Image("OnboardingBoxes").resizable().scaledToFit()` once exported to Assets.xcassets
    private var illustrationPlaceholder: some View {
        ZStack {
            // Floating house icon badge on top-right
            Image(systemName: "house.fill")
                .font(.system(size: 38))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, Color.pink.opacity(0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .offset(x: 92, y: -90)

            // Main moving boxes / items visual
            VStack(spacing: 8) {
                HStack(spacing: 16) {
                    Image(systemName: "lamp.table.fill")
                        .font(.system(size: 42))
                        .foregroundColor(.white.opacity(0.95))
                    Image(systemName: "teddybear.fill")
                        .font(.system(size: 48))
                        .foregroundColor(Color(red: 0.65, green: 0.40, blue: 0.22))
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 38))
                        .foregroundColor(.green.opacity(0.85))
                }

                HStack(spacing: 12) {
                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: 86))
                        .foregroundColor(Color(red: 0.96, green: 0.81, blue: 0.60))
                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: 74))
                        .foregroundColor(Color(red: 0.94, green: 0.76, blue: 0.52))
                }
            }
            .offset(y: 12)

            // Floating tree icon on bottom-left
            Image(systemName: "tree.fill")
                .font(.system(size: 34))
                .foregroundColor(.green.opacity(0.9))
                .offset(x: -115, y: 80)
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
    OnboardingOneView()
}
