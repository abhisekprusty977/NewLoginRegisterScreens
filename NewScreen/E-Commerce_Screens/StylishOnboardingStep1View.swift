//
//  StylishOnboardingStep1View.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishOnboardingStep1View: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name if you export the illustration from Splash screen-2.pdf into Assets.xcassets
    var illustrationAssetName: String = "logone"
    
    // Optional callbacks for navigation flow
    var onSkip: (() -> Void)? = nil
    var onNext: (() -> Void)? = nil
    
    // State
    @State private var animateContent: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Exact Palette matched to Splash screen-2.pdf & StylishSplashView
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)     // #F83758
    private let darkSlate = Color(red: 0.09, green: 0.13, blue: 0.20)    // #17223B
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.63, green: 0.63, blue: 0.66)    // #A0A0A9
    private let dotInactive = Color(red: 0.09, green: 0.13, blue: 0.20).opacity(0.20)
    
    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Header Bar ("1/3" left, "Skip" right)
                HStack {
                    HStack(spacing: 0) {
                        Text("1")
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
                
                // 2. Central Shopping Illustration (Asset with SwiftUI Fallback)
                Group {
                    if UIImage(named: illustrationAssetName) != nil {
                        Image(illustrationAssetName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        onboardingIllustrationFallback
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .padding(.horizontal, 20)
                .scaleEffect(animateContent ? 1.0 : 0.94)
                .opacity(animateContent ? 1.0 : 0.0)
                
                // 3. Title & Description Copy
                VStack(spacing: 12) {
                    Text("Choose Products")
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
                
                // 4. Bottom Navigation Bar (Pagination Dots Centered + "Next" Right)
                ZStack {
                    // Centered 3-dot Page Indicator (1 active capsule, 2 inactive circles)
                    HStack(spacing: 10) {
                        Capsule()
                            .fill(darkSlate)
                            .frame(width: 40, height: 8)
                        
                        Circle()
                            .fill(dotInactive)
                            .frame(width: 8, height: 8)
                        
                        Circle()
                            .fill(dotInactive)
                            .frame(width: 8, height: 8)
                    }
                    
                    // Right-aligned "Next" button
                    HStack {
                        Spacer()
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onNext {
                                onNext()
                            } else {
                                alertTitle = "Next Step"
                                alertMessage = "Navigating to Onboarding Step 2/3."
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
    
    // MARK: - Fallback Boutique Illustration (Matched to Splash screen-2.pdf)
    private var onboardingIllustrationFallback: some View {
        ZStack {
            // Subtle background wall frames
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.gray.opacity(0.22), lineWidth: 2)
                .frame(width: 56, height: 76)
                .offset(x: -38, y: -62)
            
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.gray.opacity(0.22), lineWidth: 2)
                .frame(width: 56, height: 76)
                .offset(x: 38, y: -74)
            
            // Red boutique counter
            RoundedRectangle(cornerRadius: 4)
                .fill(brandRed.opacity(0.92))
                .frame(width: 150, height: 100)
                .offset(x: 18, y: 78)
            
            // Counter top accent
            Rectangle()
                .fill(brandRed)
                .frame(width: 162, height: 10)
                .offset(x: 18, y: 28)
            
            // Dark front display block
            RoundedRectangle(cornerRadius: 4)
                .fill(darkSlate)
                .frame(width: 120, height: 48)
                .offset(x: -10, y: 104)
            
            // Boutique icons representing dress, handbag & shopping bag
            Image(systemName: "bag.fill")
                .font(.system(size: 32))
                .foregroundColor(brandRed.opacity(0.85))
                .offset(x: -32, y: 8)
            
            Image(systemName: "handbag.fill")
                .font(.system(size: 30))
                .foregroundColor(brandRed)
                .offset(x: -88, y: -88)
            
            Image(systemName: "tshirt.fill")
                .font(.system(size: 46))
                .foregroundColor(brandRed)
                .offset(x: -112, y: -22)
            
            Image(systemName: "figure.stand")
                .font(.system(size: 92))
                .foregroundColor(darkSlate)
                .offset(x: 112, y: 42)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        StylishOnboardingStep1View()
    }
}
