//
//  PhoneUPIHomeView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 22/12/26.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

// MARK: - Main Single-Page View
struct PhoneUPIHomeView: View {
    // Bottom Navigation & Interactive State
    @State private var selectedTab: HomeTab = .home
    @State private var selectedQRPage: Int = 0
    @State private var isUPILiteActive: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var showShareSheet: Bool = false
    
    private let upiID: String = "8339934221@ybl"
    private let bankLabel: String = "Bank Of India - 3523"
    
    // Design System Colors (Matched strictly to IMG_0395..IMG_0399)
    private let phonePePurple = Color(red: 0.37, green: 0.15, blue: 0.62)
    private let phonePePurpleBright = Color(red: 0.44, green: 0.10, blue: 0.78)
    private let heroPlumTop = Color(red: 0.25, green: 0.00, blue: 0.17)
    private let heroPlumBottom = Color(red: 0.40, green: 0.01, blue: 0.24)
    private let softCardBg = Color(red: 0.96, green: 0.96, blue: 0.97)
    private let textPrimary = Color(red: 0.10, green: 0.10, blue: 0.12)
    private let textSecondary = Color(red: 0.42, green: 0.43, blue: 0.46)
    private let badgeMaroon = Color(red: 0.56, green: 0.04, blue: 0.24)
    private let offerOrange = Color(red: 0.98, green: 0.46, blue: 0.04)
    private let investBlue = Color(red: 0.06, green: 0.44, blue: 0.88)
    private let positiveGreen = Color(red: 0.06, green: 0.56, blue: 0.24)
    private let dividerGray = Color(red: 0.94, green: 0.94, blue: 0.95)
    
    enum HomeTab: String, CaseIterable {
        case home = "Home"
        case search = "Search"
        case alerts = "Alerts"
        case history = "History"
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            // Continuous Single-Page Scrollable Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // 1. Hero Bike Policy Banner + Floating Top Profile/Help Bar (IMG_0395)
                    heroBannerSection
                    
                    // 2. Money Transfers (IMG_0395)
                    moneyTransfersSection
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                    
                    // 3. Horizontal Promo Pills (IMG_0395)
                    promoPillsCarousel
                        .padding(.top, 22)
                    
                    sectionDivider
                    
                    // 4. Recharge & Bills (IMG_0395)
                    rechargeAndBillsSection
                        .padding(.horizontal, 16)
                    
                    sectionDivider
                    
                    // 5. Loans (IMG_0396)
                    loansSection
                        .padding(.horizontal, 16)
                    
                    sectionDivider
                    
                    // 6. Gold, Silver & Platinum (IMG_0396)
                    goldSilverSection
                        .padding(.horizontal, 16)
                    
                    // 7. Dark "Did you know?" Banner (IMG_0396)
                    didYouKnowBanner
                        .padding(.top, 18)
                    
                    // 8. Insurance (IMG_0396)
                    insuranceSection
                        .padding(.horizontal, 16)
                        .padding(.top, 18)
                    
                    sectionDivider
                    
                    // 9. Mutual Funds (IMG_0397)
                    mutualFundsSection
                        .padding(.horizontal, 16)
                    
                    sectionDivider
                    
                    // 10. Deposits & Savings (IMG_0397)
                    depositsAndSavingsSection
                        .padding(.horizontal, 16)
                    
                    sectionDivider
                    
                    // 11. Travel & Transit (IMG_0397)
                    travelAndTransitSection
                        .padding(.horizontal, 16)
                    
                    sectionDivider
                    
                    // 12. New Credit Card (IMG_0398)
                    newCreditCardSection
                        .padding(.horizontal, 16)
                    
                    sectionDivider
                    
                    // 13. Offers & Rewards (IMG_0398)
                    offersAndRewardsSection
                        .padding(.horizontal, 16)
                    
                    sectionDivider
                    
                    // 14. PhonePe Invest Stocks Carousel (IMG_0398)
                    phonePeInvestSection
                        .padding(.top, 4)
                    
                    sectionDivider
                    
                    // 15. MY QR Card + UPI Lite Activate Row (IMG_0399)
                    myQRSection
                        .padding(.horizontal, 20)
                        .padding(.top, 18)
                    
                    sectionDivider
                    
