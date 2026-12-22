//
//  GPayGiftCardsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Gift Card Model
struct GPayGiftCard: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let isCashback: Bool
    let categories: Set<GPayGiftFilter>
    let brandStyle: GiftCardBrandStyle
    
    enum GiftCardBrandStyle: Equatable {
        case ajio
        case amazonFresh
        case amazonPrime
        case amazonShopping
        case americanEagle
        case apollo
        case bathBodyWorks
        case barbequeNation
        case baskinRobbins
        case bata
        case bigbasket
    }
}

enum GPayGiftFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case offers = "Offers (60)"
    case popular = "Popular"
    case shopping = "Shopping"
    case food = "Food"
    
    var id: String { rawValue }
}

// MARK: - Main Single-Page View
struct PayUpiGiftCardsView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Filter & UI State
    @State private var selectedFilter: GPayGiftFilter = .all
    @State private var selectedCard: GPayGiftCard? = nil
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Gift Cards Data (Matched verbatim to IMG_0364.PNG)
    private let giftCards: [GPayGiftCard] = [
        GPayGiftCard(
            title: "Ajio E-Gift Card",
            subtitle: "5% cashback",
            isCashback: true,
            categories: [.all, .offers, .popular, .shopping],
            brandStyle: .ajio
        ),
        GPayGiftCard(
            title: "Amazon Fresh Voucher",
            subtitle: "Starts at ₹250",
            isCashback: false,
            categories: [.all, .popular, .food, .shopping],
            brandStyle: .amazonFresh
        ),
        GPayGiftCard(
            title: "Amazon Prime (12 m...",
            subtitle: "15% cashback",
            isCashback: true,
            categories: [.all, .offers, .popular],
            brandStyle: .amazonPrime
        ),
        GPayGiftCard(
            title: "Amazon Prime Vouc...",
            subtitle: "15% cashback",
            isCashback: true,
            categories: [.all, .offers, .popular],
            brandStyle: .amazonPrime
        ),
        GPayGiftCard(
            title: "Amazon Shopping V...",
            subtitle: "2% cashback",
            isCashback: true,
            categories: [.all, .offers, .popular, .shopping],
            brandStyle: .amazonShopping
        ),
        GPayGiftCard(
            title: "American Eagle Gift C...",
            subtitle: "3.5% cashback",
            isCashback: true,
            categories: [.all, .offers, .shopping],
            brandStyle: .americanEagle
        ),
        GPayGiftCard(
            title: "Apollo Healing E-Gi...",
            subtitle: "10% cashback",
            isCashback: true,
            categories: [.all, .offers],
            brandStyle: .apollo
        ),
        GPayGiftCard(
            title: "BATH & BODY WORKS Gift ...",
            subtitle: "Starts at ₹500",
            isCashback: false,
            categories: [.all, .shopping],
            brandStyle: .bathBodyWorks
        ),
        GPayGiftCard(
            title: "Barbeque Nation E-Gi...",
            subtitle: "5% cashback",
            isCashback: true,
            categories: [.all, .offers, .food, .popular],
            brandStyle: .barbequeNation
        ),
        GPayGiftCard(
            title: "Baskin Robbins",
            subtitle: "5% cashback",
            isCashback: true,
            categories: [.all, .offers, .food],
            brandStyle: .baskinRobbins
        ),
        GPayGiftCard(
            title: "Bata Insta",
            subtitle: "Starts at ₹500",
            isCashback: false,
            categories: [.all, .shopping],
            brandStyle: .bata
        ),
        GPayGiftCard(
            title: "Bigbasket E-Gift Card",
            subtitle: "4% cashback",
            isCashback: true,
            categories: [.all, .offers, .food, .popular],
            brandStyle: .bigbasket
        )
    ]
    
    private var filteredCards: [GPayGiftCard] {
        if selectedFilter == .all {
            return giftCards
        }
        return giftCards.filter { $0.categories.contains(selectedFilter) }
    }
    
    private let threeColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let bannerBg = Color(red: 0.95, green: 0.97, blue: 1.00)
    private let cardBg = Color(red: 0.96, green: 0.97, blue: 0.99)
    private let selectedChipBg = Color(red: 0.78, green: 0.90, blue: 1.00)
    private let selectedChipText = Color(red: 0.02, green: 0.25, blue: 0.48)
    private let cashbackGreen = Color(red: 0.07, green: 0.48, blue: 0.22)
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar
                
                // 2. Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // "Your gift cards" Banner Pill
                        yourGiftCardsBanner
                            .padding(.horizontal, 16)
                            .padding(.top, 10)
                        
                        // Horizontal Filter Chips Row
                        filterChipsRow
                            .padding(.top, 18)
                        
                        // 3-Column Gift Cards Grid
                        LazyVGrid(columns: threeColumns, spacing: 12) {
                            ForEach(filteredCards) { card in
                                giftCardTile(card)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                        .padding(.bottom, 32)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(item: $selectedCard) { card in
            giftCardDetailSheet(card)
                .presentationDetents([.height(340)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Gift Cards Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Your gift cards") {
                triggerAlert(title: "Your Gift Cards", message: "You currently have 0 active gift cards.")
            }
            Button("Redeem a code") {
                triggerAlert(title: "Redeem Code", message: "Enter your gift card code to add it to your account.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Get assistance with gift card purchases or cashback.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Navigation Header Bar
    private var headerBar: some View {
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
            
            Text("Gift cards")
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(textPrimary)
            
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
        .padding(.vertical, 8)
        .background(Color.white)
    }
    
    // MARK: - 2. "Your gift cards" Banner Pill
    private var yourGiftCardsBanner: some View {
        HStack(spacing: 14) {
            Image(systemName: "gift.fill")
                .font(.system(size: 20))
                .foregroundColor(textPrimary)
            
            Text("Your gift cards")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(textPrimary)
            
            Spacer()
            
            Button {
                triggerAlert(title: "Your Gift Cards", message: "View and manage all your purchased gift cards here.")
            } label: {
                Text("See all")
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(linkBlue)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .frame(height: 54)
        .background(bannerBg)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
    
    // MARK: - 3. Horizontal Filter Chips Row
    private var filterChipsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(GPayGiftFilter.allCases) { filter in
                    let isSelected = selectedFilter == filter
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedFilter = filter
                        }
                    } label: {
                        Text(filter.rawValue)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(isSelected ? selectedChipText : textPrimary)
                            .padding(.horizontal, 16)
                            .frame(height: 36)
                            .background(isSelected ? selectedChipBg : Color.white)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(
                                        isSelected ? Color.clear : Color.gray.opacity(0.42),
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    // MARK: - 4. Gift Card Grid Tile
    private func giftCardTile(_ card: GPayGiftCard) -> some View {
        Button {
            selectedCard = card
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                // White Rounded Inner Logo Container
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white)
                        .frame(height: 78)
                    
                    brandLogoView(for: card.brandStyle)
                        .padding(.horizontal, 6)
                }
                
                // Title & Cashback / Starting Price
                VStack(alignment: .leading, spacing: 6) {
                    Text(card.title)
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(height: 36, alignment: .topLeading)
                    
                    Text(card.subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(card.isCashback ? cashbackGreen : textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                .padding(.horizontal, 4)
                
                Spacer(minLength: 2)
            }
            .padding(8)
            .frame(maxWidth: .infinity, minHeight: 168, alignment: .top)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Crisp Brand Logo Views
    @ViewBuilder
    private func brandLogoView(for style: GPayGiftCard.GiftCardBrandStyle) -> some View {
        switch style {
        case .ajio:
            Text("AJIO")
                .font(.system(size: 21, weight: .regular, design: .default))
                .tracking(2.2)
                .foregroundColor(Color(red: 0.16, green: 0.22, blue: 0.28))
            
        case .amazonFresh:
            VStack(spacing: -2) {
                HStack(spacing: 2) {
                    Text("amazon")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(textPrimary)
                    Text("fresh")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(Color(red: 0.35, green: 0.68, blue: 0.12))
                }
                Text("voucher")
                    .font(.system(size: 8.5, weight: .medium))
                    .foregroundColor(textSecondary)
            }
            
        case .amazonPrime:
            VStack(spacing: -3) {
                Text("amazon prime")
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundColor(Color(red: 0.00, green: 0.62, blue: 0.90))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Image(systemName: "arrow.uturn.right")
                    .rotationEffect(.degrees(18))
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(Color(red: 0.00, green: 0.62, blue: 0.90))
                    .opacity(0.6)
            }
            
        case .amazonShopping:
            VStack(spacing: 1) {
                Text("amazon")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(textPrimary)
                Text("shopping voucher")
                    .font(.system(size: 7.5, weight: .medium))
                    .foregroundColor(textSecondary)
                    .lineLimit(1)
            }
            
        case .americanEagle:
            VStack(spacing: 4) {
                Image(systemName: "bird.fill")
                    .font(.system(size: 20))
                    .foregroundColor(textPrimary)
                Text("AMERICAN EAGLE")
                    .font(.system(size: 6, weight: .semibold))
                    .tracking(0.5)
                    .foregroundColor(textSecondary)
            }
            
        case .apollo:
            VStack(spacing: 0) {
                Image(systemName: "cross.case.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(red: 0.00, green: 0.45, blue: 0.56))
                Text("Apollo")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color(red: 0.00, green: 0.45, blue: 0.56))
                Text("HOSPITALS")
                    .font(.system(size: 6.5, weight: .bold))
                    .foregroundColor(Color(red: 0.00, green: 0.45, blue: 0.56))
            }
            
        case .bathBodyWorks:
            Text("Bath & Body Works")
                .font(.system(size: 8.5, weight: .semibold))
                .foregroundColor(Color(red: 0.14, green: 0.34, blue: 0.58))
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
        case .barbequeNation:
            VStack(spacing: 0) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 10))
                    .foregroundColor(Color(red: 0.90, green: 0.36, blue: 0.08))
                Text("BARBEQUE")
                    .font(.system(size: 11, weight: .black))
                    .foregroundColor(Color(red: 0.90, green: 0.36, blue: 0.08))
                Text("NATION")
                    .font(.system(size: 8.5, weight: .bold))
                    .foregroundColor(Color(red: 0.90, green: 0.36, blue: 0.08))
            }
            
        case .baskinRobbins:
            ZStack {
                Circle()
                    .stroke(Color(red: 0.90, green: 0.14, blue: 0.52), lineWidth: 2)
                    .frame(width: 48, height: 48)
                VStack(spacing: -2) {
                    Text("BR")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(Color(red: 0.04, green: 0.36, blue: 0.72))
                    Text("baskin\nrobbins")
                        .font(.system(size: 5.5, weight: .bold))
                        .foregroundColor(Color(red: 0.04, green: 0.36, blue: 0.72))
                        .multilineTextAlignment(.center)
                }
            }
            
        case .bata:
            Text("Bata")
                .font(.system(size: 23, weight: .heavy, design: .serif))
                .italic()
                .foregroundColor(Color(red: 0.85, green: 0.06, blue: 0.12))
            
        case .bigbasket:
            VStack(spacing: 2) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(red: 0.52, green: 0.76, blue: 0.14))
                        .frame(width: 42, height: 38)
                    Text("bb")
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(red: 0.85, green: 0.08, blue: 0.16))
                }
                Text("bigbasket")
                    .font(.system(size: 8.5, weight: .semibold))
                    .foregroundColor(Color(red: 0.85, green: 0.08, blue: 0.16))
            }
        }
    }
    
    // MARK: - Interactive Gift Card Detail Sheet
    private func giftCardDetailSheet(_ card: GPayGiftCard) -> some View {
        VStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(cardBg)
                    .frame(width: 140, height: 86)
                brandLogoView(for: card.brandStyle)
            }
            .padding(.top, 24)
            
            Text(card.title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
            
            Text(card.subtitle)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(card.isCashback ? cashbackGreen : textSecondary)
            
            Text("Instant digital delivery. Redeem online or in-store.")
                .font(.system(size: 13.5))
                .foregroundColor(textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            Button {
                selectedCard = nil
                triggerAlert(title: "Purchase Gift Card", message: "Proceeding to buy \(card.title).")
            } label: {
                Text("Buy gift card")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.top, 6)
            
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
    PayUpiGiftCardsView()
}
