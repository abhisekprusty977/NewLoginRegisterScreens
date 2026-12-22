//
//  PayUpiAirtelPrepaidView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Models
struct RechargeHistoryItem: Identifiable, Equatable {
    let id = UUID()
    let amountText: String
    let planPriceText: String?
    let paidDateText: String
    let timestampDivider: String?
    let energyBadge: String?
}

struct PrepaidPlanItem: Identifiable, Equatable {
    let id = UUID()
    let price: Int
    let data: String
    let validity: String
    let category: String
    let perkText: String?
    let perkExtraCount: Int
}

// MARK: - Main Single-Page View
struct PayUpiAirtelPrepaidView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Account Selector State
    @State private var accountName: String = "Abhisek"
    @State private var accountPhone: String = "+91 7567456876"
    @State private var isAccountDropdownOpen: Bool = false
    
    // Plans Drawer State
    @State private var searchText: String = ""
    @State private var selectedTab: String = "Best Top-Ups"
    @State private var selectedPlan: PrepaidPlanItem? = nil
    
    // Alerts & Dialogs
    @State private var showMenuSheet: Bool = false
    @State private var showEditAccountSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Plan Tabs (Matched verbatim across IMG_0377..IMG_0380)
    private let planTabs: [String] = [
        "Best Top-Ups",
        "For you",
        "Top data",
        "Unlimited 5G",
        "International roaming",
        "Top up",
        "Others",
        "Inflight roaming",
        "Unlimited",
        "Plan vouchers",
        "Data"
    ]
    
    // Recharge History Data (Matched verbatim to IMG_0377 & IMG_0379)
    private let rechargeHistory: [RechargeHistoryItem] = [
        RechargeHistoryItem(
            amountText: "₹299",
            planPriceText: nil,
            paidDateText: "Paid • 10 Mar 2023",
            timestampDivider: nil,
            energyBadge: "Energy earned in"
        ),
        RechargeHistoryItem(
            amountText: "₹162.90",
            planPriceText: "Plan price ₹161.00",
            paidDateText: "Paid • 28 Feb 2025",
            timestampDivider: "28 Feb 2025, 10:15 am",
            energyBadge: nil
        ),
        RechargeHistoryItem(
            amountText: "₹279",
            planPriceText: "Plan price ₹279.00",
            paidDateText: "Paid • 17 Jan 2025",
            timestampDivider: "17 Jan, 12:17 am",
            energyBadge: nil
        )
    ]
    
    // Prepaid Plans Data (Matched verbatim to IMG_0377..IMG_0380)
    private let allPlans: [PrepaidPlanItem] = [
        PrepaidPlanItem(
            price: 200,
            data: "30GB",
            validity: "28 days",
            category: "Best Top-Ups",
            perkText: "JioHotstar Mobile for...",
            perkExtraCount: 3
        ),
        PrepaidPlanItem(
            price: 29,
            data: "500MB",
            validity: "30 days",
            category: "Best Top-Ups",
            perkText: nil,
            perkExtraCount: 0
        ),
        PrepaidPlanItem(
            price: 299,
            data: "1.5GB/day",
            validity: "28 days",
            category: "Unlimited 5G",
            perkText: "Wynk Music & Hellotunes",
            perkExtraCount: 2
        ),
        PrepaidPlanItem(
            price: 161,
            data: "12GB",
            validity: "30 days",
            category: "Top data",
            perkText: nil,
            perkExtraCount: 0
        )
    ]
    
    private var filteredPlans: [PrepaidPlanItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            return allPlans.filter {
                "\($0.price)".contains(query) ||
                $0.data.localizedCaseInsensitiveContains(query) ||
                $0.validity.localizedCaseInsensitiveContains(query)
            }
        }
        let matching = allPlans.filter { $0.category == selectedTab }
        return matching.isEmpty ? allPlans : matching
    }
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let pillLightBlue = Color(red: 0.78, green: 0.90, blue: 1.00)
    private let pillDarkBlueText = Color(red: 0.02, green: 0.22, blue: 0.42)
    private let airtelRed = Color(red: 0.90, green: 0.00, blue: 0.00)
    private let successGreen = Color(red: 0.08, green: 0.48, blue: 0.20)
    private let avatarPurple = Color(red: 0.56, green: 0.26, blue: 0.68)
    private let softCardBg = Color(red: 0.96, green: 0.97, blue: 0.99)
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar
                
                // 2. Account Selector Row (Abhisek / Plan valid till 10 Jan 2027)
                accountSelectorBar
                
                Divider()
                    .background(Color.gray.opacity(0.22))
                
                // 3. Scrollable Recharge History Feed
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        ForEach(rechargeHistory) { item in
                            if let divider = item.timestampDivider {
                                timestampDividerView(divider)
                            }
                            
                            rechargeOrderCard(item)
                            
                            if let energyLabel = item.energyBadge {
                                HStack(spacing: 4) {
                                    Text(energyLabel)
                                        .font(.system(size: 12.5))
                                        .foregroundColor(textPrimary)
                                    Button {
                                        triggerAlert(
                                            title: "Indi-Home",
                                            message: "Energy earned from your ₹299 recharge has been added to Indi-Home!"
                                        )
                                    } label: {
                                        Text("Indi-Home")
                                            .font(.system(size: 12.5, weight: .medium))
                                            .foregroundColor(linkBlue)
                                            .underline()
                                    }
                                    .buttonStyle(.plain)
                                    Image(systemName: "house.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(successGreen)
                                }
                                .padding(.top, -4)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 22)
                }
                
                // 4. Bottom Plans Drawer
                plansBottomDrawer
            }
            
            // 5. Expanded Account Dropdown Overlay (IMG_0378.PNG)
            if isAccountDropdownOpen {
                accountDropdownOverlay
                    .transition(.opacity)
            }
        }
        .navigationBarHidden(true)
        .sheet(item: $selectedPlan) { plan in
            planConfirmationSheet(plan)
                .presentationDetents([.height(280)])
                .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showEditAccountSheet) {
            editAccountSheet
                .presentationDetents([.height(260)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Airtel Prepaid Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Link another number") {
                triggerAlert(title: "Link Account", message: "Enter another Airtel prepaid mobile number to link.")
            }
            Button("Recharge history") {
                triggerAlert(title: "History", message: "Showing your past Airtel prepaid recharges.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Contact Google Pay support for prepaid recharge issues.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Top Navigation Bar
    private var headerBar: some View {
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
            
            ZStack {
                Circle()
                    .fill(airtelRed)
                    .frame(width: 40, height: 40)
                Text("airtel")
                    .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Text("Airtel Prepaid")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(textPrimary)
            
            Spacer()
            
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
        .padding(.vertical, 8)
        .background(Color.white)
    }
    
    // MARK: - 2. Account Selector Row
    private var accountSelectorBar: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                isAccountDropdownOpen.toggle()
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(avatarPurple)
                        .frame(width: 28, height: 28)
                    Text(String(accountName.prefix(1)).uppercased())
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(accountName)
                        .font(.system(size: 15.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    Text("Plan is valid till 10 Jan 2027")
                        .font(.system(size: 13))
                        .foregroundColor(textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .rotationEffect(.degrees(isAccountDropdownOpen ? 180 : 0))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.white)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 3. Expanded Account Dropdown Overlay (IMG_0378.PNG)
    private var accountDropdownOverlay: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 56) // Offset below top headerBar
            
            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(primaryBlue)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(accountName)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(textPrimary)
                        Text(accountPhone)
                            .font(.system(size: 13.5))
                            .foregroundColor(textSecondary)
                    }
                    
                    Spacer()
                    
                    Button {
                        isAccountDropdownOpen = false
                        showEditAccountSheet = true
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(linkBlue)
                            .frame(width: 34, height: 34)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        isAccountDropdownOpen = false
                        triggerAlert(
                            title: "Remove Account?",
                            message: "Are you sure you want to unlink \(accountPhone)?"
                        )
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(linkBlue)
                            .frame(width: 34, height: 34)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                Button {
                    isAccountDropdownOpen = false
                    triggerAlert(title: "Link Account", message: "Enter a new Airtel prepaid number to link.")
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "plus.circle")
                            .font(.system(size: 21, weight: .medium))
                            .foregroundColor(linkBlue)
                        Text("Link account")
                            .font(.system(size: 15.5, weight: .medium))
                            .foregroundColor(linkBlue)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .background(Color.white)
            
            // Dimmed Scrim
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isAccountDropdownOpen = false
                    }
                }
        }
    }
    
    // MARK: - 4. Recharge Order History Card
    private func rechargeOrderCard(_ item: RechargeHistoryItem) -> some View {
        HStack {
            Spacer(minLength: 88)
            
            VStack(alignment: .leading, spacing: 10) {
                Text("Recharge order")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Text(item.amountText)
                    .font(.system(size: 32, weight: .regular))
                    .foregroundColor(textPrimary)
                
                if let planPrice = item.planPriceText {
                    Text(planPrice)
                        .font(.system(size: 13.5))
                        .foregroundColor(textSecondary)
                }
                
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundColor(successGreen)
                    Text(item.paidDateText)
                        .font(.system(size: 13))
                        .foregroundColor(textPrimary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(textPrimary)
                }
                .padding(.top, 2)
                
                Button {
                    triggerAlert(
                        title: "Repeat Recharge",
                        message: "Proceeding to repeat your \(item.amountText) recharge for \(accountPhone)."
                    )
                } label: {
                    Text("Repeat recharge")
                        .font(.system(size: 14.5, weight: .medium))
                        .foregroundColor(pillDarkBlueText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(pillLightBlue)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(18)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 2)
        }
    }
    
    private func timestampDividerView(_ text: String) -> some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(Color.gray.opacity(0.24))
                .frame(height: 1)
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(textSecondary)
                .fixedSize()
            Rectangle()
                .fill(Color.gray.opacity(0.24))
                .frame(height: 1)
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - 5. Bottom Plans Drawer (IMG_0377..IMG_0380)
    private var plansBottomDrawer: some View {
        VStack(spacing: 0) {
            // Grabber Handle
            Capsule()
                .fill(Color.gray.opacity(0.32))
                .frame(width: 36, height: 4)
                .padding(.top, 10)
            
            // Search Field
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(textPrimary)
                
                TextField("Search for a plan or enter amount", text: $searchText)
                    .font(.system(size: 15.5))
                    .foregroundColor(textPrimary)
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
            .frame(height: 46)
            .background(Color.white)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.gray.opacity(0.55), lineWidth: 1)
            )
            .padding(.horizontal, 16)
            .padding(.top, 14)
            
            // Horizontally Scrollable Plan Tabs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 24) {
                    ForEach(planTabs, id: \.self) { tab in
                        let isSelected = selectedTab == tab
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                selectedTab = tab
                            }
                        } label: {
                            VStack(spacing: 10) {
                                Text(tab)
                                    .font(.system(size: 14.5, weight: .medium))
                                    .foregroundColor(isSelected ? linkBlue : textPrimary)
                                    .padding(.top, 14)
                                
                                Capsule()
                                    .fill(isSelected ? linkBlue : Color.clear)
                                    .frame(height: 3)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
            }
            
            Divider()
                .background(Color.gray.opacity(0.22))
            
            // Filtered Plan Cards List
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(filteredPlans) { plan in
                        planCard(plan)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .frame(height: 230)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: -4)
    }
    
    private func planCard(_ plan: PrepaidPlanItem) -> some View {
        Button {
            selectedPlan = plan
        } label: {
            VStack(spacing: 0) {
                HStack(alignment: .center, spacing: 18) {
                    Text("₹\(plan.price)")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundColor(textPrimary)
                        .frame(width: 68, alignment: .leading)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 24) {
                            Text("Data")
                                .font(.system(size: 13.5))
                                .foregroundColor(textPrimary)
                                .frame(width: 56, alignment: .leading)
                            Text(plan.data)
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundColor(textPrimary)
                        }
                        HStack(spacing: 24) {
                            Text("Validity")
                                .font(.system(size: 13.5))
                                .foregroundColor(textPrimary)
                                .frame(width: 56, alignment: .leading)
                            Text(plan.validity)
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundColor(textPrimary)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(linkBlue)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                
                if let perk = plan.perkText {
                    HStack(spacing: 8) {
                        HStack(spacing: -6) {
                            Circle().fill(Color.blue.opacity(0.85)).frame(width: 22, height: 22)
                            Circle().fill(Color.red).frame(width: 22, height: 22)
                            Circle().fill(Color.pink).frame(width: 22, height: 22)
                            Circle()
                                .fill(Color.gray.opacity(0.25))
                                .frame(width: 22, height: 22)
                                .overlay(
                                    Text("+\(plan.perkExtraCount)")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(textPrimary)
                                )
                        }
                        
                        Text(perk)
                            .font(.system(size: 13))
                            .foregroundColor(textPrimary)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(textSecondary)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(softCardBg)
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.gray.opacity(0.22), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Sheets
    private func planConfirmationSheet(_ plan: PrepaidPlanItem) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("₹\(plan.price) Airtel Prepaid Plan")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            Text("Data: \(plan.data)  •  Validity: \(plan.validity)")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(textSecondary)
            
            if let perk = plan.perkText {
                Text("Includes: \(perk) (+\(plan.perkExtraCount) more perks)")
                    .font(.system(size: 14))
                    .foregroundColor(textSecondary)
            }
            
            Spacer()
            
            Button {
                selectedPlan = nil
                triggerAlert(
                    title: "Proceeding to Pay",
                    message: "Recharging \(accountPhone) with the ₹\(plan.price) plan."
                )
            } label: {
                Text("Pay ₹\(plan.price)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 22)
    }
    
    private var editAccountSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Edit Nickname")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            TextField("Account nickname", text: $accountName)
                .font(.system(size: 15.5))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(softCardBg)
                .cornerRadius(12)
            
            Spacer()
            
            Button {
                showEditAccountSheet = false
            } label: {
                Text("Save")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 22)
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiAirtelPrepaidView()
}
