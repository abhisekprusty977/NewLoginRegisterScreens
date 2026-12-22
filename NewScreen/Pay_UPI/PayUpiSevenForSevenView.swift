//
//  GPaySevenForSevenView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Main Single-Page View
struct PayUpiSevenForSevenView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Interactive Campaign State
    @State private var completedPayments: Int = 1
    private let totalPayments: Int = 7
    @State private var isCampaignRulesExpanded: Bool = false
    @State private var isTermsExpanded: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Design System Colors
    private let topSkyBg = Color(red: 0.93, green: 0.96, blue: 1.00)
    private let hillGreen = Color(red: 0.00, green: 0.48, blue: 0.23)
    private let roadDarkGreen = Color(red: 0.00, green: 0.30, blue: 0.14)
    private let progressYellow = Color(red: 0.99, green: 0.78, blue: 0.06)
    private let coinGold = Color(red: 0.99, green: 0.84, blue: 0.36)
    private let badgeBlueBg = Color(red: 0.84, green: 0.91, blue: 1.00)
    private let cardBg = Color(red: 0.96, green: 0.97, blue: 0.99)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    
    private var progressFraction: CGFloat {
        CGFloat(min(max(completedPayments, 0), totalPayments)) / CGFloat(totalPayments)
    }
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // --- SECTION 1: Top Header + Winding Road Progress Banner ---
                    topCampaignHeader
                    progressIllustrationBanner
                    
                    // --- Overlapping Cashback Callout Card ---
                    nextPaymentCalloutCard
                        .padding(.horizontal, 16)
                        .offset(y: -28)
                        .padding(.bottom, -10)
                    
                    // --- SECTION 2: How to earn + Action Cards + Accordions ---
                    howToEarnSection
                        .padding(.horizontal, 16)
                        .padding(.top, 10)
                    
                    // --- Collapsible Accordions ---
                    VStack(spacing: 0) {
                        Divider()
                            .background(Color.gray.opacity(0.22))
                            .padding(.top, 24)
                        
                        accordionRow(
                            title: "Campaign rules",
                            isExpanded: $isCampaignRulesExpanded,
                            bodyText: """
                            • Make 7 eligible merchant payments of ₹1 or more during the campaign period.
                            • Payments must be made to unique merchants via QR scan, mobile recharge, or online merchant checkout.
                            • Once 7 payments are completed, flat ₹7 cashback is credited directly to your linked bank account.
                            """
                        )
                        
                        Divider()
                            .background(Color.gray.opacity(0.22))
                        
                        accordionRow(
                            title: "Terms & conditions",
                            isExpanded: $isTermsExpanded,
                            bodyText: """
                            • Offer is valid for selected Google Pay users in India only.
                            • Person-to-person (P2P) transfers and failed/refunded transactions do not count toward the 7-payment goal.
                            • Google Pay reserves the right to modify or end the offer at any time.
                            """
                        )
                        
                        Divider()
                            .background(Color.gray.opacity(0.22))
                    }
                    .padding(.bottom, 40)
                }
                .frame(maxWidth: .infinity)
            }
            .ignoresSafeArea(edges: .top)
        }
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Top Sky Header & Countdown Pill
    private var topCampaignHeader: some View {
        VStack(spacing: 0) {
            // Top Nav Row (✕ and "7 for 7")
            HStack(spacing: 18) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
                Text("7 for 7")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.top, 56)
            
            // Progress Headline
            Text(
                completedPayments >= totalPayments
                ? "7 of 7 done! You earned ₹7!"
                : "\(completedPayments) of \(totalPayments) done, keep going!"
            )
            .font(.system(size: 24, weight: .regular))
            .foregroundColor(textPrimary)
            .padding(.top, 18)
            
            Text(
                completedPayments >= totalPayments
                ? "Cashback has been added to your rewards"
                : "Keep paying more merchants to earn ₹7"
            )
            .font(.system(size: 15.5, weight: .regular))
            .foregroundColor(textPrimary.opacity(0.9))
            .padding(.top, 8)
            
            // "Ends in 11 days" Timer Pill
            HStack(spacing: 7) {
                Image(systemName: "timer")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(textPrimary)
                Text("Ends in 11 days")
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundColor(textPrimary)
            }
            .padding(.horizontal, 16)
            .frame(height: 36)
            .background(Color.white)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.03), radius: 4, x: 0, y: 1)
            .padding(.top, 20)
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity)
        .background(topSkyBg)
    }
    
    // MARK: - 2. Winding Green Road Progress Illustration Banner
    private var progressIllustrationBanner: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            
            ZStack {
                topSkyBg
                
                // White Background Clouds
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 150, height: 150)
                    .position(x: w * 0.14, y: 78)
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 170, height: 170)
                    .position(x: w * 0.45, y: 84)
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 190, height: 190)
                    .position(x: w * 0.85, y: 72)
                
                // Soft Distant Buildings & Gift Silhouette
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(red: 0.78, green: 0.86, blue: 0.92).opacity(0.8))
                    .frame(width: 72, height: 74)
                    .position(x: w * 0.66, y: 86)
                
                // Rolling Green Hill Base
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h))
                    path.addLine(to: CGPoint(x: 0, y: 118))
                    path.addQuadCurve(
                        to: CGPoint(x: w, y: 145),
                        control: CGPoint(x: w * 0.48, y: 20)
                    )
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.closeSubpath()
                }
                .fill(hillGreen)
                
                // Winding S-Curve Road Track (Dark Green Base)
                SPathRoadShape()
                    .stroke(
                        roadDarkGreen,
                        style: StrokeStyle(lineWidth: 26, lineCap: .round, lineJoin: .round)
                    )
                    .padding(.horizontal, 52)
                    .padding(.top, 118)
                    .padding(.bottom, 58)
                
                // Active Yellow Progress Path (Animates live with completedPayments)
                SPathRoadShape()
                    .trim(from: 0, to: max(progressFraction * 0.94, 0.22))
                    .stroke(
                        progressYellow,
                        style: StrokeStyle(lineWidth: 16, lineCap: .round, lineJoin: .round)
                    )
                    .padding(.horizontal, 52)
                    .padding(.top, 118)
                    .padding(.bottom, 58)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: completedPayments)
                
                // Start Gold Coin Node (Bottom Left)
                ZStack {
                    Circle()
                        .fill(progressYellow)
                        .frame(width: 40, height: 40)
                    Circle()
                        .fill(coinGold)
                        .frame(width: 28, height: 28)
                }
                .position(x: 56, y: h - 58)
                
                // Goal Dark Circle Node (Top Center-Right)
                Circle()
                    .fill(roadDarkGreen)
                    .frame(width: 42, height: 42)
                    .position(x: w * 0.675, y: 118)
                
                // Left Shopping / Clothing Illustration
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white)
                        .frame(width: 42, height: 68)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.4), lineWidth: 1.5))
                    Image(systemName: "tshirt.fill")
                        .font(.system(size: 26))
                        .foregroundColor(progressYellow)
                }
                .position(x: w * 0.16, y: 146)
                
                // Center-Left Standing Figure
                Image(systemName: "figure.stand")
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundColor(Color(red: 0.48, green: 0.85, blue: 0.62))
                    .position(x: w * 0.37, y: 120)
                
                // Left Coffee Mugs & Receipt Illustration
                ZStack {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.system(size: 32))
                        .foregroundColor(progressYellow.opacity(0.9))
                        .offset(x: -16, y: -6)
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white.opacity(0.92))
                        .offset(x: 16, y: 8)
                }
                .position(x: w * 0.14, y: 268)
                
                // Center Two Friendly Characters
                Image(systemName: "figure.wave")
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundColor(Color(red: 0.32, green: 0.72, blue: 0.98))
                    .position(x: w * 0.50, y: 242)
                
                Image(systemName: "figure.wave")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundColor(.orange)
                    .position(x: w * 0.68, y: 226)
                
                // Right QR Merchant Stand
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white)
                        .frame(width: 34, height: 38)
                        .overlay(
                            Image(systemName: "qrcode")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(textPrimary)
                        )
                }
                .position(x: w * 0.90, y: 212)
                
                // Bottom-Right Charging Phone Battery Card
                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white)
                        .frame(width: 50, height: 78)
                        .overlay(
                            VStack(spacing: 3) {
                                Spacer()
                                ForEach(0..<4, id: \.self) { _ in
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(progressYellow.opacity(0.85))
                                        .frame(width: 36, height: 9)
                                }
                            }
                                .padding(.bottom, 8)
                        )
                    
                    ZStack {
                        Circle()
                            .fill(progressYellow)
                            .frame(width: 22, height: 22)
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .offset(y: -8)
                }
                .position(x: w * 0.89, y: h - 92)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 410)
        .clipped()
    }
    
    // MARK: - 3. Overlapping Callout Banner Card
    private var nextPaymentCalloutCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.00, green: 0.48, blue: 0.98))
                    .frame(width: 44, height: 44)
                Image(systemName: "iphone")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)
                Image(systemName: "sparkle")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(progressYellow)
                    .offset(x: 11, y: -9)
            }
            
            Text("Keep the cashback coming with your next payment")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(textPrimary)
                .lineSpacing(2.5)
            
            Spacer(minLength: 4)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.gray.opacity(0.28), lineWidth: 1)
        )
    }
    
    // MARK: - 4. How to earn Section & Action Cards
    private var howToEarnSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("How to earn")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Text("\(completedPayments)/\(totalPayments) payments")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(textPrimary)
                    .padding(.horizontal, 12)
                    .frame(height: 28)
                    .background(badgeBlueBg)
                    .clipShape(Capsule())
            }
            
            Text("Make any merchant payment of ₹1 or more")
                .font(.system(size: 14.5))
                .foregroundColor(textPrimary.opacity(0.9))
                .padding(.bottom, 6)
            
            // 3 Stacked Light Blue-Gray Action Cards
            VStack(spacing: 12) {
                howToEarnActionCard(
                    icon: "qrcode.viewfinder",
                    title: "Scan & pay at stores",
                    subtitle: "Min. ₹1"
                ) {
                    recordMockPayment(via: "QR Store Payment")
                }
                
                howToEarnActionCard(
                    icon: "iphone",
                    title: "Pay for mobile recharge",
                    subtitle: "Min. ₹1"
                ) {
                    recordMockPayment(via: "Mobile Recharge")
                }
                
                howToEarnActionCard(
                    icon: "receipt",
                    title: "Make any payment",
                    subtitle: "Min. ₹1"
                ) {
                    recordMockPayment(via: "Merchant Payment")
                }
            }
        }
    }
    
    private func howToEarnActionCard(
        icon: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 18) {
                Image(systemName: icon)
                    .font(.system(size: 23, weight: .medium))
                    .foregroundColor(linkBlue)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    
                    Text(subtitle)
                        .font(.system(size: 13.5))
                        .foregroundColor(textSecondary)
                }
                
                Spacer()
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 74, alignment: .leading)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 5. Collapsible Accordion Row
    private func accordionRow(
        title: String,
        isExpanded: Binding<Bool>,
        bodyText: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.22)) {
                    isExpanded.wrappedValue.toggle()
                }
            } label: {
                HStack {
                    Text(title)
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(textPrimary)
                        .rotationEffect(.degrees(isExpanded.wrappedValue ? 180 : 0))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 20)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            if isExpanded.wrappedValue {
                Text(bodyText)
                    .font(.system(size: 14))
                    .foregroundColor(textSecondary)
                    .lineSpacing(4)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 18)
            }
        }
    }
    
    // MARK: - Live Progress Helper
    private func recordMockPayment(via source: String) {
        if completedPayments < totalPayments {
            withAnimation(.easeInOut(duration: 0.35)) {
                completedPayments += 1
            }
            if completedPayments == totalPayments {
                alertTitle = "Congratulations! 🎉"
                alertMessage = "You completed all 7 merchant payments via \(source) and unlocked ₹7 cashback!"
            } else {
                alertTitle = "Payment Counted"
                alertMessage = "\(source) completed! Progress updated to \(completedPayments)/\(totalPayments) payments."
            }
        } else {
            alertTitle = "Campaign Completed"
            alertMessage = "You've already completed all 7 payments and earned ₹7 cashback!"
        }
        showAlert = true
    }
}

// MARK: - Custom S-Curve Winding Road Shape
struct SPathRoadShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        
        // Start bottom-left, curve up-right, bend back left, then curve up to top-right goal
        path.move(to: CGPoint(x: 4, y: h))
        path.addLine(to: CGPoint(x: w * 0.56, y: h))
        path.addCurve(
            to: CGPoint(x: w * 0.56, y: h * 0.55),
            control1: CGPoint(x: w * 0.92, y: h),
            control2: CGPoint(x: w * 0.92, y: h * 0.55)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.36, y: h * 0.22),
            control1: CGPoint(x: w * 0.14, y: h * 0.55),
            control2: CGPoint(x: w * 0.14, y: h * 0.22)
        )
        path.addCurve(
            to: CGPoint(x: w * 0.72, y: 0),
            control1: CGPoint(x: w * 0.58, y: h * 0.22),
            control2: CGPoint(x: w * 0.72, y: h * 0.12)
        )
        return path
    }
}

// MARK: - Preview
#Preview {
    PayUpiSevenForSevenView()
}