                    upiLiteRow
                        .padding(.horizontal, 18)
                        .padding(.bottom, 108) // Clearance for bottom tab bar
                }
                .frame(maxWidth: .infinity)
            }
            .ignoresSafeArea(edges: .top)
            
            // Sticky Bottom Navigation Bar with Center QR FAB
            bottomNavigationBar
        }
        .sheet(isPresented: $showShareSheet) {
            ShareLink(item: "Pay me on PhonePe via UPI ID: \(upiID)") {
                VStack(spacing: 14) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 56))
                        .foregroundColor(phonePePurpleBright)
                    Text("Share My QR & UPI ID")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(textPrimary)
                    Text(upiID)
                        .font(.system(size: 14.5))
                        .foregroundColor(textSecondary)
                }
                .padding(24)
            }
            .presentationDetents([.height(230)])
            .presentationCornerRadius(24)
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Hero Banner (IMG_0395.jpg)
    private var heroBannerSection: some View {
        ZStack(alignment: .top) {
            LinearGradient(
                colors: [heroPlumTop, heroPlumBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // Bottom Road Strip + City Skyline Silhouette
            VStack(spacing: 0) {
                Spacer()
                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(0..<18, id: \.self) { i in
                        Rectangle()
                            .fill(Color.black.opacity(0.22))
                            .frame(width: 16, height: CGFloat([24, 42, 30, 56, 38, 22, 48, 34, 60, 28, 44, 32, 50, 26, 40, 54, 36, 28][i]))
                    }
                }
                Rectangle()
                    .fill(Color(red: 0.28, green: 0.26, blue: 0.29))
                    .frame(height: 46)
                    .overlay(
                        HStack {
                            Spacer()
                            Text("*T&C Apply | BN/2341")
                                .font(.system(size: 10, weight: .regular))
                                .foregroundColor(.white.opacity(0.65))
                                .padding(.trailing, 18)
                                .padding(.bottom, 8)
                        },
                        alignment: .bottomTrailing
                    )
            }
            
            // Left Blue Scooter Visual
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.22))
                        .frame(width: 96, height: 96)
                    Image(systemName: "scooter")
                        .font(.system(size: 56, weight: .medium))
                        .foregroundColor(Color(red: 0.14, green: 0.62, blue: 0.96))
                }
                .padding(.leading, 22)
                .padding(.top, 148)
                Spacer()
            }
            
            // Foreground Top Controls + Policy Text
            VStack(spacing: 0) {
                HStack {
                    // Profile Avatar + QR mini badge
                    ZStack(alignment: .bottomTrailing) {
                        if UIImage(named: "profile_avatar") != nil {
                            Image("profile_avatar")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 34, height: 34)
                                .clipShape(Circle())
                        } else {
                            Circle()
                                .fill(Color.white.opacity(0.24))
                                .frame(width: 34, height: 34)
                                .overlay(
                                    Text("A")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(.white)
                                )
                        }
                        Circle()
                            .fill(Color.white)
                            .frame(width: 15, height: 15)
                            .overlay(
                                Image(systemName: "qrcode")
                                    .font(.system(size: 8.5, weight: .bold))
                                    .foregroundColor(textPrimary)
                            )
                            .offset(x: 3, y: 2)
                    }
                    .onTapGesture {
                        triggerAlert(title: "Profile", message: "Viewing your PhonePe account and linked UPI IDs.")
                    }
                    
                    Spacer()
                    
                    Button {
                        triggerAlert(title: "Help & Support", message: "Need help with payments, policies, or orders?")
                    } label: {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundColor(.white)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 18)
                .padding(.top, 52)
                
                Text("Your Bike Policy is Due for Renewal")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.95))
                    .padding(.top, 20)
                
                Text("OD14G4586")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                    .tracking(0.6)
                    .padding(.top, 6)
                
                Button {
                    triggerAlert(title: "Renew Bike Policy", message: "Fetching renewal quotes for OD15G5786.")
                } label: {
                    HStack(spacing: 8) {
                        Text("Buy now")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 24, height: 24)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundColor(heroPlumTop)
                        }
                    }
                }
                .buttonStyle(.plain)
                .padding(.top, 14)
                
                Spacer()
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 292)
        .clipped()
    }
    
    // MARK: - 2. Money Transfers (IMG_0395.jpg)
    private var moneyTransfersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Money Transfers")
                    .font(.system(size: 17.5, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    triggerAlert(title: "Refer & Earn ₹200", message: "Invite friends to PhonePe and earn ₹200 cashback on their first UPI payment.")
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "indianrupeesign.circle.fill")
                            .font(.system(size: 13))
                            .foregroundColor(offerOrange)
                        Text("Refer → ₹200")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(Color(red: 0.62, green: 0.34, blue: 0.08))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color(red: 0.99, green: 0.95, blue: 0.89))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            
            HStack(alignment: .top, spacing: 8) {
                moneyTransferItem(icon: "phone.fill", title: "To Mobile\nNumber", badgeText: nil, showGreenDot: true)
                moneyTransferItem(icon: "building.columns.fill", title: "To Bank &\nSelf A/c", badgeText: nil, showGreenDot: false)
                moneyTransferItem(icon: "wallet.bifold.fill", title: "PhonePe\nWallet", badgeText: "Offer", showGreenDot: false)
                moneyTransferItem(icon: "indianrupeesign.square.fill", title: "Check\nBalance", badgeText: nil, showGreenDot: false)
            }
        }
    }
    
    private func moneyTransferItem(icon: String, title: String, badgeText: String?, showGreenDot: Bool) -> some View {
        Button {
            triggerAlert(title: title.replacingOccurrences(of: "\n", with: " "), message: "Opening \(title.replacingOccurrences(of: "\n", with: " ")).")
        } label: {
            VStack(spacing: 10) {
                ZStack(alignment: .top) {
                    Circle()
                        .fill(phonePePurpleBright)
                        .frame(width: 56, height: 56)
                        .overlay(
                            Image(systemName: icon)
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(.white)
                        )
                    
                    if let badge = badgeText {
                        Text(badge)
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(offerOrange)
                            .clipShape(Capsule())
                            .offset(y: -8)
                    }
                    
                    if showGreenDot {
                        Circle()
                            .fill(positiveGreen)
                            .frame(width: 11, height: 11)
                            .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                            .offset(x: 20, y: 2)
                    }
                }
                
                Text(title)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(1.5)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 3. Horizontal Promo Pills (IMG_0395.jpg)
    private var promoPillsCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                promoPillCard(icon: "creditcard.fill", iconColor: investBlue, title: "Free HDFC Credit Card")
                promoPillCard(icon: "cross.case.fill", iconColor: .red, title: "Health Insurance at 25%* Off")
            }
            .padding(.horizontal, 16)
        }
    }
    
    private func promoPillCard(icon: String, iconColor: Color, title: String) -> some View {
        Button {
            triggerAlert(title: title, message: "Explore offer details and eligibility.")
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(iconColor)
                Text(title)
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundColor(textPrimary)
            }
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(softCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.gray.opacity(0.18), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 4. Recharge & Bills (IMG_0395.jpg)
    private var rechargeAndBillsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Recharge & Bills")
            
            HStack(alignment: .top, spacing: 10) {
                serviceTile(icon: "iphone", iconColor: offerOrange, title: "Mobile\nRecharge")
                serviceTile(icon: "house.fill", iconColor: .red, title: "Rent via\nCredit Card")
                serviceTile(icon: "lightbulb.fill", iconColor: .orange, title: "Electricity\nBill")
                serviceTile(icon: "calendar.badge.clock", iconColor: investBlue, title: "Loan\nRepayment")
            }
            
            wideActionBanner(text: "Recharge your FASTag", highlight: nil, icon: "car.fill", iconColor: .teal, moreTitle: "More")
        }
    }
    
    // MARK: - 5. Loans (IMG_0396.PNG)
    private var loansSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Loans")
            
            HStack(alignment: .top, spacing: 10) {
                serviceTile(icon: "person.fill", iconColor: phonePePurpleBright, title: "Personal\nLoan")
                serviceTile(icon: "chart.bar.fill", iconColor: .teal, title: "Mutual\nFunds Loan")
                serviceTile(icon: "circle.hexagongrid.fill", iconColor: .orange, title: "Gold\nLoan")
                serviceTile(icon: "gauge.with.needle", iconColor: .blue, title: "Credit\nScore", bottomBadge: "Latest")
            }
            
            wideActionBanner(text: "Get loan of up to ", highlight: "₹10 Lakh", icon: "bag.fill", iconColor: .brown, moreTitle: "More")
        }
    }
    
    // MARK: - 6. Gold, Silver & Platinum (IMG_0396.PNG)
    private var goldSilverSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Gold, Silver & Platinum")
            
            HStack(alignment: .top, spacing: 10) {
                serviceTile(icon: "cylinder.fill", iconColor: .orange, title: "Daily Gold\nwith ₹10")
                serviceTile(icon: "rectangle.fill", iconColor: .yellow, title: "Buy\nGold", centerText: "24K")
                serviceTile(icon: "cylinder.fill", iconColor: .gray, title: "Daily Silver\nwith ₹10")
                serviceTile(icon: "seal.fill", iconColor: Color(red: 0.48, green: 0.60, blue: 0.72), title: "Buy Silver")
            }
            
            wideActionBanner(text: "Start Gold savings in 10 secs", highlight: nil, icon: "dollarsign.circle.fill", iconColor: .orange, moreTitle: "More")
        }
    }
    
    // MARK: - 7. Dark "Did you know?" Banner (IMG_0396.PNG)
    private var didYouKnowBanner: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Did you know?")
                    .font(.system(size: 13.5))
                    .foregroundColor(.white.opacity(0.8))
                HStack(spacing: 10) {
                    Text("Bike policy prevents ₹2000* fines")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 24, height: 24)
                        .overlay(
                            Image(systemName: "arrow.right")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(textPrimary)
                        )
                }
            }
            
            Spacer()
            
            Image(systemName: "scooter")
                .font(.system(size: 46))
                .foregroundColor(.yellow)
        }
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity)
        .frame(height: 88)
        .background(Color(red: 0.10, green: 0.10, blue: 0.12))
    }
    
    // MARK: - 8. Insurance (IMG_0396.PNG)
    private var insuranceSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Insurance")
            
            HStack(alignment: .top, spacing: 10) {
                serviceTile(icon: "scooter", iconColor: phonePePurpleBright, title: "Bike")
                serviceTile(icon: "car.fill", iconColor: investBlue, title: "Car")
                serviceTile(icon: "cross.case.fill", iconColor: .red, title: "Health", topBadge: "25% Off *")
                serviceTile(icon: "umbrella.fill", iconColor: .teal, title: "Life")
            }
            
            wideActionBanner(text: "OD14G4586 - Renew now", highlight: nil, icon: "scooter", iconColor: phonePePurpleBright, moreTitle: "More")
        }
    }
    
    // MARK: - 9. Mutual Funds (IMG_0397.PNG)
    private var mutualFundsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Mutual Funds")
            
            HStack(alignment: .top, spacing: 10) {
                serviceTile(icon: "calendar", iconColor: investBlue, title: "Best SIP\nFunds")
                serviceTile(icon: "arrow.up.right.circle.fill", iconColor: .teal, title: "High Growth\nFunds")
                serviceTile(icon: "bag.fill", iconColor: positiveGreen, title: "Top New\nfunds")
                serviceTile(icon: "banknote.fill", iconColor: .pink, title: "Daily SIP\nwith ₹10")
            }
            
            wideActionBanner(text: "Start a SIP in 5 seconds", highlight: nil, icon: "chart.bar.fill", iconColor: phonePePurpleBright, moreTitle: "More")
        }
    }
    
    // MARK: - 10. Deposits & Savings (IMG_0397.PNG)
    private var depositsAndSavingsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Deposits & Savings")
            
            HStack(alignment: .top, spacing: 10) {
                serviceTile(icon: "archivebox.fill", iconColor: investBlue, title: "FD")
                serviceTile(icon: "cylinder.fill", iconColor: .teal, title: "Daily\nDeposit")
                serviceTile(icon: "calendar.badge.plus", iconColor: positiveGreen, title: "Monthly\nRD", topBadge: "New")
                serviceTile(icon: "person.crop.rectangle.fill", iconColor: .blue, title: "Tatkal NPS\nAccount")
            }
            
            wideActionBanner(text: "7-day FD trial pack: Earn 4%*", highlight: nil, icon: "banknote.fill", iconColor: .teal, moreTitle: "More")
        }
    }
    
    // MARK: - 11. Travel & Transit (IMG_0397.PNG)
    private var travelAndTransitSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Travel & Transit")
            
            HStack(alignment: .top, spacing: 10) {
                serviceTile(icon: "airplane", iconColor: investBlue, title: "Flight", topBadge: "Sale")
                serviceTile(icon: "bus.fill", iconColor: .red, title: "Bus")
                serviceTile(icon: "tram.fill", iconColor: .blue, title: "Train")
                serviceTile(icon: "building.2.fill", iconColor: .orange, title: "Hotel")
            }
            
            wideActionBanner(text: "Flat 12% Off* On Flights", highlight: nil, icon: "airplane", iconColor: investBlue, moreTitle: "More")
        }
    }
    
    // MARK: - 12. New Credit Card (IMG_0398.PNG)
    private var newCreditCardSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("New Credit Card")
            
            HStack(alignment: .top, spacing: 12) {
                creditCardTile(title: "PhonePe\nHDFC card", bg: .black, accent: .red, tag: "FREE")
                creditCardTile(title: "PhonePe\nSBI card", bg: Color(red: 0.00, green: 0.14, blue: 0.24), accent: .cyan, tag: nil)
                creditCardTile(title: "Credit Builder\nCard", bg: phonePePurple, accent: .orange, tag: nil)
                creditCardTile(title: "Axis\nCredit Card", bg: Color(red: 0.56, green: 0.04, blue: 0.22), accent: .white, tag: nil)
            }
        }
    }
    
    private func creditCardTile(title: String, bg: Color, accent: Color, tag: String?) -> some View {
        Button {
            triggerAlert(title: title.replacingOccurrences(of: "\n", with: " "), message: "Check eligibility and apply online.")
        } label: {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(bg)
                        .frame(width: 62, height: 84)
                        .overlay(
                            VStack {
                                Image(systemName: "creditcard.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(accent)
                                Spacer()
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.orange.opacity(0.85))
                                    .frame(width: 14, height: 10)
                            }
                                .padding(10)
                        )
                    
                    if let tag = tag {
                        Text(tag)
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 2)
                            .background(positiveGreen)
                            .rotationEffect(.degrees(-24))
                            .offset(y: 12)
                    }
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(1.5)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 13. Offers & Rewards (IMG_0398.PNG)
    private var offersAndRewardsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Offers & Rewards")
            
            HStack(alignment: .top, spacing: 10) {
                serviceTile(icon: "gift.fill", iconColor: phonePePurpleBright, title: "Offer\nZone")
                serviceTile(icon: "ticket.fill", iconColor: Color(red: 0.62, green: 0.44, blue: 0.96), title: "Brand\nVouchers")
                serviceTile(icon: "star.fill", iconColor: .orange, title: "Most\nPopular")
                serviceTile(icon: "applelogo", iconColor: investBlue, title: "Apple\nStore")
            }
            
            wideActionBanner(text: "Find the best offers for you", highlight: nil, icon: "seal.fill", iconColor: .teal, moreTitle: "More")
        }
    }
    
    // MARK: - 14. PhonePe Invest Stocks Carousel (IMG_0398.PNG)
    private var phonePeInvestSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Looking for stocks or ETFs? Find both on")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(textPrimary)
                Text("PhonePe Invest")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(investBlue)
            }
            .padding(.horizontal, 16)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    stockCard(initial: "S", name: "State Bank of India", price: "1,083.00", badgeColor: Color(red: 0.14, green: 0.08, blue: 0.42), points: [0.2, 0.7, 0.15, 0.4, 0.25, 0.3, 0.45, 0.1, 0.6, 0.2])
                    stockCard(initial: "E", name: "Eternal Ltd.", price: "401.40", badgeColor: .black, points: [0.2, 0.1, 0.05, 0.15, 0.25, 0.4, 0.55, 0.5, 0.65, 0.8])
                }
                .padding(.horizontal, 16)
            }
            
            Button {
                triggerAlert(title: "PhonePe Invest", message: "Explore stocks, ETFs, and mutual funds.")
            } label: {
                HStack(spacing: 6) {
                    Text("Explore PhonePe Invest")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(phonePePurpleBright)
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 17))
                        .foregroundColor(phonePePurpleBright)
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.top, 4)
        }
    }
    
    private func stockCard(initial: String, name: String, price: String, badgeColor: Color, points: [CGFloat]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Circle()
                .fill(badgeColor)
                .frame(width: 40, height: 40)
                .overlay(
                    Text(initial)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                )
            
            Text(name)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(textPrimary)
                .lineLimit(1)
            
            Text(price)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(textPrimary)
            
            Text("Previous closing price")
                .font(.system(size: 12))
                .foregroundColor(textSecondary)
            
            // Mini Green Sparkline Chart
            SparklineView(points: points, color: positiveGreen)
                .frame(height: 52)
                .padding(.top, 2)
        }
        .padding(14)
        .frame(width: 178)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.gray.opacity(0.18), lineWidth: 1)
        )
    }
    
    // MARK: - 15. MY QR Card (IMG_0399.PNG)
    private var myQRSection: some View {
        VStack(spacing: 16) {
            VStack(spacing: 18) {
                // Bank Name Row
                HStack(spacing: 8) {
                    Circle()
                        .fill(investBlue)
                        .frame(width: 24, height: 24)
                        .overlay(
                            Image(systemName: "star.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.orange)
                        )
                    Text(bankLabel)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(textPrimary)
                }
                
                // Real Generated QR Code + Center "पे" Badge
                ZStack {
                    Image(uiImage: generateQRCode(from: "upi://pay?pa=\(upiID)&pn=Abhisek%20Prusty&cu=INR"))
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 236, height: 236)
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 58, height: 58)
                    Circle()
                        .fill(textPrimary)
                        .frame(width: 50, height: 50)
                        .overlay(
                            Text("पे")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.white)
                        )
                }
                
                // UPI ID + Copy Icon
                HStack(spacing: 8) {
                    Text("UPI ID: \(upiID)")
                        .font(.system(size: 14.5))
                        .foregroundColor(textSecondary)
                    
                    Button {
                        UIPasteboard.general.string = upiID
                        triggerAlert(title: "UPI ID Copied", message: "\(upiID) copied to your clipboard.")
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 15))
                            .foregroundColor(textSecondary)
                    }
                    .buttonStyle(.plain)
                }
                
                // Download & Share Buttons
                HStack(spacing: 12) {
                    Button {
                        triggerAlert(title: "QR Downloaded", message: "Saved your PhonePe QR code to Photos.")
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.down.circle")
                                .font(.system(size: 15))
                            Text("Download")
                                .font(.system(size: 14.5, weight: .medium))
                        }
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 20)
                        .frame(height: 40)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.gray.opacity(0.32), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        showShareSheet = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 15))
                            Text("Share")
                                .font(.system(size: 14.5, weight: .medium))
                        }
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 22)
                        .frame(height: 40)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.gray.opacity(0.32), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 4)
            
            // Pagination Dots
            HStack(spacing: 6) {
                ForEach(0..<4, id: \.self) { idx in
                    Capsule()
                        .fill(selectedQRPage == idx ? textPrimary : Color.gray.opacity(0.35))
                        .frame(width: selectedQRPage == idx ? 16 : 6, height: 6)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedQRPage = idx
                            }
                        }
                }
            }
        }
    }
    
    // MARK: - 16. UPI Lite Activate Row (IMG_0399.PNG)
    private var upiLiteRow: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.teal.opacity(0.18))
                    .frame(width: 44, height: 44)
                Image(systemName: "bolt.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.orange)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("UPI Lite")
                    .font(.system(size: 16.5, weight: .semibold))
                    .foregroundColor(textPrimary)
                Text(isUPILiteActive ? "Active • Ready for PIN-free pay" : "Pay PIN-free")
                    .font(.system(size: 13.5))
                    .foregroundColor(textSecondary)
            }
            
            Spacer()
            
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isUPILiteActive.toggle()
                }
                triggerAlert(
                    title: isUPILiteActive ? "UPI Lite Activated" : "UPI Lite Deactivated",
                    message: isUPILiteActive
                    ? "Enjoy instant, PIN-free payments directly from your device balance."
                    : "UPI Lite has been turned off."
                )
            } label: {
                Text(isUPILiteActive ? "Active ✓" : "Activate")
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(isUPILiteActive ? positiveGreen : phonePePurpleBright)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 10)
    }
    
    // MARK: - 17. Sticky Bottom Navigation Bar
    private var bottomNavigationBar: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                tabButton(.home, icon: "house.fill")
                tabButton(.search, icon: "magnifyingglass")
                
                // Center Spacer for Floating QR Button
                Spacer().frame(width: 72)
                
                tabButton(.alerts, icon: "bell")
                tabButton(.history, icon: "clock")
            }
            .padding(.top, 10)
            .padding(.bottom, 22)
            .background(
                Color.white
                    .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: -3)
                    .ignoresSafeArea(edges: .bottom)
            )
            
            // Center Floating Purple QR Button
            Button {
                triggerAlert(title: "Scan & Pay", message: "Opening QR code camera scanner.")
            } label: {
                ZStack {
                    Circle()
                        .fill(phonePePurpleBright)
                        .frame(width: 58, height: 58)
                        .shadow(color: phonePePurpleBright.opacity(0.35), radius: 8, x: 0, y: 4)
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .offset(y: -20)
        }
    }
    
    private func tabButton(_ tab: HomeTab, icon: String) -> some View {
        let isSelected = (selectedTab == tab)
        return Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: isSelected ? .bold : .regular))
                Text(tab.rawValue)
                    .font(.system(size: 11.5, weight: isSelected ? .semibold : .regular))
            }
            .foregroundColor(isSelected ? textPrimary : textSecondary)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Reusable Components
    private var sectionDivider: some View {
        Rectangle()
            .fill(dividerGray)
            .frame(height: 8)
            .padding(.vertical, 18)
    }
    
    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 17.5, weight: .bold))
            .foregroundColor(textPrimary)
    }
    
    private func serviceTile(
        icon: String,
        iconColor: Color,
        title: String,
        topBadge: String? = nil,
        bottomBadge: String? = nil,
        centerText: String? = nil
    ) -> some View {
        Button {
            triggerAlert(title: title.replacingOccurrences(of: "\n", with: " "), message: "Opening \(title.replacingOccurrences(of: "\n", with: " ")).")
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(softCardBg)
                        .frame(height: 52)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(Color.gray.opacity(0.14), lineWidth: 1)
                        )
                    
                    if let text = centerText {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(iconColor)
                            .frame(width: 34, height: 24)
                            .overlay(
                                Text(text)
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(.white)
                            )
                    } else {
                        Image(systemName: icon)
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(iconColor)
                    }
                    
                    if let badge = topBadge {
                        Text(badge)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(badgeMaroon)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                            .offset(x: -14, y: -24)
                    }
                    
                    if let badge = bottomBadge {
                        Text(badge)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1.5)
                            .background(Color.yellow)
                            .clipShape(Capsule())
                            .offset(y: 18)
                    }
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(1.5)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
    
    private func wideActionBanner(text: String, highlight: String?, icon: String, iconColor: Color, moreTitle: String) -> some View {
        HStack(spacing: 10) {
            Button {
                triggerAlert(title: text + (highlight ?? ""), message: "Viewing details and available options.")
            } label: {
                HStack {
                    if let highlight = highlight {
                        (Text(text).foregroundColor(textPrimary) + Text(highlight).foregroundColor(positiveGreen).bold())
                            .font(.system(size: 14, weight: .medium))
                    } else {
                        Text(text)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(textPrimary)
                    }
                    Spacer()
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(iconColor)
                }
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(softCardBg)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.gray.opacity(0.14), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            
            Button {
                triggerAlert(title: "View All", message: "Showing more options in this category.")
            } label: {
                HStack(spacing: 4) {
                    Text(moreTitle)
                        .font(.system(size: 13.5, weight: .bold))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(phonePePurpleBright)
                .frame(width: 82, height: 44)
                .background(softCardBg)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.gray.opacity(0.14), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - CoreImage QR Generator
    private func generateQRCode(from string: String) -> UIImage {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        
        if let outputImage = filter.outputImage,
           let cgImage = context.createCGImage(outputImage, from: outputImage.extent) {
            return UIImage(cgImage: cgImage)
        }
        return UIImage(systemName: "qrcode") ?? UIImage()
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Mini Sparkline Graph for PhonePe Invest Cards
private struct SparklineView: View {
    let points: [CGFloat]
    let color: Color
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let stepX = w / CGFloat(max(points.count - 1, 1))
            
            ZStack {
                Path { path in
                    guard let first = points.first else { return }
                    path.move(to: CGPoint(x: 0, y: h * (1 - first)))
                    for i in 1..<points.count {
                        path.addLine(to: CGPoint(x: CGFloat(i) * stepX, y: h * (1 - points[i])))
                    }
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.addLine(to: CGPoint(x: 0, y: h))
                    path.closeSubpath()
                }
                .fill(LinearGradient(colors: [color.opacity(0.28), color.opacity(0.0)], startPoint: .top, endPoint: .bottom))
                
                Path { path in
                    guard let first = points.first else { return }
                    path.move(to: CGPoint(x: 0, y: h * (1 - first)))
                    for i in 1..<points.count {
                        path.addLine(to: CGPoint(x: CGFloat(i) * stepX, y: h * (1 - points[i])))
                    }
                }
                .stroke(color, lineWidth: 1.8)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    PhoneUPIHomeView()
}
