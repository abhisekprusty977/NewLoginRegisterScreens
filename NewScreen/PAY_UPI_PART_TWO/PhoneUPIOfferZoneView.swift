//
//  PhoneUPIOfferZoneView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 22/12/26.
//

import SwiftUI

// MARK: - Models
enum OfferCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case beauty = "Beauty"
    case health = "Health"
    case electronics = "Electronics"
    case fashion = "Fashion"
    case entertainment = "Entertainment"
    case food = "Food"
    case grocery = "Grocery"
    case payments = "Payments"
    case others = "Others"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2.fill"
        case .beauty: return "paintbrush.pointed"
        case .health: return "dumbbell"
        case .electronics: return "iphone"
        case .fashion: return "handbag"
        case .entertainment: return "play.circle"
        case .food: return "takeoutbag.and.cup.and.straw"
        case .grocery: return "bag"
        case .payments: return "indianrupeesign.circle"
        case .others: return "ellipsis.circle.fill"
        }
    }
}

struct PhonePeFeaturedOffer: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let brandTag: String
    let badgeText: String
    let backgroundColors: [Color]
    let accentColor: Color
}

struct RewardStoreOffer: Identifiable, Equatable {
    let id = UUID()
    let brand: String
    let title: String
    let category: OfferCategory
    let logoText: String
    let bannerColors: [Color]
    let bannerIcon: String
    let logoBackground: Color
    let logoForeground: Color
    let isDarkCard: Bool
    let terms: String
}

