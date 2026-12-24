//
//  StylishShippingView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct StylishPaymentMethod: Identifiable, Equatable {
    let id = UUID()
    let brand: Brand
    let maskedNumber: String
    
    enum Brand: String {
        case visa = "VISA"
        case paypal = "PayPal"
        case maestro = "Maestro"
        case applePay = "Apple Pay"
    }
}

struct StylishShippingView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional amounts (defaults match Shipping.pdf)
    var orderAmount: Int = 7000
    var shippingAmount: Int = 30
    
    // Optional callback when user taps "Continue"
    var onContinue: ((StylishPaymentMethod) -> Void)? = nil
    
    // Payment Methods State (4 rows matching Shipping.pdf)
    private let paymentMethods: [StylishPaymentMethod] = [
        StylishPaymentMethod(brand: .visa, maskedNumber: "*********2109"),
        StylishPaymentMethod(brand: .paypal, maskedNumber: "*********2109"),
        StylishPaymentMethod(brand: .maestro, maskedNumber: "*********2109"),
        StylishPaymentMethod(brand: .applePay, maskedNumber: "*********2109")
    ]
    
    @State private var selectedMethodID: UUID? = nil
    @State private var selectedTab: Tab = .home
    @State private var showSuccessPopup: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    private enum Tab {
        case home, wishlist, cart, search, setting
    }
    
    // Exact Palette matched to Shipping.pdf & Stylish design system
    private let pageBg = Color(red: 0.99, green: 0.99, blue: 0.99)      // #FDFDFD
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)    // #F83758
    private let cardBg = Color(red: 0.96, green: 0.96, blue: 0.96)      // #F4F4F4
    private let dividerColor = Color(red: 0.85, green: 0.85, blue: 0.85)
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.56, green: 0.56, blue: 0.56)
    
    private var totalAmount: Int {
        orderAmount + shippingAmount
    }
    
    private var selectedMethod: StylishPaymentMethod {
        paymentMethods.first(where: { $0.id == selectedMethodID }) ?? paymentMethods[0]
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            pageBg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Centered "Checkout")
                topNavBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Order / Shipping / Total Summary
                        VStack(spacing: 18) {
                            summaryRow(title: "Order", value: formatINR(orderAmount), isTotal: false)
                            summaryRow(title: "Shipping", value: formatINR(shippingAmount), isTotal: false)
                            summaryRow(title: "Total", value: formatINR(totalAmount), isTotal: true)
                        }
                        .padding(.horizontal, 26)
                        .padding(.top, 14)
                        
                        // Divider
                        Rectangle()
                            .fill(dividerColor)
                            .frame(height: 0.8)
                            .padding(.horizontal, 26)
                            .padding(.vertical, 26)
                        
                        // 3. Payment Section Header
                        Text("Payment")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 26)
                            .padding(.bottom, 16)
                        
                        // 4. Selectable Payment Method Cards
                        VStack(spacing: 18) {
                            ForEach(paymentMethods) { method in
                                paymentCardRow(method)
                            }
                        }
                        .padding(.horizontal, 26)
                        
                        // 5. Primary "Continue" Button
                        Button {
                            handleContinue()
                        } label: {
                            Text("Continue")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(brandRed)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .shadow(color: brandRed.opacity(0.24), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 26)
                        .padding(.top, 32)
                        .padding(.bottom, 110)
                    }
                }
            }
            
            // 6. Bottom Tab Bar with Floating Center Cart Button
            bottomTabBar
            
            // 7. Payment Done Success Overlay
            if showSuccessPopup {
                paymentSuccessOverlay
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                    .zIndex(10)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationBarHidden(true)
        .onAppear {
            if selectedMethodID == nil {
                selectedMethodID = paymentMethods.first?.id
            }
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
            }
            
            Text("Checkout")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(textPrimary)
        }
    }
    
    // MARK: - 2. Summary Row Helper
    private func summaryRow(title: String, value: String, isTotal: Bool) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: isTotal ? .semibold : .regular))
                .foregroundColor(isTotal ? Color(red: 0.28, green: 0.28, blue: 0.28) : textMuted)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 17, weight: isTotal ? .semibold : .regular))
                .foregroundColor(isTotal ? Color(red: 0.28, green: 0.28, blue: 0.28) : textMuted)
        }
    }
    
    // MARK: - 4. Payment Method Card Row
    private func paymentCardRow(_ method: StylishPaymentMethod) -> some View {
        let isSelected = selectedMethod.id == method.id
        
        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedMethodID = method.id
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            HStack {
                brandBadge(for: method.brand)
                
                Spacer()
                
                Text(method.maskedNumber)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color(red: 0.42, green: 0.42, blue: 0.42))
                    .tracking(1.0)
            }
            .padding(.horizontal, 18)
            .frame(height: 58)
            .background(cardBg)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(isSelected ? brandRed : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func brandBadge(for brand: StylishPaymentMethod.Brand) -> some View {
        switch brand {
        case .visa:
            Text("VISA")
                .font(.system(size: 18, weight: .black, design: .default))
                .italic()
                .foregroundColor(Color(red: 0.08, green: 0.20, blue: 0.56))
            
        case .paypal:
            HStack(spacing: 1) {
                Text("Pay")
                    .font(.system(size: 16, weight: .heavy))
                    .italic()
                    .foregroundColor(Color(red: 0.00, green: 0.19, blue: 0.53))
                Text("Pal")
                    .font(.system(size: 16, weight: .heavy))
                    .italic()
                    .foregroundColor(Color(red: 0.00, green: 0.61, blue: 0.87))
            }
            
        case .maestro:
            HStack(spacing: -8) {
                Circle()
                    .fill(Color(red: 0.92, green: 0.00, blue: 0.11))
                    .frame(width: 22, height: 22)
                Circle()
                    .fill(Color(red: 0.00, green: 0.60, blue: 0.86).opacity(0.9))
                    .frame(width: 22, height: 22)
            }
            
        case .applePay:
            HStack(spacing: 3) {
                Image(systemName: "apple.logo")
                    .font(.system(size: 15, weight: .semibold))
                Text("Pay")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(.black)
        }
    }
    
    // MARK: - 5. Payment Success Popup Overlay
    private var paymentSuccessOverlay: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        showSuccessPopup = false
                    }
                }
            
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(brandRed)
                        .frame(width: 78, height: 78)
                        .shadow(color: brandRed.opacity(0.32), radius: 10, x: 0, y: 5)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Text("Payment done successfully.")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .multilineTextAlignment(.center)
                
                Button {
                    withAnimation {
                        showSuccessPopup = false
                    }
                } label: {
                    Text("Done")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 140, height: 44)
                        .background(brandRed)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 32)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.black.opacity(0.18), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 36)
        }
    }
    
    // MARK: - 6. Bottom Tab Bar with Floating Center Cart Button
    private var bottomTabBar: some View {
        ZStack(alignment: .top) {
            Rectangle()
                .fill(Color.white)
                .frame(height: 78)
                .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: -3)
            
            HStack {
                bottomTabItem(icon: "house", title: "Home", tab: .home)
                Spacer()
                bottomTabItem(icon: "heart", title: "Wishlist", tab: .wishlist)
                Spacer()
                Spacer().frame(width: 64)
                Spacer()
                bottomTabItem(icon: "magnifyingglass", title: "Search", tab: .search)
                Spacer()
                bottomTabItem(icon: "gearshape", title: "Setting", tab: .setting)
            }
            .padding(.horizontal, 22)
            .padding(.top, 12)
            
            Button {
                selectedTab = .cart
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                triggerAlert(title: "Cart", message: "Open your shopping cart.")
            } label: {
                ZStack {
                    Circle()
                        .fill(selectedTab == .cart ? brandRed : Color.white)
                        .frame(width: 56, height: 56)
                        .shadow(color: Color.black.opacity(0.14), radius: 8, x: 0, y: 4)
                    
                    Image(systemName: "cart")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(selectedTab == .cart ? .white : .black)
                }
            }
            .buttonStyle(.plain)
            .offset(y: -18)
        }
    }
    
    private func bottomTabItem(icon: String, title: String, tab: Tab) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? brandRed : .black)
                
                Text(title)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? brandRed : .black)
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Actions & Helpers
    private func handleContinue() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onContinue {
            onContinue(selectedMethod)
        } else {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                showSuccessPopup = true
            }
        }
    }
    
    private func formatINR(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_IN")
        let formatted = formatter.string(from: NSNumber(value: value)) ?? "\(value)"
        return "₹ \(formatted)"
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
        StylishShippingView()
    }
}
