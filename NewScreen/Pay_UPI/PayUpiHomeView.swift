//
//  GPayHomeView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Models
struct GPayContact: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let initials: String?
    let color: Color
    var imageName: String? = nil
    var isBrandText: Bool = false
    var brandText: String = ""
}

struct GPayServiceItem: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    var badgeText: String? = nil
    var isBrandCircle: Bool = false
    var brandColor: Color = .clear
    var brandLabel: String = ""
}

enum GPayTab: String, CaseIterable {
    case home = "Home"
    case money = "Money"
    case you = "You"
}

// MARK: - Main Single-Page View
struct PayUpiHomeView: View {
    // Search & Navigation State
    @State private var searchText: String = ""
    @State private var selectedTab: GPayTab = .home
    @State private var showMoreContacts: Bool = false
    @State private var showQRScannerSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var isSearchFocused: Bool
    
    // Design System Colors
    private let bgBlueTint = Color(red: 0.89, green: 0.94, blue: 1.00)
    private let actionTileBg = Color(red: 0.83, green: 0.89, blue: 1.00)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let pillBg = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let circleBg = Color(red: 0.93, green: 0.95, blue: 0.98)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let greenBadgeBg = Color(red: 0.77, green: 0.94, blue: 0.78)
    private let greenBadgeText = Color(red: 0.08, green: 0.42, blue: 0.15)
    private let sponsoredBg = Color(red: 1.00, green: 0.95, blue: 0.95)
    private let sponsoredMaroon = Color(red: 0.44, green: 0.17, blue: 0.21)
    
    // Contacts Data (Matched to FirstSection.PNG)
    private let primaryContacts: [GPayContact] = [
        GPayContact(name: "SHEKHAR\nCHAUHAN", initials: "S", color: Color(red: 0.36, green: 0.56, blue: 0.23)),
        GPayContact(name: "VISHAL\nKUMAR RA...", initials: "V", color: Color(red: 0.69, green: 0.24, blue: 0.06)),
        GPayContact(name: "VIMAL SO\nNARESH C...", initials: "V", color: Color(red: 0.02, green: 0.30, blue: 0.58)),
        GPayContact(name: "Suneel", initials: nil, color: .gray, imageName: "contact_suneel"),
        GPayContact(name: "anup kumar", initials: "a", color: Color(red: 0.49, green: 0.35, blue: 0.74)),
        GPayContact(name: "Dominos\nPizza", initials: "D", color: Color(red: 0.00, green: 0.47, blue: 0.52)),
        GPayContact(name: "Zomato", initials: nil, color: Color(red: 0.89, green: 0.13, blue: 0.24), isBrandText: true, brandText: "zomato")
    ]
    
    private let extraContacts: [GPayContact] = [
        GPayContact(name: "Rohan\nVerma", initials: "R", color: Color(red: 0.16, green: 0.45, blue: 0.78)),
        GPayContact(name: "Priya\nSharma", initials: "P", color: Color(red: 0.72, green: 0.20, blue: 0.42)),
        GPayContact(name: "Karan\nMehta", initials: "K", color: Color(red: 0.22, green: 0.58, blue: 0.48))
    ]
    
    private var displayedContacts: [GPayContact] {
        let base = showMoreContacts ? primaryContacts + extraContacts : primaryContacts
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return base
        }
        return base.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    // Bills & Recharges Data (Matched to SecondSection.PNG)
    private let billsItems: [GPayServiceItem] = [
        GPayServiceItem(title: "Airtel\nPrepaid", icon: "", isBrandCircle: true, brandColor: Color(red: 0.90, green: 0.00, blue: 0.00), brandLabel: "airtel"),
        GPayServiceItem(title: "Jio Prepaid", icon: "", isBrandCircle: true, brandColor: Color(red: 0.04, green: 0.31, blue: 0.65), brandLabel: "Jio"),
        GPayServiceItem(title: "Mobile\nrecharge", icon: "iphone"),
        GPayServiceItem(title: "DTH / Cable\nTV", icon: "tv"),
        GPayServiceItem(title: "Electricity", icon: "lightbulb"),
        GPayServiceItem(title: "FASTag\nrecharge", icon: "car.side.front.open"),
        GPayServiceItem(title: "Postpaid\nmobile", icon: "iphone"),
        GPayServiceItem(title: "Broadband /\nLandline", icon: "wifi.router")
    ]
    
