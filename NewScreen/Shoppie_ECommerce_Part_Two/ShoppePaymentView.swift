//
//  ShoppePaymentView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct PaymentOrderItem: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let unitPrice: Double
    let quantity: Int
    let fallbackColor: Color
}

struct SavedPaymentCard: Identifiable, Equatable {
    let id = UUID()
    let brandName: String
    let lastFour: String
    let cardholderName: String
    let expiry: String
}

struct ShoppeVoucher: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let validUntil: String
    let discountPercent: Double
    let iconName: String
}

enum ShippingOptionType: String, CaseIterable {
    case standard = "Standard"
    case express = "Express"
    
    var duration: String {
        switch self {
        case .standard: return "5-7 days"
        case .express: return "1-2 days"
        }
    }
    
    var cost: Double {
        switch self {
        case .standard: return 0.0
        case .express: return 12.0
        }
    }
    
    var priceLabel: String {
        switch self {
        case .standard: return "FREE"
        case .express: return "$12,00"
        }
    }
    
    var deliveryEstimate: String {
        switch self {
        case .standard: return "Delivered on or before Thursday, 23 April 2020"
        case .express: return "Delivered on or before Monday, 20 April 2020"
        }
    }
}

enum PaymentStatusState {
    case none
    case inProgress
    case failed
    case success
}

