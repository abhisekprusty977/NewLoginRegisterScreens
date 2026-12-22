//
//  GPayReferFriendsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Referral Contact Model
struct GPayReferralContact: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let phone: String
    let initial: String
    let avatarColor: Color
    var isInvited: Bool = false
}

// MARK: - Main Single-Page View
struct PayUpiReferFriendsView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & Interactive State
    @State private var isSearching: Bool = false
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showRulesSheet: Bool = false
    @State private var showFAQSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Contacts Data (Matched verbatim to Second.PNG)
    @State private var contacts: [GPayReferralContact] = [
        GPayReferralContact(
            name: "Abhishek Jamun",
            phone: "+91 7809276567",
            initial: "A",
            avatarColor: Color(red: 0.00, green: 0.54, blue: 0.48)
        ),
        GPayReferralContact(
            name: "Ac Repair",
            phone: "+91 9608767856",
            initial: "A",
            avatarColor: Color(red: 0.55, green: 0.43, blue: 0.39)
        ),
        GPayReferralContact(
            name: "Airtel Fiber Baripada",
            phone: "+91 8917376578",
            initial: "A",
            avatarColor: Color(red: 0.02, green: 0.35, blue: 0.65)
        )
    ]
    
    private var filteredContacts: [GPayReferralContact] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return contacts }
        return contacts.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.phone.localizedCaseInsensitiveContains(query)
        }
    }
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let heroBg = Color(red: 0.90, green: 0.96, blue: 1.00)
    private let referPillBg = Color(red: 0.76, green: 0.90, blue: 1.00)
    private let inviteCardTop = Color(red: 0.95, green: 0.97, blue: 1.00)
    private let inviteCardBottom = Color(red: 0.82, green: 0.90, blue: 0.99)
    private let welcomeCardTop = Color(red: 0.98, green: 0.95, blue: 1.00)
    private let welcomeCardBottom = Color(red: 0.91, green: 0.84, blue: 0.99)
    private let learnCardTop = Color(red: 0.74, green: 0.90, blue: 0.99)
    private let learnCardBottom = Color(red: 0.93, green: 0.96, blue: 1.00)
    private let coinGold = Color(red: 0.99, green: 0.76, blue: 0.10)
    private let envelopeBlue = Color(red: 0.56, green: 0.80, blue: 0.98)
    private let giftYellow = Color(red: 0.99, green: 0.72, blue: 0.16)
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // --- SECTION 1: Hero Banner ("Refer friends & earn cashback") ---
                    heroHeaderBanner
                    
                    // --- How to earn (2 Tall Cards) ---
                    howToEarnSection
                        .padding(.horizontal, 16)
                        .padding(.top, 26)
                    
                    // --- Learn more (2 Cards) ---
                    learnMoreSection
                        .padding(.horizontal, 16)
                        .padding(.top, 28)
                    
                    // --- SECTION 2: Refer friends Contact List ---
                    referFriendsListSection
                        .padding(.horizontal, 16)
                        .padding(.top, 32)
                        .padding(.bottom, 40)
                }
                .frame(maxWidth: .infinity)
            }
            .ignoresSafeArea(edges: .top)
            .onTapGesture {
                isSearchFocused = false
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showRulesSheet) {
            rulesSheet
                .presentationDetents([.medium])
                .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showFAQSheet) {
            faqSheet
                .presentationDetents([.medium])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Referral Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Share referral link") {
                triggerAlert(title: "Share Link", message: "Your referral link is ready to share via WhatsApp, Messages, or email.")
            }
            Button("Full rules") { showRulesSheet = true }
            Button("FAQ") { showFAQSheet = true }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Hero Header Banner
    private var heroHeaderBanner: some View {
        ZStack(alignment: .top) {
            heroBg
            
            // Vector Illustration Layer (strictly bounded via GeometryReader)
            GeometryReader { geo in
                let w = geo.size.width
                ZStack {
                    // Soft Blue Diagonal Sweep
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 245))
                        path.addQuadCurve(
                            to: CGPoint(x: w, y: 175),
                            control: CGPoint(x: w * 0.55, y: 240)
                        )
                        path.addLine(to: CGPoint(x: w, y: 255))
                        path.addLine(to: CGPoint(x: 0, y: 255))
                        path.closeSubpath()
                    }
                    .fill(Color(red: 0.78, green: 0.90, blue: 0.99).opacity(0.65))
                    
                    // Left Hand + Phone
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white)
                            .frame(width: 24, height: 38)
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.5), lineWidth: 1.5))
                            .rotationEffect(.degrees(12))
                        
                        Image(systemName: "hand.raised.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color(red: 0.78, green: 0.56, blue: 0.36))
                            .rotationEffect(.degrees(25))
                            .offset(x: -10, y: 20)
                    }
                    .position(x: w * 0.58, y: 206)
                    
                    // Yellow Bird carrying envelope
                    Image(systemName: "bird.fill")
                        .font(.system(size: 32))
                        .foregroundColor(coinGold)
                        .rotationEffect(.degrees(-12))
                        .position(x: w * 0.74, y: 186)
                    
                    // Blue Open Envelope with Gold Coin
                    ZStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(envelopeBlue)
                            .frame(width: 42, height: 28)
                        Circle()
                            .fill(coinGold)
                            .frame(width: 16, height: 16)
                            .offset(y: -4)
                    }
                    .rotationEffect(.degrees(-16))
                    .position(x: w * 0.84, y: 168)
                    
                    // Right Hand + Phone
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white)
                            .frame(width: 24, height: 38)
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.5), lineWidth: 1.5))
                            .rotationEffect(.degrees(-8))
                        
                        Image(systemName: "hand.raised.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color(red: 0.72, green: 0.48, blue: 0.32))
                            .rotationEffect(.degrees(-25))
                            .offset(x: 12, y: 18)
                    }
                    .position(x: w * 0.91, y: 186)
                    
                    // Sparkles
                    Image(systemName: "sparkle")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.orange)
                        .position(x: w * 0.90, y: 146)
                }
            }
            
            // Foreground Header Controls + Copy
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
                
                Text("Refer friends & earn cashback")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundColor(textPrimary)
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                
                Button {
                    triggerAlert(
                        title: "Refer Now",
                        message: "Share your Google Pay referral link with friends to earn up to ₹301 cashback."
                    )
                } label: {
                    Text("Refer now")
                        .font(.system(size: 14.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 24)
                        .frame(height: 40)
                        .background(referPillBg)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                Spacer()
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 244)
        .clipped()
    }
    
    // MARK: - 2. How to earn Section
    private var howToEarnSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How to earn")
                .font(.system(size: 22, weight: .regular))
                .foregroundColor(textPrimary)
            
            HStack(spacing: 12) {
                // Card 1: Earn ₹301 - Invite new friends
                Button {
                    triggerAlert(
                        title: "Invite New Friends",
                        message: "Earn ₹301 when a new friend joins Google Pay and makes their first payment."
                    )
                } label: {
                    VStack(spacing: 0) {
                        // Coin Badge Pill
                        earnBadgePill(amount: "Earn ₹301")
                            .padding(.top, 18)
                        
                        Spacer()
                        
                        // Envelope + Coin + Person Illustration
                        ZStack(alignment: .bottom) {
                            // Light blue bottom curved shelf
                            Rectangle()
                                .fill(inviteCardBottom)
                                .frame(height: 92)
                            
                            // Envelope Graphic
                            ZStack {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(envelopeBlue)
                                    .frame(width: 82, height: 58)
                                Circle()
                                    .fill(coinGold)
                                    .frame(width: 34, height: 34)
                                    .overlay(Circle().stroke(Color.orange.opacity(0.35), lineWidth: 2))
                                    .offset(y: -4)
                                Path { p in
                                    p.move(to: CGPoint(x: 0, y: 0))
                                    p.addLine(to: CGPoint(x: 41, y: -24))
                                    p.addLine(to: CGPoint(x: 82, y: 0))
                                }
                                .fill(envelopeBlue.opacity(0.85))
                                .frame(width: 82, height: 24)
                                .offset(y: -17)
                            }
                            .offset(x: 8, y: -76)
                            
                            // Waving Person
                            Image(systemName: "figure.wave")
                                .font(.system(size: 36, weight: .semibold))
                                .foregroundColor(Color(red: 0.24, green: 0.34, blue: 0.72))
                                .offset(x: -46, y: -70)
                            
                            // Sparkles
                            Image(systemName: "sparkle")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(coinGold)
                                .offset(x: -42, y: -132)
                            
                            Image(systemName: "sparkle")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(coinGold)
                                .offset(x: 52, y: -124)
                            
                            Text("Invite new friends")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(textPrimary)
                                .multilineTextAlignment(.center)
                                .padding(.bottom, 28)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 274)
                    .background(inviteCardTop)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                .buttonStyle(.plain)
                
                // Card 2: Earn ₹21 - Welcome friends back
                Button {
                    triggerAlert(
                        title: "Welcome Friends Back",
                        message: "Earn ₹21 when you invite an inactive friend back to Google Pay."
                    )
                } label: {
                    VStack(spacing: 0) {
                        // Coin Badge Pill
                        earnBadgePill(amount: "Earn ₹21")
                            .padding(.top, 18)
                        
                        Spacer()
                        
                        // Gift Box + 2 People Illustration
                        ZStack(alignment: .bottom) {
                            Rectangle()
                                .fill(welcomeCardBottom)
                                .frame(height: 92)
                            
                            // Big Yellow Gift Box with Blue Ribbon
                            ZStack {
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(giftYellow)
                                    .frame(width: 72, height: 64)
                                Rectangle()
                                    .fill(Color(red: 0.24, green: 0.50, blue: 0.96))
                                    .frame(width: 12, height: 64)
                                Image(systemName: "gift.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(Color(red: 0.24, green: 0.50, blue: 0.96))
                                    .offset(y: -36)
                                // Small GPay tag
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white)
                                    .frame(width: 24, height: 28)
                                    .overlay(
                                        Image(systemName: "checkmark.seal.fill")
                                            .font(.system(size: 13))
                                            .foregroundColor(linkBlue)
                                    )
                                    .offset(x: 20, y: -12)
                            }
                            .offset(y: -76)
                            
                            // Left Person
                            Image(systemName: "figure.wave")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundColor(Color(red: 0.28, green: 0.56, blue: 0.88))
                                .offset(x: -50, y: -74)
                            
                            // Right Person
                            Image(systemName: "figure.stand")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundColor(Color(red: 0.24, green: 0.68, blue: 0.34))
                                .offset(x: 50, y: -74)
                            
                            Text("Welcome friends\nback")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(textPrimary)
                                .multilineTextAlignment(.center)
                                .padding(.bottom, 18)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 274)
                    .background(welcomeCardTop)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private func earnBadgePill(amount: String) -> some View {
        HStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(coinGold)
                    .frame(width: 20, height: 20)
                Text("₹")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.orange)
            }
            Text(amount)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundColor(textPrimary)
        }
        .padding(.horizontal, 12)
        .frame(height: 32)
        .background(Color.white)
        .clipShape(Capsule())
    }
    
    // MARK: - 3. Learn more Section
    private var learnMoreSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Learn more")
                .font(.system(size: 22, weight: .regular))
                .foregroundColor(textPrimary)
            
            HStack(spacing: 12) {
                // Full rules Card
                Button {
                    showRulesSheet = true
                } label: {
                    VStack(spacing: 0) {
                        ZStack {
                            learnCardTop
                            
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white)
                                .frame(width: 66, height: 82)
                                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                                .overlay(
                                    VStack(spacing: 8) {
                                        ForEach(0..<4, id: \.self) { idx in
                                            HStack(spacing: 6) {
                                                Circle()
                                                    .fill([Color.blue, Color.green, Color.orange, Color.yellow][idx].opacity(0.75))
                                                    .frame(width: 8, height: 8)
                                                Capsule()
                                                    .fill(Color.blue.opacity(0.28))
                                                    .frame(width: 30, height: 4)
                                            }
                                        }
                                    }
                                )
                            
                            Image(systemName: "pencil")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(linkBlue)
                                .offset(x: 34, y: 20)
                        }
                        .frame(height: 112)
                        
                        HStack {
                            Text("Full rules")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(textPrimary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .background(learnCardBottom)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
                
                // FAQ Card
                Button {
                    showFAQSheet = true
                } label: {
                    VStack(spacing: 0) {
                        ZStack {
                            learnCardTop
                            
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.35))
                                    .frame(width: 66, height: 66)
                                    .overlay(Circle().stroke(Color.gray.opacity(0.65), lineWidth: 3.5))
                                Text("?")
                                    .font(.system(size: 38, weight: .heavy))
                                    .foregroundColor(.white)
                                Rectangle()
                                    .fill(Color.gray.opacity(0.75))
                                    .frame(width: 8, height: 28)
                                    .rotationEffect(.degrees(-25))
                                    .offset(x: 22, y: 38)
                            }
                        }
                        .frame(height: 112)
                        
                        HStack {
                            Text("FAQ")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(textPrimary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .background(learnCardBottom)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - 4. Refer friends Contact List Section
    private var referFriendsListSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Refer friends")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isSearching.toggle()
                        if !isSearching {
                            searchText = ""
                            isSearchFocused = false
                        } else {
                            isSearchFocused = true
                        }
                    }
                } label: {
                    Image(systemName: isSearching ? "xmark" : "magnifyingglass")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            
            if isSearching {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search contacts...", text: $searchText)
                        .font(.system(size: 15))
                        .focused($isSearchFocused)
                        .autocorrectionDisabled(true)
                }
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background(Color(red: 0.95, green: 0.96, blue: 0.98))
                .clipShape(Capsule())
            }
            
            VStack(spacing: 22) {
                ForEach(filteredContacts) { contact in
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(contact.avatarColor)
                                .frame(width: 44, height: 44)
                            Text(contact.initial)
                                .font(.system(size: 20, weight: .regular))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 3) {
                            Text(contact.name)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(textPrimary)
                                .lineLimit(1)
                            
                            Text(contact.phone)
                                .font(.system(size: 14))
                                .foregroundColor(textSecondary)
                        }
                        
                        Spacer()
                        
                        Button {
                            if let idx = contacts.firstIndex(where: { $0.id == contact.id }) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    contacts[idx].isInvited = true
                                }
                            }
                            triggerAlert(
                                title: "Invite Sent",
                                message: "Referral invite sent to \(contact.name) (\(contact.phone))."
                            )
                        } label: {
                            Text(contact.isInvited ? "Invited" : "Invite")
                                .font(.system(size: 14.5, weight: .semibold))
                                .foregroundColor(contact.isInvited ? Color(red: 0.08, green: 0.48, blue: 0.22) : linkBlue)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
    // MARK: - Sheets
    private var rulesSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Referral Program Rules")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            Text("• Invite friends who have never used Google Pay before to earn ₹301 cashback.\n• Welcome back friends who haven't transacted recently to earn ₹21.\n• Cashback is credited directly to your linked bank account after your friend completes their first qualifying UPI payment.")
                .font(.system(size: 14.5))
                .foregroundColor(textSecondary)
                .lineSpacing(5)
            
            Spacer()
            
            Button {
                showRulesSheet = false
            } label: {
                Text("Got it")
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
    
    private var faqSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Frequently Asked Questions")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            Text("Q: When do I get my referral reward?\nA: Rewards are typically credited immediately once your friend completes their first payment using your link.\n\nQ: Is there a limit on referrals?\nA: You can earn referral cashback up to the annual limit specified in Google Pay terms.")
                .font(.system(size: 14.5))
                .foregroundColor(textSecondary)
                .lineSpacing(4)
            
            Spacer()
            
            Button {
                showFAQSheet = false
            } label: {
                Text("Close")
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
    PayUpiReferFriendsView()
}
