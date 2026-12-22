//
//  GPayMoneyView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Models
struct GPayBankAccount: Identifiable {
    let id = UUID()
    let name: String
    let accountSuffix: String
    let accountType: String
    let logoType: BankLogoType
    let mockBalance: String
    var isBalanceVisible: Bool = false
    
    enum BankLogoType {
        case boi
        case icici
        case sbi
    }
}

struct GPayTransaction: Identifiable {
    let id = UUID()
    let title: String
    let date: String
    let amount: String
    let isCredit: Bool
    let avatarColor: Color
    let initial: String?
    let isAirtel: Bool
}

// MARK: - Main Single-Page View
struct PayUpiMoneyView: View {
    @State private var selectedTab: GPayTab = .money
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Bank Accounts (matched verbatim to FirstSection_2.PNG)
    @State private var bankAccounts: [GPayBankAccount] = [
        GPayBankAccount(
            name: "Bank of India",
            accountSuffix: "••••3653",
            accountType: "Savings account",
            logoType: .boi,
            mockBalance: "₹42,850.00"
        ),
        GPayBankAccount(
            name: "ICICI Bank",
            accountSuffix: "••••4674",
            accountType: "Savings account",
            logoType: .icici,
            mockBalance: "₹18,320.50"
        ),
        GPayBankAccount(
            name: "State Bank of India",
            accountSuffix: "••••3578",
            accountType: "Savings account",
            logoType: .sbi,
            mockBalance: "₹64,110.25"
        )
    ]
    
    // Transaction History (matched verbatim to SecondSection_2.PNG)
    private let transactions: [GPayTransaction] = [
        GPayTransaction(
            title: "Airtel Prepaid",
            date: "11 December",
            amount: "₹380.90",
            isCredit: false,
            avatarColor: Color(red: 0.90, green: 0.00, blue: 0.00),
            initial: nil,
            isAirtel: true
        ),
        GPayTransaction(
            title: "SHEKHAR CHAUHAN DAS",
            date: "1 November",
            amount: "₹11,200",
            isCredit: false,
            avatarColor: Color(red: 0.36, green: 0.56, blue: 0.23),
            initial: "S",
            isAirtel: false
        ),
        GPayTransaction(
            title: "Abhisek Prusty",
            date: "28 October",
            amount: "+ ₹1,000",
            isCredit: true,
            avatarColor: Color(red: 0.49, green: 0.35, blue: 0.74),
            initial: "a",
            isAirtel: false
        ),
        GPayTransaction(
            title: "VISHAL KUMAR",
            date: "7 October",
            amount: "₹384",
            isCredit: false,
            avatarColor: Color(red: 0.69, green: 0.24, blue: 0.06),
            initial: "V",
            isAirtel: false
        ),
        GPayTransaction(
            title: "Dominos Pizza",
            date: "27 August",
            amount: "₹283.50",
            isCredit: false,
            avatarColor: Color(red: 0.00, green: 0.47, blue: 0.52),
            initial: "D",
            isAirtel: false
        )
    ]
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let creditGreen = Color(red: 0.08, green: 0.48, blue: 0.22)
    private let cardBg = Color(red: 0.96, green: 0.98, blue: 1.00)
    private let circleBg = Color(red: 0.93, green: 0.95, blue: 0.98)
    private let sbiBlue = Color(red: 0.00, green: 0.56, blue: 0.78)
    private let iciciOrange = Color(red: 0.95, green: 0.43, blue: 0.13)
    private let iciciMaroon = Color(red: 0.68, green: 0.14, blue: 0.14)
    private let boiOrange = Color(red: 0.90, green: 0.29, blue: 0.08)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            // Main Single-Page Scrollable Content
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // --- SECTION 1: Scenic Header + "Money" Title ---
                    topMoneyHeader
                    
                    // --- Bank Accounts List & CIBIL Score ---
                    accountsAndCibilSection
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    
                    // --- Credit for you (2 Side-by-Side Cards) ---
                    creditForYouSection
                        .padding(.horizontal, 20)
                        .padding(.top, 30)
                    
