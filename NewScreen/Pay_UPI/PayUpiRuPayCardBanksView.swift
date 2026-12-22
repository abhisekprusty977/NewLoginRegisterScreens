//
//  GPayRuPayCardBanksView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI
import UIKit

// MARK: - RuPay Bank Model
struct GPayRuPayBank: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let shortName: String
    let logoType: RuPayLogoType
    var indexLetter: String {
        String(name.prefix(1)).uppercased()
    }
    
    enum RuPayLogoType: Equatable {
        case axis, icici, hdfc, sbi, pnb, bob, au, bandhan, boi, csb
    }
}

// MARK: - Main Single-Page View
struct PayUpiRuPayCardBanksView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & UI State
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // A–Z Scrubber State
    @State private var activeIndexItem: String? = nil
    @State private var isScrubbing: Bool = false
    @State private var scrubberHeight: CGFloat = 1
    
    // Right-Side Index Scrubber Symbols
    private let alphabetIndex: [String] = [
        "★", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L",
        "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"
    ]
    
    // Popular 2-Column Grid Banks
    private let popularBanks: [GPayRuPayBank] = [
        GPayRuPayBank(name: "Axis Bank", shortName: "Axis Bank", logoType: .axis),
        GPayRuPayBank(name: "ICICI Bank", shortName: "ICICI Bank", logoType: .icici),
        GPayRuPayBank(name: "HDFC Bank", shortName: "HDFC Bank", logoType: .hdfc),
        GPayRuPayBank(name: "State Bank of India", shortName: "State Bank of\nIndia", logoType: .sbi),
        GPayRuPayBank(name: "Punjab National Bank", shortName: "Punjab\nNational Bank", logoType: .pnb),
        GPayRuPayBank(name: "Bank of Baroda", shortName: "Bank of\nBaroda", logoType: .bob)
    ]
    
    // All Banks List (Full A–Z demo entries ready for your real data)
    private let allBanks: [GPayRuPayBank] = [
        GPayRuPayBank(name: "AU Small Finance Bank RuPay credit card", shortName: "AU Small Finance Bank", logoType: .au),
        GPayRuPayBank(name: "Axis Bank RuPay credit card", shortName: "Axis Bank", logoType: .axis),
        GPayRuPayBank(name: "Bandhan Bank RuPay credit card", shortName: "Bandhan Bank", logoType: .bandhan),
        GPayRuPayBank(name: "Bank of Baroda RuPay credit card", shortName: "Bank of Baroda", logoType: .bob),
        GPayRuPayBank(name: "Bank of India RuPay credit card", shortName: "Bank of India", logoType: .boi),
        GPayRuPayBank(name: "CSB Bank RuPay credit card", shortName: "CSB Bank", logoType: .csb),
        GPayRuPayBank(name: "HDFC Bank RuPay credit card", shortName: "HDFC Bank", logoType: .hdfc),
        GPayRuPayBank(name: "ICICI Bank RuPay credit card", shortName: "ICICI Bank", logoType: .icici),
        GPayRuPayBank(name: "Punjab National Bank RuPay credit card", shortName: "Punjab National Bank", logoType: .pnb),
        GPayRuPayBank(name: "State Bank of India RuPay credit card", shortName: "State Bank of India", logoType: .sbi)
    ]
    
    private var filteredPopular: [GPayRuPayBank] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return popularBanks }
        return popularBanks.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    private var filteredAll: [GPayRuPayBank] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return allBanks }
        return allBanks.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    // First bank ID for each available starting letter (so ScrollViewReader jumps accurately)
    private var firstBankIDByLetter: [String: UUID] {
        var map: [String: UUID] = [:]
        for bank in filteredAll {
            if map[bank.indexLetter] == nil {
                map[bank.indexLetter] = bank.id
            }
        }
        return map
    }
    
    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let softCardBg = Color(red: 0.96, green: 0.97, blue: 0.99)
    private let axisMaroon = Color(red: 0.61, green: 0.11, blue: 0.31)
    private let iciciOrange = Color(red: 0.95, green: 0.43, blue: 0.13)
    private let iciciMaroon = Color(red: 0.68, green: 0.14, blue: 0.14)
    private let hdfcRed = Color(red: 0.92, green: 0.11, blue: 0.14)
    private let hdfcBlue = Color(red: 0.00, green: 0.29, blue: 0.60)
    private let sbiBlue = Color(red: 0.00, green: 0.58, blue: 0.85)
    private let pnbYellow = Color(red: 0.99, green: 0.78, blue: 0.08)
    private let bobOrange = Color(red: 0.92, green: 0.38, blue: 0.10)
    private let auOrange = Color(red: 0.95, green: 0.48, blue: 0.13)
    private let auPurple = Color(red: 0.42, green: 0.16, blue: 0.44)
    private let bandhanRed = Color(red: 0.88, green: 0.18, blue: 0.12)
    private let csbBlue = Color(red: 0.04, green: 0.28, blue: 0.58)
    private let upiGreen = Color(red: 0.08, green: 0.56, blue: 0.24)
    private let upiOrange = Color(red: 0.95, green: 0.48, blue: 0.13)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Outlined Search Pill Header
                topSearchPillHeader
                
                // 2. Scrollable Content + Functional A–Z Scrubber
                ScrollViewReader { proxy in
                    ZStack(alignment: .trailing) {
                        ScrollView(showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 0) {
                                Text("Select bank to add RuPay card")
                                    .font(.system(size: 22, weight: .regular))
                                    .foregroundColor(textPrimary)
                                    .padding(.top, 18)
                                    .id("TOP_STAR")
                                
                                // 2-Column Popular Banks Grid
                                if !filteredPopular.isEmpty {
                                    LazyVGrid(columns: gridColumns, spacing: 12) {
                                        ForEach(filteredPopular) { bank in
                                            popularBankTile(bank)
                                        }
                                    }
                                    .padding(.top, 20)
                                }
                                
                                // "All banks" Section
                                if !filteredAll.isEmpty {
                                    Text("All banks")
                                        .font(.system(size: 16.5, weight: .medium))
                                        .foregroundColor(textPrimary)
                                        .padding(.top, 30)
                                        .padding(.bottom, 14)
                                    
                                    VStack(spacing: 22) {
                                        ForEach(filteredAll) { bank in
                                            allBankRow(bank)
                                                .id(bank.id)
                                        }
                                    }
                                }
                                
                                // Empty Search State
                                if filteredPopular.isEmpty && filteredAll.isEmpty {
                                    VStack(spacing: 10) {
                                        Image(systemName: "magnifyingglass")
                                            .font(.system(size: 32, weight: .light))
                                            .foregroundColor(.gray.opacity(0.55))
                                        Text("No RuPay banks found")
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundColor(textSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.top, 80)
                                }
                            }
                            .padding(.leading, 20)
                            .padding(.trailing, 38)
                            .padding(.bottom, 92)
                        }
                        .onTapGesture {
                            isSearchFocused = false
                        }
                        
                        // Floating Letter Bubble while scrubbing
                        if isScrubbing, let active = activeIndexItem {
                            scrubBubble(for: active)
                                .padding(.trailing, 42)
                                .transition(.scale.combined(with: .opacity))
                        }
                        
                        // Right-Side Interactive A–Z Quick-Jump Scrubber
                        alphabetScrubber(proxy: proxy)
                            .padding(.trailing, 8)
                            .padding(.top, 12)
                            .padding(.bottom, 76)
                    }
                }
            }
            
            // 3. Pinned Bottom RuPay Credit on UPI Footer
            ruPayUpiFooter
        }
        .navigationBarHidden(true)
        .confirmationDialog("RuPay Card Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("How RuPay on UPI works") {
                triggerAlert(
                    title: "RuPay Credit on UPI",
                    message: "Link your eligible RuPay credit card to make merchant QR and online UPI payments directly from Google Pay."
                )
            }
            Button("Get help") {
                triggerAlert(
                    title: "Help & Support",
                    message: "Need help linking your RuPay credit card? Make sure your card is linked to your registered mobile number."
                )
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Sticky Top Outlined Search Pill Header
    private var topSearchPillHeader: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 28, height: 34)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            TextField("Search credit cards", text: $searchText)
                .font(.system(size: 16))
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
            
            Button {
                showMenuSheet = true
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 28, height: 34)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(Color.white)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(Color.gray.opacity(0.55), lineWidth: 1)
        )
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Color.white)
    }
    
    // MARK: - 2. Interactive A–Z Scrubber (Larger Font + Tap + Drag + Haptics)
    private func alphabetScrubber(proxy: ScrollViewProxy) -> some View {
        VStack(spacing: 3) {
            ForEach(alphabetIndex, id: \.self) { item in
                let isActive = (activeIndexItem == item && isScrubbing)
                let hasMatch = (item == "★") || (firstBankIDByLetter[item] != nil)
                
                Group {
                    if item == "★" {
                        Image(systemName: isActive ? "star.fill" : "star")
                            .font(.system(size: 13, weight: .semibold))
                    } else {
                        Text(item)
                            .font(.system(size: 13, weight: isActive ? .bold : .medium))
                    }
                }
                .foregroundColor(
                    isActive
                    ? primaryBlue
                    : (hasMatch ? textPrimary.opacity(0.9) : textPrimary.opacity(0.35))
                )
                .frame(width: 26, height: 17)
                .scaleEffect(isActive ? 1.25 : 1.0)
                .animation(.easeOut(duration: 0.12), value: isActive)
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .background(
            GeometryReader { geo in
                Color.clear
                    .onAppear { scrubberHeight = max(geo.size.height, 1) }
                    .onChange(of: geo.size.height) { _, newHeight in
                        scrubberHeight = max(newHeight, 1)
                    }
            }
        )
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    isSearchFocused = false
                    let y = min(max(value.location.y, 0), scrubberHeight)
                    let fraction = y / scrubberHeight
                    let index = min(max(Int(fraction * CGFloat(alphabetIndex.count)), 0), alphabetIndex.count - 1)
                    let selected = alphabetIndex[index]
                    
                    if activeIndexItem != selected {
                        activeIndexItem = selected
                        withAnimation(.easeOut(duration: 0.12)) {
                            isScrubbing = true
                        }
                        UISelectionFeedbackGenerator().selectionChanged()
                        scrollToSection(for: selected, proxy: proxy)
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeOut(duration: 0.25)) {
                        isScrubbing = false
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        if !isScrubbing {
                            activeIndexItem = nil
                        }
                    }
                }
        )
    }
    
    // Floating Indicator Bubble shown while dragging
    private func scrubBubble(for symbol: String) -> some View {
        ZStack {
            Circle()
                .fill(primaryBlue)
                .frame(width: 52, height: 52)
                .shadow(color: .black.opacity(0.18), radius: 8, x: 0, y: 3)
            
            if symbol == "★" {
                Image(systemName: "star.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            } else {
                Text(symbol)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
            }
        }
    }
    
    // Smart Scroll: Exact match, otherwise nearest available letter below/above
    private func scrollToSection(for symbol: String, proxy: ScrollViewProxy) {
        if symbol == "★" {
            withAnimation(.easeInOut(duration: 0.18)) {
                proxy.scrollTo("TOP_STAR", anchor: .top)
            }
            return
        }
        
        if let exactID = firstBankIDByLetter[symbol] {
            withAnimation(.easeInOut(duration: 0.18)) {
                proxy.scrollTo(exactID, anchor: .top)
            }
            return
        }
        
        // Fallback to the closest available letter at or after the chosen letter
        let availableLetters = firstBankIDByLetter.keys.sorted()
        if let nextLetter = availableLetters.first(where: { $0 > symbol }),
           let nextID = firstBankIDByLetter[nextLetter] {
            withAnimation(.easeInOut(duration: 0.18)) {
                proxy.scrollTo(nextID, anchor: .top)
            }
        } else if let prevLetter = availableLetters.last(where: { $0 < symbol }),
                  let prevID = firstBankIDByLetter[prevLetter] {
            withAnimation(.easeInOut(duration: 0.18)) {
                proxy.scrollTo(prevID, anchor: .top)
            }
        }
    }
    
    // MARK: - 3. Popular Bank 2-Column Tile
    private func popularBankTile(_ bank: GPayRuPayBank) -> some View {
        Button {
            triggerAlert(
                title: bank.name,
                message: "Proceeding to find and link your \(bank.name) RuPay credit card."
            )
        } label: {
            HStack(spacing: 10) {
                bankLogoView(for: bank.logoType, size: 36)
                
                Text(bank.shortName)
                    .font(.system(size: 14.5, weight: .medium))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            .background(softCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 4. All Banks List Row
    private func allBankRow(_ bank: GPayRuPayBank) -> some View {
        Button {
            triggerAlert(
                title: bank.name,
                message: "Proceeding to find and link your \(bank.name)."
            )
        } label: {
            HStack(spacing: 16) {
                bankLogoView(for: bank.logoType, size: 42)
                
                Text(bank.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.leading)
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 5. Brand Logo Views
    @ViewBuilder
    private func bankLogoView(for type: GPayRuPayBank.RuPayLogoType, size: CGFloat) -> some View {
        switch type {
        case .axis:
            ZStack {
                Circle().fill(Color.white).frame(width: size, height: size)
                    .overlay(Circle().stroke(Color.gray.opacity(0.28), lineWidth: 0.8))
                Image(systemName: "triangle.fill").font(.system(size: size * 0.48)).foregroundColor(axisMaroon)
            }
        case .icici:
            ZStack {
                Circle().fill(Color.white).frame(width: size, height: size)
                    .overlay(Circle().stroke(Color.gray.opacity(0.28), lineWidth: 0.8))
                Circle()
                    .fill(LinearGradient(colors: [iciciOrange, iciciMaroon], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: size * 0.68, height: size * 0.68)
                    .overlay(Text("i").font(.system(size: size * 0.38, weight: .heavy, design: .serif)).italic().foregroundColor(.white))
            }
        case .hdfc:
            ZStack {
                Circle().fill(Color.white).frame(width: size, height: size)
                    .overlay(Circle().stroke(Color.gray.opacity(0.28), lineWidth: 0.8))
                Rectangle().stroke(hdfcRed, lineWidth: size * 0.085).frame(width: size * 0.48, height: size * 0.48)
                Rectangle().fill(hdfcBlue).frame(width: size * 0.20, height: size * 0.20)
            }
        case .sbi:
            ZStack {
                Circle().fill(Color.white).frame(width: size, height: size)
                    .overlay(Circle().stroke(Color.gray.opacity(0.28), lineWidth: 0.8))
                Circle().fill(sbiBlue).frame(width: size * 0.68, height: size * 0.68)
                VStack(spacing: 0) {
                    Circle().fill(Color.white).frame(width: size * 0.14, height: size * 0.14)
                    Rectangle().fill(Color.white).frame(width: size * 0.055, height: size * 0.22)
                }
                .offset(y: size * 0.07)
            }
        case .pnb:
            ZStack {
                Circle().fill(Color.white).frame(width: size, height: size)
                    .overlay(Circle().stroke(Color.gray.opacity(0.28), lineWidth: 0.8))
                Circle().fill(pnbYellow).frame(width: size * 0.68, height: size * 0.68)
                Circle().stroke(Color.white, lineWidth: 2).frame(width: size * 0.36, height: size * 0.36).offset(y: -2)
            }
        case .bob:
            ZStack {
                Circle().fill(Color.white).frame(width: size, height: size)
                    .overlay(Circle().stroke(Color.gray.opacity(0.28), lineWidth: 0.8))
                Circle().fill(bobOrange).frame(width: size * 0.68, height: size * 0.68)
                    .overlay(Text("B").font(.system(size: size * 0.42, weight: .black)).italic().foregroundColor(.white))
            }
        case .au:
            ZStack {
                Circle().fill(auOrange).frame(width: size, height: size)
                Text("AU").font(.system(size: size * 0.38, weight: .black)).foregroundColor(auPurple)
            }
        case .bandhan:
            ZStack {
                Circle().fill(bandhanRed).frame(width: size, height: size)
                Circle().stroke(Color.white.opacity(0.9), lineWidth: 2.5).frame(width: size * 0.46, height: size * 0.56)
            }
        case .boi:
            ZStack {
                Circle().fill(Color.white).frame(width: size, height: size)
                    .overlay(Circle().stroke(Color.gray.opacity(0.28), lineWidth: 0.8))
                Image(systemName: "star.fill").font(.system(size: size * 0.52)).foregroundColor(iciciOrange)
            }
        case .csb:
            ZStack {
                Circle().fill(csbBlue).frame(width: size, height: size)
                Text("CSB Bank").font(.system(size: size * 0.17, weight: .bold)).foregroundColor(pnbYellow)
            }
        }
    }
    
    // MARK: - 6. Pinned Bottom RuPay Credit on UPI Footer
    private var ruPayUpiFooter: some View {
        VStack(spacing: 1) {
            HStack(spacing: 2) {
                Text("RuPay").font(.system(size: 13.5, weight: .heavy)).italic().foregroundColor(textPrimary.opacity(0.85))
                Image(systemName: "chevron.right").font(.system(size: 10, weight: .black)).foregroundColor(upiOrange)
                Image(systemName: "chevron.right").font(.system(size: 10, weight: .black)).foregroundColor(upiGreen).offset(x: -5)
            }
            Text("Credit on").font(.system(size: 6.5, weight: .medium)).foregroundColor(textSecondary)
            HStack(spacing: 1) {
                Text("UPI").font(.system(size: 12, weight: .black)).italic().foregroundColor(textSecondary)
                Image(systemName: "play.fill").font(.system(size: 7.5)).foregroundColor(upiGreen)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
        .padding(.bottom, 22)
        .background(
            Color.white
                .shadow(color: .black.opacity(0.03), radius: 6, x: 0, y: -3)
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiRuPayCardBanksView()
}
