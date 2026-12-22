//
//  PayUpiBroadbandProvidersView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Broadband Provider Model
struct PayUpiBroadbandProvider: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let logoType: BroadbandLogoType
    
    enum BroadbandLogoType: Equatable {
        case network777
        case aaa
        case acnPrime
        case act
        case aitspl
        case allconnect
        case ani
        case anonet
        case anonetPartner
        case anu
        case apb
    }
}

// MARK: - Main Single-Page View
struct PayUpiBroadbandProvidersView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & UI State
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // All Service Providers (Matched verbatim to IMG_0362.PNG)
    private let providers: [PayUpiBroadbandProvider] = [
        PayUpiBroadbandProvider(name: "777 Network Broadband", logoType: .network777),
        PayUpiBroadbandProvider(name: "AAA Broadband", logoType: .aaa),
        PayUpiBroadbandProvider(name: "ACN Prime", logoType: .acnPrime),
        PayUpiBroadbandProvider(name: "ACT Broadband", logoType: .act),
        PayUpiBroadbandProvider(name: "AITSPL Broadband", logoType: .aitspl),
        PayUpiBroadbandProvider(name: "ALLCONNECT GIGAFIBER", logoType: .allconnect),
        PayUpiBroadbandProvider(name: "ANI Network Broadband", logoType: .ani),
        PayUpiBroadbandProvider(name: "ANONET", logoType: .anonet),
        PayUpiBroadbandProvider(name: "ANONET Partner", logoType: .anonetPartner),
        PayUpiBroadbandProvider(name: "ANU Broadband", logoType: .anu),
        PayUpiBroadbandProvider(name: "APB Broadband", logoType: .apb)
    ]
    
    private var filteredProviders: [PayUpiBroadbandProvider] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return providers }
        return providers.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let actRed = Color(red: 0.86, green: 0.08, blue: 0.16)
    private let acnPink = Color(red: 0.72, green: 0.16, blue: 0.44)
    private let anonetTeal = Color(red: 0.00, green: 0.56, blue: 0.62)
    private let aniBlue = Color(red: 0.12, green: 0.34, blue: 0.72)
    private let aitsplGreen = Color(red: 0.16, green: 0.56, blue: 0.28)
    private let anuRed = Color(red: 0.82, green: 0.14, blue: 0.16)
    private let anuPurple = Color(red: 0.42, green: 0.18, blue: 0.58)
    private let networkBlue = Color(red: 0.08, green: 0.48, blue: 0.82)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Search Header
                topSearchHeader
                
                // 2. Scrollable Service Providers List
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("All service providers")
                            .font(.system(size: 16.5, weight: .medium))
                            .foregroundColor(textPrimary)
                            .padding(.top, 18)
                        
                        if filteredProviders.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 32, weight: .light))
                                    .foregroundColor(.gray.opacity(0.55))
                                Text("No service providers found")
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
        .confirmationDialog("Broadband Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Payment history") {
                triggerAlert(title: "Payment History", message: "Viewing your recent broadband and landline bill payments.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Need help finding your Customer ID, Account Number, or Landline Number?")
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
                
                TextField("Search service providers", text: $searchText)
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
    private func providerRow(_ provider: PayUpiBroadbandProvider) -> some View {
        Button {
            triggerAlert(
                title: provider.name,
                message: "Enter your Customer ID, Account Number, or Registered Mobile Number to fetch and pay your broadband bill."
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
    private func providerLogoView(for type: PayUpiBroadbandProvider.BroadbandLogoType) -> some View {
        switch type {
        case .network777:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(networkBlue.opacity(0.65), lineWidth: 1.2))
                ZStack {
                    Image(systemName: "triangle")
                        .rotationEffect(.degrees(180))
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(networkBlue)
                    Text("7")
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(textPrimary)
                        .offset(y: -2)
                }
            }
            
        case .aaa:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: -2) {
                    Image(systemName: "triangle")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [acnPink, aitsplGreen, networkBlue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    Text("AAA")
                        .font(.system(size: 6, weight: .black))
                        .foregroundColor(textPrimary)
                }
            }
            
        case .acnPrime:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                HStack(spacing: 1) {
                    Text("ACN")
                        .font(.system(size: 7.5, weight: .black))
                        .foregroundColor(textPrimary)
                    Text("PRIME")
                        .font(.system(size: 6, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 2)
                        .padding(.vertical, 1)
                        .background(acnPink)
                }
            }
            
        case .act:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: -2) {
                    Text("ACT")
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(actRed)
                    Text("FIBERNET")
                        .font(.system(size: 4.5, weight: .bold))
                        .foregroundColor(textSecondary)
                }
            }
            
        case .aitspl:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                HStack(spacing: 1) {
                    Text("Aitspl")
                        .font(.system(size: 7.5, weight: .bold))
                        .foregroundColor(aniBlue)
                    Text("Broadband")
                        .font(.system(size: 4.2, weight: .semibold))
                        .foregroundColor(aitsplGreen)
                }
            }
            
        case .allconnect:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                Text("ALLCONNECT")
                    .font(.system(size: 5.5, weight: .heavy))
                    .foregroundColor(networkBlue)
            }
            
        case .ani:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: -2) {
                    Text("ani")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .italic()
                        .foregroundColor(aniBlue)
                    Text("everywhere")
                        .font(.system(size: 4.5, weight: .semibold))
                        .foregroundColor(.orange)
                }
            }
            
        case .anonet:
            ZStack {
                Circle()
                    .fill(anonetTeal)
                    .frame(width: 42, height: 42)
                Text("A")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundColor(.white)
            }
            
        case .anonetPartner:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                Text("ANONET")
                    .font(.system(size: 7.5, weight: .black))
                    .foregroundColor(aniBlue)
            }
            
        case .anu:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: -2) {
                    Text("AB")
                        .font(.system(size: 15, weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [anuPurple, anuRed],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    Text("ANU BROADBAND")
                        .font(.system(size: 3.8, weight: .bold))
                        .foregroundColor(textSecondary)
                }
            }
            
        case .apb:
            ZStack {
                Circle()
                    .fill(Color.black)
                    .frame(width: 42, height: 42)
                    .overlay(Circle().stroke(Color.gray.opacity(0.35), lineWidth: 1))
                Text("apb")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .green, .red],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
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
    PayUpiBroadbandProvidersView()
}
