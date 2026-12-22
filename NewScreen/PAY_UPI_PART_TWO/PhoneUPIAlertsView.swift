//
//  PhoneUPIAlertsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 22/12/26.
//

import SwiftUI

// MARK: - Alert Model
struct PhonePeAlertItem: Identifiable, Equatable {
    let id = UUID()
    let icon: String
    let iconColor: Color
    let message: String
    let highlightAmount: String?
    let subtitle: String
    let timeAgo: String
    let actionTitle: String
    let actionMessage: String
}

// MARK: - Main Single-Page View
struct PhoneUPIAlertsView: View {
    // Interactive State
    @State private var selectedTab: BottomTab = .alerts
    @State private var alerts: [PhonePeAlertItem] = [
        PhonePeAlertItem(
            icon: "megaphone",
            iconColor: Color(red: 0.44, green: 0.14, blue: 0.72),
            message: "Invite your contact – Hank M. Zakroff to PhonePe & get up to ₹200 Cashback*.",
            highlightAmount: nil,
            subtitle: "Refer & Earn.",
            timeAgo: "1d",
            actionTitle: "Refer & Earn",
            actionMessage: "Invite Hank M. Zakroff to PhonePe and earn up to ₹200 cashback on their first UPI payment."
        ),
        PhonePeAlertItem(
            icon: "scooter",
            iconColor: Color(red: 0.44, green: 0.14, blue: 0.72),
            message: "The insurance policy for your bike OD14G4586 expires on 28 Dec.",
            highlightAmount: nil,
            subtitle: "Renew it now!",
            timeAgo: "1d",
            actionTitle: "Renew Bike Insurance",
            actionMessage: "Fetching renewal quotes for your bike OD14G4586 before it expires on 28 Dec."
        ),
        PhonePeAlertItem(
            icon: "photo",
            iconColor: Color(red: 0.14, green: 0.14, blue: 0.16),
            message: "Pay your Water bill of ₹1542 for WS/RRK/1863925 before 19-Jan-2027",
            highlightAmount: "₹1542",
            subtitle: "Pay now",
            timeAgo: "2d",
            actionTitle: "Water Bill Payment",
            actionMessage: "Proceeding to pay ₹1542 for consumer ID WS/RRK/1863925."
        )
    ]
    
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    enum BottomTab: String, CaseIterable {
        case home = "Home"
        case search = "Search"
        case alerts = "Alerts"
        case history = "History"
    }
    
    // Design System Colors (Matched strictly to IMG_0415.jpg)
    private let phonePePurple = Color(red: 0.38, green: 0.14, blue: 0.66)
    private let phonePePurpleBright = Color(red: 0.44, green: 0.10, blue: 0.78)
    private let textPrimary = Color(red: 0.10, green: 0.10, blue: 0.12)
    private let textSecondary = Color(red: 0.44, green: 0.45, blue: 0.48)
    private let offerZoneBgTop = Color(red: 0.99, green: 0.95, blue: 0.93)
    private let offerZoneBgBottom = Color(red: 1.00, green: 0.99, blue: 0.98)
    private let softLavenderCircle = Color(red: 0.94, green: 0.90, blue: 0.99)
    private let cardBorder = Color.gray.opacity(0.14)
    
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
                            title: "Alerts Help",
                            message: "Manage bill reminders, policy renewals, and cashback notifications. Tap × to dismiss an alert."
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
                