// MARK: - Main View
struct ShoppePaymentView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional navigation callbacks
    var onEditAddressTap: (() -> Void)? = nil
    var onEditContactTap: (() -> Void)? = nil
    var onEditPaymentMethodTap: (() -> Void)? = nil
    var onPayTap: ((Double, ShippingOptionType) -> Void)? = nil
    
    @State private var selectedBottomTab: BottomTab = .cart
    
    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }
    
    // Interactive State
    @State private var shippingAddress: String = "26, Duong So 2, Thao Dien Ward, An Phu, District 2,\nHo Chi Minh city"
    @State private var contactPhone: String = "+84932000000"
    @State private var contactEmail: String = "amandamorgan@example.com"
    @State private var selectedShipping: ShippingOptionType = .standard
    @State private var selectedPaymentMethod: String = "Card"
    
    // Payment Status Modal State (54 / 55 / 56)
    @State private var paymentStatus: PaymentStatusState = .none
    @State private var spinnerRotation: Double = 0
    @State private var shouldSimulateFailureOnNextPay: Bool = false
    var onTrackOrderTap: (() -> Void)? = nil
    
    // Edit Shipping Address Bottom Sheet State
    @State private var showEditAddressSheet: Bool = false
    @State private var addressCountry: String = "India"
    @State private var addressStreet: String = "Magadi Main Rd, next to Prasanna Theatre, C"
    @State private var addressCity: String = "Bengaluru, Karnataka 560023"
    @State private var addressPostcode: String = "70000"
    
    // Voucher Sheet State
    @State private var showVoucherSheet: Bool = false
    @State private var appliedVoucher: ShoppeVoucher? = nil
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Payment Methods Bottom Sheet State
    @State private var showPaymentMethodSheet: Bool = false
    @State private var savedCards: [SavedPaymentCard] = [
        SavedPaymentCard(
            brandName: "Mastercard",
            lastFour: "1579",
            cardholderName: "AMANDA MORGAN",
            expiry: "12/22"
        )
    ]
    @State private var selectedCardId: UUID? = nil
    
    // Active Vouchers matched to 49 Add Voucher.pdf
    private let activeVouchers: [ShoppeVoucher] = [
        ShoppeVoucher(
            title: "First Purchase",
            subtitle: "5% off for your next order",
            validUntil: "Valid Until 5.16.20",
            discountPercent: 0.05,
            iconName: "bag.fill"
        ),
        ShoppeVoucher(
            title: "Gift From Customer Care",
            subtitle: "15% off your next purchase",
            validUntil: "Valid Until 6.20.20",
            discountPercent: 0.15,
            iconName: "gift.fill"
        )
    ]
    
    // Sample Order Items matched to 48 Payment.pdf
    private let items: [PaymentOrderItem] = [
        PaymentOrderItem(
            imageName: "pop_1",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            unitPrice: 17.00,
            quantity: 1,
            fallbackColor: Color(red: 0.85, green: 0.86, blue: 0.88)
        ),
        PaymentOrderItem(
            imageName: "cart_item_2",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            unitPrice: 17.00,
            quantity: 1,
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.18)
        )
    ]
    
    // Exact Palette matched to 48 Payment.pdf & 49 Add Voucher.pdf
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let cardBg = Color(red: 0.98, green: 0.98, blue: 0.99)        // #FAFAFC
    private let darkButtonBg = Color(red: 0.13, green: 0.13, blue: 0.13)  // #202020
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.32, green: 0.32, blue: 0.35)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)
    
    // Computed Totals
    private var totalItemCount: Int {
        items.reduce(0) { $0 + $1.quantity }
    }
    
    private var subtotal: Double {
        items.reduce(0) { $0 + ($1.unitPrice * Double($1.quantity)) }
    }
    
    private var voucherDiscountAmount: Double {
        guard let voucher = appliedVoucher else { return 0.0 }
        return subtotal * voucher.discountPercent
    }
    
    private var grandTotal: Double {
        max(0, subtotal + selectedShipping.cost - voucherDiscountAmount)
    }
    
    private func formatPrice(_ value: Double) -> String {
        String(format: "$%.2f", value).replacingOccurrences(of: ".", with: ",")
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // 1. Fixed Top Header ("Payment")
                HStack {
                    Text("Payment")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(textPrimary)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 14)
                
                // 2. Scrollable Payment Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Shipping Address Card
                        infoCard(
                            title: "Shipping Address",
                            bodyText: shippingAddress,
                            onEdit: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                if let onEditAddressTap {
                                    onEditAddressTap()
                                } else {
                                    withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                                        showEditAddressSheet = true
                                    }
                                }
                            }
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        
                        // Contact Information Card
                        infoCard(
                            title: "Contact Information",
                            bodyText: "\(contactPhone)\n\(contactEmail)",
                            onEdit: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                if let onEditContactTap {
                                    onEditContactTap()
                                } else {
                                    triggerAlert(title: "Contact Information", message: "Edit phone number or email.")
                                }
                            }
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        
                        // Items Header + Count Badge + "Add Voucher" Button
                        HStack(spacing: 10) {
                            Text("Items")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)
                            
                            Text("\(totalItemCount)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(textPrimary)
                                .frame(width: 28, height: 28)
                                .background(softBlue)
                                .clipShape(Circle())
                            
                            Spacer()
                            
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                                    showVoucherSheet = true
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    if let applied = appliedVoucher {
                                        Text("\(Int(applied.discountPercent * 100))% Off")
                                            .font(.system(size: 12.5, weight: .semibold))
                                        Image(systemName: "xmark")
                                            .font(.system(size: 10, weight: .bold))
                                    } else {
                                        Text("Add Voucher")
                                            .font(.system(size: 12.5, weight: .medium))
                                    }
                                }
                                .foregroundColor(brandBlue)
                                .padding(.horizontal, 14)
                                .frame(height: 30)
                                .background(appliedVoucher != nil ? softBlue : Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(brandBlue, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        
                        // Items List
                        VStack(spacing: 14) {
                            ForEach(items) { item in
                                paymentItemRow(item)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                        
                        // Shipping Options Section
                        Text("Shipping Options")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 26)
                        
                        VStack(spacing: 10) {
                            ForEach(ShippingOptionType.allCases, id: \.self) { option in
                                shippingOptionRow(option)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        
                        // Estimated Delivery Date
                        Text(selectedShipping.deliveryEstimate)
                            .font(.system(size: 12.5))
                            .foregroundColor(textSecondary)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                        
                        // Payment Method Section
                        HStack {
                            Text("Payment Method")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)
                            
                            Spacer()
                            
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                if let onEditPaymentMethodTap {
                                    onEditPaymentMethodTap()
                                } else {
                                    if selectedCardId == nil {
                                        selectedCardId = savedCards.first?.id
                                    }
                                    withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                                        showPaymentMethodSheet = true
                                    }
                                }
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(brandBlue)
                                        .frame(width: 30, height: 30)
                                    
                                    Image(systemName: "pencil")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        
                        // Selected Payment Method Chip ("Card")
                        HStack {
                            Text(selectedPaymentMethod)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(brandBlue)
                                .padding(.horizontal, 18)
                                .frame(height: 32)
                                .background(softBlue)
                                .clipShape(Capsule())
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        .padding(.bottom, 120)
                    }
                }
            }
            
            // 3. Sticky Total & Pay Bar + Bottom Tab Bar (Pure White Edge-to-Edge)
            VStack(spacing: 0) {
                bottomPayBar
                bottomTabBar
            }
            .background(Color.white.ignoresSafeArea(edges: .bottom))
            
            // 4. Active Vouchers Bottom Sheet Overlay (49 Add Voucher.pdf)
            if showVoucherSheet {
                // Dimmed Backdrop
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            showVoucherSheet = false
                        }
                    }
                    .transition(.opacity)
                
                // White Bottom Sheet
                activeVouchersSheet
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            // 5. Edit Shipping Address Bottom Sheet Overlay (51 Edit Shipping Address.pdf)
            if showEditAddressSheet {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            showEditAddressSheet = false
                        }
                    }
                    .transition(.opacity)
                
                editShippingAddressSheet
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            // 6. Payment Methods Bottom Sheet Overlay (52 Choose Payment Method 1 Card.pdf)
            if showPaymentMethodSheet {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            showPaymentMethodSheet = false
                        }
                    }
                    .transition(.opacity)
                
                paymentMethodsSheet
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            // 7. Payment Status Dialog Overlay (54 / 55 / 56)
            if paymentStatus != .none {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        if paymentStatus != .inProgress {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                paymentStatus = .none
                            }
                        }
                    }
                    .transition(.opacity)
                
                paymentStatusDialog
                    .transition(.scale(scale: 0.92).combined(with: .opacity))
            }
        }
        .background(Color.white.ignoresSafeArea(edges: .bottom))
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Active Vouchers Bottom Sheet (Edge-to-Edge White Bottom)
    private var activeVouchersSheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Active Vouchers")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        showVoucherSheet = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(textSecondary)
                        .frame(width: 30, height: 30)
                        .background(cardBg)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 22)
            .padding(.bottom, 18)
            
            // Voucher Cards
            VStack(spacing: 14) {
                ForEach(activeVouchers) { voucher in
                    voucherCard(voucher)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 34)
        }
        .frame(maxWidth: .infinity)
        .background(
            Color.white
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 20,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 20,
                        style: .continuous
                    )
                )
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    private func voucherCard(_ voucher: ShoppeVoucher) -> some View {
        let isApplied = appliedVoucher == voucher
        
        return VStack(spacing: 0) {
            // Top Row: "Voucher" + Valid Until Pill
            HStack {
                Text("Voucher")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(brandBlue)
                
                Spacer()
                
                Text(voucher.validUntil)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(textPrimary)
                    .padding(.horizontal, 10)
                    .frame(height: 22)
                    .background(Color(red: 0.99, green: 0.93, blue: 0.93))
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 10)
            
            // Dashed Ticket Divider with Side Notches
            HStack(spacing: 0) {
                Circle()
                    .fill(Color.white)
                    .frame(width: 14, height: 14)
                    .offset(x: -7)
                
                Rectangle()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .foregroundColor(brandBlue.opacity(0.45))
                    .frame(height: 1)
                
                Circle()
                    .fill(Color.white)
                    .frame(width: 14, height: 14)
                    .offset(x: 7)
            }
            
            // Bottom Row: Icon + Title/Subtitle + "Apply" Button
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Image(systemName: voucher.iconName)
                            .font(.system(size: 13))
                            .foregroundColor(brandBlue)
                        
                        Text(voucher.title)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(textPrimary)
                    }
                    
                    Text(voucher.subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(textSecondary)
                }
                
                Spacer()
                
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        appliedVoucher = isApplied ? nil : voucher
                        showVoucherSheet = false
                    }
                } label: {
                    Text(isApplied ? "Applied" : "Apply")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 78, height: 30)
                        .background(isApplied ? darkButtonBg : brandBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 14)
        }
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(brandBlue, lineWidth: 1.2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
    
    // MARK: - Info Card (Shipping Address / Contact Information)
    private func infoCard(title: String, bodyText: String, onEdit: @escaping () -> Void) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Text(bodyText)
                    .font(.system(size: 12))
                    .foregroundColor(textSecondary)
                    .lineSpacing(2)
            }
            
            Spacer()
            
            Button(action: onEdit) {
                ZStack {
                    Circle()
                        .fill(brandBlue)
                        .frame(width: 30, height: 30)
                    
                    Image(systemName: "pencil")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
    
    // MARK: - Payment Item Row
    private func paymentItemRow(_ item: PaymentOrderItem) -> some View {
        HStack(spacing: 14) {
            ZStack(alignment: .topTrailing) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 56, height: 56)
                        .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)
                    
                    Group {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            ZStack {
                                item.fallbackColor
                                Image(systemName: "bag.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                }
                
                Text("\(item.quantity)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(textPrimary)
                    .frame(width: 22, height: 22)
                    .background(softBlue)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                    .offset(x: 4, y: -2)
            }
            
            Text(item.title)
                .font(.system(size: 12.5))
                .foregroundColor(textPrimary)
                .lineLimit(2)
            
            Spacer()
            
            Text(formatPrice(item.unitPrice))
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(textPrimary)
                .monospacedDigit()
        }
    }
    
    // MARK: - Payment Methods Bottom Sheet (52 Choose Payment Method 1 Card.pdf)
    private var paymentMethodsSheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Payment Methods")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        showPaymentMethodSheet = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(textSecondary)
                        .frame(width: 30, height: 30)
                        .background(cardBg)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 22)
            .padding(.bottom, 18)
            
            // Horizontal Row: Saved Card(s) + "+" Add Card Button
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(savedCards) { card in
                        savedCardTile(card)
                    }
                    
                    // Royal-Blue "+" Add Card Button
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        showPaymentMethodSheet = false
                        triggerAlert(
                            title: "Add New Card",
                            message: "Open the Add Card form to link another payment method."
                        )
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(brandBlue)
                                .frame(width: 52, height: 152)
                            
                            Image(systemName: "plus")
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(.white)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 34)
            }
        }
        .frame(maxWidth: .infinity)
        .background(
            Color.white
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 20,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 20,
                        style: .continuous
                    )
                )
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    // MARK: - Payment Flow Controller (54 -> 55 or 56)
    private func startPaymentFlow() {
        spinnerRotation = 0
        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            paymentStatus = .inProgress
        }
        
        withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) {
            spinnerRotation = 360
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                if shouldSimulateFailureOnNextPay {
                    paymentStatus = .failed
                    shouldSimulateFailureOnNextPay = false
                } else {
                    paymentStatus = .success
                }
            }
        }
    }
    
    // MARK: - Centered Payment Status Dialog (54 / 55 / 56)
    private var paymentStatusDialog: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                switch paymentStatus {
                case .inProgress:
                    Text("Payment is in progress")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 56)
                    
                    Text("Please, wait a few moments")
                        .font(.system(size: 13.5))
                        .foregroundColor(textSecondary)
                        .padding(.top, 8)
                        .padding(.bottom, 34)
                    
                case .failed:
                    Text("We couldn't proceed\nyour payment")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 56)
                    
                    Text("Please, change your payment method or try again")
                        .font(.system(size: 13))
                        .foregroundColor(textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    
                    HStack(spacing: 12) {
                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            startPaymentFlow()
                        } label: {
                            Text("Try Again")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 40)
                                .background(darkButtonBg)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.easeInOut(duration: 0.2)) {
                                paymentStatus = .none
                                showPaymentMethodSheet = true
                            }
                        } label: {
                            Text("Change")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 40)
                                .background(Color(red: 0.92, green: 0.92, blue: 0.94))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 22)
                    .padding(.bottom, 26)
                    
                case .success:
                    Text("Done!")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(textPrimary)
                        .padding(.top, 56)
                    
                    Text("You card has been successfully charged")
                        .font(.system(size: 13))
                        .foregroundColor(textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 6)
                    
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            paymentStatus = .none
                        }
                        if let onTrackOrderTap {
                            onTrackOrderTap()
                        } else {
                            triggerAlert(
                                title: "Track My Order",
                                message: "Order confirmed for \(formatPrice(grandTotal))."
                            )
                        }
                    } label: {
                        Text("Track My Order")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(textPrimary)
                            .frame(width: 158, height: 40)
                            .background(Color(red: 0.92, green: 0.92, blue: 0.94))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 20)
                    .padding(.bottom, 26)
                    
                case .none:
                    EmptyView()
                }
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: Color.black.opacity(0.12), radius: 14, x: 0, y: 6)
            .padding(.top, 38)
            
            // Floating Top Circular Status Badge
            floatingStatusBadge
        }
        .padding(.horizontal, 34)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
    
    @ViewBuilder
    private var floatingStatusBadge: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 76, height: 76)
                .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
            
            switch paymentStatus {
            case .inProgress:
                Circle()
                    .trim(from: 0.15, to: 0.85)
                    .stroke(brandBlue, style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
                    .frame(width: 34, height: 34)
                    .rotationEffect(.degrees(spinnerRotation))
                
            case .failed:
                Circle()
                    .fill(Color(red: 0.99, green: 0.91, blue: 0.92))
                    .frame(width: 56, height: 56)
                    .overlay(
                        Circle()
                            .fill(Color(red: 0.93, green: 0.43, blue: 0.48))
                            .frame(width: 34, height: 34)
                            .overlay(
                                Image(systemName: "exclamationmark")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                            )
                    )
                
            case .success:
                Circle()
                    .fill(brandBlue)
                    .frame(width: 54, height: 54)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    )
                
            case .none:
                EmptyView()
            }
        }
    }
    
    private func savedCardTile(_ card: SavedPaymentCard) -> some View {
        let isSelected = (selectedCardId ?? savedCards.first?.id) == card.id
        
        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedCardId = card.id
                selectedPaymentMethod = "Card •••• \(card.lastFour)"
                showPaymentMethodSheet = false
            }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Top Row: Mastercard Circles + Settings Gear + Checkmark Badge
                HStack(alignment: .center) {
                    // Overlapping Red & Yellow Circles
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.92, green: 0.00, blue: 0.11))
                            .frame(width: 24, height: 24)
                            .offset(x: -7)
                        
                        Circle()
                            .fill(Color(red: 0.97, green: 0.62, blue: 0.11).opacity(0.92))
                            .frame(width: 24, height: 24)
                            .offset(x: 7)
                    }
                    .padding(.leading, 8)
                    
                    Spacer()
                    
                    // Settings Gear Button
                    ZStack {
                        Circle()
                            .fill(softBlue)
                            .frame(width: 30, height: 30)
                        
                        Image(systemName: "gearshape")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(brandBlue)
                    }
                }
                
                Spacer()
                
                // Masked Card Number
                HStack(spacing: 12) {
                    Text("****")
                    Text("****")
                    Text("****")
                    Text(card.lastFour)
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(textPrimary)
                .monospacedDigit()
                
                Spacer(minLength: 14)
                
                // Cardholder Name & Expiry
                HStack {
                    Text(card.cardholderName)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .tracking(0.6)
                    
                    Spacer()
                    
                    Text(card.expiry)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .monospacedDigit()
                }
            }
            .padding(16)
            .frame(width: 274, height: 152)
            .background(Color(red: 0.95, green: 0.96, blue: 0.99))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? brandBlue : Color.clear, lineWidth: 1.5)
            )
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    ZStack {
                        Circle()
                            .fill(brandBlue)
                            .frame(width: 24, height: 24)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                    .offset(x: 6, y: -6)
                }
            }
            .padding(.top, 8)
            .padding(.trailing, 8)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Edit Shipping Address Bottom Sheet (51 Edit Shipping Address.pdf)
    private var editShippingAddressSheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Shipping Address")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        showEditAddressSheet = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(textSecondary)
                        .frame(width: 30, height: 30)
                        .background(cardBg)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 22)
            .padding(.bottom, 18)
            
            // Form Fields
            VStack(alignment: .leading, spacing: 14) {
                addressInputField(label: "Country", placeholder: "Enter country", text: $addressCountry)
                addressInputField(label: "Address", placeholder: "Street address", text: $addressStreet)
                addressInputField(label: "Town / City", placeholder: "City, State", text: $addressCity)
                addressInputField(label: "Postcode", placeholder: "Postcode", text: $addressPostcode, keyboardType: .numberPad)
            }
            .padding(.horizontal, 20)
            
            // Save Changes Button
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                let trimmedStreet = addressStreet.trimmingCharacters(in: .whitespacesAndNewlines)
                let trimmedCity = addressCity.trimmingCharacters(in: .whitespacesAndNewlines)
                let trimmedPostcode = addressPostcode.trimmingCharacters(in: .whitespacesAndNewlines)
                let trimmedCountry = addressCountry.trimmingCharacters(in: .whitespacesAndNewlines)
                
                shippingAddress = [
                    trimmedStreet,
                    [trimmedCity, trimmedPostcode].filter { !$0.isEmpty }.joined(separator: " "),
                    trimmedCountry
                ]
                    .filter { !$0.isEmpty }
                    .joined(separator: "\n")
                
                withAnimation(.easeInOut(duration: 0.22)) {
                    showEditAddressSheet = false
                }
            } label: {
                Text("Save Changes")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 34)
        }
        .frame(maxWidth: .infinity)
        .background(
            Color.white
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 20,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 20,
                        style: .continuous
                    )
                )
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    private func addressInputField(
        label: String,
        placeholder: String,
        text: Binding<String>,
        keyboardType: UIKeyboardType = .default
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(textPrimary)
            
            TextField(placeholder, text: text)
                .font(.system(size: 14))
                .foregroundColor(textPrimary)
                .keyboardType(keyboardType)
                .padding(.horizontal, 14)
                .frame(height: 40)
                .background(softBlue.opacity(0.65))
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
    }
    
    // MARK: - Shipping Option Row
    private func shippingOptionRow(_ option: ShippingOptionType) -> some View {
        let isSelected = selectedShipping == option
        
        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.easeInOut(duration: 0.16)) {
                selectedShipping = option
            }
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isSelected ? brandBlue : softBlue)
                        .frame(width: 22, height: 22)
                    
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                Text(option.rawValue)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(textPrimary)
                
                Text(option.duration)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(brandBlue)
                    .padding(.horizontal, 10)
                    .frame(height: 24)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                
                Spacer()
                
                Text(option.priceLabel)
                    .font(.system(size: 15.5, weight: .bold))
                    .foregroundColor(textPrimary)
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(isSelected ? softBlue : cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Sticky Bottom Pay Bar
    private var bottomPayBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(dividerColor)
                .frame(height: 0.8)
            
            HStack {
                HStack(spacing: 6) {
                    Text("Total")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(textPrimary)
                    
                    Text(formatPrice(grandTotal))
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(textPrimary)
                        .monospacedDigit()
                }
                
                Spacer()
                
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    if let onPayTap {
                        onPayTap(grandTotal, selectedShipping)
                    } else {
                        startPaymentFlow()
                    }
                } label: {
                    Text("Pay")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 132, height: 42)
                        .background(darkButtonBg)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(Color(red: 0.97, green: 0.97, blue: 0.98))
        }
    }
    
    // MARK: - Fixed Bottom Tab Bar (Cart Active with Blue Notification Dot)
    private var bottomTabBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(dividerColor)
                .frame(height: 0.8)
            
            HStack {
                tabBarItem(icon: "house", tab: .home)
                Spacer()
                tabBarItem(icon: "heart", tab: .wishlist)
                Spacer()
                tabBarItem(icon: "list.bullet.rectangle.portrait", tab: .orders)
                Spacer()
                tabBarItem(icon: "bag", tab: .cart, showBadgeDot: totalItemCount > 0)
                Spacer()
                tabBarItem(icon: "person", tab: .profile)
            }
            .padding(.horizontal, 28)
            .padding(.top, 12)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity)
            .background(Color.white)
        }
    }
    
    private func tabBarItem(icon: String, tab: BottomTab, showBadgeDot: Bool = false) -> some View {
        let isSelected = selectedBottomTab == tab
        return Button {
            selectedBottomTab = tab
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: 5) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? textPrimary : brandBlue)
                    
                    if showBadgeDot {
                        Circle()
                            .fill(brandBlue)
                            .frame(width: 8, height: 8)
                            .offset(x: 3, y: -2)
                    }
                }
                
                Capsule()
                    .fill(isSelected ? textPrimary : .clear)
                    .frame(width: 10, height: 3)
            }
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
    NavigationStack {
        ShoppePaymentView()
    }
}
