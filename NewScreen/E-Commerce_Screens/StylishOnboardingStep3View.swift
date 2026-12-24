//
//  StylishOnboardingStep3View.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishOnboardingStep3View: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name if you export the illustration from Splash screen-4.pdf into Assets.xcassets
    var illustrationAssetName: String = "logthree"
    
    // Optional callbacks for navigation flow
    var onSkip: (() -> Void)? = nil
    var onPrev: (() -> Void)? = nil
    var onGetStarted: (() -> Void)? = nil
    
    // State
    @State private var animateContent: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Exact Palette matched to Splash screen-4.pdf & StylishOnboardingStep1/2
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)     // #F83758
    private let darkSlate = Color(red: 0.09, green: 0.13, blue: 0.20)    // #17223B
    private let softPink = Color(red: 0.99, green: 0.78, blue: 0.82)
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
                // 1. Top Header Bar ("3/3" left, "Skip" right)
                HStack {
                    HStack(spacing: 0) {
                        Text("3")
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
                
                // 2. Central Illustration — exact 350 x 233.33 frame
                Group {
                    if UIImage(named: illustrationAssetName) != nil {
                        Image(illustrationAssetName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        orderIllustrationFallback
                    }
                }
                .frame(width: 350, height: 233.33)
                .frame(maxWidth: .infinity)
                .scaleEffect(animateContent ? 1.0 : 0.94)
                .opacity(animateContent ? 1.0 : 0.0)
                
                // 3. Title & Description Copy
                VStack(spacing: 12) {
                    Text("Get Your Order")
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
                .padding(.top, 28)
                .padding(.horizontal, 18)
                .opacity(animateContent ? 1.0 : 0.0)
                
                Spacer()
                
                // 4. Bottom Navigation Bar ("Prev" Left, Pagination Dots Centered, "Get Started" Right)
                ZStack {
                    // Centered 3-dot Page Indicator (inactive, inactive, active elongated capsule)
                    HStack(spacing: 10) {
                        Circle()
                            .fill(dotInactive)
                            .frame(width: 8, height: 8)
                        
                        Circle()
                            .fill(dotInactive)
                            .frame(width: 8, height: 8)
                        
                        Capsule()
                            .fill(darkSlate)
                            .frame(width: 40, height: 8)
                    }
                    
                    // Left "Prev" & Right "Get Started" buttons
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
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                            if let onGetStarted {
                                onGetStarted()
                            } else {
                                alertTitle = "Welcome!"
                                alertMessage = "Onboarding complete. Proceeding to Sign In / Home."
                                showAlert = true
                            }
                        } label: {
                            Text("Get Started")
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
    
    // MARK: - Fallback Order Illustration (Matched to 350 x 233.33 frame)
    private var orderIllustrationFallback: some View {
        ZStack {
            // Subtle floor shadow oval
            Ellipse()
                .fill(Color.gray.opacity(0.08))
                .frame(width: 280, height: 22)
                .offset(y: 96)
            
            // Left soft-pink mannequin silhouette
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(softPink)
                    .frame(width: 44, height: 74)
                Rectangle()
                    .fill(Color.gray.opacity(0.35))
                    .frame(width: 4, height: 48)
                Rectangle()
                    .fill(Color.gray.opacity(0.35))
                    .frame(width: 28, height: 3)
            }
            .offset(x: -102, y: 34)
            
            // Center figure holding shopping bags
            Image(systemName: "figure.stand")
                .font(.system(size: 120))
                .foregroundColor(darkSlate)
                .offset(x: -2, y: 24)
            
            // Left pink bag
            Image(systemName: "bag.fill")
                .font(.system(size: 36))
                .foregroundColor(softPink)
                .offset(x: -36, y: 34)
            
            // Right coral bag
            Image(systemName: "bag.fill")
                .font(.system(size: 38))
                .foregroundColor(brandRed.opacity(0.85))
                .offset(x: 34, y: 12)
            
            // Top-right red speech bubble with bag + checkmark badge
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(brandRed)
                    .frame(width: 58, height: 54)
                    .shadow(color: brandRed.opacity(0.24), radius: 8, x: 0, y: 4)
                
                Image(systemName: "bag.fill")
                    .font(.system(size: 24))
                    .foregroundColor(softPink)
                
                ZStack {
                    Circle()
                        .fill(darkSlate)
                        .frame(width: 18, height: 18)
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.white)
                }
                .offset(x: 14, y: 6)
            }
            .offset(x: 42, y: -74)
            
            // Right potted plant accent
            VStack(spacing: 2) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 36))
                    .foregroundColor(darkSlate.opacity(0.82))
                RoundedRectangle(cornerRadius: 3)
                    .fill(brandRed)
                    .frame(width: 30, height: 22)
            }
            .offset(x: 112, y: 68)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        StylishOnboardingStep3View()
    }
}
