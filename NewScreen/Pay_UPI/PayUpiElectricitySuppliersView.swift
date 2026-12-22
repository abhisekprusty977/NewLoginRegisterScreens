//
//  GPayElectricitySuppliersView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Supplier Model
struct GPayElectricitySupplier: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let logoType: SupplierLogoType
    let isSuggested: Bool
    
    enum SupplierLogoType: Equatable {
        case tp(code: String)
        case adani
        case avvnl
    }
}

// MARK: - Main Single-Page View
struct PayUpiElectricitySuppliersView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & UI State
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Suggested Suppliers (Matched verbatim to IMG_0356.PNG)
    private let suggestedSuppliers: [GPayElectricitySupplier] = [
        GPayElectricitySupplier(name: "TP Central Odisha (TPCODL)", logoType: .tp(code: "TPCODL"), isSuggested: true),
        GPayElectricitySupplier(name: "TP Southern Odisha (TPSODL) - Bill payment", logoType: .tp(code: "TPSODL"), isSuggested: true),
        GPayElectricitySupplier(name: "TP Northern Odisha (TPNODL)", logoType: .tp(code: "TPNODL"), isSuggested: true),
        GPayElectricitySupplier(name: "TP Western Odisha (TPWODL) - Bill Payment", logoType: .tp(code: "TPWODL"), isSuggested: true),
        GPayElectricitySupplier(name: "TP Southern Odisha (TPSODL) - Prepaid Meter Recharge", logoType: .tp(code: "TPSODL"), isSuggested: true),
        GPayElectricitySupplier(name: "TP Western Odisha (TPWODL) - Prepaid Meter Recharge", logoType: .tp(code: "TPWODL"), isSuggested: true)
    ]
    
    // All Electricity Suppliers (Matched verbatim to IMG_0356.PNG)
    private let allSuppliers: [GPayElectricitySupplier] = [
        GPayElectricitySupplier(name: "Adani Electricity", logoType: .adani, isSuggested: false),
        GPayElectricitySupplier(name: "Adani Electricity (SEEPZ)", logoType: .adani, isSuggested: false),
        GPayElectricitySupplier(name: "Ajmer Vidyut (AVVNL)", logoType: .avvnl, isSuggested: false)
    ]
    
    private var filteredSuggested: [GPayElectricitySupplier] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return suggestedSuppliers }
        return suggestedSuppliers.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    private var filteredAll: [GPayElectricitySupplier] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return allSuppliers }
        return allSuppliers.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let tpBlue = Color(red: 0.04, green: 0.42, blue: 0.72)
    private let adaniBlue = Color(red: 0.00, green: 0.40, blue: 0.70)
    private let adaniPurple = Color(red: 0.46, green: 0.18, blue: 0.54)
    private let avvnlYellow = Color(red: 0.90, green: 0.85, blue: 0.25)
    private let avvnlMaroon = Color(red: 0.58, green: 0.12, blue: 0.14)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Search Header
                topSearchHeader
                
                // 2. Scrollable Suppliers List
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
                        
                        // All Electricity Suppliers Section
                        if !filteredAll.isEmpty {
                            allSuppliersSection
                                .padding(.horizontal, 20)
                                .padding(.top, 22)
                                .padding(.bottom, 90) // Clearance for sticky Bharat Connect footer
                        }
                        
                        // Empty Search State
                        if filteredSuggested.isEmpty && filteredAll.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 32, weight: .light))
                                    .foregroundColor(.gray.opacity(0.55))
                                Text("No electricity suppliers found")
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
        .confirmationDialog("Electricity Bill Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Payment history") {
                triggerAlert(title: "Payment History", message: "Viewing your past electricity bill payments.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Need help finding your consumer number or electricity board?")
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
                
                TextField("Search suppliers", text: $searchText)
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
            HStack {
                Text("Suggested")
                    .font(.system(size: 16.5, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    triggerAlert(
                        title: "Suggested Suppliers",
                        message: "These electricity boards are suggested based on your current location."
                    )
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundColor(textPrimary.opacity(0.85))
                }
                .buttonStyle(.plain)
            }
            
            VStack(spacing: 22) {
                ForEach(filteredSuggested) { supplier in
                    supplierRow(supplier)
                }
            }
        }
    }
    
    // MARK: - 3. All Electricity Suppliers Section
    private var allSuppliersSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("All electricity suppliers")
                .font(.system(size: 16.5, weight: .medium))
                .foregroundColor(textPrimary)
            
            VStack(spacing: 22) {
                ForEach(filteredAll) { supplier in
                    supplierRow(supplier)
                }
            }
        }
    }
    
    // MARK: - Supplier Row
    private func supplierRow(_ supplier: GPayElectricitySupplier) -> some View {
        Button {
            triggerAlert(
                title: supplier.name,
                message: "Enter your Consumer Number / CA Number to fetch and pay your electricity bill."
            )
        } label: {
            HStack(spacing: 16) {
                supplierLogoView(for: supplier.logoType)
                
                Text(supplier.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(2)
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Brand Logo Views
    @ViewBuilder
    private func supplierLogoView(for type: GPayElectricitySupplier.SupplierLogoType) -> some View {
        switch type {
        case .tp(let code):
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(
                        Circle()
                            .stroke(Color.gray.opacity(0.35), lineWidth: 1)
                    )
                
                Text(code)
                    .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                    .foregroundColor(tpBlue)
                    .tracking(-0.2)
            }
            
        case .adani:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(
                        Circle()
                            .stroke(Color.gray.opacity(0.35), lineWidth: 1)
                    )
                
                VStack(spacing: -1) {
                    Text("adani")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [adaniBlue, adaniPurple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    Text("Electricity")
                        .font(.system(size: 6, weight: .medium))
                        .foregroundColor(textSecondary)
                }
            }
            
        case .avvnl:
            ZStack {
                Circle()
                    .fill(avvnlYellow)
                    .frame(width: 42, height: 42)
                    .overlay(
                        Circle()
                            .stroke(Color.gray.opacity(0.3), lineWidth: 0.8)
                    )
                
                Circle()
                    .fill(Color.white.opacity(0.75))
                    .frame(width: 24, height: 24)
                    .overlay(
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(avvnlMaroon)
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
    PayUpiElectricitySuppliersView()
}
