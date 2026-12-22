//
//  PayUpiCreditCardBanksView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Credit Card Bank Model
struct PayUpiCreditCardBank: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let logoType: CreditCardLogoType
    let isSuggested: Bool
    
    enum CreditCardLogoType: Equatable {
        case sbiCard
        case hdfc
        case axis
        case rbl
        case icici
        case indusind
        case kotak
        case au
        case bobcard
    }
}

// MARK: - Main Single-Page View
struct PayUpiCreditCardBanksView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & UI State
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Suggested Banks (Matched verbatim to IMG_0360.PNG)
    private let suggestedBanks: [PayUpiCreditCardBank] = [
        PayUpiCreditCardBank(name: "SBI Card", logoType: .sbiCard, isSuggested: true),
        PayUpiCreditCardBank(name: "HDFC Bank Credit Card", logoType: .hdfc, isSuggested: true),
        PayUpiCreditCardBank(name: "Axis Bank Credit Card", logoType: .axis, isSuggested: true),
        PayUpiCreditCardBank(name: "RBL Bank Credit Card", logoType: .rbl, isSuggested: true),
        PayUpiCreditCardBank(name: "ICICI Bank Credit Card", logoType: .icici, isSuggested: true),
        PayUpiCreditCardBank(name: "IndusInd Bank Credit Card", logoType: .indusind, isSuggested: true),
        PayUpiCreditCardBank(name: "Kotak Mahindra Bank Credit Card", logoType: .kotak, isSuggested: true)
    ]
    
    // All Banks (Matched verbatim to IMG_0360.PNG)
    private let allBanks: [PayUpiCreditCardBank] = [
        PayUpiCreditCardBank(name: "AU Bank Credit Card", logoType: .au, isSuggested: false),
        PayUpiCreditCardBank(name: "Axis Bank Credit Card", logoType: .axis, isSuggested: false),
        PayUpiCreditCardBank(name: "BOBCARD One Credit Card", logoType: .bobcard, isSuggested: false)
    ]
    
    private var filteredSuggested: [PayUpiCreditCardBank] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return suggestedBanks }
        return suggestedBanks.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    private var filteredAll: [PayUpiCreditCardBank] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return allBanks }
        return allBanks.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let sbiBlue = Color(red: 0.00, green: 0.58, blue: 0.85)
    private let hdfcRed = Color(red: 0.92, green: 0.11, blue: 0.14)
    private let hdfcBlue = Color(red: 0.00, green: 0.29, blue: 0.60)
    private let axisMaroon = Color(red: 0.61, green: 0.11, blue: 0.31)
    private let rblBlue = Color(red: 0.12, green: 0.22, blue: 0.52)
    private let rblRed = Color(red: 0.88, green: 0.10, blue: 0.14)
    private let iciciOrange = Color(red: 0.95, green: 0.43, blue: 0.13)
    private let iciciMaroon = Color(red: 0.68, green: 0.14, blue: 0.14)
    private let indusMaroon = Color(red: 0.56, green: 0.16, blue: 0.18)
    private let kotakRed = Color(red: 0.92, green: 0.11, blue: 0.14)
    private let kotakBlue = Color(red: 0.00, green: 0.22, blue: 0.47)
    private let auPurple = Color(red: 0.42, green: 0.16, blue: 0.44)
    private let auOrange = Color(red: 0.95, green: 0.48, blue: 0.13)
    private let bobOrange = Color(red: 0.92, green: 0.38, blue: 0.10)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Search Header
                topSearchHeader
                
                // 2. Scrollable Banks List
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Suggested Section
                        if !filteredSuggested.isEmpty {
                            suggestedSection
                                .padding(.horizontal, 20)
                                .padding(.top, 18)
                                .padding(.bottom, 22)
                        }
                        
                        // Subtle Section Divider
                        if !filteredSuggested.isEmpty && !filteredAll.isEmpty {
                            Divider()
                                .background(Color.gray.opacity(0.18))
                        }
                        
                        // All Banks Section
                        if !filteredAll.isEmpty {
                            allBanksSection
                                .padding(.horizontal, 20)
                                .padding(.top, 22)
                                .padding(.bottom, 96) // Clearance for pinned Bharat Connect footer
                        }
                        
                        // Empty Search State
                        if filteredSuggested.isEmpty && filteredAll.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 32, weight: .light))
                                    .foregroundColor(.gray.opacity(0.55))
                                Text("No banks found")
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
        .confirmationDialog("Credit Card Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Payment history") {
                triggerAlert(title: "Payment History", message: "Viewing your recent credit card bill payments.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Need help paying your credit card bill?")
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
                
                TextField("Search banks", text: $searchText)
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
    
    // MARK: - 2. Suggested Section
    private var suggestedSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Suggested")
                .font(.system(size: 16.5, weight: .medium))
                .foregroundColor(textPrimary)
            
            VStack(spacing: 22) {
                ForEach(filteredSuggested) { bank in
                    bankRow(bank)
                }
            }
        }
    }
    
    // MARK: - 3. All Banks Section
    private var allBanksSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("All banks")
                .font(.system(size: 16.5, weight: .medium))
                .foregroundColor(textPrimary)
            
            VStack(spacing: 22) {
                ForEach(filteredAll) { bank in
                    bankRow(bank)
                }
            }
        }
    }
    
    // MARK: - Bank Row
    private func bankRow(_ bank: PayUpiCreditCardBank) -> some View {
        Button {
            triggerAlert(
                title: bank.name,
                message: "Enter your last 4 card digits and registered mobile number to fetch and pay your credit card bill."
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
    
    // MARK: - Brand Logo Views
    @ViewBuilder
    private func bankLogoView(for type: PayUpiCreditCardBank.CreditCardLogoType) -> some View {
        switch type {
        case .sbiCard:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: 1) {
                    ZStack {
                        Circle()
                            .fill(sbiBlue)
                            .frame(width: 24, height: 24)
                        VStack(spacing: 0) {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 5, height: 5)
                            Rectangle()
                                .fill(Color.white)
                                .frame(width: 2, height: 9)
                        }
                        .offset(y: 3)
                    }
                    Text("SBI card")
                        .font(.system(size: 5.5, weight: .bold))
                        .foregroundColor(sbiBlue)
                }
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
            
        case .rbl:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: 0) {
                    HStack(spacing: 1) {
                        Text("b")
                            .font(.system(size: 16, weight: .black))
                            .foregroundColor(rblBlue)
                        Circle()
                            .fill(rblRed)
                            .frame(width: 5, height: 5)
                            .offset(y: -4)
                    }
                    Text("RBLBANK")
                        .font(.system(size: 5.2, weight: .bold))
                        .foregroundColor(rblBlue)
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
                Text("IndusInd\nBank")
                    .font(.system(size: 6.5, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(indusMaroon)
            }
            
        case .kotak:
            ZStack {
                Circle()
                    .fill(kotakRed)
                    .frame(width: 42, height: 42)
                HStack(spacing: 2) {
                    Text("∞")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundColor(.white)
                        .padding(.horizontal, 2)
                        .background(kotakBlue)
                        .clipShape(Circle())
                    Text("kotak")
                        .font(.system(size: 7.5, weight: .bold))
                        .foregroundColor(.white)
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
            
        case .bobcard:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: -2) {
                    Text("B")
                        .font(.system(size: 16, weight: .black))
                        .italic()
                        .foregroundColor(bobOrange)
                    Text("one")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundColor(textPrimary)
                }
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
    PayUpiCreditCardBanksView()
}
