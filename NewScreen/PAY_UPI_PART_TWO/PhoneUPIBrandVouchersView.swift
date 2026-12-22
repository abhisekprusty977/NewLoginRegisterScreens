//
//  PhoneUPIBrandVouchersView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 22/12/26.
//

import SwiftUI

// MARK: - Models
enum VoucherTab: String, CaseIterable, Identifiable {
    case bestsellers = "Bestsellers"
    case specialDeals = "Special Deals"
    case newLaunches = "New Launches"
    
    var id: String { rawValue }
}

enum VoucherCategory: String, CaseIterable, Identifiable {
    case shopping = "Shopping"
    case grocery = "Grocery"
    case jewellery = "Jewellery"
    case travel = "Travel &\nTransport"
    case beauty = "Beauty &\nWellness"
    case dining = "Dining"
    case gaming = "Gaming"
    case misc = "Miscellaneous"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .shopping: return "bag"
        case .grocery: return "basket"
        case .jewellery: return "sparkles"
        case .travel: return "suitcase"
        case .beauty: return "leaf"
        case .dining: return "fork.knife"
        case .gaming: return "diamond"
        case .misc: return "star.circle"
        }
    }
}

struct BrandVoucherItem: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let startingPrice: Int
    let cashbackText: String?
    let tab: VoucherTab
    let category: VoucherCategory
    let logoText: String
    let logoBg: Color
    let logoFg: Color
    let hasBorder: Bool
}

