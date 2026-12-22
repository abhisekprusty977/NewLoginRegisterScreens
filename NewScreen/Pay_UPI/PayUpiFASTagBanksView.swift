//
//  GPayFASTagBanksView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - FASTag Bank Model
struct GPayFASTagBank: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let logoType: FASTagLogoType
    let isPopular: Bool
    
    enum FASTagLogoType: Equatable {
        case idfc
        case icici
        case indusind
        case kotak
        case airtel
        case hdfc
        case au
        case axis
        case bajaj
        case bandhan
        case maharashtra
    }
}

// MARK: - Main Single-Page View
struct PayUpiFASTagBanksView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & UI State
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Popular Banks 2×3 Grid (Matched verbatim to IMG_0359.PNG)
    private let popularBanks: [GPayFASTagBank] = [
        GPayFASTagBank(name: "IDFC FIRST\nFASTag", logoType: .idfc, isPopular: true),
        GPayFASTagBank(name: "ICICI FASTag", logoType: .icici, isPopular: true),
        GPayFASTagBank(name: "IndusInd\nFASTag", logoType: .indusind, isPopular: true),
        GPayFASTagBank(name: "Kotak FASTag", logoType: .kotak, isPopular: true),
        GPayFASTagBank(name: "Airtel\nPayments", logoType: .airtel, isPopular: true),
        GPayFASTagBank(name: "HDFC Bank\nFASTag", logoType: .hdfc, isPopular: true)
    ]
    
    // All FASTag Banks List (Matched verbatim to IMG_0359.PNG)
    private let allBanks: [GPayFASTagBank] = [
        GPayFASTagBank(name: "AU NETC FASTag", logoType: .au, isPopular: false),
        GPayFASTagBank(name: "Airtel Payments Bank FASTag", logoType: .airtel, isPopular: false),
        GPayFASTagBank(name: "Axis Bank FASTag", logoType: .axis, isPopular: false),
        GPayFASTagBank(name: "Bajaj Pay FASTag", logoType: .bajaj, isPopular: false),
        GPayFASTagBank(name: "Bandhan Bank FASTag", logoType: .bandhan, isPopular: false),
        GPayFASTagBank(name: "Bank of Maharashtra FASTag", logoType: .maharashtra, isPopular: false)
    ]
    
    private var filteredPopular: [GPayFASTagBank] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return popularBanks }
        return popularBanks.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    private var filteredAll: [GPayFASTagBank] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return allBanks }
        return allBanks.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    private let twoColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 2)
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let cardBg = Color(red: 0.96, green: 0.97, blue: 0.99)
    private let idfcMaroon = Color(red: 0.61, green: 0.11, blue: 0.13)
    private let iciciOrange = Color(red: 0.95, green: 0.43, blue: 0.13)
    private let iciciMaroon = Color(red: 0.68, green: 0.14, blue: 0.14)
    private let indusBlue = Color(red: 0.00, green: 0.56, blue: 0.84)
    private let kotakBlue = Color(red: 0.00, green: 0.22, blue: 0.47)
    private let kotakRed = Color(red: 0.92, green: 0.11, blue: 0.14)
    private let airtelRed = Color(red: 0.90, green: 0.00, blue: 0.00)
    private let hdfcRed = Color(red: 0.92, green: 0.11, blue: 0.14)
    private let hdfcBlue = Color(red: 0.00, green: 0.29, blue: 0.60)
    private let auPurple = Color(red: 0.42, green: 0.16, blue: 0.44)
    private let auOrange = Color(red: 0.95, green: 0.48, blue: 0.13)
    private let axisMaroon = Color(red: 0.61, green: 0.11, blue: 0.31)
    private let bajajBlue = Color(red: 0.00, green: 0.42, blue: 0.72)
    private let bandhanBlue = Color(red: 0.00, green: 0.30, blue: 0.56)
    private let maharashtraBlue = Color(red: 0.00, green: 0.50, blue: 0.82)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Search Header
                topSearchHeader
                
                // 2. Scrollable Banks Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Popular Banks 2×3 Grid
                        if !filteredPopular.isEmpty {
                            popularBanksSection
                                .padding(.horizontal, 18)
                                .padding(.top, 18)
                        }
                        
                        // All FASTag Banks List
                        if !filteredAll.isEmpty {
                            allBanksSection
                                .padding(.horizontal, 20)
                                .padding(.top, 26)
                                .padding(.bottom, 96) // Clearance for pinned Bharat Connect footer
                        }
                        
                        // Empty Search State
                        if filteredPopular.isEmpty && filteredAll.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 32, weight: .light))
                                    .foregroundColor(.gray.opacity(0.55))
                                Text("No FASTag banks found")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 80)
                        }
                    }
                }
                .onTapGesture {
                    isSearchFocused = false
                }
            }
            
            // 3. Pinned Bottom Bharat Connect Footer
            bharatConnectFooter
        }
        .navigationBarHidden(true)
        .confirmationDialog("FASTag Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Recharge history") {
                triggerAlert(title: "Recharge History", message: "Viewing your recent FASTag recharges.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Need help finding your Vehicle Registration Number or FASTag bank?")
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
            
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(textPrimary)
                
                TextField("Search FASTag banks", text: $searchText)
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
    
    // MARK: - 2. Popular Banks 2×3 Grid Section
    private var popularBanksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Popular banks")
                    .font(.system(size: 16.5, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    triggerAlert(
                        title: "Popular FASTag Banks",
                        message: "These are the most commonly used NETC FASTag issuer banks."
                    )
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundColor(textPrimary.opacity(0.85))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 2)
            
            LazyVGrid(columns: twoColumns, spacing: 12) {
                ForEach(filteredPopular) { bank in
                    Button {
                        triggerAlert(
                            title: bank.name.replacingOccurrences(of: "\n", with: " "),
                            message: "Enter your Vehicle Registration Number to fetch and recharge your FASTag wallet."
                        )
                    } label: {
                        HStack(spacing: 12) {
                            bankLogoView(for: bank.logoType)
                            
                            Text(bank.name)
                                .font(.system(size: 14.5, weight: .medium))
                                .foregroundColor(textPrimary)
                                .multilineTextAlignment(.leading)
                                .lineLimit(2)
                            
                            Spacer(minLength: 2)
                        }
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
                        .background(cardBg)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - 3. All FASTag Banks List Section
    private var allBanksSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("All FASTag banks")
                .font(.system(size: 16.5, weight: .medium))
                .foregroundColor(textPrimary)
            
            VStack(spacing: 22) {
                ForEach(filteredAll) { bank in
                    Button {
                        triggerAlert(
                            title: bank.name,
                            message: "Enter your Vehicle Registration Number to fetch and recharge your FASTag wallet."
                        )
                    } label: {
                        HStack(spacing: 16) {
                            bankLogoView(for: bank.logoType)
                            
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
            }
        }
    }
    
    // MARK: - Brand Logo Views
    @ViewBuilder
    private func bankLogoView(for type: GPayFASTagBank.FASTagLogoType) -> some View {
        switch type {
        case .idfc:
            ZStack {
                Circle()
                    .fill(idfcMaroon)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.25), lineWidth: 0.8))
                VStack(spacing: 1) {
                    Rectangle()
                        .stroke(Color.white, lineWidth: 1.5)
                        .frame(width: 16, height: 14)
                    Text("IDFC FIRST")
                        .font(.system(size: 4.5, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            
        case .icici:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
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
            }
            
        case .indusind:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                Circle()
                    .stroke(indusBlue, lineWidth: 2)
                    .frame(width: 28, height: 28)
                    .overlay(
                        Text("IB")
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(idfcMaroon)
                    )
            }
            
        case .kotak:
            ZStack {
                Circle()
                    .fill(kotakBlue)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.25), lineWidth: 0.8))
                Text("∞")
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundColor(kotakRed)
                    .offset(y: -1)
            }
            
        case .airtel:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                Image(systemName: "wave.3.right")
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundColor(airtelRed)
                    .rotationEffect(.degrees(-20))
            }
            
        case .hdfc:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                ZStack {
                    Rectangle()
                        .stroke(hdfcRed, lineWidth: 3.5)
                        .frame(width: 20, height: 20)
                    Rectangle()
                        .fill(hdfcBlue)
                        .frame(width: 8, height: 8)
                }
            }
            
        case .au:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                HStack(spacing: 2) {
                    Circle()
                        .fill(auOrange)
                        .frame(width: 18, height: 18)
                        .overlay(
                            Text("AU")
                                .font(.system(size: 7.5, weight: .black))
                                .foregroundColor(auPurple)
                        )
                    Text("BANK")
                        .font(.system(size: 5.5, weight: .bold))
                        .foregroundColor(auPurple)
                }
            }
            
        case .axis:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                Image(systemName: "triangle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(axisMaroon)
            }
            
        case .bajaj:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                HStack(spacing: 2) {
                    Text("B")
                        .font(.system(size: 13, weight: .black))
                        .foregroundColor(.white)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(bajajBlue)
                    Text("PAY")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundColor(bajajBlue)
                }
            }
            
        case .bandhan:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                HStack(spacing: 2) {
                    Circle()
                        .fill(Color(red: 0.90, green: 0.14, blue: 0.16))
                        .frame(width: 8, height: 8)
                    Text("Bandhan\nBank")
                        .font(.system(size: 5.5, weight: .bold))
                        .foregroundColor(bandhanBlue)
                }
            }
            
        case .maharashtra:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                Circle()
                    .stroke(maharashtraBlue, lineWidth: 1.5)
                    .frame(width: 28, height: 28)
                    .overlay(
                        Image(systemName: "building.columns.fill")
                            .font(.system(size: 12))
                            .foregroundColor(maharashtraBlue)
                    )
            }
        }
    }
    
    // MARK: - 4. Pinned Bottom Bharat Connect Footer
    private var bharatConnectFooter: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Spacer()
                Image(systemName: "arrow.left.arrow.right.square.fill")
                    .font(.system(size: 20))
                    .foregroundColor(textPrimary.opacity(0.85))
                VStack(alignment: .leading, spacing: -2) {
                    Text("Bharat")
                        .font(.system(size: 12.5, weight: .bold))
                    Text("Connect")
                        .font(.system(size: 12.5, weight: .semibold))
                }
                .foregroundColor(textPrimary.opacity(0.85))
                Spacer()
            }
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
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
    PayUpiFASTagBanksView()
}
