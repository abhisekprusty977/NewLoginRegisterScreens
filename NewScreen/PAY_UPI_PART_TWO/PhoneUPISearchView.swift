//
//  PhoneUPISearchView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 22/12/26.
//

import SwiftUI

// MARK: - Models
struct SearchPopularItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let icon: String
    let iconColor: Color
    let badgeText: String?
    let keywords: String
}

struct SearchFeatureCardItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let assetName: String
    let fallbackColors: [Color]
    let fallbackIcon: String
}

// MARK: - Main Single-Page View
struct PhoneUPISearchView: View {
    // Interactive State
    @State private var selectedTab: BottomTab = .search
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var isListening: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    enum BottomTab: String, CaseIterable {
        case home = "Home"
        case search = "Search"
        case alerts = "Alerts"
        case history = "History"
    }
    
    // Suggestion Chips (Matched verbatim to IMG_0414.jpg)
    private let suggestionChips: [String] = [
        "Check my credit score",
        "Show my unpaid bills",
        "Book a flight",
        "Pay electricity bill"
    ]
    
    // Popular 4-Column Tiles (Matched verbatim to IMG_0414.jpg)
    private let popularItems: [SearchPopularItem] = [
        SearchPopularItem(
            title: "Credit\nScore",
            icon: "gauge.with.needle",
            iconColor: Color(red: 0.14, green: 0.48, blue: 0.92),
            badgeText: "Latest",
            keywords: "credit score cibil report"
        ),
        SearchPopularItem(
            title: "Mobile\nRecharge",
            icon: "iphone",
            iconColor: Color(red: 0.96, green: 0.48, blue: 0.06),
            badgeText: nil,
            keywords: "mobile recharge prepaid airtel jio"
        ),
        SearchPopularItem(
            title: "Loan\nRepayment",
            icon: "calendar.badge.clock",
            iconColor: Color(red: 0.08, green: 0.46, blue: 0.90),
            badgeText: nil,
            keywords: "loan emi repayment"
        ),
        SearchPopularItem(
            title: "FASTag\nRecharge",
            icon: "car.fill",
            iconColor: .teal,
            badgeText: nil,
            keywords: "fastag recharge toll car"
        )
    ]
    
    // "New for you" Feature Cards (Matched verbatim to IMG_0414.jpg)
    private let newForYouItems: [SearchFeatureCardItem] = [
        SearchFeatureCardItem(
            title: "Set up UPI Circle",
            subtitle: "Pay for your loved\nones anytime",
            assetName: "upi_circle_banner",
            fallbackColors: [Color(red: 0.88, green: 0.85, blue: 0.94), Color(red: 0.72, green: 0.68, blue: 0.82)],
            fallbackIcon: "person.3.fill"
        ),
        SearchFeatureCardItem(
            title: "Use Face ID",
            subtitle: "Enjoy easy, PIN-\nless payments",
            assetName: "face_id_banner",
            fallbackColors: [Color(red: 0.86, green: 0.87, blue: 0.90), Color(red: 0.66, green: 0.68, blue: 0.74)],
            fallbackIcon: "faceid"
        )
    ]
    
