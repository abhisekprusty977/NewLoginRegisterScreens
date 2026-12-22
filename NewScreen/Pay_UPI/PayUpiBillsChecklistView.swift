//
//  PayUpiBillsChecklistView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Models
struct PayUpiChecklistItem: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let serviceType: String
    let detail: String
    let avatarLetter: String
    let avatarColor: Color
    let provider: ProviderBadge
    
    enum ProviderBadge: String {
        case airtel = "airtel"
        case jio = "Jio"
    }
}

struct PayUpiPaymentCategory: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    var hasOffersBanner: Bool = false
}

// MARK: - Main Single-Page View
struct PayUpiBillsChecklistView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & Sheet State
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showAddBillSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // New Bill Form State
    @State private var newBillName: String = ""
    @State private var newBillDetail: String = ""
    @State private var newBillProvider: PayUpiChecklistItem.ProviderBadge = .jio
    
    // Checklist Data (Matched verbatim to FirstSection_4.PNG)
    @State private var checklistItems: [PayUpiChecklistItem] = [
        PayUpiChecklistItem(
            name: "Abhisek",
            serviceType: "Mobile recharge",
            detail: "Plan valid till 10 Jan 2027",
            avatarLetter: "A",
            avatarColor: Color(red: 0.67, green: 0.28, blue: 0.74),
            provider: .airtel
        ),
        PayUpiChecklistItem(
            name: "Akshaya Das",
            serviceType: "Mobile recharge",
            detail: "+91 8728045675",
            avatarLetter: "A",
            avatarColor: Color(red: 0.75, green: 0.11, blue: 0.34),
            provider: .jio
        ),
        PayUpiChecklistItem(
            name: "abhisek",
            serviceType: "Mobile recharge",
            detail: "+91 7567845678",
            avatarLetter: "A",
            avatarColor: Color(red: 0.47, green: 0.56, blue: 0.61),
            provider: .jio
        )
    ]
    
    private var filteredChecklist: [PayUpiChecklistItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return checklistItems }
        return checklistItems.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.detail.localizedCaseInsensitiveContains(query)
        }
    }
    
    // 3×3 Payment Categories Grid (Matched verbatim to FirstSection_4.PNG & Secondsection.PNG)
    private let categories: [PayUpiPaymentCategory] = [
        PayUpiPaymentCategory(title: "Mobile\nrecharge", icon: "iphone.gen2.badge.bolt"),
        PayUpiPaymentCategory(title: "Electricity", icon: "lightbulb"),
        PayUpiPaymentCategory(title: "DTH / Cable\nTV", icon: "tv"),
        PayUpiPaymentCategory(title: "FASTag\nrecharge", icon: "car.side.front.open"),
        PayUpiPaymentCategory(title: "Credit cards", icon: "creditcard"),
        PayUpiPaymentCategory(title: "Gas cylinder\nbooking", icon: "cylinder.split.1x2"),
        PayUpiPaymentCategory(title: "Broadband /\nLandline", icon: "wifi.router"),
        PayUpiPaymentCategory(title: "Postpaid\nmobile", icon: "iphone"),
        PayUpiPaymentCategory(title: "Gift cards", icon: "gift", hasOffersBanner: true)
    ]
    
    private let threeColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let airtelRed = Color(red: 0.90, green: 0.00, blue: 0.00)
    private let jioBlue = Color(red: 0.04, green: 0.31, blue: 0.65)
    private let offersGreenBg = Color(red: 0.78, green: 0.94, blue: 0.80)
    private let offersGreenText = Color(red: 0.08, green: 0.28, blue: 0.14)
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Search Header
                topSearchHeader
                
                // 2. Single-Page Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // --- SECTION 1: Your checklist (3) ---
                        checklistSection
                            .padding(.horizontal, 20)
                            .padding(.top, 18)
                        
                        // --- SECTION 2: Payment categories (3×3 Grid) ---
                        paymentCategoriesSection
                            .padding(.horizontal, 20)
                            .padding(.top, 30)
                        
                        // --- Suggestions for you (JioHotstar & Vi Prepaid) ---
                        suggestionsSection
                            .padding(.horizontal, 20)
                            .padding(.top, 30)
                        
                        // --- Bharat Connect Footer ---
                        bharatConnectFooter
                            .padding(.top, 42)
                            .padding(.bottom, 34)
                    }
                }
                .onTapGesture {
                    isSearchFocused = false
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddBillSheet) {
            addBillSheet
                .presentationDetents([.height(330)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Add bill or recharge") { showAddBillSheet = true }
            Button("Payment history") {
                triggerAlert(title: "Payment History", message: "Viewing your past bill and recharge payments.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Get help with bills, recharges, and Bharat Connect.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Sticky Top Search Header
    private var topSearchHeader: some View {
        HStack(spacing: 12) {
            // Back Button
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 34, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            // Outlined Search Pill ("Search by nickname")
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(textPrimary)
                
                TextField("Search by nickname", text: $searchText)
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
            .frame(height: 44)
            .background(Color.white)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.gray.opacity(0.55), lineWidth: 1)
            )
            
            // 3-Dots Menu Button
            Button {
                showMenuSheet = true
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 32, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white)
    }
    
    // MARK: - 2. Your checklist (3) Section
    private var checklistSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Your checklist (\(filteredChecklist.count))")
                .font(.system(size: 21, weight: .medium))
                .foregroundColor(textPrimary)
            
            VStack(spacing: 22) {
                ForEach(filteredChecklist) { item in
                    Button {
                        triggerAlert(title: item.name, message: "\(item.serviceType)\n\(item.detail)")
                    } label: {
                        HStack(alignment: .top, spacing: 16) {
                            // Avatar Circle with Overlapping Provider Badge
                            ZStack(alignment: .bottomTrailing) {
                                Circle()
                                    .fill(item.avatarColor)
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Text(item.avatarLetter)
                                            .font(.system(size: 21, weight: .regular))
                                            .foregroundColor(.white)
                                    )
                                
                                ZStack {
                                    Circle()
                                        .fill(item.provider == .airtel ? airtelRed : jioBlue)
                                        .frame(width: 20, height: 20)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white, lineWidth: 1.5)
                                        )
                                    
                                    Text(item.provider.rawValue)
                                        .font(.system(size: item.provider == .jio ? 7.5 : 5.5, weight: .heavy, design: .rounded))
                                        .foregroundColor(.white)
                                }
                                .offset(x: 4, y: 2)
                            }
                            .frame(width: 48, height: 48)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(textPrimary)
                                
                                Text(item.serviceType)
                                    .font(.system(size: 14))
                                    .foregroundColor(textSecondary)
                                
                                Text(item.detail)
                                    .font(.system(size: 13.5))
                                    .foregroundColor(textSecondary)
                            }
                            
                            Spacer()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                
                // "Add bills, recharges and more!" Row
                Button {
                    showAddBillSheet = true
                } label: {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .stroke(style: StrokeStyle(lineWidth: 1.6, dash: [4, 4]))
                                .foregroundColor(Color.gray.opacity(0.65))
                                .frame(width: 44, height: 44)
                            
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(linkBlue)
                        }
                        .frame(width: 48, height: 48)
                        
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Add bills, recharges and more!")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(linkBlue)
                            
                            Text("Mobile, electricity, DTH, LPG and more")
                                .font(.system(size: 13.5))
                                .foregroundColor(textSecondary)
                        }
                        
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - 3. Payment categories (3×3 Card Grid)
    private var paymentCategoriesSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Payment categories")
                    .font(.system(size: 21, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    triggerAlert(title: "All Categories", message: "Viewing all available bill payment categories.")
                } label: {
                    HStack(spacing: 4) {
                        Text("View all")
                            .font(.system(size: 14, weight: .semibold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(linkBlue)
                }
                .buttonStyle(.plain)
            }
            
            LazyVGrid(columns: threeColumns, spacing: 12) {
                ForEach(categories) { category in
                    Button {
                        triggerAlert(
                            title: category.title.replacingOccurrences(of: "\n", with: " "),
                            message: "Select a biller to pay or recharge."
                        )
                    } label: {
                        ZStack(alignment: .top) {
                            VStack(spacing: 10) {
                                Spacer(minLength: category.hasOffersBanner ? 22 : 14)
                                
                                Image(systemName: category.icon)
                                    .font(.system(size: 22, weight: .medium))
                                    .foregroundColor(linkBlue)
                                
                                Text(category.title)
                                    .font(.system(size: 13.5, weight: .medium))
                                    .foregroundColor(textPrimary)
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(1.5)
                                    .frame(minHeight: 36, alignment: .top)
                                
                                Spacer(minLength: 10)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 112)
                            
                            if category.hasOffersBanner {
                                Text("Offers")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundColor(offersGreenText)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 22)
                                    .background(offersGreenBg)
                            }
                        }
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.gray.opacity(0.12), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - 4. Suggestions for you (JioHotstar & Vi Prepaid)
    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Suggestions for you")
                .font(.system(size: 21, weight: .medium))
                .foregroundColor(textPrimary)
            
            HStack(alignment: .top, spacing: 26) {
                // JioHotstar
                Button {
                    triggerAlert(title: "JioHotstar", message: "Manage or renew your JioHotstar subscription.")
                } label: {
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.14, green: 0.56, blue: 0.98),
                                            Color(red: 0.48, green: 0.25, blue: 0.92),
                                            Color(red: 0.72, green: 0.16, blue: 0.78)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 60, height: 60)
                            
                            VStack(spacing: 2) {
                                Image(systemName: "sparkle")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                Text("JioHotstar")
                                    .font(.system(size: 9.5, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        
                        Text("JioHotstar")
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundColor(textPrimary)
                    }
                }
                .buttonStyle(.plain)
                
                // Vi Prepaid
                Button {
                    triggerAlert(title: "Vi Prepaid", message: "Recharge a Vi Prepaid mobile number.")
                } label: {
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(Color(red: 0.90, green: 0.08, blue: 0.16))
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Circle()
                                        .stroke(Color.gray.opacity(0.22), lineWidth: 1)
                                )
                            
                            ZStack(alignment: .topTrailing) {
                                Text("VI")
                                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Circle()
                                    .fill(Color(red: 1.00, green: 0.80, blue: 0.08))
                                    .frame(width: 8, height: 8)
                                    .offset(x: 2, y: 1)
                            }
                        }
                        
                        Text("Vi Prepaid")
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundColor(textPrimary)
                    }
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
        }
    }
    
    // MARK: - 5. Bharat Connect Footer
    private var bharatConnectFooter: some View {
        HStack(spacing: 6) {
            Spacer()
            Image(systemName: "arrow.left.arrow.right.square.fill")
                .font(.system(size: 22))
                .foregroundColor(textPrimary.opacity(0.85))
            VStack(alignment: .leading, spacing: -2) {
                Text("Bharat")
                    .font(.system(size: 13, weight: .bold))
                Text("Connect")
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundColor(textPrimary.opacity(0.85))
            Spacer()
        }
    }
    
    // MARK: - Add Bill / Recharge Sheet
    private var addBillSheet: some View {
        VStack(spacing: 16) {
            Text("Add Bill or Recharge")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 20)
            
            TextField("Nickname (e.g. Home Jio)", text: $newBillName)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(Color(red: 0.96, green: 0.97, blue: 0.98))
                .cornerRadius(12)
                .padding(.horizontal, 20)
            
            TextField("Mobile number or plan detail", text: $newBillDetail)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(Color(red: 0.96, green: 0.97, blue: 0.98))
                .cornerRadius(12)
                .padding(.horizontal, 20)
            
            Picker("Provider", selection: $newBillProvider) {
                Text("Jio").tag(PayUpiChecklistItem.ProviderBadge.jio)
                Text("Airtel").tag(PayUpiChecklistItem.ProviderBadge.airtel)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)
            
            Button {
                let name = newBillName.trimmingCharacters(in: .whitespacesAndNewlines)
                let detail = newBillDetail.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty {
                    let initial = String(name.prefix(1)).uppercased()
                    let newItem = PayUpiChecklistItem(
                        name: name,
                        serviceType: "Mobile recharge",
                        detail: detail.isEmpty ? "+91 98765 43210" : detail,
                        avatarLetter: initial,
                        avatarColor: newBillProvider == .airtel
                        ? Color(red: 0.67, green: 0.28, blue: 0.74)
                        : Color(red: 0.04, green: 0.31, blue: 0.65),
                        provider: newBillProvider
                    )
                    checklistItems.append(newItem)
                    newBillName = ""
                    newBillDetail = ""
                }
                showAddBillSheet = false
            } label: {
                Text("Add to Checklist")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 20)
            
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
    PayUpiBillsChecklistView()
}