// MARK: - Main Single-Page View
struct PhoneUPIOfferZoneView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Interactive State
    @State private var selectedCategory: OfferCategory = .all
    @State private var savedOfferIDs: Set<UUID> = []
    @State private var showSavedOnly: Bool = false
    @State private var isSearchVisible: Bool = false
    @State private var searchText: String = ""
    @State private var selectedReward: RewardStoreOffer? = nil
    @State private var selectedFeatured: PhonePeFeaturedOffer? = nil
    @State private var showBackToTop: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Design System Colors (Matched to IMG_0400..IMG_0409)
    private let lavenderTop = Color(red: 0.92, green: 0.89, blue: 0.99)
    private let lavenderBottom = Color(red: 0.96, green: 0.94, blue: 1.00)
    private let phonePePurple = Color(red: 0.38, green: 0.14, blue: 0.66)
    private let textPrimary = Color(red: 0.10, green: 0.10, blue: 0.12)
    private let textSecondary = Color(red: 0.40, green: 0.41, blue: 0.45)
    private let cardBorder = Color.gray.opacity(0.16)
    private let sectionDividerColor = Color(red: 0.94, green: 0.94, blue: 0.96)
    
    // Featured PhonePe Offers Carousel (IMG_0400.jpg)
    private let phonePeOffers: [PhonePeFeaturedOffer] = [
        PhonePeFeaturedOffer(
            title: "₹100* Cashba...",
            subtitle: "Pay via Wallet\nat Cinépolis",
            brandTag: "cinépolis",
            badgeText: "WALLET",
            backgroundColors: [Color(red: 0.30, green: 0.04, blue: 0.48), Color(red: 0.48, green: 0.10, blue: 0.68)],
            accentColor: .green
        ),
        PhonePeFeaturedOffer(
            title: "Up to ₹100 Off*",
            subtitle: "Use RuPay Credit\nCard at District Mo...",
            brandTag: "district",
            badgeText: "RuPay",
            backgroundColors: [Color(red: 0.04, green: 0.24, blue: 0.28), Color(red: 0.08, green: 0.38, blue: 0.42)],
            accentColor: .cyan
        ),
        PhonePeFeaturedOffer(
            title: "₹300* Cash...",
            subtitle: "Use RuPay Card on\nUPI on Tata CLiQ",
            brandTag: "TATA CLiQ",
            badgeText: "UPI",
            backgroundColors: [Color(red: 0.08, green: 0.10, blue: 0.32), Color(red: 0.20, green: 0.14, blue: 0.50)],
            accentColor: .orange
        )
    ]
    
    // Rewards Store Offers (Populated from IMG_0400..IMG_0409)
    private let rewardOffers: [RewardStoreOffer] = [
        RewardStoreOffer(brand: "PUMA", title: "Flat 40% + Extra 10% Off*", category: .fashion, logoText: "PUMA", bannerColors: [Color(white: 0.95), Color(white: 0.85)], bannerIcon: "figure.run", logoBackground: .white, logoForeground: .black, isDarkCard: false, terms: "Valid on select End of Season Sale styles."),
        RewardStoreOffer(brand: "Lenskart", title: "Free* Lenskart Gold Membership", category: .fashion, logoText: "lenskart", bannerColors: [Color(red: 0.34, green: 0.18, blue: 0.12), Color(red: 0.14, green: 0.08, blue: 0.06)], bannerIcon: "eyeglasses", logoBackground: .white, logoForeground: .black, isDarkCard: true, terms: "Unlock Buy 1 Get 1 & Gold perks."),
        RewardStoreOffer(brand: "Nykaa", title: "Up to 50% Off *+ Extra 20% Off", category: .beauty, logoText: "NYKAA", bannerColors: [Color(red: 0.05, green: 0.26, blue: 0.18), Color(red: 0.02, green: 0.14, blue: 0.10)], bannerIcon: "sparkles", logoBackground: .white, logoForeground: .black, isDarkCard: true, terms: "Applicable on minimum order of ₹999."),
        RewardStoreOffer(brand: "Vaku Luxos", title: "Get Bluetooth Calling SmartWatch @ ₹599*", category: .electronics, logoText: "VL", bannerColors: [Color(white: 0.96), Color(white: 0.88)], bannerIcon: "applewatch", logoBackground: .white, logoForeground: .black, isDarkCard: false, terms: "Includes 6 months manufacturer warranty."),
        RewardStoreOffer(brand: "Story TV", title: "Watch All Your Favourite Shows Free With a ₹1* Trial", category: .entertainment, logoText: "STORY\nTV", bannerColors: [Color(red: 0.44, green: 0.02, blue: 0.30), Color(red: 0.14, green: 0.02, blue: 0.12)], bannerIcon: "tv.fill", logoBackground: Color(red: 0.86, green: 0.08, blue: 0.48), logoForeground: .white, isDarkCard: true, terms: "₹1 trial auto-renews unless cancelled."),
        RewardStoreOffer(brand: "Minimalist", title: "Flat ₹300 Off*", category: .beauty, logoText: "Minimalist", bannerColors: [Color(red: 0.96, green: 0.95, blue: 0.97), Color(red: 0.90, green: 0.88, blue: 0.92)], bannerIcon: "drop.fill", logoBackground: .white, logoForeground: .black, isDarkCard: false, terms: "Valid on skincare orders above ₹1,199."),
        RewardStoreOffer(brand: "Vaku Luxos", title: "Get RESO True Wireless Earbuds @ ₹499*", category: .electronics, logoText: "VL", bannerColors: [Color(white: 0.36), Color(white: 0.18)], bannerIcon: "earbuds", logoBackground: .white, logoForeground: .black, isDarkCard: true, terms: "Limited stock promotional offer."),
        RewardStoreOffer(brand: "Gadget Lane", title: "Get Wireless Bluetooth Pro 2 Earbuds @ ₹299*", category: .electronics, logoText: "GADGET\nLANE", bannerColors: [Color(white: 0.18), Color(white: 0.06)], bannerIcon: "airpodspro", logoBackground: .white, logoForeground: .teal, isDarkCard: true, terms: "Pay using PhonePe UPI for extra savings."),
        RewardStoreOffer(brand: "Bellavita", title: "Buy Any 2 Perfumes (100ml) at ₹599*", category: .beauty, logoText: "BELLAVITA", bannerColors: [Color(red: 0.42, green: 0.14, blue: 0.06), Color(red: 0.12, green: 0.04, blue: 0.02)], bannerIcon: "flame.fill", logoBackground: .white, logoForeground: .black, isDarkCard: true, terms: "Choose from Devil, Pure Musk & more."),
        RewardStoreOffer(brand: "Bellavita", title: "Flat ₹550 Off* on Premium Perfumes", category: .beauty, logoText: "BELLAVITA", bannerColors: [Color(red: 0.08, green: 0.24, blue: 0.34), Color(red: 0.04, green: 0.10, blue: 0.18)], bannerIcon: "sparkles", logoBackground: .white, logoForeground: .black, isDarkCard: true, terms: "Applicable on Night Fever & Narco packs."),
        RewardStoreOffer(brand: "GIVA", title: "Flat 28% Off*", category: .fashion, logoText: "GIVA", bannerColors: [Color(red: 0.50, green: 0.04, blue: 0.12), Color(red: 0.24, green: 0.02, blue: 0.06)], bannerIcon: "heart.fill", logoBackground: .white, logoForeground: .black, isDarkCard: true, terms: "Valid on sterling silver jewellery."),
        RewardStoreOffer(brand: "Vaku Luxos", title: "Get 10k mAh Powerbank @ ₹599*", category: .electronics, logoText: "VL", bannerColors: [Color(red: 0.78, green: 0.88, blue: 0.96), Color(red: 0.56, green: 0.72, blue: 0.88)], bannerIcon: "battery.100percent.bolt", logoBackground: .white, logoForeground: .black, isDarkCard: false, terms: "Fast charging dual-port support."),
        RewardStoreOffer(brand: "AGEasy", title: "Get Compact Massager by AGEasy for ₹899*", category: .health, logoText: "AGEasy", bannerColors: [Color(white: 0.88), Color(white: 0.76)], bannerIcon: "waveform.path.ecg", logoBackground: .white, logoForeground: .pink, isDarkCard: false, terms: "Includes 4 interchangeable heads."),
        RewardStoreOffer(brand: "AJIO", title: "Flat ₹400 Off* on minimum order value of ₹2...", category: .fashion, logoText: "AJIO", bannerColors: [Color(red: 0.78, green: 0.42, blue: 0.18), Color(red: 0.48, green: 0.20, blue: 0.08)], bannerIcon: "tshirt.fill", logoBackground: .white, logoForeground: .black, isDarkCard: true, terms: "Valid on festive & casual apparel."),
        RewardStoreOffer(brand: "Zop", title: "Get Stereo Bluetooth Headphone at ₹399*", category: .electronics, logoText: "zop", bannerColors: [Color(red: 0.62, green: 0.26, blue: 0.08), Color(red: 0.18, green: 0.08, blue: 0.02)], bannerIcon: "headphones", logoBackground: Color(red: 0.42, green: 0.06, blue: 0.18), logoForeground: .white, isDarkCard: true, terms: "Over-ear wireless headphones offer."),
        RewardStoreOffer(brand: "The Derma Co", title: "Buy 1 Get 1 Free* + Extra 5% Discount", category: .beauty, logoText: "derma", bannerColors: [Color(red: 0.76, green: 0.68, blue: 0.94), Color(red: 0.58, green: 0.48, blue: 0.84)], bannerIcon: "drop.circle.fill", logoBackground: .white, logoForeground: .teal, isDarkCard: false, terms: "Add 2 eligible products to cart."),
        RewardStoreOffer(brand: "Dot & Key", title: "Flat 30% Off*", category: .beauty, logoText: "DOT & KEY", bannerColors: [Color(red: 0.99, green: 0.72, blue: 0.22), Color(red: 0.98, green: 0.50, blue: 0.32)], bannerIcon: "sun.max.fill", logoBackground: .white, logoForeground: .orange, isDarkCard: false, terms: "Valid on Vitamin C & sunscreen range."),
        RewardStoreOffer(brand: "Mamaearth", title: "Buy 1 Get 1 Free* + Extra 5% Discount", category: .beauty, logoText: "mamaearth", bannerColors: [Color(red: 0.86, green: 0.66, blue: 0.40), Color(red: 0.72, green: 0.50, blue: 0.26)], bannerIcon: "leaf.fill", logoBackground: .white, logoForeground: .green, isDarkCard: false, terms: "Valid on select skincare combos."),
        RewardStoreOffer(brand: "mCaffeine", title: "Buy 2 & Get 2 FREE* + Extra 5% Off", category: .beauty, logoText: "mCaffeine", bannerColors: [Color(red: 0.74, green: 0.84, blue: 0.92), Color(red: 0.58, green: 0.70, blue: 0.82)], bannerIcon: "cup.and.saucer.fill", logoBackground: .white, logoForeground: .teal, isDarkCard: false, terms: "Applicable on coffee body care."),
        RewardStoreOffer(brand: "The Man Company", title: "Buy Any 6 Perfumes at Just ₹499*", category: .beauty, logoText: "TMC", bannerColors: [Color(red: 0.54, green: 0.04, blue: 0.08), Color(red: 0.20, green: 0.02, blue: 0.04)], bannerIcon: "gift.fill", logoBackground: .white, logoForeground: .black, isDarkCard: true, terms: "Curated miniature perfume gift box."),
        RewardStoreOffer(brand: "Zouk", title: "Flat ₹500 Off*", category: .fashion, logoText: "zouk.", bannerColors: [Color(red: 0.80, green: 0.88, blue: 0.92), Color(red: 0.64, green: 0.74, blue: 0.80)], bannerIcon: "backpack.fill", logoBackground: .white, logoForeground: .teal, isDarkCard: false, terms: "Valid on handcrafted bags & wallets."),
        RewardStoreOffer(brand: "Audible", title: "Get 3 months Audible Premium Plus at ₹5*", category: .entertainment, logoText: "audible", bannerColors: [Color(red: 0.90, green: 0.92, blue: 0.96), Color(red: 0.78, green: 0.82, blue: 0.88)], bannerIcon: "headphones.circle.fill", logoBackground: .white, logoForeground: .orange, isDarkCard: false, terms: "New Audible members only."),
        RewardStoreOffer(brand: "RENEE", title: "Flat 25% Off*", category: .beauty, logoText: "RENEE", bannerColors: [Color(red: 0.88, green: 0.72, blue: 0.80), Color(red: 0.68, green: 0.50, blue: 0.62)], bannerIcon: "wand.and.stars", logoBackground: .black, logoForeground: .white, isDarkCard: false, terms: "Valid on lipsticks & fragrances."),
        RewardStoreOffer(brand: "MuscleBlaze", title: "Flat ₹150 Off*", category: .health, logoText: "MB", bannerColors: [Color(red: 0.16, green: 0.24, blue: 0.30), Color(red: 0.06, green: 0.10, blue: 0.14)], bannerIcon: "figure.strengthtraining.traditional", logoBackground: .black, logoForeground: .yellow, isDarkCard: true, terms: "Minimum cart value ₹1,499."),
        RewardStoreOffer(brand: "Chemist At Play", title: "Flat ₹250 Off*", category: .beauty, logoText: "CAP", bannerColors: [Color(red: 0.44, green: 0.82, blue: 0.96), Color(red: 0.62, green: 0.46, blue: 0.92)], bannerIcon: "pills.fill", logoBackground: .white, logoForeground: .black, isDarkCard: false, terms: "Ceramide-based body care offer."),
        RewardStoreOffer(brand: "Bare Anatomy", title: "Flat ₹449 Off* on ₹898", category: .beauty, logoText: "BARE", bannerColors: [Color(red: 0.82, green: 0.76, blue: 0.92), Color(red: 0.68, green: 0.62, blue: 0.82)], bannerIcon: "comb.fill", logoBackground: .white, logoForeground: .black, isDarkCard: false, terms: "Valid on hair care routines."),
        RewardStoreOffer(brand: "Coffeeza", title: "Flat 10% Off* + Free Shipping", category: .food, logoText: "COFFEEZA", bannerColors: [Color(red: 0.76, green: 0.64, blue: 0.88), Color(red: 0.60, green: 0.48, blue: 0.74)], bannerIcon: "mug.fill", logoBackground: .white, logoForeground: .black, isDarkCard: false, terms: "Applicable on hazelnut instant coffee."),
        RewardStoreOffer(brand: "PALMONAS", title: "Flat ₹1000 Off*", category: .fashion, logoText: "PALMONAS", bannerColors: [Color(red: 0.48, green: 0.16, blue: 0.16), Color(red: 0.24, green: 0.08, blue: 0.08)], bannerIcon: "diamond.fill", logoBackground: .white, logoForeground: .black, isDarkCard: true, terms: "Valid on demi-fine jewellery."),
        RewardStoreOffer(brand: "Times Prime", title: "Get Times Prime 3 Months Membership at Just ₹699*", category: .entertainment, logoText: "TIMES\nPRIME", bannerColors: [Color(red: 0.78, green: 0.70, blue: 0.96), Color(red: 0.56, green: 0.46, blue: 0.84)], bannerIcon: "play.tv.fill", logoBackground: Color(red: 0.28, green: 0.08, blue: 0.44), logoForeground: .white, isDarkCard: false, terms: "All-in-one OTT & dining bundle."),
        // Others Category (Matched verbatim to IMG_0409.jpg)
        RewardStoreOffer(brand: "PlayHaus", title: "Flat ₹100 Off* on Purchase of Hop It Marble Puzzle", category: .others, logoText: "PH", bannerColors: [Color(red: 0.16, green: 0.06, blue: 0.44), Color(red: 0.08, green: 0.02, blue: 0.26)], bannerIcon: "puzzlepiece.fill", logoBackground: Color(red: 0.72, green: 0.90, blue: 0.24), logoForeground: .black, isDarkCard: true, terms: "Applicable on Hop It Marble Puzzle."),
        RewardStoreOffer(brand: "PlayHaus", title: "Flat ₹500 Off* on Orders Above ₹2499", category: .others, logoText: "PH", bannerColors: [Color(red: 0.04, green: 0.18, blue: 0.22), Color(red: 0.02, green: 0.08, blue: 0.12)], bannerIcon: "gamecontroller.fill", logoBackground: Color(red: 0.72, green: 0.90, blue: 0.24), logoForeground: .black, isDarkCard: true, terms: "Minimum order value ₹2,499."),
        RewardStoreOffer(brand: "PlayHaus", title: "Flat ₹100 Off* on Purchase of Slam 10 Card Game", category: .others, logoText: "PH", bannerColors: [Color(red: 0.36, green: 0.04, blue: 0.06), Color(red: 0.18, green: 0.02, blue: 0.04)], bannerIcon: "rectangle.stack.fill", logoBackground: Color(red: 0.72, green: 0.90, blue: 0.24), logoForeground: .black, isDarkCard: true, terms: "Applicable on Slam 10 Card Game.")
    ]
    
    private var filteredRewards: [RewardStoreOffer] {
        rewardOffers.filter { offer in
            let matchesCategory = (selectedCategory == .all) || (offer.category == selectedCategory)
            let matchesSaved = !showSavedOnly || savedOfferIDs.contains(offer.id)
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
            || offer.brand.localizedCaseInsensitiveContains(query)
            || offer.title.localizedCaseInsensitiveContains(query)
            return matchesCategory && matchesSaved && matchesSearch
        }
    }
    
    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            ScrollViewReader { proxy in
                VStack(spacing: 0) {
                    // 1. Sticky Top Lavender Header + Category Tabs
                    VStack(spacing: 0) {
                        topNavBar
                        
                        if isSearchVisible {
                            searchBarField
                                .padding(.horizontal, 16)
                                .padding(.bottom, 10)
                        }
                        
                        // "Offer Zone" Title + "Savings" Pill
                        HStack {
                            Text("Offer Zone")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(textPrimary)
                            
                            Spacer()
                            
                            Button {
                                triggerAlert(
                                    title: "Total Savings",
                                    message: "You have saved \(savedOfferIDs.count) offer(s) in your Offer Zone."
                                )
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "indianrupeesign.circle.fill")
                                        .font(.system(size: 15))
                                        .foregroundColor(.orange)
                                    Text("Savings")
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                }
                                .padding(.horizontal, 14)
                                .frame(height: 34)
                                .background(Color.white.opacity(0.92))
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(Color.gray.opacity(0.18), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 14)
                        
                        // Horizontally Scrollable Category Tabs
                        categoryTabBar
                    }
                    .background(
                        LinearGradient(
                            colors: [lavenderTop, lavenderBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea(edges: .top)
                    )
                    
                    // 2. Scrollable Content Body
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            Color.clear
                                .frame(height: 0)
                                .id("TOP_ANCHOR")
                            
                            if selectedCategory == .all && !showSavedOnly && searchText.isEmpty {
                                // PhonePe Offers Carousel (IMG_0400.jpg)
                                phonePeOffersSection
                                    .padding(.top, 18)
                                
                                // "464k people saved these" Strip (IMG_0400.jpg)
                                popularSavedSection
                                    .padding(.top, 22)
                                
                                // "Discover Brand Vouchers" Banner (IMG_0400.jpg)
                                brandVouchersBanner
                                    .padding(.horizontal, 16)
                                    .padding(.top, 22)
                                    .padding(.bottom, 18)
                                    .onAppear {
                                        withAnimation { showBackToTop = false }
                                    }
                                    .onDisappear {
                                        withAnimation { showBackToTop = true }
                                    }
                                
                                Rectangle()
                                    .fill(sectionDividerColor)
                                    .frame(height: 8)
                            }
                            
                            // Rewards Store 2-Column Grid (IMG_0401..IMG_0409)
                            rewardsStoreSection
                                .padding(.horizontal, 16)
                                .padding(.top, 18)
                                .padding(.bottom, 86)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                
                // 3. Floating "↑ Back to top" Pill Button
                if showBackToTop {
                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            proxy.scrollTo("TOP_ANCHOR", anchor: .top)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.up")
                                .font(.system(size: 13, weight: .bold))
                            Text("Back to top")
                                .font(.system(size: 13.5, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .frame(height: 36)
                        .background(Color(white: 0.14))
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.22), radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 18)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(item: $selectedReward) { offer in
            offerDetailSheet(offer)
                .presentationDetents([.height(340)])
                .presentationCornerRadius(24)
        }
        .sheet(item: $selectedFeatured) { offer in
            featuredOfferSheet(offer)
                .presentationDetents([.height(270)])
                .presentationCornerRadius(24)
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Top Navigation Bar
    private var topNavBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(textPrimary)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            HStack(spacing: 6) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isSearchVisible.toggle()
                        if !isSearchVisible { searchText = "" }
                    }
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(isSearchVisible ? phonePePurple : textPrimary)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
                
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showSavedOnly.toggle()
                    }
                } label: {
                    Image(systemName: showSavedOnly ? "heart.fill" : "heart")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(showSavedOnly ? .red : textPrimary)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
                
                Button {
                    triggerAlert(
                        title: "Offer Zone Help",
                        message: "Tap the heart icon on any offer to save it for later, or browse by category tabs."
                    )
                } label: {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(textPrimary)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 4)
    }
    
    private var searchBarField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(textSecondary)
            TextField("Search brands or offers...", text: $searchText)
                .font(.system(size: 15))
                .foregroundColor(textPrimary)
            if !searchText.isEmpty {
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 40)
        .background(Color.white)
        .clipShape(Capsule())
    }
    
    // MARK: - Category Tab Bar
    private var categoryTabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 28) {
                ForEach(OfferCategory.allCases) { category in
                    let isSelected = (selectedCategory == category)
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedCategory = category
                            showSavedOnly = false
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: category.icon)
                                .font(.system(size: 19, weight: isSelected ? .semibold : .regular))
                                .foregroundColor(isSelected ? textPrimary : textSecondary)
                            
                            Text(category.rawValue)
                                .font(.system(size: 12.5, weight: isSelected ? .semibold : .regular))
                                .foregroundColor(isSelected ? textPrimary : textSecondary)
                            
                            Rectangle()
                                .fill(isSelected ? phonePePurple : Color.clear)
                                .frame(height: 3)
                        }
                        .frame(minWidth: 52)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
        }
    }
    
    // MARK: - PhonePe Offers Horizontal Carousel (IMG_0400.jpg)
    private var phonePeOffersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("PhonePe Offers")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    triggerAlert(title: "PhonePe Offers", message: "Showing all wallet and RuPay cashback offers.")
                } label: {
                    Text("View All")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(phonePePurple)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(phonePeOffers) { offer in
                        Button {
                            selectedFeatured = offer
                        } label: {
                            VStack(alignment: .leading, spacing: 0) {
                                ZStack(alignment: .topTrailing) {
                                    LinearGradient(colors: offer.backgroundColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                                        .frame(width: 152, height: 100)
                                    
                                    VStack(spacing: 6) {
                                        Text(offer.brandTag)
                                            .font(.system(size: 15, weight: .heavy))
                                            .foregroundColor(.white)
                                        Text(offer.badgeText)
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(offer.accentColor.opacity(0.85))
                                            .clipShape(Capsule())
                                    }
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                }
                                .clipped()
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(offer.title)
                                        .font(.system(size: 14.5, weight: .bold))
                                        .foregroundColor(textPrimary)
                                        .lineLimit(1)
                                    Text(offer.subtitle)
                                        .font(.system(size: 12))
                                        .foregroundColor(textSecondary)
                                        .lineLimit(2)
                                }
                                .padding(10)
                            }
                            .frame(width: 152)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(cardBorder, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    // MARK: - 464k People Saved These Strip (IMG_0400.jpg)
    private var popularSavedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("464k people saved these")
                .font(.system(size: 16.5, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.horizontal, 16)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(rewardOffers.prefix(4)) { offer in
                        rewardGridCard(offer)
                            .frame(width: 152)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
    
    // MARK: - Discover Brand Vouchers Banner (IMG_0400.jpg)
    private var brandVouchersBanner: some View {
        Button {
            triggerAlert(title: "Brand Vouchers", message: "Browse vouchers from Uber, Amazon, Flipkart, and more.")
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text("Discover Brand Vouchers")
                            .font(.system(size: 15.5, weight: .bold))
                            .foregroundColor(textPrimary)
                        Circle()
                            .fill(textPrimary)
                            .frame(width: 20, height: 20)
                            .overlay(
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                            )
                    }
                    Text("Save more with vouchers")
                        .font(.system(size: 12.5))
                        .foregroundColor(textSecondary)
                }
                
                Spacer()
                
                ZStack {
                    voucherCircle("Uber", offset: CGSize(width: 12, height: -12))
                    voucherCircle("a", offset: CGSize(width: -12, height: 2))
                    voucherCircle("F", offset: CGSize(width: 14, height: 14))
                }
                .frame(width: 56, height: 50)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(cardBorder, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
    
    private func voucherCircle(_ label: String, offset: CGSize) -> some View {
        Circle()
            .fill(textPrimary)
            .frame(width: 24, height: 24)
            .overlay(
                Text(label)
                    .font(.system(size: label.count > 1 ? 7 : 11, weight: .bold))
                    .foregroundColor(.white)
            )
            .offset(offset)
    }
    
    // MARK: - Rewards Store 2-Column Grid (IMG_0401..IMG_0409)
    private var rewardsStoreSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(showSavedOnly ? "Saved offers" : "Rewards store")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                if showSavedOnly || !searchText.isEmpty {
                    Text("\(filteredRewards.count) offers")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(textSecondary)
                }
            }
            
            if filteredRewards.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: showSavedOnly ? "heart.slash" : "tag.slash")
                        .font(.system(size: 32, weight: .light))
                        .foregroundColor(.gray.opacity(0.6))
                    Text(showSavedOnly ? "No saved offers yet" : "No offers found in \(selectedCategory.rawValue)")
                        .font(.system(size: 14.5, weight: .medium))
                        .foregroundColor(textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 60)
            } else {
                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(filteredRewards) { offer in
                        rewardGridCard(offer)
                    }
                }
            }
        }
    }
    
    private func rewardGridCard(_ offer: RewardStoreOffer) -> some View {
        let isSaved = savedOfferIDs.contains(offer.id)
        
        return Button {
            selectedReward = offer
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Top Brand Visual Banner
                ZStack(alignment: .topLeading) {
                    LinearGradient(colors: offer.bannerColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                        .frame(height: 124)
                    
                    // Decorative Product Icon
                    Image(systemName: offer.bannerIcon)
                        .font(.system(size: 48, weight: .medium))
                        .foregroundColor(offer.isDarkCard ? .white.opacity(0.28) : .black.opacity(0.16))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                        .padding(14)
                    
                    // Floating Rounded-Square Brand Badge
                    Text(offer.logoText)
                        .font(.system(size: offer.logoText.count > 6 ? 8 : 10, weight: .heavy))
                        .foregroundColor(offer.logoForeground)
                        .multilineTextAlignment(.center)
                        .frame(width: 44, height: 44)
                        .background(offer.logoBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .shadow(color: .black.opacity(0.10), radius: 4, x: 0, y: 2)
                        .padding(10)
                }
                .frame(height: 124)
                .clipped()
                
                // Bottom Brand Name + Heart + Offer Title
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .center, spacing: 4) {
                        Text(offer.brand)
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(textPrimary)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Button {
                            withAnimation(.easeInOut(duration: 0.16)) {
                                if isSaved {
                                    savedOfferIDs.remove(offer.id)
                                } else {
                                    savedOfferIDs.insert(offer.id)
                                }
                            }
                        } label: {
                            Image(systemName: isSaved ? "heart.fill" : "heart")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(isSaved ? .red : Color.gray.opacity(0.45))
                                .frame(width: 24, height: 24)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Text(offer.title)
                        .font(.system(size: 12.5))
                        .foregroundColor(textSecondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 10)
                .padding(.top, 10)
                .padding(.bottom, 12)
                .frame(maxWidth: .infinity, minHeight: 74, alignment: .topLeading)
                .background(Color.white)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Detail Sheets
    private func offerDetailSheet(_ offer: RewardStoreOffer) -> some View {
        let isSaved = savedOfferIDs.contains(offer.id)
        
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Text(offer.logoText)
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundColor(offer.logoForeground)
                    .frame(width: 48, height: 48)
                    .background(offer.logoBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(cardBorder, lineWidth: 1))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(offer.brand)
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(textPrimary)
                    Text(offer.category.rawValue)
                        .font(.system(size: 13))
                        .foregroundColor(textSecondary)
                }
                
                Spacer()
                
                Button {
                    if isSaved {
                        savedOfferIDs.remove(offer.id)
                    } else {
                        savedOfferIDs.insert(offer.id)
                    }
                } label: {
                    Image(systemName: isSaved ? "heart.fill" : "heart")
                        .font(.system(size: 20))
                        .foregroundColor(isSaved ? .red : textSecondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 24)
            
            Text(offer.title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(textPrimary)
            
            Text(offer.terms)
                .font(.system(size: 14))
                .foregroundColor(textSecondary)
                .lineSpacing(3)
            
            Spacer()
            
            Button {
                selectedReward = nil
                triggerAlert(title: "\(offer.brand) Offer Claimed", message: "Your offer code has been copied and is ready to redeem.")
            } label: {
                Text("Claim Now")
                    .font(.system(size: 16, weight: .semibold))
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
    
    private func featuredOfferSheet(_ offer: PhonePeFeaturedOffer) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(offer.brandTag.uppercased())
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(phonePePurple)
                .padding(.top, 24)
            
            Text(offer.title)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(textPrimary)
            
            Text(offer.subtitle.replacingOccurrences(of: "\n", with: " "))
                .font(.system(size: 15))
                .foregroundColor(textSecondary)
            
            Spacer()
            
            Button {
                selectedFeatured = nil
                triggerAlert(title: "Offer Activated", message: "Pay via PhonePe \(offer.badgeText) to avail this offer.")
            } label: {
                Text("Pay & Avail")
                    .font(.system(size: 16, weight: .semibold))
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
    PhoneUPIOfferZoneView()
}
