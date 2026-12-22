//
//  GPayGasProvidersView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Gas Provider Model
struct GPayGasProvider: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let logoType: GasLogoType
    
    enum GasLogoType: Equatable {
        case bharatGas
        case bharatGasCommercial
        case hpGas
        case indaneGas
    }
}

// MARK: - Main Single-Page View
struct PayUpiGasProvidersView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & UI State
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // All Gas Providers (Matched verbatim to IMG_0361.PNG)
    private let providers: [GPayGasProvider] = [
        GPayGasProvider(name: "Bharat Gas (BPCL)", logoType: .bharatGas),
        GPayGasProvider(name: "Bharat Gas (BPCL) - Commercial", logoType: .bharatGasCommercial),
        GPayGasProvider(name: "HP Gas Cylinder (LPG)", logoType: .hpGas),
        GPayGasProvider(name: "Indane Gas (Indian Oil)", logoType: .indaneGas)
    ]
    
    private var filteredProviders: [GPayGasProvider] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return providers }
        return providers.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let bpclBlue = Color(red: 0.00, green: 0.38, blue: 0.72)
    private let bpclYellow = Color(red: 0.99, green: 0.84, blue: 0.04)
    private let hpBlue = Color(red: 0.04, green: 0.24, blue: 0.58)
    private let hpRed = Color(red: 0.88, green: 0.12, blue: 0.16)
    private let indaneOrange = Color(red: 0.95, green: 0.42, blue: 0.08)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Search Header
                topSearchHeader
                
                // 2. Scrollable Gas Providers List
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("All gas providers")
                            .font(.system(size: 16.5, weight: .medium))
                            .foregroundColor(textPrimary)
                            .padding(.top, 18)
                        
                        if filteredProviders.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 32, weight: .light))
                                    .foregroundColor(.gray.opacity(0.55))
                                Text("No gas providers found")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 70)
                        } else {
                            VStack(spacing: 22) {
                                ForEach(filteredProviders) { provider in
                                    providerRow(provider)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 96) // Clearance for pinned Bharat Connect footer
                }
                .onTapGesture {
                    isSearchFocused = false
                }
            }
            
            // 3. Pinned Bottom Bharat Connect Footer
            bharatConnectFooter
        }
        .navigationBarHidden(true)
        .confirmationDialog("Gas Booking Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Booking history") {
                triggerAlert(title: "Booking History", message: "Viewing your recent LPG gas cylinder bookings.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Need help finding your 17-digit LPG ID or registered mobile number?")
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
    
    // MARK: - 2. Provider Row
    private func providerRow(_ provider: GPayGasProvider) -> some View {
        Button {
            triggerAlert(
                title: provider.name,
                message: "Enter your Registered Mobile Number, Consumer Number, or 17-digit LPG ID to book a cylinder."
            )
        } label: {
            HStack(spacing: 16) {
                providerLogoView(for: provider.logoType)
                
                Text(provider.name)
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
    private func providerLogoView(for type: GPayGasProvider.GasLogoType) -> some View {
        switch type {
        case .bharatGas:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: 0) {
                    Text("Bharatgas")
                        .font(.system(size: 6.5, weight: .heavy))
                        .foregroundColor(bpclBlue)
                        .padding(.horizontal, 3)
                        .padding(.vertical, 2)
                        .background(bpclYellow)
                        .clipShape(RoundedRectangle(cornerRadius: 2))
                    Text("COOK FOOD, SERVE LOVE")
                        .font(.system(size: 2.8, weight: .bold))
                        .foregroundColor(bpclBlue)
                        .padding(.top, 1)
                }
            }
            
        case .bharatGasCommercial:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: 1) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(bpclYellow)
                            .frame(width: 24, height: 22)
                        VStack(spacing: 0) {
                            Circle()
                                .fill(bpclBlue)
                                .frame(width: 10, height: 10)
                            Text("Bharat\nPetroleum")
                                .font(.system(size: 3.5, weight: .heavy))
                                .foregroundColor(bpclBlue)
                                .multilineTextAlignment(.center)
                        }
                    }
                    Text("energising lives")
                        .font(.system(size: 3.0, weight: .semibold))
                        .foregroundColor(bpclBlue)
                }
            }
            
        case .hpGas:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: -1) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 13))
                        .foregroundColor(hpRed)
                    Text("HP")
                        .font(.system(size: 8.5, weight: .black))
                        .foregroundColor(hpBlue)
                    Text("GAS")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundColor(hpBlue)
                }
            }
            
        case .indaneGas:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                HStack(spacing: 2) {
                    Circle()
                        .fill(indaneOrange)
                        .frame(width: 11, height: 11)
                        .overlay(
                            Text("IO")
                                .font(.system(size: 4.5, weight: .black))
                                .foregroundColor(.white)
                        )
                    Text("Indane")
                        .font(.system(size: 8.5, weight: .heavy, design: .serif))
                        .foregroundColor(indaneOrange)
                }
            }
        }
    }
    
    // MARK: - 3. Pinned Bottom Bharat Connect Footer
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
    PayUpiGasProvidersView()
}
