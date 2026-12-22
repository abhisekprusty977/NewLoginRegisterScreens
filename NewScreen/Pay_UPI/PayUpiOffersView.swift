//
//  GPayOffersView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

//
//  GPayOffersView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Popular Offer Model
struct GPayPopularOffer: Identifiable, Equatable {
    let id = UUID()
    let brand: String
    let title: String
    let subtitle: String
    let terms: String
}

// MARK: - Main Single-Page View
struct PayUpiOffersView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Interactive State
    @State private var joinedSevenForSeven: Bool = false
    @State private var selectedOffer: GPayPopularOffer? = nil
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Popular Offers Data (Matched verbatim to IMG_0365_2.PNG)
    private let popularOffers: [GPayPopularOffer] = [
        GPayPopularOffer(
            brand: "Pocket money",
            title: "Earn flat ₹11 cashback",
            subtitle: "On your family member’s 1st transaction (min ₹100) with month...",
            terms: "Valid on your family member's first UPI transaction of ₹100 or more using a linked monthly pocket money limit."
        ),
        GPayPopularOffer(
            brand: "From Google Pay",
            title: "Earn up to ₹50 cashback",
            subtitle: "On your next mobile recharge or electricity bill payment",
            terms: "Minimum payment of ₹199 required. Scratch card is rewarded immediately upon successful payment."
        )
    ]
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let softCardBg = Color(red: 0.95, green: 0.97, blue: 1.00)
    private let headerPink = Color(red: 0.97, green: 0.93, blue: 1.00)
    private let headerLavender = Color(red: 0.88, green: 0.80, blue: 0.99)
    private let violetAccent = Color(red: 0.64, green: 0.42, blue: 0.90)
    private let voucherYellow = Color(red: 0.99, green: 0.78, blue: 0.10)
    private let voucherBlue = Color(red: 0.36, green: 0.68, blue: 0.96)
    private let coinGold = Color(red: 0.99, green: 0.76, blue: 0.16)
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Pastel Lavender Header Banner (strictly clipped to screen width)
                    topCelebratoryHeader
                    
                    // 2. Exclusive offers Section
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Exclusive offers")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundColor(textPrimary)
                        
                        // Card 1: Flat ₹10 cashback on CIBIL check
                        cibilExclusiveCard
                        
                        // Card 2: Get flat ₹7 on making 7 merchant payments
                        sevenForSevenExclusiveCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    
                    // 3. Popular offers Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Popular offers")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundColor(textPrimary)
                        
                        VStack(spacing: 14) {
                            ForEach(popularOffers) { offer in
                                popularOfferCard(offer)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 28)
                    .padding(.bottom, 36)
                }
                .frame(maxWidth: .infinity)
            }
            .ignoresSafeArea(edges: .top)
        }
        .navigationBarHidden(true)
        .sheet(item: $selectedOffer) { offer in
            offerDetailSheet(offer)
                .presentationDetents([.height(320)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Offers Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("My rewards") {
                triggerAlert(title: "My Rewards", message: "You have earned ₹193 in total cashback and rewards.")
            }
            Button("Offer terms") {
                triggerAlert(title: "Terms & Conditions", message: "Cashback offers are subject to eligibility and transaction limits.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Pastel Lavender Celebratory Header Banner
    private var topCelebratoryHeader: some View {
        ZStack(alignment: .top) {
            // Base Gradient
            LinearGradient(
                colors: [Color(red: 0.98, green: 0.95, blue: 1.00), headerPink],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // Decorative Wave Curves (anchored with GeometryReader so it never widens the ScrollView)
            GeometryReader { geo in
                let w = geo.size.width
                ZStack {
                    Ellipse()
                        .fill(headerLavender.opacity(0.55))
                        .frame(width: w * 0.72, height: 120)
                        .position(x: w * 0.12, y: 175)
                    
                    Ellipse()
                        .fill(headerLavender.opacity(0.75))
                        .frame(width: w * 0.85, height: 145)
                        .position(x: w * 0.86, y: 170)
                    
                    // Left Polka-Dot Gift Box + Gold Coin
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(violetAccent.opacity(0.78))
                            .frame(width: 68, height: 58)
                            .overlay(
                                VStack(spacing: 10) {
                                    HStack(spacing: 14) {
                                        Circle().fill(Color.purple.opacity(0.45)).frame(width: 9, height: 9)
                                        Circle().fill(Color.purple.opacity(0.45)).frame(width: 9, height: 9)
                                    }
                                    HStack(spacing: 14) {
                                        Circle().fill(Color.purple.opacity(0.45)).frame(width: 9, height: 9)
                                        Circle().fill(Color.purple.opacity(0.45)).frame(width: 9, height: 9)
                                    }
                                }
                            )
                            .offset(x: 12, y: 14)
                        
                        Circle()
                            .fill(coinGold)
                            .frame(width: 30, height: 30)
                            .overlay(Circle().stroke(Color.orange.opacity(0.45), lineWidth: 2))
                    }
                    .position(x: w * 0.13, y: 162)
                    
                    // Starbursts & Confetti
                    Image(systemName: "sun.max")
                        .font(.system(size: 22, weight: .light))
                        .foregroundColor(violetAccent.opacity(0.65))
                        .position(x: w * 0.23, y: 124)
                    
                    Image(systemName: "sparkle")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.orange)
                        .position(x: w * 0.50, y: 126)
                    
                    Image(systemName: "sun.max")
                        .font(.system(size: 26, weight: .light))
                        .foregroundColor(Color.pink.opacity(0.42))
                        .position(x: w * 0.62, y: 158)
                    
                    Circle()
                        .fill(violetAccent.opacity(0.8))
                        .frame(width: 8, height: 8)
                        .position(x: w * 0.55, y: 98)
                    
                    // Right Gift Box with Vouchers (★, %, ★)
                    ZStack(alignment: .bottom) {
                        HStack(spacing: -8) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(violetAccent)
                                .frame(width: 34, height: 52)
                                .rotationEffect(.degrees(-18))
                                .overlay(
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.75))
                                        .offset(y: -12)
                                )
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(voucherBlue)
                                .frame(width: 34, height: 60)
                                .overlay(
                                    Text("%")
                                        .font(.system(size: 15, weight: .heavy))
                                        .foregroundColor(primaryBlue.opacity(0.85))
                                        .offset(y: -14)
                                )
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(voucherYellow)
                                .frame(width: 34, height: 54)
                                .rotationEffect(.degrees(18))
                                .overlay(
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(.orange.opacity(0.9))
                                        .offset(y: -12)
                                )
                        }
                        .offset(y: -34)
                        
                        ZStack {
                            Rectangle()
                                .fill(violetAccent.opacity(0.72))
                                .frame(width: 102, height: 54)
                            Rectangle()
                                .fill(violetAccent.opacity(0.92))
                                .frame(width: 15, height: 54)
                        }
                    }
                    .position(x: w * 0.81, y: 170)
                }
            }
            
            // Top Navigation Buttons (< Back and ⋮ Menu)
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
        }
        .frame(maxWidth: .infinity)
        .frame(height: 196)
        .clipped()
    }
    
    // MARK: - 2. Exclusive Offer Card 1 (CIBIL Check)
    private var cibilExclusiveCard: some View {
        ZStack(alignment: .bottomTrailing) {
            // Right Illustration (strictly inside card bounds)
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(Color(red: 0.72, green: 0.89, blue: 1.00).opacity(0.55))
                    .frame(width: 122, height: 122)
                    .offset(x: 16, y: 12)
                
                VStack(spacing: -6) {
                    Image(systemName: "gauge.with.needle")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.red, .orange, .yellow, .green],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .offset(x: 6, y: 4)
                    
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.white)
                        .frame(width: 54, height: 70)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(Color.gray.opacity(0.35), lineWidth: 2)
                        )
                        .overlay(
                            Circle()
                                .fill(Color(red: 0.88, green: 0.94, blue: 1.00))
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Image(systemName: "building.columns.fill")
                                        .font(.system(size: 14))
                                        .foregroundColor(primaryBlue)
                                )
                        )
                        .offset(x: 6, y: 8)
                }
                
                Image(systemName: "gift.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.orange)
                    .offset(x: -50, y: -6)
                
                Circle()
                    .fill(coinGold)
                    .frame(width: 14, height: 14)
                    .offset(x: -64, y: -48)
                
                Circle()
                    .fill(coinGold)
                    .frame(width: 10, height: 10)
                    .offset(x: -46, y: -64)
            }
            .padding(.trailing, 6)
            .padding(.bottom, 4)
            
            // Left Text Content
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
                
                Spacer(minLength: 18)
                
                Button {
                    triggerAlert(
                        title: "CIBIL Check Offer",
                        message: "Check your CIBIL score for free and unlock flat ₹10 cashback."
                    )
                } label: {
                    Text("Check for free")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(linkBlue)
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 188, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
        .background(softCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    // MARK: - 3. Exclusive Offer Card 2 (7 Merchant Payments)
    private var sevenForSevenExclusiveCard: some View {
        ZStack(alignment: .bottomTrailing) {
            // Right Illustration (strictly inside card bounds)
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(Color(red: 0.72, green: 0.89, blue: 1.00).opacity(0.45))
                    .frame(width: 126, height: 126)
                    .offset(x: 12, y: 16)
                
                Ellipse()
                    .fill(Color(red: 0.08, green: 0.62, blue: 0.24))
                    .frame(width: 148, height: 64)
                    .offset(x: 20, y: 30)
                
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 0.14, green: 0.50, blue: 0.96))
                    .frame(width: 50, height: 42)
                    .offset(x: -34, y: -12)
                
                ZStack {
                    Circle()
                        .fill(coinGold)
                        .frame(width: 30, height: 30)
                    Text("₹")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.orange)
                }
                .offset(x: -42, y: -50)
                
                Capsule()
                    .fill(voucherYellow)
                    .frame(width: 11, height: 40)
                    .rotationEffect(.degrees(18))
                    .offset(x: -50, y: 4)
                
                Image(systemName: "figure.arms.open")
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundColor(linkBlue)
                    .offset(x: -88, y: -8)
                
                Image(systemName: "figure.arms.open")
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundColor(Color(red: 0.22, green: 0.66, blue: 0.34))
                    .offset(x: -8, y: -6)
            }
            .padding(.trailing, 4)
            
            // Left Text Content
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
                
                Spacer(minLength: 18)
                
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        joinedSevenForSeven = true
                    }
                    triggerAlert(
                        title: "7 for 7 Offer",
                        message: "You've joined the offer! Make 7 merchant payments of ₹50 or more to earn flat ₹7."
                    )
                } label: {
                    Text(joinedSevenForSeven ? "Joined ✓" : "Join now")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(joinedSevenForSeven ? Color(red: 0.08, green: 0.48, blue: 0.22) : linkBlue)
                }
                .buttonStyle(.plain)
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 188, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
        .background(softCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    // MARK: - 4. Popular Offer Outlined Card
    private func popularOfferCard(_ offer: GPayPopularOffer) -> some View {
        Button {
            selectedOffer = offer
        } label: {
            HStack(alignment: .top, spacing: 14) {
                googlePayBadgeIcon(size: 46)
                
                VStack(alignment: .leading, spacing: 5) {
                    Text(offer.brand)
                        .font(.system(size: 14.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    
                    Text(offer.title)
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .padding(.top, 2)
                    
                    Text(offer.subtitle)
                        .font(.system(size: 13.5))
                        .foregroundColor(textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer(minLength: 4)
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(textPrimary.opacity(0.8))
                    .padding(.top, 46)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.gray.opacity(0.32), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Reusable Google Pay 4-Color Badge Icon
    private func googlePayBadgeIcon(size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(Color.gray.opacity(0.22), lineWidth: 0.8)
                )
            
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
    
    // MARK: - Offer Detail Sheet
    private func offerDetailSheet(_ offer: GPayPopularOffer) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                googlePayBadgeIcon(size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(offer.brand)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(textSecondary)
                    Text(offer.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(textPrimary)
                }
            }
            .padding(.top, 24)
            
            Text(offer.subtitle)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(textPrimary)
            
            Text(offer.terms)
                .font(.system(size: 13.5))
                .foregroundColor(textSecondary)
                .lineSpacing(3)
            
            Spacer()
            
            Button {
                selectedOffer = nil
                triggerAlert(title: offer.brand, message: "Offer activated! Complete a qualifying transaction to earn cashback.")
            } label: {
                Text("Start offer")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 22)
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiOffersView()
}