                // 2. Scrollable Alerts & Offer Zone Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Bold "Alerts" Title
                        Text("Alerts")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 18)
                            .padding(.top, 4)
                            .padding(.bottom, 16)
                        
                        // Dismissible Alerts List
                        if alerts.isEmpty {
                            emptyAlertsState
                        } else {
                            VStack(spacing: 0) {
                                ForEach(alerts) { item in
                                    alertRow(item)
                                }
                            }
                        }
                        
                        // OFFER ZONE Tinted Band (IMG_0415.jpg)
                        offerZoneSection
                            .padding(.top, 12)
                        
                        Spacer(minLength: 110)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            
            // 3. Sticky Bottom Navigation Bar (Alerts tab active)
            bottomNavigationBar
        }
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Alert Row
    private func alertRow(_ item: PhonePeAlertItem) -> some View {
        Button {
            triggerAlert(title: item.actionTitle, message: item.actionMessage)
        } label: {
            HStack(alignment: .top, spacing: 16) {
                // Left Icon
                Image(systemName: item.icon)
                    .font(.system(size: 22, weight: .regular))
                    .foregroundColor(item.iconColor)
                    .frame(width: 30, height: 30, alignment: .center)
                    .padding(.top, 2)
                
                // Center Message & Subtitle
                VStack(alignment: .leading, spacing: 6) {
                    formattedMessage(for: item)
                        .font(.system(size: 15.5, weight: .regular))
                        .lineSpacing(2.5)
                        .multilineTextAlignment(.leading)
                    
                    Text(item.subtitle)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(textSecondary)
                }
                
                Spacer(minLength: 8)
                
                // Right Dismiss (×) Button + Time Ago
                VStack(alignment: .trailing, spacing: 18) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            alerts.removeAll { $0.id == item.id }
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(textSecondary)
                            .frame(width: 24, height: 24)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    
                    Text(item.timeAgo)
                        .font(.system(size: 13))
                        .foregroundColor(textSecondary)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 20)
            .background(Color.white)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // Highlight "₹1542" in purple when present (matching IMG_0415.jpg)
    private func formattedMessage(for item: PhonePeAlertItem) -> Text {
        if let amount = item.highlightAmount,
           let range = item.message.range(of: amount) {
            let before = String(item.message[..<range.lowerBound])
            let after = String(item.message[range.upperBound...])
            return Text(before).foregroundColor(textPrimary)
            + Text(amount).foregroundColor(phonePePurple)
            + Text(after).foregroundColor(textPrimary)
        }
        return Text(item.message).foregroundColor(textPrimary)
    }
    
    // Empty state when all alerts are dismissed
    private var emptyAlertsState: some View {
        VStack(spacing: 12) {
            Image(systemName: "bell.slash")
                .font(.system(size: 36, weight: .light))
                .foregroundColor(.gray.opacity(0.55))
            Text("You're all caught up!")
                .font(.system(size: 15.5, weight: .semibold))
                .foregroundColor(textPrimary)
            Text("No new alerts right now.")
                .font(.system(size: 13.5))
                .foregroundColor(textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
    
    // MARK: - OFFER ZONE Section (IMG_0415.jpg)
    private var offerZoneSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("OFFER ZONE")
                .font(.system(size: 12.5, weight: .medium))
                .foregroundColor(textSecondary)
                .tracking(1.6)
                .padding(.horizontal, 18)
            
            HStack(spacing: 12) {
                // Card 1: Offers For You
                offerZoneCard(
                    icon: "gift.fill",
                    iconColor: Color(red: 0.16, green: 0.78, blue: 0.86),
                    title: "Offers For You",
                    subtitle: "Exciting Offers",
                    isMoreCard: false
                ) {
                    triggerAlert(title: "Offers For You", message: "Opening personalised offers in Offer Zone.")
                }
                
                // Card 2: Most Popular
                offerZoneCard(
                    icon: "star.fill",
                    iconColor: Color(red: 0.99, green: 0.62, blue: 0.08),
                    title: "Most Popular",
                    subtitle: "Top Picks Today",
                    isMoreCard: false
                ) {
                    triggerAlert(title: "Most Popular", message: "Viewing today's top trending deals and cashback offers.")
                }
                
                // Card 3: More
                offerZoneCard(
                    icon: "arrow.right",
                    iconColor: phonePePurpleBright,
                    title: "More",
                    subtitle: nil,
                    isMoreCard: true
                ) {
                    triggerAlert(title: "Offer Zone", message: "Navigate to PhonePeOfferZoneView to browse all offers.")
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.top, 24)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [offerZoneBgTop, offerZoneBgBottom],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    private func offerZoneCard(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String?,
        isMoreCard: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 12) {
                if isMoreCard {
                    ZStack {
                        Circle()
                            .fill(softLavenderCircle)
                            .frame(width: 44, height: 44)
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(iconColor)
                    }
                    .padding(.top, 10)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(iconColor)
                        .frame(height: 44)
                        .padding(.top, 10)
                }
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundColor(isMoreCard ? phonePePurpleBright : textPrimary)
                        .lineLimit(1)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(phonePePurple)
                            .lineLimit(1)
                    }
                }
                
                Spacer(minLength: 4)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .frame(height: 148)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(cardBorder, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.025), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Sticky Bottom Navigation Bar
    private var bottomNavigationBar: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                tabButton(.home, icon: "house")
                tabButton(.search, icon: "magnifyingglass")
                
                // Center Spacer for Floating QR Button
                Spacer().frame(width: 72)
                
                tabButton(.alerts, icon: "bell.fill")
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
    PhoneUPIAlertsView()
}