                    // --- SECTION 2: Transaction History ---
                    transactionHistorySection
                        .padding(.horizontal, 20)
                        .padding(.top, 32)
                        .padding(.bottom, 108) // Clearance for Bottom Tab Bar
                }
            }
            .ignoresSafeArea(edges: .top)
            
            // Bottom Tab Bar (Home / Money / You)
            bottomTabBar
        }
        .confirmationDialog("Money Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Add bank account") {
                triggerAlert(title: "Add Bank Account", message: "Choose your bank to link a new account via UPI.")
            }
            Button("Refresh balances") {
                for idx in bankAccounts.indices {
                    bankAccounts[idx].isBalanceVisible = false
                }
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Contact Google Pay support for account assistance.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Pastel Header Banner with "Money" Title & 3-Dots Menu
    private var topMoneyHeader: some View {
        ZStack(alignment: .bottomLeading) {
            // Soft Mint / Sky Background Gradient
            LinearGradient(
                colors: [
                    Color(red: 0.90, green: 0.97, blue: 0.98),
                    Color(red: 0.94, green: 0.99, blue: 0.96)
                ],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            .frame(height: 170)
            
            // Decorative Vector Hills, Rising Bars & Sun
            HStack {
                Spacer()
                HStack(alignment: .bottom, spacing: 8) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.65))
                        .frame(width: 14, height: 34)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(red: 0.78, green: 0.89, blue: 0.68).opacity(0.75))
                        .frame(width: 14, height: 50)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.65))
                        .frame(width: 14, height: 64)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(red: 0.78, green: 0.89, blue: 0.68).opacity(0.75))
                        .frame(width: 14, height: 80)
                }
                .padding(.trailing, 56)
                .padding(.bottom, 22)
            }
            .frame(height: 170)
            
            // Small Sun Circle
            Circle()
                .fill(Color(red: 1.00, green: 0.88, blue: 0.70).opacity(0.85))
                .frame(width: 24, height: 24)
                .offset(x: 98, y: -96)
            
            // Sitting Woman Silhouette Badge (Bottom Right)
            HStack {
                Spacer()
                ZStack {
                    Capsule()
                        .fill(Color(red: 0.68, green: 0.89, blue: 0.96))
                        .frame(width: 58, height: 14)
                        .offset(y: 16)
                    Image(systemName: "figure.seated.side.left")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(Color(red: 0.84, green: 0.64, blue: 0.24))
                }
                .padding(.trailing, 26)
                .padding(.bottom, 10)
            }
            .frame(height: 170)
            
            // "Money" Title (Bottom Left) + 3-Dots Menu (Top Right)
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
                
                HStack {
                    Text("Money")
                        .font(.system(size: 32, weight: .regular))
                        .foregroundColor(textPrimary)
                    Spacer()
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 16)
            }
            .frame(height: 170)
        }
    }
    
    // MARK: - 2. Bank Accounts & CIBIL Score Section
    private var accountsAndCibilSection: some View {
        VStack(spacing: 22) {
            ForEach($bankAccounts) { $account in
                HStack(alignment: .top, spacing: 16) {
                    // Bank Logo Circle
                    bankLogoView(for: account.logoType)
                    
                    // Account Name & Type
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(account.name) \(account.accountSuffix)")
                            .font(.system(size: 16.5, weight: .medium))
                            .foregroundColor(textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Text(account.accountType)
                            .font(.system(size: 14))
                            .foregroundColor(textSecondary)
                    }
                    
                    Spacer(minLength: 8)
                    
                    // Interactive "Check balance" / Live Balance Toggle
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            account.isBalanceVisible.toggle()
                        }
                    } label: {
                        if account.isBalanceVisible {
                            Text(account.mockBalance)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(creditGreen)
                        } else {
                            Text("Check balance")
                                .font(.system(size: 14.5, weight: .semibold))
                                .foregroundColor(linkBlue)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 2)
                }
            }
            
            // CIBIL Score Row
            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    Circle()
                        .fill(circleBg)
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "gauge.with.needle")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.red, .orange, .green],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("CIBIL score")
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    
                    Text("New score available")
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                }
                
                Spacer()
                
                Button {
                    triggerAlert(title: "CIBIL Score", message: "Your latest credit score is ready to view.")
                } label: {
                    Text("Check")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(linkBlue)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    @ViewBuilder
    private func bankLogoView(for type: GPayBankAccount.BankLogoType) -> some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 44, height: 44)
                .overlay(
                    Circle()
                        .stroke(Color.gray.opacity(0.24), lineWidth: 1)
                )
            
            switch type {
            case .boi:
                Image(systemName: "star.fill")
                    .font(.system(size: 20))
                    .foregroundColor(boiOrange)
            case .icici:
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [iciciOrange, iciciMaroon],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 28, height: 28)
                    Text("i")
                        .font(.system(size: 16, weight: .heavy, design: .serif))
                        .italic()
                        .foregroundColor(.white)
                }
            case .sbi:
                ZStack {
                    Circle()
                        .fill(sbiBlue)
                        .frame(width: 28, height: 28)
                    VStack(spacing: 0) {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 6, height: 6)
                        Rectangle()
                            .fill(Color.white)
                            .frame(width: 2.5, height: 11)
                    }
                    .offset(y: 4)
                }
            }
        }
    }
    
    // MARK: - 3. Credit for you (2 Side-by-Side Cards)
    private var creditForYouSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Credit for you")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(textPrimary)
            
            HStack(spacing: 14) {
                // Card 1: Flex by Google Pay
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top) {
                        ZStack {
                            Circle()
                                .fill(Color(red: 0.89, green: 0.94, blue: 1.00))
                                .frame(width: 48, height: 48)
                            Image(systemName: "creditcard.fill")
                                .font(.system(size: 20))
                                .foregroundColor(primaryBlue)
                        }
                        
                        Spacer()
                        
                        Text("New")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(linkBlue)
                            .clipShape(Capsule())
                    }
                    
                    Text("Flex by Google Pay")
                        .font(.system(size: 15.5, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)
                    
                    Text("UPI credit card made\nsimple")
                        .font(.system(size: 13))
                        .foregroundColor(textSecondary)
                        .lineSpacing(2)
                    
                    Spacer(minLength: 6)
                    
                    Button {
                        triggerAlert(title: "Flex by Google Pay", message: "Check eligibility for the Flex UPI credit card.")
                    } label: {
                        Text("Check details")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(linkBlue)
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: 200, alignment: .leading)
                .background(cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                
                // Card 2: Personal loan
                VStack(alignment: .leading, spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.89, green: 0.94, blue: 1.00))
                            .frame(width: 48, height: 48)
                        Image(systemName: "indianrupeesign.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Color(red: 0.98, green: 0.72, blue: 0.12))
                    }
                    
                    Text("Personal loan")
                        .font(.system(size: 15.5, weight: .semibold))
                        .foregroundColor(textPrimary)
                    
                    Text("Up to ₹40 lakh,\ninstant approval")
                        .font(.system(size: 13))
                        .foregroundColor(textSecondary)
                        .lineSpacing(2)
                    
                    Spacer(minLength: 6)
                    
                    Button {
                        triggerAlert(title: "Personal Loan", message: "View instant personal loan offers up to ₹40 lakh.")
                    } label: {
                        Text("Check details")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(linkBlue)
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: 200, alignment: .leading)
                .background(cardBg)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
        }
    }
    
    // MARK: - 4. Transaction History Section
    private var transactionHistorySection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Transaction history")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    triggerAlert(title: "All Transactions", message: "Showing your complete transaction history.")
                } label: {
                    HStack(spacing: 4) {
                        Text("See all")
                            .font(.system(size: 14, weight: .semibold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(linkBlue)
                }
                .buttonStyle(.plain)
            }
            
            VStack(spacing: 20) {
                ForEach(transactions) { tx in
                    Button {
                        triggerAlert(title: tx.title, message: "Amount: \(tx.amount)\nDate: \(tx.date)")
                    } label: {
                        HStack(spacing: 16) {
                            // Avatar Circle
                            ZStack {
                                Circle()
                                    .fill(tx.avatarColor)
                                    .frame(width: 44, height: 44)
                                
                                if tx.isAirtel {
                                    Text("airtel")
                                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                                        .foregroundColor(.white)
                                } else {
                                    Text(tx.initial ?? "")
                                        .font(.system(size: 20, weight: .regular))
                                        .foregroundColor(.white)
                                }
                            }
                            
                            // Name & Date
                            VStack(alignment: .leading, spacing: 3) {
                                Text(tx.title)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(textPrimary)
                                
                                Text(tx.date)
                                    .font(.system(size: 13.5))
                                    .foregroundColor(textSecondary)
                            }
                            
                            Spacer()
                            
                            // Amount (Green for credit)
                            Text(tx.amount)
                                .font(.system(size: 15.5, weight: .medium))
                                .foregroundColor(tx.isCredit ? creditGreen : textPrimary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - 5. Bottom Tab Bar (Home / Money / You)
    private var bottomTabBar: some View {
        HStack {
            tabBarItem(tab: .home) {
                Image(systemName: "house")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(selectedTab == .home ? primaryBlue : textPrimary)
            }
            
            Spacer()
            
            tabBarItem(tab: .money) {
                Image(systemName: "indianrupeesign.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(selectedTab == .money ? primaryBlue : textPrimary)
            }
            
            Spacer()
            
            tabBarItem(tab: .you) {
                if UIImage(named: "user_profile") != nil {
                    Image("user_profile")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 26, height: 26)
                        .clipShape(Circle())
                } else {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.20, green: 0.45, blue: 0.78))
                            .frame(width: 26, height: 26)
                        Text("AP")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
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
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiMoneyView()
}