// MARK: - Main Single-Page View
struct PhoneUPIBrandVouchersView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Interactive State
    @State private var selectedBannerPage: Int = 2
    @State private var searchText: String = ""
    @State private var selectedCategory: VoucherCategory? = nil
    @State private var selectedTab: VoucherTab = .bestsellers
    @State private var selectedVoucher: BrandVoucherItem? = nil
    @State private var purchaseAmount: String = "500"
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Design System Colors (Matched strictly to IMG_0410..IMG_0413)
    private let pageBg = Color(red: 0.96, green: 0.96, blue: 0.97)
    private let phonePePurple = Color(red: 0.39, green: 0.12, blue: 0.72)
    private let bannerDark = Color(red: 0.16, green: 0.02, blue: 0.27)
    private let bannerMid = Color(red: 0.27, green: 0.04, blue: 0.44)
    private let savingsGreenBg = Color(red: 0.93, green: 0.98, blue: 0.94)
    private let savingsGreenText = Color(red: 0.10, green: 0.56, blue: 0.22)
    private let textPrimary = Color(red: 0.10, green: 0.10, blue: 0.12)
    private let textSecondary = Color(red: 0.42, green: 0.43, blue: 0.46)
    private let dividerGray = Color.gray.opacity(0.18)
    
    // All Brand Vouchers (Matched verbatim to IMG_0411, IMG_0412, IMG_0413)
    private let allVouchers: [BrandVoucherItem] = [
        // --- Bestsellers (IMG_0411.PNG) ---
        BrandVoucherItem(name: "Peter England E-Voucher", startingPrice: 500, cashbackText: nil, tab: .bestsellers, category: .shopping, logoText: "PETER\nENGLAND", logoBg: Color(red: 0.02, green: 0.36, blue: 0.28), logoFg: .white, hasBorder: true),
        BrandVoucherItem(name: "Reliance Trends E-Gift Voucher", startingPrice: 100, cashbackText: "Get upto 5% Cashback*", tab: .bestsellers, category: .shopping, logoText: "TRENDS", logoBg: Color(white: 0.32), logoFg: .white, hasBorder: true),
        BrandVoucherItem(name: "Tanishq E-Voucher", startingPrice: 500, cashbackText: "Get flat 2% cashback*", tab: .bestsellers, category: .jewellery, logoText: "TANISHQ", logoBg: .white, logoFg: .black, hasBorder: true),
        BrandVoucherItem(name: "Allen Solly E-Voucher", startingPrice: 500, cashbackText: nil, tab: .bestsellers, category: .shopping, logoText: "AS", logoBg: .white, logoFg: Color(red: 0.04, green: 0.22, blue: 0.34), hasBorder: true),
        BrandVoucherItem(name: "Zepto E-Gift Card", startingPrice: 100, cashbackText: "Get flat 3% cashback*", tab: .bestsellers, category: .grocery, logoText: "zepto", logoBg: Color(red: 0.36, green: 0.16, blue: 0.56), logoFg: .white, hasBorder: false),
        BrandVoucherItem(name: "Van Heusen E-Voucher", startingPrice: 500, cashbackText: nil, tab: .bestsellers, category: .shopping, logoText: "VH", logoBg: .white, logoFg: .black, hasBorder: true),
        BrandVoucherItem(name: "Reliance Jio Mart E-Gift Card", startingPrice: 250, cashbackText: nil, tab: .bestsellers, category: .grocery, logoText: "JioMart", logoBg: Color(red: 0.00, green: 0.48, blue: 0.78), logoFg: .white, hasBorder: false),
        BrandVoucherItem(name: "Kalyan Gold Jewellers E-Voucher", startingPrice: 500, cashbackText: nil, tab: .bestsellers, category: .jewellery, logoText: "KALYAN", logoBg: Color(red: 0.86, green: 0.10, blue: 0.14), logoFg: .white, hasBorder: true),
        
        // --- Special Deals (IMG_0412.PNG) ---
        BrandVoucherItem(name: "BigBasket E-Voucher", startingPrice: 500, cashbackText: nil, tab: .specialDeals, category: .grocery, logoText: "bb", logoBg: Color(red: 0.62, green: 0.82, blue: 0.22), logoFg: .black, hasBorder: false),
        BrandVoucherItem(name: "Swiggy Money E-Voucher", startingPrice: 250, cashbackText: nil, tab: .specialDeals, category: .dining, logoText: "S", logoBg: .white, logoFg: .orange, hasBorder: true),
        BrandVoucherItem(name: "Reliance Jio Mart E-Gift Card", startingPrice: 250, cashbackText: nil, tab: .specialDeals, category: .grocery, logoText: "JioMart", logoBg: Color(red: 0.00, green: 0.48, blue: 0.78), logoFg: .white, hasBorder: false),
        BrandVoucherItem(name: "Taneira E-Voucher", startingPrice: 250, cashbackText: nil, tab: .specialDeals, category: .shopping, logoText: "TANEIRA", logoBg: .white, logoFg: Color(red: 0.56, green: 0.36, blue: 0.28), hasBorder: true),
        BrandVoucherItem(name: "Croma E-Voucher", startingPrice: 500, cashbackText: nil, tab: .specialDeals, category: .misc, logoText: "croma", logoBg: Color(red: 0.14, green: 0.62, blue: 0.58), logoFg: .white, hasBorder: true),
        BrandVoucherItem(name: "Reliance Smart Bazaar E-Gift Card", startingPrice: 250, cashbackText: nil, tab: .specialDeals, category: .grocery, logoText: "SMART\nBAZAAR", logoBg: Color(red: 0.96, green: 0.08, blue: 0.08), logoFg: .white, hasBorder: false),
        BrandVoucherItem(name: "Zomato E-Voucher", startingPrice: 500, cashbackText: nil, tab: .specialDeals, category: .dining, logoText: "zomato", logoBg: .white, logoFg: Color(red: 0.88, green: 0.14, blue: 0.20), hasBorder: true),
        
        // --- New Launches (IMG_0413.PNG) ---
        BrandVoucherItem(name: "Air India E-Gift Card", startingPrice: 100, cashbackText: nil, tab: .newLaunches, category: .travel, logoText: "AIR\nINDIA", logoBg: Color(red: 0.90, green: 0.08, blue: 0.22), logoFg: .white, hasBorder: false),
        BrandVoucherItem(name: "Zepto E-Gift Card", startingPrice: 100, cashbackText: "Get flat 3% cashback*", tab: .newLaunches, category: .grocery, logoText: "zepto", logoBg: Color(red: 0.36, green: 0.16, blue: 0.56), logoFg: .white, hasBorder: false),
        BrandVoucherItem(name: "Mia By Tanishq E-Voucher", startingPrice: 500, cashbackText: nil, tab: .newLaunches, category: .jewellery, logoText: "Mia", logoBg: .white, logoFg: .black, hasBorder: true),
        BrandVoucherItem(name: "Nykaa Fashion E-Gift Voucher", startingPrice: 10, cashbackText: nil, tab: .newLaunches, category: .beauty, logoText: "NYKAA\nFASHION", logoBg: .black, logoFg: Color(red: 0.96, green: 0.36, blue: 0.58), hasBorder: false),
        BrandVoucherItem(name: "Amazon Prime Shopping Edition", startingPrice: 399, cashbackText: nil, tab: .newLaunches, category: .shopping, logoText: "prime", logoBg: .white, logoFg: .black, hasBorder: true),
        BrandVoucherItem(name: "Reliance Jewels E-Gift Voucher", startingPrice: 250, cashbackText: nil, tab: .newLaunches, category: .jewellery, logoText: "Jewels", logoBg: Color(red: 0.72, green: 0.06, blue: 0.10), logoFg: .white, hasBorder: true),
        BrandVoucherItem(name: "Reliance Smart Point E-Gift Card", startingPrice: 250, cashbackText: nil, tab: .newLaunches, category: .grocery, logoText: "SMART\nPOINT", logoBg: Color(red: 0.96, green: 0.08, blue: 0.08), logoFg: .white, hasBorder: false),
        BrandVoucherItem(name: "Trends Footwear E-Gift Voucher", startingPrice: 250, cashbackText: nil, tab: .newLaunches, category: .shopping, logoText: "TRENDS", logoBg: .white, logoFg: .black, hasBorder: true)
    ]
    
    private var filteredVouchers: [BrandVoucherItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return allVouchers.filter { item in
            let matchesTab = (item.tab == selectedTab) || !query.isEmpty || selectedCategory != nil
            let matchesCategory = (selectedCategory == nil) || (item.category == selectedCategory)
            let matchesQuery = query.isEmpty || item.name.localizedCaseInsensitiveContains(query)
            return matchesTab && matchesCategory && matchesQuery
        }
    }
    
    private let categoryColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)
    
    var body: some View {
        ZStack {
            pageBg
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar
                
                // 2. Scrollable Content Body
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        // Top Purple Promo Banner (IMG_0410.jpg)
                        promoBannerCard
                            .padding(.horizontal, 12)
                            .padding(.top, 10)
                        
                        // Search by Brand Name Pill
                        searchBarView
                            .padding(.horizontal, 12)
                        
                        // 4x2 Categories Card
                        categoriesGridCard
                            .padding(.horizontal, 12)
                        
                        // "₹19 lakh saved / By 2 lakh customers" Banner
                        savingsStripCard
                            .padding(.horizontal, 12)
                        
                        // Tabbed Voucher List Card (Bestsellers / Special Deals / New Launches)
                        vouchersListSection
                    }
                    .padding(.bottom, 32)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(item: $selectedVoucher) { voucher in
            voucherPurchaseSheet(voucher)
                .presentationDetents([.height(340)])
                .presentationCornerRadius(24)
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Sticky Top Navigation Bar
    private var headerBar: some View {
        ZStack {
            Text("Brand Vouchers")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(textPrimary)
            
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundColor(textPrimary)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Button {
                    triggerAlert(
                        title: "Brand Vouchers Help",
                        message: "Buy instant E-Vouchers for top brands and earn cashback directly into your PhonePe wallet."
                    )
                } label: {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(textPrimary)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white)
    }
    
    // MARK: - 2. Top Promo Banner Card (IMG_0410.jpg)
    private var promoBannerCard: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [bannerDark, bannerMid],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Right Gift Box Illustration
            HStack {
                Spacer()
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 0.48, green: 0.24, blue: 0.84))
                        .frame(width: 118, height: 84)
                        .rotationEffect(.degrees(-8))
                        .offset(x: -14, y: 8)
                    Image(systemName: "gift.fill")
                        .font(.system(size: 74))
                        .foregroundColor(Color(red: 0.90, green: 0.26, blue: 0.26))
                        .offset(x: 24, y: 6)
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white)
                        .frame(width: 42, height: 42)
                        .overlay(
                            Text("TRENDS")
                                .font(.system(size: 7, weight: .heavy))
                                .foregroundColor(.black)
                        )
                        .rotationEffect(.degrees(-14))
                        .offset(x: -44, y: -20)
                }
                .padding(.trailing, 10)
            }
            
            // Left Copy + CTA
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Spacer()
                    Text("*T&C Apply")
                        .font(.system(size: 9.5))
                        .foregroundColor(.white.opacity(0.65))
                }
                
                Text("Buy E-Voucher & get")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white)
                    .padding(.top, 8)
                
                Text("Flat 5% Cashback*")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 2)
                
                Button {
                    selectedTab = .bestsellers
                    triggerAlert(title: "Flat 5% Cashback*", message: "Browse eligible brand E-Vouchers below to earn up to 5% cashback.")
                } label: {
                    HStack(spacing: 4) {
                        Text("Buy now")
                            .font(.system(size: 13, weight: .bold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10.5, weight: .bold))
                    }
                    .foregroundColor(textPrimary)
                    .padding(.horizontal, 16)
                    .frame(height: 32)
                    .background(Color.white)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 14)
                
                Spacer()
                
                HStack {
                    Text("*Offer is not applicable on Credit Card Payments")
                        .font(.system(size: 8.5))
                        .foregroundColor(.white.opacity(0.65))
                    Spacer()
                }
            }
            .padding(14)
            
            // Pagination Dots
            HStack(spacing: 5) {
                ForEach(0..<4, id: \.self) { idx in
                    Capsule()
                        .fill(selectedBannerPage == idx ? Color.white : Color.white.opacity(0.45))
                        .frame(width: selectedBannerPage == idx ? 14 : 5, height: 5)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedBannerPage = idx
                            }
                        }
                }
            }
            .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 158)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    
    // MARK: - 3. Search Bar Pill
    private var searchBarView: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(textPrimary)
            
            TextField("Search by Brand Name", text: $searchText)
                .font(.system(size: 15.5))
                .foregroundColor(textPrimary)
                .autocorrectionDisabled(true)
            
            if !searchText.isEmpty {
                Button { searchText = "" } label: {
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
        .overlay(
            Capsule()
                .stroke(Color.gray.opacity(0.18), lineWidth: 1)
        )
    }
    
    // MARK: - 4. 4x2 Categories Grid Card
    private var categoriesGridCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Categories")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(textPrimary)
                Spacer()
                if selectedCategory != nil {
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedCategory = nil
                        }
                    } label: {
                        Text("Clear")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(phonePePurple)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            LazyVGrid(columns: categoryColumns, spacing: 20) {
                ForEach(VoucherCategory.allCases) { category in
                    let isSelected = (selectedCategory == category)
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedCategory = isSelected ? nil : category
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: category.icon)
                                .font(.system(size: 24, weight: .regular))
                                .foregroundColor(phonePePurple)
                                .frame(height: 30)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(isSelected ? phonePePurple.opacity(0.12) : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            
                            Text(category.rawValue)
                                .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                                .foregroundColor(isSelected ? phonePePurple : textPrimary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    
    // MARK: - 5. "₹19 lakh saved" Strip Card
    private var savingsStripCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("₹19 lakh saved")
                    .font(.system(size: 15.5, weight: .bold))
                    .foregroundColor(savingsGreenText)
                Text("By 2 lakh customers")
                    .font(.system(size: 12.5))
                    .foregroundColor(textPrimary)
            }
            
            Spacer()
            
            // Mini Brand Icons Cluster (Swiggy, Nykaa, Myntra vibe)
            HStack(spacing: -8) {
                miniBrandBadge("S", bg: .white, fg: .orange)
                miniBrandBadge("NYK", bg: .white, fg: .pink)
                miniBrandBadge("M", bg: .white, fg: .red)
                miniBrandBadge("my", bg: Color(red: 0.96, green: 0.16, blue: 0.24), fg: .white)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            LinearGradient(
                colors: [savingsGreenBg, Color.white],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.green.opacity(0.12), lineWidth: 1)
        )
    }
    
    private func miniBrandBadge(_ text: String, bg: Color, fg: Color) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(bg)
            .frame(width: 30, height: 30)
            .overlay(
                Text(text)
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundColor(fg)
            )
            .shadow(color: .black.opacity(0.08), radius: 3, x: 0, y: 1)
    }
    
    // MARK: - 6. Tabbed Vouchers List Card
    private var vouchersListSection: some View {
        VStack(spacing: 0) {
            // 3-Tab Switcher
            HStack(spacing: 0) {
                ForEach(VoucherTab.allCases) { tab in
                    let isSelected = (selectedTab == tab)
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedTab = tab
                        }
                    } label: {
                        VStack(spacing: 12) {
                            Text(tab.rawValue)
                                .font(.system(size: 14.5, weight: .semibold))
                                .foregroundColor(isSelected ? phonePePurple : textSecondary)
                                .padding(.top, 14)
                            
                            Rectangle()
                                .fill(isSelected ? phonePePurple : Color.clear)
                                .frame(height: 3)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(Color.white)
            
            Divider()
                .background(dividerGray)
            
            // Filtered Voucher Rows
            if filteredVouchers.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 28, weight: .light))
                        .foregroundColor(.gray.opacity(0.6))
                    Text("No brand vouchers found")
                        .font(.system(size: 14.5, weight: .medium))
                        .foregroundColor(textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 48)
                .background(Color.white)
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(filteredVouchers) { voucher in
                        voucherRow(voucher)
                        Divider()
                            .padding(.leading, 88)
                            .background(dividerGray)
                    }
                }
                .background(Color.white)
            }
        }
    }
    
    private func voucherRow(_ voucher: BrandVoucherItem) -> some View {
        Button {
            purchaseAmount = "\(voucher.startingPrice)"
            selectedVoucher = voucher
        } label: {
            HStack(spacing: 16) {
                // Brand Logo Tile
                Text(voucher.logoText)
                    .font(.system(size: voucher.logoText.count > 6 ? 8 : 11, weight: .heavy))
                    .foregroundColor(voucher.logoFg)
                    .multilineTextAlignment(.center)
                    .frame(width: 56, height: 56)
                    .background(voucher.logoBg)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(voucher.hasBorder ? Color.gray.opacity(0.22) : Color.clear, lineWidth: 1)
                    )
                
                // Voucher Name, Starting Price & Optional Cashback Badge
                VStack(alignment: .leading, spacing: 5) {
                    Text(voucher.name)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(textPrimary)
                        .multilineTextAlignment(.leading)
                    
                    Text("From: ₹\(voucher.startingPrice)")
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                    
                    if let cashback = voucher.cashbackText {
                        HStack(spacing: 6) {
                            ZStack {
                                Circle()
                                    .fill(savingsGreenText)
                                    .frame(width: 15, height: 15)
                                Text("%")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            Text(cashback)
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundColor(savingsGreenText)
                        }
                        .padding(.top, 1)
                    }
                }
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Voucher Purchase Sheet
    private func voucherPurchaseSheet(_ voucher: BrandVoucherItem) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Text(voucher.logoText)
                    .font(.system(size: 9.5, weight: .heavy))
                    .foregroundColor(voucher.logoFg)
                    .frame(width: 48, height: 48)
                    .background(voucher.logoBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(dividerGray, lineWidth: 1))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(voucher.name)
                        .font(.system(size: 17.5, weight: .bold))
                        .foregroundColor(textPrimary)
                    if let cashback = voucher.cashbackText {
                        Text(cashback)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(savingsGreenText)
                    }
                }
                Spacer()
            }
            .padding(.top, 24)
            
            Text("Enter Voucher Amount (min ₹\(voucher.startingPrice))")
                .font(.system(size: 13.5, weight: .medium))
                .foregroundColor(textSecondary)
            
            HStack(spacing: 4) {
                Text("₹")
                    .font(.system(size: 18, weight: .semibold))
                TextField("\(voucher.startingPrice)", text: $purchaseAmount)
                    .font(.system(size: 18, weight: .semibold))
                    .keyboardType(.numberPad)
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(pageBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            
            Spacer()
            
            Button {
                let amt = Int(purchaseAmount) ?? voucher.startingPrice
                selectedVoucher = nil
                triggerAlert(
                    title: "Proceeding to Pay",
                    message: "Purchasing ₹\(amt) \(voucher.name)."
                )
            } label: {
                Text("Buy E-Voucher for ₹\(purchaseAmount.isEmpty ? "\(voucher.startingPrice)" : purchaseAmount)")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(phonePePurple)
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
    PhoneUPIBrandVouchersView()
}
