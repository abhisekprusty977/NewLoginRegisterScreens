//
//  GPayDTHProvidersView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - DTH Provider Model
struct GPayDTHProvider: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let logoType: DTHLogoType
    let isSuggested: Bool
    
    enum DTHLogoType: Equatable {
        case tataPlay
        case airtel
        case d2h
        case sunDirect
        case dishTV
        case actDigital
        case alka
        case amrita
        case angelCable
    }
}

// MARK: - Main Single-Page View
struct PayUpiDTHProvidersView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & UI State
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Suggested DTH Providers (Matched verbatim to IMG_0358.PNG)
    private let suggestedProviders: [GPayDTHProvider] = [
        GPayDTHProvider(name: "Tata Play DTH (formerly Tata Sky)", logoType: .tataPlay, isSuggested: true),
        GPayDTHProvider(name: "Airtel Digital TV", logoType: .airtel, isSuggested: true),
        GPayDTHProvider(name: "D2H", logoType: .d2h, isSuggested: true),
        GPayDTHProvider(name: "Sun Direct", logoType: .sunDirect, isSuggested: true),
        GPayDTHProvider(name: "Dish TV", logoType: .dishTV, isSuggested: true)
    ]
    
    // All DTH / Cable Providers (Matched verbatim to IMG_0358.PNG)
    private let allProviders: [GPayDTHProvider] = [
        GPayDTHProvider(name: "ACT Digital TV", logoType: .actDigital, isSuggested: false),
        GPayDTHProvider(name: "Airtel Digital TV", logoType: .airtel, isSuggested: false),
        GPayDTHProvider(name: "Alka Vishwadarshan", logoType: .alka, isSuggested: false),
        GPayDTHProvider(name: "Amrita Cable Networks", logoType: .amrita, isSuggested: false),
        GPayDTHProvider(name: "Angel Cable And Broadband Service", logoType: .angelCable, isSuggested: false)
    ]
    
    private var filteredSuggested: [GPayDTHProvider] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return suggestedProviders }
        return suggestedProviders.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    private var filteredAll: [GPayDTHProvider] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return allProviders }
        return allProviders.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let tataPink = Color(red: 0.89, green: 0.04, blue: 0.48)
    private let airtelRed = Color(red: 0.90, green: 0.00, blue: 0.00)
    private let d2hPurple = Color(red: 0.42, green: 0.16, blue: 0.56)
    private let sunOrange = Color(red: 0.96, green: 0.42, blue: 0.08)
    private let dishOrange = Color(red: 0.94, green: 0.32, blue: 0.08)
    private let actRed = Color(red: 0.86, green: 0.08, blue: 0.16)
    private let alkaPlum = Color(red: 0.82, green: 0.68, blue: 0.74)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Search Header
                topSearchHeader
                
                // 2. Scrollable Providers List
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
                        
                        // All DTH / Cable Providers Section
                        if !filteredAll.isEmpty {
                            allProvidersSection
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
                                Text("No DTH or cable providers found")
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
        .confirmationDialog("DTH Recharge Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Recharge history") {
                triggerAlert(title: "Recharge History", message: "Viewing your recent DTH and cable TV recharges.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Need help finding your Subscriber ID or VC Number?")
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
                
                TextField("Search DTH service providers", text: $searchText)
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
                ForEach(filteredSuggested) { provider in
                    providerRow(provider)
                }
            }
        }
    }
    
    // MARK: - 3. All DTH / Cable Providers Section
    private var allProvidersSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("All DTH / cable providers")
                .font(.system(size: 16.5, weight: .medium))
                .foregroundColor(textPrimary)
            
            VStack(spacing: 22) {
                ForEach(filteredAll) { provider in
                    providerRow(provider)
                }
            }
        }
    }
    
    // MARK: - Provider Row
    private func providerRow(_ provider: GPayDTHProvider) -> some View {
        Button {
            triggerAlert(
                title: provider.name,
                message: "Enter your Subscriber ID, Registered Mobile Number, or VC Number to recharge."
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
    private func providerLogoView(for type: GPayDTHProvider.DTHLogoType) -> some View {
        switch type {
        case .tataPlay:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: -2) {
                    Text("TATA")
                        .font(.system(size: 9.5, weight: .black))
                        .foregroundColor(textPrimary)
                    Text("PLAY")
                        .font(.system(size: 9.5, weight: .black))
                        .foregroundColor(tataPink)
                }
            }
            
        case .airtel:
            ZStack {
                Circle()
                    .fill(airtelRed)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.25), lineWidth: 0.8))
                Text("airtel")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
            }
            
        case .d2h:
            ZStack {
                Circle()
                    .fill(d2hPurple)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.28), lineWidth: 1))
                Text("d2h")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
            }
            
        case .sunDirect:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: -2) {
                    Text("SUN")
                        .font(.system(size: 11.5, weight: .black))
                        .italic()
                        .foregroundColor(sunOrange)
                    Text("DIRECT")
                        .font(.system(size: 5.5, weight: .bold))
                        .foregroundColor(textPrimary)
                }
            }
            
        case .dishTV:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                Text("dishtv")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundColor(dishOrange)
            }
            
        case .actDigital:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: -2) {
                    Text("ACT")
                        .font(.system(size: 12.5, weight: .black))
                        .foregroundColor(actRed)
                    Text("DIGITAL")
                        .font(.system(size: 5.2, weight: .bold))
                        .foregroundColor(textSecondary)
                }
            }
            
        case .alka:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                Rectangle()
                    .fill(alkaPlum.opacity(0.75))
                    .frame(width: 34, height: 11)
                    .overlay(
                        Text("ALKA")
                            .font(.system(size: 6, weight: .bold))
                            .foregroundColor(textPrimary)
                    )
            }
            
        case .amrita:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                Image(systemName: "dot.radiowaves.left.and.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(textPrimary)
            }
            
        case .angelCable:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(textPrimary.opacity(0.75), lineWidth: 1.1))
                Text("ANGEL\nCABLE &\nSERVICE")
                    .font(.system(size: 5.2, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(textPrimary)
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
    PayUpiDTHProvidersView()
}