    // Credit Cards & Loans Data
    private let creditItems: [GPayServiceItem] = [
        GPayServiceItem(title: "Flex credit\ncard", icon: "creditcard", badgeText: "15% back"),
        GPayServiceItem(title: "Personal\nloan", icon: "indianrupeesign.circle"),
        GPayServiceItem(title: "CIBIL score", icon: "gauge.with.needle")
    ]
    
    private let fourColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            // Main Single-Page Scrollable Content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // --- SECTION 1: Top Search Header + Scenic Banner ---
                    topHeaderAndBanner
                    
                    // --- Quick Actions 4-Column Row ---
                    quickActionsRow
                        .padding(.top, 20)
                        .padding(.horizontal, 16)
                    
                    // --- Horizontal Status Pills (Bank balance / Transactions / UPI Lite) ---
                    statusPillsCarousel
                        .padding(.top, 22)
                    
                    // --- Send Money Grid ---
                    sendMoneySection
                        .padding(.top, 26)
                        .padding(.horizontal, 16)
                    
                    // --- SECTION 2: Bills & Recharges ---
                    billsAndRechargesSection
                        .padding(.top, 30)
                        .padding(.horizontal, 16)
                    
                    // --- Credit Cards & Loans ---
                    creditCardsSection
                        .padding(.top, 30)
                        .padding(.horizontal, 16)
                    
                    // --- SECTION 3: Offers & Rewards ---
                    offersAndRewardsSection
                        .padding(.top, 30)
                        .padding(.horizontal, 16)
                    
                    // --- Sponsored Apple Card (iPhone 18 Pro) ---
                    sponsoredCard
                        .padding(.top, 26)
                        .padding(.horizontal, 16)
                    
