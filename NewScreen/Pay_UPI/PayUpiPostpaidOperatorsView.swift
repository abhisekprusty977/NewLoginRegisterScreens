//
//  GPayPostpaidOperatorsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Postpaid Operator Model
struct GPayPostpaidOperator: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let logoType: PostpaidLogoType
    
    enum PostpaidLogoType: Equatable {
        case airtel
        case bsnl
        case jio
        case mtnlDelhi
        case mtnlMumbai
        case vi
        case wiwanet
    }
}

// MARK: - Main Single-Page View
struct PayUpiPostpaidOperatorsView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Search & UI State
    @State private var searchText: String = ""
    @FocusState private var isSearchFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // All Mobile Operators (Matched verbatim to IMG_0363.PNG)
    private let operators: [GPayPostpaidOperator] = [
        GPayPostpaidOperator(name: "Airtel Postpaid Mobile", logoType: .airtel),
        GPayPostpaidOperator(name: "BSNL Postpaid Mobile", logoType: .bsnl),
        GPayPostpaidOperator(name: "Jio Postpaid Mobile", logoType: .jio),
        GPayPostpaidOperator(name: "MTNL Delhi - Dolphin", logoType: .mtnlDelhi),
        GPayPostpaidOperator(name: "MTNL Dolphin - Mumbai Postpaid Mobile", logoType: .mtnlMumbai),
        GPayPostpaidOperator(name: "Vi Postpaid Mobile", logoType: .vi),
        GPayPostpaidOperator(name: "Wiwanet Solution", logoType: .wiwanet)
    ]
    
    private var filteredOperators: [GPayPostpaidOperator] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return operators }
        return operators.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let airtelRed = Color(red: 0.90, green: 0.00, blue: 0.00)
    private let jioBlue = Color(red: 0.04, green: 0.31, blue: 0.65)
    private let mtnlDelhiOrange = Color(red: 0.92, green: 0.34, blue: 0.12)
    private let mtnlMumbaiGreen = Color(red: 0.06, green: 0.50, blue: 0.26)
    private let viTeal = Color(red: 0.00, green: 0.52, blue: 0.46)
    private let wiwanetBlue = Color(red: 0.02, green: 0.45, blue: 0.72)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Search Header
                topSearchHeader
                
                // 2. Scrollable Operators List
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("All mobile operators")
                            .font(.system(size: 16.5, weight: .medium))
                            .foregroundColor(textPrimary)
                            .padding(.top, 18)
                        
                        if filteredOperators.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 32, weight: .light))
                                    .foregroundColor(.gray.opacity(0.55))
                                Text("No mobile operators found")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 70)
                        } else {
                            VStack(spacing: 22) {
                                ForEach(filteredOperators) { op in
                                    operatorRow(op)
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
        .confirmationDialog("Postpaid Mobile Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Payment history") {
                triggerAlert(title: "Payment History", message: "Viewing your recent postpaid mobile bill payments.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Need help paying your postpaid mobile bill?")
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
                
                TextField("Search mobile operators", text: $searchText)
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
    
    // MARK: - 2. Operator Row
    private func operatorRow(_ op: GPayPostpaidOperator) -> some View {
        Button {
            triggerAlert(
                title: op.name,
                message: "Enter your postpaid mobile number to fetch and pay your latest bill."
            )
        } label: {
            HStack(spacing: 16) {
                operatorLogoView(for: op.logoType)
                
                Text(op.name)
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
    private func operatorLogoView(for type: GPayPostpaidOperator.PostpaidLogoType) -> some View {
        switch type {
        case .airtel:
            ZStack {
                Circle()
                    .fill(airtelRed)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.25), lineWidth: 0.8))
                Text("airtel")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
            }
            
        case .bsnl:
            ZStack {
                Circle()
                    .fill(Color(red: 0.96, green: 0.97, blue: 0.98))
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                HStack(spacing: -2) {
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.red)
                    Image(systemName: "arrow.down.left")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.blue)
                }
            }
            
        case .jio:
            ZStack {
                Circle()
                    .fill(jioBlue)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.25), lineWidth: 0.8))
                Text("Jio")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
            }
            
        case .mtnlDelhi:
            ZStack {
                Circle()
                    .fill(mtnlDelhiOrange)
                    .frame(width: 44, height: 44)
                Text("M")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundColor(.white)
            }
            
        case .mtnlMumbai:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: 1) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(mtnlMumbaiGreen)
                    Text("MTNL")
                        .font(.system(size: 8.5, weight: .heavy))
                        .foregroundColor(textPrimary)
                }
            }
            
        case .vi:
            ZStack {
                Circle()
                    .fill(viTeal)
                    .frame(width: 44, height: 44)
                Text("V")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundColor(.white)
            }
            
        case .wiwanet:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                HStack(spacing: 2) {
                    Text("C")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(wiwanetBlue)
                    VStack(alignment: .leading, spacing: -1) {
                        Text("mobile")
                            .font(.system(size: 6.5, weight: .bold))
                            .foregroundColor(textPrimary)
                        Text("stay connected")
                            .font(.system(size: 3.5, weight: .medium))
                            .foregroundColor(textSecondary)
                    }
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
    PayUpiPostpaidOperatorsView()
}