    private var filteredPopular: [SearchPopularItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return popularItems }
        return popularItems.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.keywords.localizedCaseInsensitiveContains(query)
        }
    }
    
    // Design System Colors (Matched strictly to IMG_0414.jpg)
    private let phonePePurpleBright = Color(red: 0.44, green: 0.10, blue: 0.78)
    private let searchFieldBg = Color(red: 0.96, green: 0.95, blue: 0.99)
    private let tileBg = Color(red: 0.96, green: 0.96, blue: 0.97)
    private let textPrimary = Color(red: 0.10, green: 0.10, blue: 0.12)
    private let textSecondary = Color(red: 0.42, green: 0.43, blue: 0.46)
    private let latestYellow = Color(red: 0.99, green: 0.82, blue: 0.10)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Right Help Icon
                HStack {
                    Spacer()
                    Button {
                        triggerAlert(
                            title: "Search Help",
                            message: "Type or tap the mic to search services, bills, contacts, or offers."
                        )
                    } label: {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundColor(textPrimary)
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.top, 4)
                
                // 2. Scrollable Search Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Bold "Search" Title
                        Text("Search")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 18)
                            .padding(.top, 4)
                        
                        // Soft Lavender Pill Search Bar
                        searchBarView
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                        
                        // Horizontal Suggestion Chips
                        suggestionChipsRow
                            .padding(.top, 18)
                        
                        // "Popular" 4-Tile Section
                        popularSection
                            .padding(.horizontal, 16)
                            .padding(.top, 26)
                        
                        // "New for you" 2-Column Cards
                        newForYouSection
                            .padding(.horizontal, 16)
                            .padding(.top, 28)
                            .padding(.bottom, 110) // Clearance for sticky bottom bar
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .onTapGesture {
                    isSearchFocused = false
                }
            }
            
            // 3. Sticky Bottom Navigation Bar (Search tab active)
            bottomNavigationBar
        }
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Search Bar Pill
    private var searchBarView: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(textPrimary)
            
            TextField("Type or speak here...", text: $searchText)
                .font(.system(size: 16.5))
                .foregroundColor(textPrimary)
                .focused($isSearchFocused)
                .autocorrectionDisabled(true)
            
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 17))
                        .foregroundColor(.gray.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
            
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isListening.toggle()
                }
                if isListening {
                    triggerAlert(
                        title: "Voice Search",
                        message: "Listening... Try saying \"Check my credit score\" or \"Mobile recharge\"."
                    )
                }
            } label: {
                Image(systemName: isListening ? "mic.fill" : "mic")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(isListening ? phonePePurpleBright : textSecondary)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .frame(height: 54)
        .background(searchFieldBg)
        .clipShape(Capsule())
    }
    
    // MARK: - Horizontal Suggestion Chips
    private var suggestionChipsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(suggestionChips, id: \.self) { chip in
                    Button {
                        searchText = chip
                        isSearchFocused = false
                        triggerAlert(title: chip, message: "Running quick action for \"\(chip)\".")
                    } label: {
                        Text(chip)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 16)
                            .frame(height: 36)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(Color.gray.opacity(0.28), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    // MARK: - Popular 4-Tile Section
    private var popularSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Popular")
                .font(.system(size: 16.5, weight: .bold))
                .foregroundColor(textPrimary)
            
            if filteredPopular.isEmpty {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(textSecondary)
                    Text("No matching services for \"\(searchText)\"")
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                }
                .padding(.vertical, 16)
            } else {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(filteredPopular) { item in
                        Button {
                            triggerAlert(
                                title: item.title.replacingOccurrences(of: "\n", with: " "),
                                message: "Opening \(item.title.replacingOccurrences(of: "\n", with: " "))."
                            )
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(tileBg)
                                        .frame(height: 56)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .stroke(Color.gray.opacity(0.14), lineWidth: 1)
                                        )
                                    
                                    Image(systemName: item.icon)
                                        .font(.system(size: 24, weight: .medium))
                                        .foregroundColor(item.iconColor)
                                    
                                    if let badge = item.badgeText {
                                        Text(badge)
                                            .font(.system(size: 9.5, weight: .bold))
                                            .foregroundColor(textPrimary)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 1.5)
                                            .background(latestYellow)
                                            .clipShape(Capsule())
                                            .offset(y: 16)
                                    }
                                }
                                
                                Text(item.title)
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundColor(textPrimary)
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(1.5)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
    // MARK: - "New for you" 2-Column Feature Cards
    private var newForYouSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("New for you")
                .font(.system(size: 16.5, weight: .bold))
                .foregroundColor(textPrimary)
            
            HStack(spacing: 12) {
                ForEach(newForYouItems) { card in
                    Button {
                        triggerAlert(
                            title: card.title,
                            message: card.subtitle.replacingOccurrences(of: "\n", with: " ")
                        )
                    } label: {
                        VStack(alignment: .leading, spacing: 0) {
                            // Top Visual Banner (uses Asset if added, else clean gradient visual)
                            Group {
                                if UIImage(named: card.assetName) != nil {
                                    Image(card.assetName)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    ZStack {
                                        LinearGradient(
                                            colors: card.fallbackColors,
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                        Image(systemName: card.fallbackIcon)
                                            .font(.system(size: 46, weight: .medium))
                                            .foregroundColor(.white.opacity(0.85))
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 152)
                            .clipped()
                            
                            // Bottom Card Copy
                            VStack(alignment: .leading, spacing: 6) {
                                Text(card.title)
                                    .font(.system(size: 15.5, weight: .bold))
                                    .foregroundColor(textPrimary)
                                
                                Text(card.subtitle)
                                    .font(.system(size: 13.5))
                                    .foregroundColor(textSecondary)
                                    .lineSpacing(2)
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(.horizontal, 12)
                            .padding(.top, 14)
                            .padding(.bottom, 18)
                            .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                            .background(Color.white)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.gray.opacity(0.18), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - Sticky Bottom Navigation Bar
    private var bottomNavigationBar: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                tabButton(.home, icon: "house")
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
    
    private func tabButton(_ tab: BottomTab, icon: String) -> some View {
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
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PhoneUPISearchView()
}
