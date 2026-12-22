//
//  GPayYouView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI
import UIKit

// MARK: - Main Single-Page View
struct PayUpiYouView: View {
    @State private var selectedTab: GPayTab = .you
    @State private var showQRCodeSheet: Bool = false
    @State private var showMenuSheet: Bool = false
    @State private var showLanguageSheet: Bool = false
    @State private var selectedLanguage: String = "English"
    @State private var upiReceiveAllowed: Bool = false
    @State private var showCopiedToast: Bool = false
    
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // User Details (matched verbatim to FirstSection_3.PNG)
    private let userName = "Abhisek Prusty"
    private let upiID = "abhisekprusty555-3@okicici"
    private let phoneNumber = "9934522134"
    
    private let languages = ["English", "हिन्दी (Hindi)", "ଓଡ଼ିଆ (Odia)", "বাংলা (Bengali)", "தமிழ் (Tamil)", "తెలుగు (Telugu)"]
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let softCardBg = Color(red: 0.96, green: 0.98, blue: 1.00)
    private let rewardsBg = Color(red: 1.00, green: 0.95, blue: 0.86)
    private let rewardsText = Color(red: 0.49, green: 0.30, blue: 0.04)
    private let referBg = Color(red: 0.87, green: 0.97, blue: 0.99)
    private let referText = Color(red: 0.02, green: 0.35, blue: 0.45)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            // Main Single-Page Scrollable Content
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // --- SECTION 1: Scenic Header + Profile Info ---
                    topProfileHeader
                    
                    // --- Rewards Earned & Refer a Friend Pills ---
                    rewardsAndReferralRow
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    
                    // --- Receive Money Banner Card ---
                    receiveMoneyCard
                        .padding(.horizontal, 20)
                        .padding(.top, 18)
                    
                    // --- Set up payment methods 1/3 Card ---
                    paymentMethodsCard
                        .padding(.horizontal, 20)
                        .padding(.top, 18)
                    
