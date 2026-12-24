//
//  StylishOnboardingStep2View.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishOnboardingStep2View: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name if you export the illustration from Splash screen-3.pdf into Assets.xcassets
    var illustrationAssetName: String = "logtwo"
    
    // Optional callbacks for navigation flow
    var onSkip: (() -> Void)? = nil
    var onPrev: (() -> Void)? = nil
    var onNext: (() -> Void)? = nil
    
    // State
    @State private var animateContent: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Exact Palette matched to Splash screen-3.pdf & StylishOnboardingStep1View
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)     // #F83758
    private let darkSlate = Color(red: 0.09, green: 0.13, blue: 0.20)    // #17223B
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.63, green: 0.63, blue: 0.66)    // #A0A0A9
    private let prevMuted = Color(red: 0.77, green: 0.77, blue: 0.77)    // #C4C4C4
    private let dotInactive = Color(red: 0.09, green: 0.13, blue: 0.20).opacity(0.20)
    
    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Header Bar ("2/3" left, "Skip" right)
                HStack {
                    HStack(spacing: 0) {
                        Text("2")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(textPrimary)
                        Text("/3")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(textMuted)
                    }
                    
                    Spacer()
                    
                    Button {
                        if let onSkip {
                            onSkip()
                        } else {
                            alertTitle = "Skipped"
                            alertMessage = "Skipping onboarding to Sign In / Home."
                            showAlert = true
                        }
                    } label: {
                        Text("Skip")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(textPrimary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                
                Spacer()
                
                // 2. Central Payment & Support Illustration (Asset with SwiftUI Fallback)
                Group {
                    if UIImage(named: illustrationAssetName) != nil {
                        Image(illustrationAssetName)
                            .resizable()
                            .scaledToFit()
                    } else {
                        paymentIllustrationFallback
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .padding(.horizontal, 20)
                .scaleEffect(animateContent ? 1.0 : 0.94)
                .opacity(animateContent ? 1.0 : 0.0)
                
                // 3. Title & Description Copy
                VStack(spacing: 12) {
                    Text("Make Payment")
                        .font(.system(size: 26, weight: .heavy))
                        .foregroundColor(textPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text("Amet minim mollit non deserunt ullamco est sit aliqua dolor do amet sint. Velit officia consequat duis enim velit mollit.")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(textMuted)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(.horizontal, 12)
                }
                .padding(.top, 22)
                .padding(.horizontal, 18)
                .opacity(animateContent ? 1.0 : 0.0)
                
                Spacer()
                
                // 4. Bottom Navigation Bar ("Prev" Left, Pagination Dots Centered, "Next" Right)
                ZStack {
                    // Centered 3-dot Page Indicator (inactive, active elongated capsule, inactive)
                    HStack(spacing: 10) {
                        Circle()
                            .fill(dotInactive)
                            .frame(width: 8, height: 8)
                        
                        Capsule()
                            .fill(darkSlate)
                            .frame(width: 40, height: 8)
                        
                        Circle()
                            .fill(dotInactive)
                            .frame(width: 8, height: 8)
                    }
                    
                    // Left "Prev" & Right "Next" buttons
                    HStack {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onPrev {
                                onPrev()
                            } else {
                                dismiss()
                            }
                        } label: {
                            Text("Prev")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(prevMuted)
                        }
                        .buttonStyle(.plain)
                        
                        Spacer()
                        
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onNext {
                                onNext()
                            } else {
                                alertTitle = "Next Step"
                                alertMessage = "Navigating to Onboarding Step 3/3."
                                showAlert = true
                            }
                        } label: {
                            Text("Next")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(brandRed)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) {
                animateContent = true
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Fallback Payment Illustration (Matched to Splash screen-3.pdf)
    private var paymentIllustrationFallback: some View {
        ZStack {
            // Center tablet mockup
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(darkSlate)
                .frame(width: 170, height: 226)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.white)
                        .padding(8)
                        .overlay(
                            VStack(spacing: 12) {
                                // Red Cart Icon Box with "3" badge
                                ZStack(alignment: .topTrailing) {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(brandRed)
                                        .frame(width: 56, height: 50)
                                        .overlay(
                                            Image(systemName: "cart")
                                                .font(.system(size: 22, weight: .medium))
                                                .foregroundColor(.white)
                                        )
                                    
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 18, height: 18)
                                        .overlay(
                                            Text("3")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(darkSlate)
                                        )
                                        .offset(x: 4, y: -4)
                                }
                                .padding(.top, 20)
                                
                                // Summary line placeholders
                                VStack(spacing: 6) {
                                    HStack {
                                        Capsule().fill(Color.gray.opacity(0.25)).frame(width: 48, height: 5)
                                        Spacer()
                                        Capsule().fill(Color.gray.opacity(0.25)).frame(width: 22, height: 5)
                                    }
                                    HStack {
                                        Capsule().fill(Color.gray.opacity(0.20)).frame(width: 64, height: 5)
                                        Spacer()
                                        Capsule().fill(Color.gray.opacity(0.20)).frame(width: 22, height: 5)
                                    }
                                    HStack {
                                        Capsule().fill(Color.gray.opacity(0.20)).frame(width: 52, height: 5)
                                        Spacer()
                                        Capsule().fill(darkSlate.opacity(0.8)).frame(width: 24, height: 5)
                                    }
                                }
                                .padding(.horizontal, 16)
                                
                                // Red "PAY" Pill Button
                                Capsule()
                                    .fill(brandRed)
                                    .frame(width: 82, height: 26)
                                    .overlay(
                                        Text("PAY")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                                    .padding(.top, 6)
                                
                                Spacer()
                            }
                        )
                )
            
            // Left circular support agent badge
            Circle()
                .fill(Color.white)
                .frame(width: 96, height: 96)
                .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
                .overlay(
                    Image(systemName: "headphones.circle.fill")
                        .font(.system(size: 54))
                        .foregroundColor(brandRed)
                )
                .offset(x: -96, y: -28)
            
            // Right question mark bubble
            Circle()
                .fill(Color.white)
                .frame(width: 40, height: 40)
                .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
                .overlay(
                    Text("?")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(darkSlate)
                )
                .offset(x: 112, y: -56)
            
            // Bottom-left red shopping bag accent
            Image(systemName: "bag.fill")
                .font(.system(size: 38))
                .foregroundColor(brandRed)
                .offset(x: -74, y: 92)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        StylishOnboardingStep2View()
    }
}