                    // --- Manage Your Money ---
                    manageYourMoneySection
                        .padding(.top, 28)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 155) // Clearance for floating Scan QR + Tab Bar
                }
            }
            .ignoresSafeArea(edges: .top)
            .onTapGesture {
                isSearchFocused = false
            }
            
            // Floating "Scan QR" Button & Bottom Tab Bar
            VStack(spacing: 12) {
                floatingScanQRButton
                bottomTabBar
            }
        }
        .sheet(isPresented: $showQRScannerSheet) {
            qrScannerPlaceholderSheet
                .presentationDetents([.medium])
                .presentationCornerRadius(24)
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Top Search Bar & Scenic Illustration Banner
    private var topHeaderAndBanner: some View {
        ZStack(alignment: .top) {
            // Soft Blue Sky Gradient Background
            LinearGradient(
                colors: [Color(red: 0.91, green: 0.96, blue: 1.00), Color(red: 0.96, green: 0.99, blue: 0.97)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 245)
            
            // Vector Scenic Background (Hills, Buildings, Bank & Food Cart)
            VStack {
                Spacer()
                HStack(alignment: .bottom, spacing: 0) {
                    // Left Side Buildings & Bank Icon
                    HStack(alignment: .bottom, spacing: 8) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(red: 0.78, green: 0.86, blue: 0.63))
                            .frame(width: 28, height: 52)
                        Image(systemName: "building.columns.fill")
                            .font(.system(size: 38))
                            .foregroundColor(Color(red: 0.45, green: 0.76, blue: 0.77))
                    }
                    .padding(.leading, 12)
                    
                    Spacer()
                    
                    // Right Side Market Cart & City Skyline
                    HStack(alignment: .bottom, spacing: 8) {
                        Image(systemName: "storefront.fill")
                            .font(.system(size: 36))
                            .foregroundColor(Color(red: 0.82, green: 0.62, blue: 0.38))
                        Image(systemName: "figure.stand")
                            .font(.system(size: 28))
                            .foregroundColor(Color(red: 0.24, green: 0.62, blue: 0.90))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(red: 0.96, green: 0.80, blue: 0.80))
                            .frame(width: 26, height: 60)
                    }
                    .padding(.trailing, 14)
                }
                .padding(.bottom, 10)
            }
            .frame(height: 245)
            
            // Floating Search Pill + Profile Avatar
            HStack(spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(textPrimary)
                    
                    TextField("Pay by name or phone number", text: $searchText)
                        .font(.system(size: 15.5))
                        .foregroundColor(textPrimary)
                        .focused($isSearchFocused)
                        .autocorrectionDisabled(true)
                    
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray.opacity(0.6))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .frame(height: 48)
                .background(Color.white)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
                
                // Profile Avatar Button
                Button {
                    triggerAlert(title: "Profile", message: "Signed in as Abhisek Prusty")
                } label: {
                    profileAvatarView(size: 40)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 58)
        }
    }
    
    // MARK: - 2. Quick Actions (Scan QR / Pay anyone / Bank transfer / Mobile recharge)
    private var quickActionsRow: some View {
        HStack(alignment: .top, spacing: 10) {
            quickActionTile(icon: "qrcode.viewfinder", title: "Scan any\nQR code") {
                showQRScannerSheet = true
            }
            quickActionTile(icon: "indianrupeesign.square", title: "Pay\nanyone") {
                triggerAlert(title: "Pay Anyone", message: "Enter a UPI ID, phone number, or pick a contact.")
            }
            quickActionTile(icon: "building.columns.fill", title: "Bank\ntransfer") {
                triggerAlert(title: "Bank Transfer", message: "Transfer directly via account number & IFSC.")
            }
            quickActionTile(icon: "iphone", title: "Mobile\nrecharge") {
                triggerAlert(title: "Mobile Recharge", message: "Select a prepaid operator to recharge.")
            }
        }
    }
    
    private func quickActionTile(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(actionTileBg)
                        .frame(width: 64, height: 64)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(primaryBlue)
                }
                
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(1.5)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 3. Horizontal Status Pills
    private var statusPillsCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                statusPill(icon: "building.columns.fill", iconColor: primaryBlue, topText: "Bank balance", bottomText: "Check", bottomColor: textPrimary) {
                    triggerAlert(title: "Bank Balance", message: "Fetching your latest bank balance...")
                }
                
                statusPill(icon: "clock.arrow.circlepath", iconColor: Color(red: 0.10, green: 0.56, blue: 0.24), topText: "Transactions", bottomText: "See all", bottomColor: textPrimary) {
                    triggerAlert(title: "Transactions", message: "Showing your recent UPI transactions.")
                }
                
                statusPill(icon: "bolt.fill", iconColor: linkBlue, topText: "UPI Lite", bottomText: "Activate", bottomColor: linkBlue) {
                    triggerAlert(title: "UPI Lite", message: "Activate PIN-free small value payments.")
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    private func statusPill(icon: String, iconColor: Color, topText: String, bottomText: String, bottomColor: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(circleBg)
                        .frame(width: 38, height: 38)
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(topText)
                        .font(.system(size: 12.5))
                        .foregroundColor(.gray)
                    
                    Text(bottomText)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(bottomColor)
                }
            }
            .padding(.leading, 10)
            .padding(.trailing, 20)
            .frame(height: 58)
            .background(Color.white)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.gray.opacity(0.16), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 4. Send Money Grid
    private var sendMoneySection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Send money")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(textPrimary)
            
            LazyVGrid(columns: fourColumns, spacing: 18) {
                ForEach(displayedContacts) { contact in
                    Button {
                        triggerAlert(title: "Send Money", message: "Open payment chat with \(contact.name.replacingOccurrences(of: "\n", with: " "))")
                    } label: {
                        VStack(spacing: 8) {
                            contactAvatar(contact)
                            
                            Text(contact.name)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(textPrimary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .frame(height: 32, alignment: .top)
                        }
                    }
                    .buttonStyle(.plain)
                }
                
                // "More" / "Less" Toggle Button
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showMoreContacts.toggle()
                    }
                } label: {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 58, height: 58)
                                .overlay(
                                    Circle()
                                        .stroke(Color.gray.opacity(0.24), lineWidth: 1)
                                )
                            
                            Image(systemName: showMoreContacts ? "chevron.up" : "chevron.down")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(linkBlue)
                        }
                        
                        Text(showMoreContacts ? "Less" : "More")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(textPrimary)
                            .frame(height: 32, alignment: .top)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    @ViewBuilder
    private func contactAvatar(_ contact: GPayContact) -> some View {
        if let imageName = contact.imageName, UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 58, height: 58)
                .clipShape(Circle())
        } else if contact.isBrandText {
            ZStack {
                Circle()
                    .fill(contact.color)
                    .frame(width: 58, height: 58)
                Text(contact.brandText)
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .italic()
                    .foregroundColor(.white)
            }
        } else {
            ZStack {
                Circle()
                    .fill(contact.color)
                    .frame(width: 58, height: 58)
                Text(contact.initials ?? String(contact.name.prefix(1)))
                    .font(.system(size: 25, weight: .regular))
                    .foregroundColor(.white)
            }
        }
    }
    
    // MARK: - 5. Bills & Recharges Section
    private var billsAndRechargesSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Bills & recharges")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    triggerAlert(title: "Manage Bills", message: "Manage your saved billers and autopay.")
                } label: {
                    HStack(spacing: 4) {
                        Text("Manage")
                            .font(.system(size: 14, weight: .semibold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(linkBlue)
                }
                .buttonStyle(.plain)
            }
            
            LazyVGrid(columns: fourColumns, spacing: 20) {
                ForEach(billsItems) { item in
                    Button {
                        triggerAlert(title: item.title.replacingOccurrences(of: "\n", with: " "), message: "Proceed with payment or recharge.")
                    } label: {
                        VStack(spacing: 8) {
                            if item.isBrandCircle {
                                ZStack {
                                    Circle()
                                        .fill(item.brandColor)
                                        .frame(width: 54, height: 54)
                                    Text(item.brandLabel)
                                        .font(.system(size: item.brandLabel == "Jio" ? 18 : 13, weight: .heavy, design: .rounded))
                                        .foregroundColor(.white)
                                }
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(circleBg)
                                        .frame(width: 54, height: 54)
                                    Image(systemName: item.icon)
                                        .font(.system(size: 21, weight: .regular))
                                        .foregroundColor(textPrimary)
                                }
                            }
                            
                            Text(item.title)
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundColor(textPrimary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .frame(height: 34, alignment: .top)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - 6. Credit Cards & Loans Section
    private var creditCardsSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Credit cards & loans")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(textPrimary)
            
            LazyVGrid(columns: fourColumns, spacing: 16) {
                ForEach(creditItems) { item in
                    Button {
                        triggerAlert(title: item.title.replacingOccurrences(of: "\n", with: " "), message: "Explore eligibility and offers.")
                    } label: {
                        VStack(spacing: 6) {
                            ZStack(alignment: .bottom) {
                                Circle()
                                    .fill(circleBg)
                                    .frame(width: 54, height: 54)
                                    .overlay(
                                        Image(systemName: item.icon)
                                            .font(.system(size: 22, weight: .regular))
                                            .foregroundColor(textPrimary)
                                    )
                                
                                if let badge = item.badgeText {
                                    Text(badge)
                                        .font(.system(size: 10.5, weight: .semibold))
                                        .foregroundColor(greenBadgeText)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(greenBadgeBg)
                                        .clipShape(Capsule())
                                        .offset(y: 8)
                                }
                            }
                            .padding(.bottom, item.badgeText != nil ? 6 : 0)
                            
                            Text(item.title)
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundColor(textPrimary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .frame(height: 34, alignment: .top)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - 7. Offers & Rewards Section
    private var offersAndRewardsSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Offers & rewards")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(textPrimary)
            
            HStack(spacing: 10) {
                rewardCircle(icon: "trophy", iconColor: Color(red: 0.49, green: 0.36, blue: 0.05), bgColor: Color(red: 0.99, green: 0.93, blue: 0.80), title: "Rewards")
                rewardCircle(icon: "percent", iconColor: Color(red: 0.56, green: 0.14, blue: 0.72), bgColor: Color(red: 0.96, green: 0.88, blue: 0.99), title: "Offers")
                rewardCircle(icon: "envelope.open", iconColor: Color(red: 0.04, green: 0.39, blue: 0.47), bgColor: Color(red: 0.84, green: 0.96, blue: 0.98), title: "Referrals")
                rewardCircle(icon: "gift.fill", iconColor: linkBlue, bgColor: Color(red: 0.88, green: 0.95, blue: 1.00), title: "7 for 7")
            }
        }
    }
    
    private func rewardCircle(icon: String, iconColor: Color, bgColor: Color, title: String) -> some View {
        Button {
            triggerAlert(title: title, message: "View your available \(title.lowercased()).")
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(bgColor)
                        .frame(width: 56, height: 56)
                    Image(systemName: icon)
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(textPrimary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 8. Sponsored Card (iPhone 18 Pro)
    private var sponsoredCard: some View {
        VStack(spacing: 0) {
            // Top Visual Showcase
            ZStack {
                Color(red: 0.96, green: 0.96, blue: 0.97)
                
                VStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "applelogo")
                            .font(.system(size: 16))
                        Text("iPhone 18 Pro")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .foregroundColor(sponsoredMaroon)
                    
                    if UIImage(named: "iphone_18_pro_banner") != nil {
                        Image("iphone_18_pro_banner")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 110)
                    } else {
                        ZStack {
                            Text("PRO")
                                .font(.system(size: 74, weight: .black))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.gray.opacity(0.32), Color.gray.opacity(0.14)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.48, green: 0.16, blue: 0.22), Color(red: 0.28, green: 0.08, blue: 0.12)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 240, height: 50)
                                .shadow(color: .black.opacity(0.22), radius: 10, x: 0, y: 6)
                                .overlay(
                                    HStack(spacing: 8) {
                                        Circle().fill(Color.black.opacity(0.5)).frame(width: 16, height: 16)
                                        Circle().fill(Color.black.opacity(0.5)).frame(width: 16, height: 16)
                                        Circle().fill(Color.black.opacity(0.5)).frame(width: 16, height: 16)
                                        Spacer()
                                        Image(systemName: "applelogo")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.35))
                                    }
                                        .padding(.horizontal, 16)
                                )
                        }
                    }
                    
                    Button {
                        triggerAlert(title: "Sponsored • Apple", message: "Learn more about iPhone 18 Pro.")
                    } label: {
                        Text("Learn more")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Color(red: 0.00, green: 0.45, blue: 0.90))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 24)
            }
            
            // Bottom Soft Blush Text Footer
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Sponsored • Apple")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(textPrimary)
                    
                    Spacer()
                    
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(textPrimary)
                }
                
                Text("iPhone 18 Pro\nPro further.")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(textPrimary)
                    .lineSpacing(3)
                
                Button {
                    triggerAlert(title: "Sponsored • Apple", message: "Opening iPhone 18 Pro offer details.")
                } label: {
                    Text("Learn more")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(sponsoredMaroon)
                        .padding(.top, 4)
                }
                .buttonStyle(.plain)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(sponsoredBg)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    // MARK: - 9. Manage Your Money Section
    private var manageYourMoneySection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Manage your money")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(textPrimary)
            
            VStack(spacing: 22) {
                Button {
                    triggerAlert(title: "Transaction History", message: "Viewing all past transactions.")
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 21, weight: .semibold))
                            .foregroundColor(linkBlue)
                            .frame(width: 28)
                        
                        Text("See transaction history")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(textPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(textPrimary)
                    }
                }
                .buttonStyle(.plain)
                
                Button {
                    triggerAlert(title: "Check Bank Balance", message: "Checking your linked bank account balance.")
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: "building.columns.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(linkBlue)
                            .frame(width: 28)
                        
                        Text("Check bank balance")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(textPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(textPrimary)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Floating "Scan QR" Button
    private var floatingScanQRButton: some View {
        Button {
            showQRScannerSheet = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: 19, weight: .semibold))
                Text("Scan QR")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(primaryBlue)
            .padding(.horizontal, 22)
            .frame(height: 52)
            .background(actionTileBg)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.14), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Bottom Tab Bar (Home / Money / You)
    private var bottomTabBar: some View {
        HStack {
            // Home Tab
            tabBarItem(tab: .home) {
                Image(systemName: "house.fill")
                    .font(.system(size: 20))
                    .foregroundColor(selectedTab == .home ? primaryBlue : textPrimary)
            }
            
            Spacer()
            
            // Money Tab
            tabBarItem(tab: .money) {
                Image(systemName: "indianrupeesign.circle")
                    .font(.system(size: 22))
                    .foregroundColor(selectedTab == .money ? primaryBlue : textPrimary)
            }
            
            Spacer()
            
            // You Tab (Profile Avatar)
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
    
    // MARK: - Shared Helpers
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
                    .font(.system(size: size * 0.38, weight: .bold))
                    .foregroundColor(.white)
            }
        }
    }
    
    private var qrScannerPlaceholderSheet: some View {
        VStack(spacing: 18) {
            Image(systemName: "qrcode.viewfinder")
                .font(.system(size: 72, weight: .light))
                .foregroundColor(primaryBlue)
                .padding(.top, 24)
            
            Text("Scan any UPI QR Code")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
            
            Text("Point your camera at a QR code to pay instantly.")
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            Button {
                showQRScannerSheet = false
            } label: {
                Text("Close")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 28)
            .padding(.top, 8)
            
            Spacer()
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
    PayUpiHomeView()
}
