//
//  OnboardingThreeView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//
import SwiftUI

// MARK: - Main View
struct OnboardingThreeView: View {
    @State private var currentPage: Int = 2
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to On boarding 3.pdf
    private let gradientTop = Color(red: 1.00, green: 0.65, blue: 0.34)     // Soft warm peach-orange
    private let gradientBottom = Color(red: 0.96, green: 0.44, blue: 0.14)  // Rich deep orange
    private let inactiveSliderColor = Color(red: 0.96, green: 0.85, blue: 0.78)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Rounded Orange Gradient Card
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

                        // Hero Door & Expert Person Illustration
                        // Replace with Image("OnboardingExpert").resizable().scaledToFit() once added to Assets.xcassets
                        Image("People").resizable().scaledToFit()
                        //illustrationPlaceholder
                        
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
                    Text("Expert People")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.primary)

                    Text("We have the best in class individuals\nworking just for you. They are well trained\nand capable of handling anything you need.")
                        .font(.system(size: 15.5))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                }
                .padding(.horizontal, 28)
                .padding(.top, 36)

                // 3. Page Indicator Dots (Slider - Page 3 Active)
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

                // 4. Primary Get Started Button (Exact Same Gradient as Top Hero Card)
                Button {
                    triggerAlert("Get Started tapped — Navigate to Login/Home")
                } label: {
                    Text("Get Started")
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
            // Large soft center halo behind door
            Circle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 280, height: 280)
                .offset(y: 35)

            // Top-left circle behind shield badge
            Circle()
                .fill(Color.white.opacity(0.16))
                .frame(width: 82, height: 82)
                .offset(x: -56, y: -125)

            // Right circle behind calendar badge
            Circle()
                .fill(Color.white.opacity(0.14))
                .frame(width: 84, height: 84)
                .offset(x: 112, y: -18)

            // Bottom-left circle behind heart badge
            Circle()
                .fill(Color.white.opacity(0.14))
                .frame(width: 48, height: 48)
                .offset(x: -118, y: 92)

            // Small ambient floating dots
            Circle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 10, height: 10)
                .offset(x: -145, y: -10)
        }
    }

    // MARK: - Illustration Placeholder
    /// Replace with `Image("OnboardingExpert").resizable().scaledToFit()` once exported to Assets.xcassets
    private var illustrationPlaceholder: some View {
        ZStack {
            // Top-left floating checkmark shield badge
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 32))
                .foregroundColor(.white.opacity(0.95))
                .offset(x: -56, y: -125)

            // Main door "36" + expert + package visual
            ZStack(alignment: .bottom) {
                // Ground shadow
                Ellipse()
                    .fill(Color.black.opacity(0.12))
                    .frame(width: 230, height: 18)
                    .offset(y: 8)

                HStack(alignment: .bottom, spacing: 10) {
                    // Delivery / Service Expert
                    Image(systemName: "figure.stand")
                        .font(.system(size: 92))
                        .foregroundColor(.black.opacity(0.88))

                    // Door "36"
                    ZStack(alignment: .top) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(white: 0.94))
                            .frame(width: 110, height: 195)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 3)
                            )

                        Text("36")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.gray)
                            .padding(.top, 28)

                        // Door handle
                        HStack {
                            Circle()
                                .fill(Color.gray.opacity(0.8))
                                .frame(width: 8, height: 8)
                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, 108)
                    }

                    // Potted Plant
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 48))
                        .foregroundColor(Color(red: 0.08, green: 0.58, blue: 0.18))
                        .padding(.bottom, 12)
                }

                // Parcel Box in front of door
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 42))
                    .foregroundColor(Color(red: 0.87, green: 0.78, blue: 0.66))
                    .offset(x: -26, y: 2)
            }
            .offset(y: 12)

            // Right floating calendar icon
            Image(systemName: "calendar")
                .font(.system(size: 30, weight: .semibold))
                .foregroundColor(.white)
                .padding(8)
                .background(Color.green.opacity(0.85))
                .cornerRadius(10)
                .offset(x: 112, y: -18)

            // Bottom-left floating heart icon
            Image(systemName: "heart.fill")
                .font(.system(size: 20))
                .foregroundColor(Color(red: 1.0, green: 0.82, blue: 0.32))
                .offset(x: -118, y: 92)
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
    OnboardingThreeView()
}