                    // --- SECTION 2: Menu & Settings List ---
                    menuListSection
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .padding(.bottom, 110) // Clearance for Bottom Tab Bar
                }
            }
            .ignoresSafeArea(edges: .top)
            
            // Bottom Tab Bar (Home / Money / You)
            bottomTabBar
            
            // Copied UPI ID Toast
            if showCopiedToast {
                VStack {
                    Spacer()
                    Text("UPI ID copied to clipboard")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(textPrimary.opacity(0.92))
                        .clipShape(Capsule())
                        .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $showQRCodeSheet) {
            qrCodeSheet
                .presentationDetents([.medium])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Account Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Copy UPI ID") { copyUPIID() }
            Button("Show QR code") { showQRCodeSheet = true }
            Button("Settings") {
                triggerAlert(title: "Settings", message: "Manage privacy, notifications, and app lock.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Select Language", isPresented: $showLanguageSheet, titleVisibility: .visible) {
            ForEach(languages, id: \.self) { lang in
                Button(lang) {
                    selectedLanguage = lang.components(separatedBy: " ").first ?? lang
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Scenic Header + User Profile Info
    private var topProfileHeader: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top Pastel Yellow/Green Hills Banner
            ZStack(alignment: .bottomLeading) {
                LinearGradient(
                    colors: [
                        Color(red: 0.99, green: 0.96, blue: 0.88),
                        Color(red: 0.95, green: 0.99, blue: 0.93)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .frame(height: 165)
                
                // Soft decorative sun & hills
                Circle()
                    .fill(Color(red: 1.00, green: 0.92, blue: 0.68).opacity(0.65))
                    .frame(width: 90, height: 90)
                    .offset(x: 215, y: -32)
                
                HStack {
                    Spacer()
                    Image(systemName: "tree.fill")
                        .font(.system(size: 38))
                        .foregroundColor(Color(red: 0.68, green: 0.84, blue: 0.56).opacity(0.85))
                        .padding(.trailing, 20)
                        .padding(.bottom, 10)
                }
                .frame(height: 165)
                
                // 3-Dots Menu (Top Right)
                VStack {
                    HStack {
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
                    .padding(.top, 52)
                    .padding(.trailing, 10)
                    
                    Spacer()
                    
                    // Name
                    HStack {
                        Text(userName)
                            .font(.system(size: 28, weight: .regular))
                            .foregroundColor(textPrimary)
                        Spacer()
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 14)
                }
                .frame(height: 165)
            }
            
            // UPI ID + Phone + Profile Avatar with QR Badge
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 10) {
                    Button {
                        copyUPIID()
                    } label: {
                        Text("UPI ID: \(upiID)")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .buttonStyle(.plain)
                    
                    Text(phoneNumber)
                        .font(.system(size: 15.5, weight: .regular))
                        .foregroundColor(textPrimary)
                }
                
                Spacer()
                
                // Circular Profile Photo + Overlapping QR Badge
                Button {
                    showQRCodeSheet = true
                } label: {
                    ZStack(alignment: .bottomTrailing) {
                        profileAvatarView(size: 74)
                        
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 30, height: 30)
                                .shadow(color: .black.opacity(0.14), radius: 4, x: 0, y: 2)
                            
                            Image(systemName: "qrcode")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(textPrimary)
                        }
                        .offset(x: 2, y: 2)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)
            .padding(.bottom, 6)
            .background(
                LinearGradient(
                    colors: [Color(red: 0.94, green: 0.98, blue: 0.93), .white],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
    
    // MARK: - 2. Rewards Earned & Refer a Friend Pills
    private var rewardsAndReferralRow: some View {
        HStack(spacing: 12) {
            // ₹193 Rewards earned
            Button {
                triggerAlert(title: "Rewards Earned", message: "You have earned ₹193 in cashback and scratch cards.")
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 20))
                        .foregroundColor(rewardsText)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("₹193")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(rewardsText)
                        Text("Rewards earned")
                            .font(.system(size: 12.5))
                            .foregroundColor(rewardsText.opacity(0.9))
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .frame(height: 66)
                .background(rewardsBg)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            
            // Get ₹301 Refer a friend
            Button {
                triggerAlert(title: "Refer a Friend", message: "Invite friends to Google Pay and earn up to ₹301.")
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 19))
                        .foregroundColor(referText)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Get ₹301")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(referText)
                        Text("Refer a friend")
                            .font(.system(size: 12.5))
                            .foregroundColor(referText.opacity(0.9))
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .frame(height: 66)
                .background(referBg)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 3. Receive Money Banner Card
    private var receiveMoneyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 16) {
                ZStack(alignment: .bottomTrailing) {
                    Image(systemName: "iphone")
                        .font(.system(size: 38, weight: .regular))
                        .foregroundColor(Color.gray.opacity(0.65))
                    
                    Image(systemName: upiReceiveAllowed ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(upiReceiveAllowed ? .green : Color(red: 0.90, green: 0.22, blue: 0.21))
                        .background(Circle().fill(Color.white).padding(2))
                        .offset(x: 6, y: 2)
                }
                .frame(width: 48, height: 48)
                
                Text(upiReceiveAllowed
                     ? "You can now receive money on Google Pay from any UPI app"
                     : "Receive money on Google Pay from any UPI app")
                .font(.system(size: 15.5, weight: .medium))
                .foregroundColor(textPrimary)
                .lineSpacing(3)
            }
            
            if !upiReceiveAllowed {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        upiReceiveAllowed = true
                    }
                } label: {
                    Text("Allow")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(linkBlue)
                }
                .buttonStyle(.plain)
                .padding(.leading, 64)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(softCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    // MARK: - 4. Set up payment methods 1/3 Card
    private var paymentMethodsCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Set up payment methods 1/3")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(linkBlue)
            }
            
            HStack(alignment: .top, spacing: 8) {
                // Bank account (3 accounts)
                Button {
                    triggerAlert(title: "Bank Account", message: "3 bank accounts linked via UPI.")
                } label: {
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(Color.clear)
                                .frame(width: 62, height: 62)
                            
                            Image(systemName: "building.columns.fill")
                                .font(.system(size: 25))
                                .foregroundColor(linkBlue)
                        }
                        
                        VStack(spacing: 2) {
                            Text("Bank account")
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundColor(textPrimary)
                                .multilineTextAlignment(.center)
                            Text("3 accounts")
                                .font(.system(size: 12))
                                .foregroundColor(textSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                
                // RuPay credit card
                dashedPaymentMethodItem(
                    icon: "creditcard.fill",
                    title: "RuPay credit\ncard",
                    subtitle: "Pay with UPI"
                ) {
                    triggerAlert(title: "RuPay Credit Card", message: "Link your RuPay credit card to pay via UPI.")
                }
                
                // UPI Lite
                dashedPaymentMethodItem(
                    icon: "bolt.fill",
                    title: "UPI Lite",
                    subtitle: "Pay PIN-free"
                ) {
                    triggerAlert(title: "UPI Lite", message: "Activate UPI Lite for fast PIN-free payments.")
                }
            }
        }
        .padding(18)
        .background(softCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    private func dashedPaymentMethodItem(icon: String, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                        .foregroundColor(Color.gray.opacity(0.45))
                        .frame(width: 62, height: 62)
                    
                    Circle()
                        .fill(Color(red: 0.87, green: 0.92, blue: 1.00))
                        .frame(width: 48, height: 48)
                        .overlay(
                            Image(systemName: icon)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(primaryBlue)
                        )
                        .frame(width: 62, height: 62)
                    
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(linkBlue)
                        .background(Circle().fill(Color.white).padding(2))
                        .offset(x: 2, y: 2)
                }
                
                VStack(spacing: 2) {
                    Text(title)
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .multilineTextAlignment(.center)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(textSecondary)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 5. Menu & Settings List (Section 2)
    private var menuListSection: some View {
        VStack(spacing: 24) {
            menuRow(icon: "qrcode", title: "Your QR code", subtitle: "Use to receive money from any UPI app") {
                showQRCodeSheet = true
            }
            
            menuRow(icon: "arrow.triangle.2.circlepath", title: "Autopay", subtitle: "No pending requests") {
                triggerAlert(title: "Autopay", message: "You have no pending autopay requests.")
            }
            
            menuRow(icon: "heart.fill", title: "Set up pocket money", subtitle: "Help your family pay without a bank account") {
                triggerAlert(title: "Pocket Money", message: "Set a monthly spend limit for family members.")
            }
            
            menuRow(icon: "gearshape.fill", title: "Settings", subtitle: nil) {
                triggerAlert(title: "Settings", message: "Open Google Pay app settings.")
            }
            
            menuRow(icon: "person.crop.circle", title: "Manage Google account", subtitle: nil) {
                triggerAlert(title: "Google Account", message: "Manage security, data, and privacy settings.")
            }
            
            menuRow(icon: "questionmark.circle", title: "Get help", subtitle: nil) {
                triggerAlert(title: "Get Help", message: "Browse FAQs or chat with support.")
            }
            
            menuRow(icon: "globe", title: "Language", subtitle: selectedLanguage) {
                showLanguageSheet = true
            }
        }
    }
    
    private func menuRow(icon: String, title: String, subtitle: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: subtitle != nil ? .top : .center, spacing: 18) {
                Image(systemName: icon)
                    .font(.system(size: 21, weight: .regular))
                    .foregroundColor(linkBlue)
                    .frame(width: 26)
                    .padding(.top, subtitle != nil ? 2 : 0)
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 13.5))
                            .foregroundColor(textSecondary)
                    }
                }
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 6. Bottom Tab Bar (Home / Money / You)
    private var bottomTabBar: some View {
        HStack {
            tabBarItem(tab: .home) {
                Image(systemName: "house")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(selectedTab == .home ? primaryBlue : textPrimary)
            }
            
            Spacer()
            
            tabBarItem(tab: .money) {
                Image(systemName: "indianrupeesign.circle")
                    .font(.system(size: 22))
                    .foregroundColor(selectedTab == .money ? primaryBlue : textPrimary)
            }
            
            Spacer()
            
            tabBarItem(tab: .you) {
                profileAvatarView(size: 26)
            }
        }
        .padding(.horizontal, 36)
        .padding(.top, 10)
        .padding(.bottom, 22)
        .background(Color(red: 0.94, green: 0.96, blue: 0.99).ignoresSafeArea(edges: .bottom))
    }
    
    private func tabBarItem<Icon: View>(tab: GPayTab, @ViewBuilder icon: () -> Icon) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(Color(red: 0.76, green: 0.88, blue: 0.99))
                            .frame(width: 60, height: 32)
                    }
                    icon()
                }
                .frame(height: 32)
                
                Text(tab.rawValue)
                    .font(.system(size: 12, weight: isSelected ? .bold : .medium))
                    .foregroundColor(textPrimary)
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Helpers
    @ViewBuilder
    private func profileAvatarView(size: CGFloat) -> some View {
        if UIImage(named: "user_profile") != nil {
            Image("user_profile")
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
        } else {
            ZStack {
                Circle()
                    .fill(Color(red: 0.20, green: 0.45, blue: 0.78))
                    .frame(width: size, height: size)
                Text("AP")
                    .font(.system(size: size * 0.36, weight: .bold))
                    .foregroundColor(.white)
            }
        }
    }
    
    private var qrCodeSheet: some View {
        VStack(spacing: 16) {
            Text(userName)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            Image(systemName: "qrcode")
                .resizable()
                .interpolation(.none)
                .scaledToFit()
                .frame(width: 170, height: 170)
                .foregroundColor(textPrimary)
                .padding(16)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
            
            Text("UPI ID: \(upiID)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(textSecondary)
            
            Button {
                copyUPIID()
                showQRCodeSheet = false
            } label: {
                Text("Copy UPI ID")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 28)
            
            Spacer()
        }
    }
    
    private func copyUPIID() {
        UIPasteboard.general.string = upiID
        withAnimation(.easeInOut(duration: 0.2)) {
            showCopiedToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeInOut(duration: 0.2)) {
                showCopiedToast = false
            }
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
    PayUpiYouView()
}
