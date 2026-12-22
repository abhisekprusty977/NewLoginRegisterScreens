//
//  GPayRewardsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Cashback Reward Card Model
struct GPayCashbackReward: Identifiable, Equatable {
    let id = UUID()
    let amount: String
    let subtitle: String = "Cashback"
    let dateText: String
    let source: String
}

// MARK: - Main Single-Page View
struct PayUpiRewardsView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Interactive State
    @State private var showAllRewards: Bool = false
    @State private var joinedSevenForSeven: Bool = false
    @State private var selectedReward: GPayCashbackReward? = nil
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Rewards Grid Data (Matched verbatim to IMG_0371.jpg & IMG_0372.PNG)
    private let primaryRewards: [GPayCashbackReward] = [
        GPayCashbackReward(amount: "₹15", dateText: "Earned on 18 Dec 2026", source: "Mobile Recharge"),
        GPayCashbackReward(amount: "₹6", dateText: "Earned on 15 Dec 2026", source: "Merchant QR Payment"),
        GPayCashbackReward(amount: "₹8", dateText: "Earned on 12 Dec 2026", source: "Electricity Bill"),
        GPayCashbackReward(amount: "₹10", dateText: "Earned on 9 Dec 2026", source: "Merchant QR Payment"),
        GPayCashbackReward(amount: "₹20", dateText: "Earned on 4 Dec 2026", source: "Referral Bonus"),
        GPayCashbackReward(amount: "₹20", dateText: "Earned on 1 Dec 2026", source: "Cashback Offer")
    ]
    
    private let extraRewards: [GPayCashbackReward] = [
        GPayCashbackReward(amount: "₹12", dateText: "Earned on 26 Nov 2026", source: "DTH Recharge"),
        GPayCashbackReward(amount: "₹5", dateText: "Earned on 22 Nov 2026", source: "Merchant QR Payment")
    ]
    
    private var displayedRewards: [GPayCashbackReward] {
        showAllRewards ? primaryRewards + extraRewards : primaryRewards
    }
    
    private let twoColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 2)
    
    // Design System Colors
    private let headerCream = Color(red: 0.99, green: 0.97, blue: 0.91)
    private let sponsoredBg = Color(red: 0.99, green: 0.95, blue: 0.96)
    private let sponsoredMaroon = Color(red: 0.44, green: 0.16, blue: 0.21)
    private let softCardBg = Color(red: 0.95, green: 0.97, blue: 1.00)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let coinGold = Color(red: 0.99, green: 0.76, blue: 0.12)
    private let chestYellow = Color(red: 0.96, green: 0.72, blue: 0.18)
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // --- SECTION 1: Cream Rewards Header + Sponsored Card ---
                    topRewardsHeader
                    
                    sponsoredLoanCard
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                    
                    // --- Your rewards 2-Column Grid ---
                    yourRewardsSection
                        .padding(.horizontal, 16)
                        .padding(.top, 28)
                    
                    // --- SECTION 2: More ways to earn ---
                    moreWaysToEarnSection
                        .padding(.horizontal, 16)
                        .padding(.top, 32)
                        .padding(.bottom, 36)
                }
                .frame(maxWidth: .infinity)
            }
            .ignoresSafeArea(edges: .top)
        }
        .navigationBarHidden(true)
        .sheet(item: $selectedReward) { reward in
            rewardDetailSheet(reward)
                .presentationDetents([.height(290)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Rewards Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Rewards history") {
                triggerAlert(title: "Rewards History", message: "Total cashback earned: ₹196.80 across all eligible offers.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Need help with missing cashback or scratch cards?")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Cream Header Banner ("₹196.80 Total rewards")
    private var topRewardsHeader: some View {
        ZStack(alignment: .top) {
            headerCream
            
            // Right Treasure Chest + Coins + Gift Illustration (GeometryReader bounded)
            GeometryReader { geo in
                let w = geo.size.width
                ZStack {
                    // Soft cream-gold halo behind chest
                    Circle()
                        .fill(Color(red: 0.98, green: 0.92, blue: 0.72).opacity(0.65))
                        .frame(width: 170, height: 170)
                        .position(x: w * 0.78, y: 158)
                    
                    // Open Chest Body
                    ZStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(chestYellow)
                            .frame(width: 96, height: 42)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.orange.opacity(0.35))
                            .frame(width: 82, height: 10)
                            .offset(y: -12)
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                            .frame(width: 12, height: 12)
                            .offset(x: -30, y: -12)
                    }
                    .position(x: w * 0.76, y: 186)
                    
                    // Giant Gold Coin peeking out
                    Circle()
                        .fill(coinGold)
                        .frame(width: 44, height: 44)
                        .overlay(Circle().stroke(Color.orange.opacity(0.35), lineWidth: 3))
                        .position(x: w * 0.80, y: 136)
                    
                    // Small Blue Gift Box
                    Image(systemName: "gift.fill")
                        .font(.system(size: 32))
                        .foregroundColor(Color(red: 0.44, green: 0.68, blue: 0.98))
                        .rotationEffect(.degrees(-14))
                        .position(x: w * 0.70, y: 150)
                    
                    // Floating Coin + Sparkles
                    Circle()
                        .fill(coinGold)
                        .frame(width: 18, height: 10)
                        .rotationEffect(.degrees(25))
                        .position(x: w * 0.62, y: 140)
                    
                    Image(systemName: "sparkle")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(coinGold)
                        .position(x: w * 0.89, y: 106)
                }
            }
            
            // Foreground Nav + Total Amount
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .frame(width: 40, height: 40)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                    
                    Button {
                        showMenuSheet = true
                    } label: {
                        Image(systemName: "ellipsis")
                            .rotationEffect(.degrees(90))
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .frame(width: 40, height: 40)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 10)
                .padding(.top, 52)
                
                Text("₹196.80")
                    .font(.system(size: 38, weight: .regular))
                    .foregroundColor(textPrimary)
                    .padding(.horizontal, 22)
                    .padding(.top, 10)
                
                Text("Total rewards")
                    .font(.system(size: 15.5))
                    .foregroundColor(textPrimary.opacity(0.88))
                    .padding(.horizontal, 22)
                    .padding(.top, 4)
                
                Spacer()
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 204)
        .clipped()
    }
    
    // MARK: - 2. Sponsored Airtel Finance Card
    private var sponsoredLoanCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Text("Sponsored")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(textPrimary)
                }
                
                Text("Get personal loans\nup to ₹1500000")
                    .font(.system(size: 16.5, weight: .medium))
                    .foregroundColor(textPrimary)
                    .lineSpacing(2)
                
                Text("Through Airtel Finance")
                    .font(.system(size: 13))
                    .foregroundColor(textSecondary)
                
                Spacer(minLength: 8)
                
                Button {
                    triggerAlert(
                        title: "Airtel Finance",
                        message: "Check your instant personal loan eligibility up to ₹15,00,000."
                    )
                } label: {
                    Text("Explore now")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(sponsoredMaroon)
                }
                .buttonStyle(.plain)
            }
            
            Spacer(minLength: 4)
            
            // Right Red Promo Card Visual
            if UIImage(named: "airtel_finance_promo") != nil {
                Image("airtel_finance_promo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 126, height: 136)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.85, green: 0.04, blue: 0.08), Color(red: 0.45, green: 0.02, blue: 0.04)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 126, height: 136)
                    
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white)
                            .frame(width: 66, height: 94)
                            .overlay(
                                VStack(spacing: 5) {
                                    Text("airtel")
                                        .font(.system(size: 10, weight: .heavy))
                                        .foregroundColor(.red)
                                    Text("₹15,00,000")
                                        .font(.system(size: 9.5, weight: .bold))
                                        .foregroundColor(textPrimary)
                                    Text("Apply Now")
                                        .font(.system(size: 7.5, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(textPrimary)
                                        .clipShape(Capsule())
                                }
                            )
                            .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(sponsoredBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    // MARK: - 3. Your rewards 2-Column Grid
    private var yourRewardsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your rewards")
                .font(.system(size: 21, weight: .regular))
                .foregroundColor(textPrimary)
            
            LazyVGrid(columns: twoColumns, spacing: 14) {
                ForEach(displayedRewards) { reward in
                    Button {
                        selectedReward = reward
                    } label: {
                        rewardTileCard(reward)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Centered Outlined "More rewards" Pill Button
            HStack {
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        showAllRewards.toggle()
                    }
                } label: {
                    Text(showAllRewards ? "Show less" : "More rewards")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(linkBlue)
                        .padding(.horizontal, 24)
                        .frame(height: 40)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(Color.gray.opacity(0.45), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                Spacer()
            }
            .padding(.top, 12)
        }
    }
    
    private func rewardTileCard(_ reward: GPayCashbackReward) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top Celebratory Coupon Artwork
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.99, green: 0.93, blue: 0.78),
                        Color(red: 0.98, green: 0.89, blue: 0.94)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Store awning silhouette (left)
                Image(systemName: "storefront.fill")
                    .font(.system(size: 36))
                    .foregroundColor(Color(red: 0.44, green: 0.68, blue: 0.98).opacity(0.75))
                    .offset(x: -54, y: -12)
                
                // Gift box silhouette (right)
                Image(systemName: "gift.fill")
                    .font(.system(size: 30))
                    .foregroundColor(Color.orange.opacity(0.72))
                    .offset(x: 56, y: -14)
                
                // Center tilted coupons (yellow ★ & blue %)
                HStack(spacing: -6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(coinGold)
                        .frame(width: 30, height: 48)
                        .rotationEffect(.degrees(-18))
                        .overlay(
                            Image(systemName: "star.fill")
                                .font(.system(size: 11))
                                .foregroundColor(.orange)
                                .rotationEffect(.degrees(-18))
                        )
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(red: 0.36, green: 0.68, blue: 0.98))
                        .frame(width: 28, height: 44)
                        .rotationEffect(.degrees(14))
                        .overlay(
                            Text("%")
                                .font(.system(size: 13, weight: .heavy))
                                .foregroundColor(primaryBlue.opacity(0.85))
                                .rotationEffect(.degrees(14))
                        )
                }
                .offset(y: 4)
                
                // Small starburst dot
                Image(systemName: "sun.max")
                    .font(.system(size: 14, weight: .light))
                    .foregroundColor(.gray.opacity(0.65))
                    .offset(x: -16, y: -30)
            }
            .frame(height: 86)
            .frame(maxWidth: .infinity)
            .clipped()
            
            // Bottom Amount + "Cashback" Label
            VStack(alignment: .leading, spacing: 4) {
                Text(reward.amount)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Text(reward.subtitle)
                    .font(.system(size: 13.5))
                    .foregroundColor(textPrimary.opacity(0.85))
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.gray.opacity(0.28), lineWidth: 1)
        )
    }
    
    // MARK: - 4. More ways to earn Section (IMG_0372.PNG)
    private var moreWaysToEarnSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("More ways to earn")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    triggerAlert(title: "All Offers", message: "Opening all cashback offers and campaigns.")
                } label: {
                    HStack(spacing: 4) {
                        Text("See more")
                            .font(.system(size: 14, weight: .semibold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(linkBlue)
                }
                .buttonStyle(.plain)
            }
            
            // Card 1: Flat ₹10 cashback on CIBIL check
            cibilCard
            
            // Card 2: Get flat ₹7 on making 7 merchant payments
            sevenForSevenCard
            
            // Card 3: New welcome back offer
            welcomeBackCard
        }
    }
    
    private var cibilCard: some View {
        ZStack(alignment: .bottomTrailing) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(Color(red: 0.72, green: 0.89, blue: 1.00).opacity(0.55))
                    .frame(width: 118, height: 118)
                    .offset(x: 16, y: 12)
                
                VStack(spacing: -6) {
                    Image(systemName: "gauge.with.needle")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.red, .orange, .yellow, .green],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white)
                        .frame(width: 52, height: 66)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.gray.opacity(0.35), lineWidth: 2)
                        )
                        .overlay(
                            Image(systemName: "building.columns.fill")
                                .font(.system(size: 16))
                                .foregroundColor(primaryBlue)
                        )
                }
                .offset(x: 6, y: 8)
                
                Image(systemName: "gift.fill")
                    .font(.system(size: 26))
                    .foregroundColor(.orange)
                    .offset(x: -50, y: -6)
            }
            .padding(.trailing, 8)
            .padding(.bottom, 4)
            
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    googlePayBadgeIcon(size: 28)
                    Text("Google Pay")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(textPrimary)
                }
                
                Text("Flat ₹10 cashback on\nCIBIL check")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(textPrimary)
                    .lineSpacing(3)
                
                Spacer(minLength: 16)
                
                Button {
                    triggerAlert(title: "CIBIL Check Offer", message: "Check your CIBIL score for free to unlock flat ₹10 cashback.")
                } label: {
                    Text("Check for free")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(linkBlue)
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 184, alignment: .leading)
        }
        .background(softCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    private var sevenForSevenCard: some View {
        ZStack(alignment: .bottomTrailing) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(Color(red: 0.72, green: 0.89, blue: 1.00).opacity(0.45))
                    .frame(width: 122, height: 122)
                    .offset(x: 12, y: 16)
                
                Ellipse()
                    .fill(Color(red: 0.08, green: 0.62, blue: 0.24))
                    .frame(width: 142, height: 60)
                    .offset(x: 18, y: 28)
                
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 0.14, green: 0.50, blue: 0.96))
                    .frame(width: 48, height: 40)
                    .offset(x: -34, y: -12)
                
                ZStack {
                    Circle().fill(coinGold).frame(width: 28, height: 28)
                    Text("₹").font(.system(size: 15, weight: .bold)).foregroundColor(.orange)
                }
                .offset(x: -42, y: -46)
                
                Image(systemName: "figure.arms.open")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(linkBlue)
                    .offset(x: -84, y: -8)
                
                Image(systemName: "figure.arms.open")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(Color(red: 0.22, green: 0.66, blue: 0.34))
                    .offset(x: -8, y: -6)
            }
            .padding(.trailing, 4)
            
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    googlePayBadgeIcon(size: 28)
                    Text("Get flat ₹7")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(textPrimary)
                }
                
                Text("On making 7 merchant\npayments")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(textPrimary)
                    .lineSpacing(3)
                
                Spacer(minLength: 16)
                
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        joinedSevenForSeven = true
                    }
                    triggerAlert(title: "7 for 7 Offer", message: "You joined the offer! Make 7 merchant payments of ₹1+ to earn ₹7.")
                } label: {
                    Text(joinedSevenForSeven ? "Joined ✓" : "Join now")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(joinedSevenForSeven ? Color(red: 0.08, green: 0.48, blue: 0.22) : linkBlue)
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 184, alignment: .leading)
        }
        .background(softCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    private var welcomeBackCard: some View {
        ZStack(alignment: .bottomTrailing) {
            HStack(spacing: 12) {
                Image(systemName: "figure.wave")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(Color(red: 0.16, green: 0.66, blue: 0.34))
                Image(systemName: "figure.wave")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(Color(red: 0.90, green: 0.26, blue: 0.21))
            }
            .padding(.trailing, 18)
            .padding(.bottom, 8)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("New welcome back offer")
                    .font(.system(size: 16.5, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Text("Earn ₹21 when you welcome friends back to Google Pay")
                    .font(.system(size: 13.5))
                    .foregroundColor(textSecondary)
                    .lineSpacing(2)
                    .padding(.trailing, 96)
                
                Spacer(minLength: 14)
                
                Button {
                    triggerAlert(title: "Invite & Earn", message: "Invite an inactive friend back to Google Pay and earn ₹21 cashback.")
                } label: {
                    Text("Invite & earn")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(linkBlue)
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 146, alignment: .leading)
        }
        .background(softCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    // MARK: - Helpers
    private func googlePayBadgeIcon(size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: size, height: size)
                .overlay(Circle().stroke(Color.gray.opacity(0.22), lineWidth: 0.8))
            
            HStack(spacing: -size * 0.14) {
                Capsule()
                    .fill(Color(red: 0.26, green: 0.52, blue: 0.96))
                    .frame(width: size * 0.22, height: size * 0.42)
                    .rotationEffect(.degrees(35))
                Capsule()
                    .fill(Color(red: 0.20, green: 0.66, blue: 0.33))
                    .frame(width: size * 0.22, height: size * 0.42)
                    .rotationEffect(.degrees(-35))
                Capsule()
                    .fill(Color(red: 0.98, green: 0.74, blue: 0.02))
                    .frame(width: size * 0.22, height: size * 0.42)
                    .rotationEffect(.degrees(35))
                Capsule()
                    .fill(Color(red: 0.92, green: 0.26, blue: 0.21))
                    .frame(width: size * 0.22, height: size * 0.42)
                    .rotationEffect(.degrees(-35))
            }
        }
    }
    
    private func rewardDetailSheet(_ reward: GPayCashbackReward) -> some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(headerCream)
                    .frame(width: 72, height: 72)
                Text(reward.amount)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(textPrimary)
            }
            .padding(.top, 24)
            
            Text("\(reward.amount) Cashback Earned")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
            
            Text("\(reward.source) • \(reward.dateText)")
                .font(.system(size: 14))
                .foregroundColor(textSecondary)
            
            Text("Deposited directly into your linked bank account.")
                .font(.system(size: 13.5))
                .foregroundColor(textSecondary)
            
            Spacer()
            
            Button {
                selectedReward = nil
            } label: {
                Text("Done")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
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
    PayUpiRewardsView()
}
