//
//  GPayPocketMoneyOfferView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Main Single-Page View
struct PayUpiPocketMoneyOfferView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Interactive State
    @State private var showSetupSheet: Bool = false
    @State private var showShareSheet: Bool = false
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Setup Form State
    @State private var memberName: String = ""
    @State private var monthlyLimit: String = "1000"
    
    // Design System Colors (matched strictly to ONLY ONE.jpg)
    private let headerBlue = Color(red: 0.78, green: 0.86, blue: 0.99)
    private let cardPurpleTop = Color(red: 0.85, green: 0.62, blue: 0.98)
    private let cardBlueBottom = Color(red: 0.24, green: 0.45, blue: 0.96)
    private let coinGold = Color(red: 0.98, green: 0.74, blue: 0.14)
    private let coinAmber = Color(red: 0.68, green: 0.42, blue: 0.04)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let dividerGray = Color.gray.opacity(0.22)
    
    private let detailBullets: [String] = [
        "The person setting up Pocket Money and their family member should be on Google Pay",
        "Your family member should use Pocket Money to make their first transaction of minimum amount ₹100 during the offer period",
        "Applicable only on pocket money set up with a monthly limit"
    ]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            headerBlue
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Navigation Bar (< Back, Share, ⋮ Menu)
                topNavBar
                
                // 2. Centered Illustration Card
                illustrationHeroCard
                    .padding(.top, 10)
                    .padding(.bottom, 26)
                
                // 3. White Rounded Content Sheet
                contentBottomSheet
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showSetupSheet) {
            setupPocketMoneySheet
                .presentationDetents([.height(340)])
                .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showShareSheet) {
            ShareLink(
                item: "Earn flat ₹11 cashback on your family member's 1st transaction (min ₹100) with monthly Pocket Money on Google Pay! Offer expires 7 Jan 2027."
            ) {
                VStack(spacing: 14) {
                    Image(systemName: "square.and.arrow.up.circle.fill")
                        .font(.system(size: 56))
                        .foregroundColor(primaryBlue)
                    Text("Share Pocket Money Offer")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(textPrimary)
                    Text("Tap above to share this offer with your family members.")
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
            }
            .presentationDetents([.height(240)])
            .presentationCornerRadius(24)
        }
        .confirmationDialog("Offer Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Share offer") { showShareSheet = true }
            Button("Report an issue") {
                triggerAlert(title: "Help & Feedback", message: "Contact Google Pay support regarding this Pocket Money offer.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Top Navigation Bar
    private var topNavBar: some View {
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
            
            HStack(spacing: 6) {
                Button {
                    showShareSheet = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(textPrimary)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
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
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }
    
    // MARK: - 2. Centered Illustration Card
    private var illustrationHeroCard: some View {
        ZStack {
            if UIImage(named: "pocket_money_offer_banner") != nil {
                Image("pocket_money_offer_banner")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 224, height: 224)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            } else {
                // High-fidelity vector fallback matching ONLY ONE.jpg
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [cardPurpleTop, Color(red: 0.52, green: 0.56, blue: 0.96), cardBlueBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 224, height: 224)
                    .overlay(
                        ZStack {
                            // Soft glowing backdrop behind coin
                            Circle()
                                .fill(Color.white.opacity(0.20))
                                .frame(width: 146, height: 146)
                                .offset(y: -26)
                            
                            // Sparkles
                            Image(systemName: "sparkle")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white.opacity(0.9))
                                .offset(x: -72, y: -42)
                            Image(systemName: "sparkle")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white.opacity(0.9))
                                .offset(x: 68, y: -48)
                            Circle()
                                .fill(Color.white.opacity(0.8))
                                .frame(width: 4, height: 4)
                                .offset(x: 56, y: -28)
                            
                            // Golden Heart-Handshake Coin
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(red: 1.00, green: 0.84, blue: 0.28), coinGold],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 78, height: 78)
                                    .shadow(color: .black.opacity(0.14), radius: 8, x: 0, y: 4)
                                
                                Image(systemName: "heart.circle")
                                    .font(.system(size: 46, weight: .medium))
                                    .foregroundColor(coinAmber.opacity(0.85))
                            }
                            .offset(y: -46)
                            
                            // Family Trio Holding Phone (Bottom)
                            HStack(spacing: -8) {
                                Image(systemName: "figure.stand")
                                    .font(.system(size: 62, weight: .semibold))
                                    .foregroundColor(Color(red: 0.99, green: 0.86, blue: 0.22))
                                    .offset(y: 12)
                                
                                ZStack {
                                    Image(systemName: "figure.stand")
                                        .font(.system(size: 56, weight: .semibold))
                                        .foregroundColor(Color(red: 0.22, green: 0.72, blue: 0.98))
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(Color(red: 0.18, green: 0.20, blue: 0.24))
                                        .frame(width: 14, height: 22)
                                        .offset(y: 4)
                                }
                                .offset(y: 22)
                                
                                Image(systemName: "figure.stand")
                                    .font(.system(size: 62, weight: .semibold))
                                    .foregroundColor(Color(red: 0.99, green: 0.86, blue: 0.22))
                                    .offset(y: 12)
                            }
                            .offset(y: 54)
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
        }
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
    }
    
    // MARK: - 3. White Rounded Bottom Sheet Content
    private var contentBottomSheet: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Google Pay Badge + "Pocket money"
                    HStack(spacing: 14) {
                        googlePayBadgeIcon(size: 40)
                        
                        Text("Pocket money")
                            .font(.system(size: 16.5, weight: .medium))
                            .foregroundColor(textPrimary)
                    }
                    .padding(.top, 26)
                    
                    // Headline
                    Text("Earn flat ₹11 cashback")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundColor(textPrimary)
                        .padding(.top, 20)
                    
                    // Subtitle
                    Text("On your family member’s 1st transaction (min ₹100) with monthly Pocket Money")
                        .font(.system(size: 15))
                        .foregroundColor(textPrimary.opacity(0.92))
                        .lineSpacing(3)
                        .padding(.top, 10)
                    
                    Divider()
                        .background(dividerGray)
                        .padding(.vertical, 20)
                    
                    // Expiry Row
                    HStack(spacing: 14) {
                        Image(systemName: "hourglass")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(Color(red: 0.08, green: 0.48, blue: 0.28))
                        
                        Text("Expires 7 Jan 2027")
                            .font(.system(size: 15.5, weight: .medium))
                            .foregroundColor(textPrimary)
                    }
                    
                    // Details Section
                    Text("Details")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(textPrimary)
                        .padding(.top, 26)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(detailBullets, id: \.self) { bullet in
                            HStack(alignment: .top, spacing: 10) {
                                Text("•")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(textPrimary)
                                Text(bullet)
                                    .font(.system(size: 14.5))
                                    .foregroundColor(textPrimary.opacity(0.92))
                                    .lineSpacing(3)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
                .padding(.horizontal, 22)
            }
            
            // Pinned Bottom "Set up Pocket Money" Button
            VStack(spacing: 0) {
                Button {
                    showSetupSheet = true
                } label: {
                    Text("Set up Pocket Money")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(primaryBlue)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 22)
                .padding(.top, 12)
                .padding(.bottom, 26)
            }
            .background(Color.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .ignoresSafeArea(edges: .bottom)
    }
    
    // MARK: - Reusable Google Pay 4-Color Badge Icon
    private func googlePayBadgeIcon(size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(Color.gray.opacity(0.24), lineWidth: 0.8)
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
    
    // MARK: - Interactive Setup Pocket Money Sheet
    private var setupPocketMoneySheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Set up monthly Pocket Money")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            TextField("Family member name or phone", text: $memberName)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(Color(red: 0.96, green: 0.97, blue: 0.99))
                .cornerRadius(12)
            
            HStack {
                Text("₹")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(textPrimary)
                TextField("Monthly limit (min ₹100)", text: $monthlyLimit)
                    .font(.system(size: 15))
                    .keyboardType(.numberPad)
            }
            .padding(.horizontal, 14)
            .frame(height: 46)
            .background(Color(red: 0.96, green: 0.97, blue: 0.99))
            .cornerRadius(12)
            
            Spacer()
            
            Button {
                let target = memberName.trimmingCharacters(in: .whitespacesAndNewlines)
                let limitVal = Int(monthlyLimit) ?? 0
                showSetupSheet = false
                if limitVal < 100 {
                    triggerAlert(title: "Minimum Limit", message: "Please set a monthly limit of at least ₹100 to qualify for the ₹11 cashback offer.")
                } else {
                    let recipient = target.isEmpty ? "your family member" : target
                    triggerAlert(title: "Pocket Money Sent", message: "Monthly limit of ₹\(limitVal) set up for \(recipient). You'll earn flat ₹11 cashback after their first ₹100+ transaction.")
                }
            } label: {
                Text("Continue")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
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
    PayUpiPocketMoneyOfferView()
}
