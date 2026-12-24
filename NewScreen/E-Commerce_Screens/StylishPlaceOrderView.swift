//
//  StylishPlaceOrderView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishPlaceOrderView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name for the product thumbnail from Place Order.pdf
    var productImageName: String = "girltwo"
    
    // Optional callback when user taps "Proceed to Payment"
    var onProceedToPayment: ((Double) -> Void)? = nil
    
    // Interactive State (defaults match Place Order.pdf)
    @State private var isWishlisted: Bool = false
    @State private var selectedSize: Int = 42
    @State private var selectedQty: Int = 1
    @State private var appliedCouponDiscount: Double = 0.0
    @State private var appliedCouponCode: String? = nil
    
    // Pickers & Alerts
    @State private var showSizePicker: Bool = false
    @State private var showQtyPicker: Bool = false
    @State private var showCouponSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    private let unitPrice: Double = 7000.0
    private let availableSizes: [Int] = [38, 40, 42, 44, 46]
    private let availableQuantities: [Int] = [1, 2, 3, 4, 5]
    
    // Computed Pricing
    private var orderAmount: Double {
        unitPrice * Double(selectedQty)
    }
    
    private var orderTotal: Double {
        max(0, orderAmount - appliedCouponDiscount)
    }
    
    // Exact Palette matched to Place Order.pdf & Stylish design system
    private let pageBg = Color(red: 0.99, green: 0.99, blue: 0.99)      // #FDFDFD
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)    // #F83758
    private let chipBg = Color(red: 0.95, green: 0.95, blue: 0.95)      // #F2F2F2
    private let dividerColor = Color(red: 0.89, green: 0.89, blue: 0.89)
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.45, green: 0.45, blue: 0.45)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            pageBg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back + Centered "Shopping Bag" + Heart)
                topNavBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Product Card Row
                        productSummaryRow
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                        
                        // 3. Apply Coupons Row
                        applyCouponsRow
                            .padding(.horizontal, 20)
                            .padding(.top, 34)
                        
                        sectionDivider
                            .padding(.vertical, 24)
                        
                        // 4. Order Payment Details
                        orderPaymentDetailsSection
                            .padding(.horizontal, 20)
                        
                        sectionDivider
                            .padding(.vertical, 24)
                        
                        // 5. Order Total & EMI Available
                        orderTotalSection
                            .padding(.horizontal, 20)
                            .padding(.bottom, 130)
                    }
                }
            }
            
            // 6. Sticky Bottom Checkout Bar
            bottomBar
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .confirmationDialog("Select Size", isPresented: $showSizePicker, titleVisibility: .visible) {
            ForEach(availableSizes, id: \.self) { size in
                Button("Size \(size)") {
                    selectedSize = size
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Select Quantity", isPresented: $showQtyPicker, titleVisibility: .visible) {
            ForEach(availableQuantities, id: \.self) { qty in
                Button("Qty \(qty)") {
                    selectedQty = qty
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Select a Coupon", isPresented: $showCouponSheet, titleVisibility: .visible) {
            Button("STYLISH500 (Save ₹ 500)") {
                appliedCouponCode = "STYLISH500"
                appliedCouponDiscount = 500
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            Button("SAVE1000 (Save ₹ 1,000)") {
                appliedCouponCode = "SAVE1000"
                appliedCouponDiscount = 1000
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            if appliedCouponCode != nil {
                Button("Remove Coupon", role: .destructive) {
                    appliedCouponCode = nil
                    appliedCouponDiscount = 0
                }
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
    private var topNavBar: some View {
        ZStack {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(textPrimary)
                        .frame(width: 36, height: 36, alignment: .leading)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Button {
                    isWishlisted.toggle()
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Image(systemName: isWishlisted ? "heart.fill" : "heart")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(isWishlisted ? brandRed : textPrimary)
                        .frame(width: 36, height: 36, alignment: .trailing)
                }
                .buttonStyle(.plain)
            }
            
            Text("Shopping Bag")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(textPrimary)
        }
    }
    
    // MARK: - 2. Product Summary Row
    private var productSummaryRow: some View {
        HStack(alignment: .top, spacing: 18) {
            // Product Image
            Group {
                if UIImage(named: productImageName) != nil {
                    Image(productImageName)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Color(red: 0.96, green: 0.96, blue: 0.97)
                        Image(systemName: "figure.dress.line.vertical.figure")
                            .font(.system(size: 42))
                            .foregroundColor(brandRed.opacity(0.75))
                    }
                }
            }
            .frame(width: 120, height: 146)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            
            // Details Column
            VStack(alignment: .leading, spacing: 7) {
                Text("Women's Casual Wear")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(textPrimary)
                
                Text("Checked Single-Breasted\nBlazer")
                    .font(.system(size: 13.5, weight: .regular))
                    .foregroundColor(textPrimary.opacity(0.85))
                    .lineSpacing(2)
                
                // Size & Qty Picker Chips
                HStack(spacing: 10) {
                    selectorChip(title: "Size", value: "\(selectedSize)") {
                        showSizePicker = true
                    }
                    
                    selectorChip(title: "Qty", value: "\(selectedQty)") {
                        showQtyPicker = true
                    }
                }
                .padding(.top, 4)
                
                // Delivery Estimate
                HStack(spacing: 4) {
                    Text("Delivery by")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(textPrimary)
                    Text("10 May 2XXX")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(textPrimary)
                }
                .padding(.top, 6)
            }
            .padding(.top, 6)
            
            Spacer(minLength: 0)
        }
    }
    
    private func selectorChip(title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(textPrimary)
                
                Text(value)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(textPrimary)
                
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(textPrimary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(chipBg)
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 3. Apply Coupons Row
    private var applyCouponsRow: some View {
        HStack {
            HStack(spacing: 10) {
                Image(systemName: "ticket")
                    .font(.system(size: 19, weight: .regular))
                    .foregroundColor(textPrimary)
                
                Text(appliedCouponCode != nil ? "Coupon: \(appliedCouponCode!)" : "Apply Coupons")
                    .font(.system(size: 15.5, weight: .medium))
                    .foregroundColor(textPrimary)
            }
            
            Spacer()
            
            Button {
                showCouponSheet = true
            } label: {
                Text(appliedCouponCode != nil ? "Change" : "Select")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(brandRed)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 4. Order Payment Details
    private var orderPaymentDetailsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Order Payment Details")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(textPrimary)
                .padding(.bottom, 4)
            
            // Order Amounts
            HStack {
                Text("Order Amounts")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Text(formatINR(orderAmount, spaced: true))
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(textPrimary)
            }
            
            // Convenience
            HStack {
                HStack(spacing: 10) {
                    Text("Convenience")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(textPrimary)
                    
                    Button {
                        triggerAlert(
                            title: "Convenience Fee",
                            message: "No convenience fee is applied to this order."
                        )
                    } label: {
                        Text("Know More")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(brandRed)
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
                
                Button {
                    showCouponSheet = true
                } label: {
                    Text(appliedCouponDiscount > 0 ? "- \(formatINR(appliedCouponDiscount, spaced: true))" : "Apply Coupon")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(brandRed)
                }
                .buttonStyle(.plain)
            }
            
            // Delivery Fee
            HStack {
                Text("Delivery Fee")
                    .font(.system(size: 14.5, weight: .regular))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Text("Free")
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(brandRed)
            }
        }
    }
    
    // MARK: - 5. Order Total & EMI Available
    private var orderTotalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Order Total")
                    .font(.system(size: 16.5, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Text(formatINR(orderTotal, spaced: true))
                    .font(.system(size: 16.5, weight: .semibold))
                    .foregroundColor(textPrimary)
            }
            
            HStack(spacing: 16) {
                Text("EMI Available")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(textPrimary)
                
                Button {
                    triggerAlert(
                        title: "EMI Options",
                        message: "No-cost EMI available starting at ₹ 1,167/month for 6 months."
                    )
                } label: {
                    Text("Details")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(brandRed)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - 6. Sticky Bottom Bar
    private var bottomBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(dividerColor)
                .frame(height: 0.8)
            
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(formatINR(orderTotal, spaced: false))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(textPrimary)
                    
                    Button {
                        triggerAlert(
                            title: "Price Details",
                            message: "Order Amount: \(formatINR(orderAmount, spaced: true))\nDiscount: \(formatINR(appliedCouponDiscount, spaced: true))\nDelivery Fee: Free\nTotal: \(formatINR(orderTotal, spaced: true))"
                        )
                    } label: {
                        Text("View Details")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(brandRed)
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
                
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    if let onProceedToPayment {
                        onProceedToPayment(orderTotal)
                    } else {
                        triggerAlert(
                            title: "Proceed to Payment",
                            message: "Continuing to payment for \(formatINR(orderTotal, spaced: false))."
                        )
                    }
                } label: {
                    Text("Proceed to Payment")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 26)
                        .frame(height: 50)
                        .background(brandRed)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .shadow(color: brandRed.opacity(0.24), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 26)
            .background(Color(red: 0.97, green: 0.97, blue: 0.97))
        }
        .ignoresSafeArea(edges: .bottom)
    }
    
    // MARK: - Helpers
    private var sectionDivider: some View {
        Rectangle()
            .fill(dividerColor)
            .frame(height: 0.8)
            .padding(.horizontal, 20)
    }
    
    private func formatINR(_ value: Double, spaced: Bool) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.locale = Locale(identifier: "en_IN")
        let numberString = formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
        return spaced ? "₹ \(numberString)" : "₹\(numberString)"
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
        StylishPlaceOrderView()
    }
}
