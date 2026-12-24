//
//  StylishCheckoutView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct CheckoutShoppingItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let variations: [String]
    var selectedVariation: String
    let rating: String
    let numericRating: Int
    let price: String
    let discountLabel: String
    let originalPrice: String
    let orderCount: Int
    let imageName: String
    let fallbackSymbol: String
}

struct StylishCheckoutView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Delivery Address State (defaults match Checkout.pdf)
    @State private var addressText: String = "216 St Paul's Rd, London N1 2LL, UK"
    @State private var contactNumber: String = "+44-784232"
    
    // Shopping List State (defaults match Checkout.pdf)
    @State private var items: [CheckoutShoppingItem] = [
        CheckoutShoppingItem(
            title: "Women's Casual Wear",
            variations: ["Black", "Red"],
            selectedVariation: "Black",
            rating: "4.8",
            numericRating: 4,
            price: "$34.00",
            discountLabel: "upto 33% off",
            originalPrice: "$64.00",
            orderCount: 1,
            imageName: "girltwo",
            fallbackSymbol: "figure.dress.line.vertical.figure"
        ),
        CheckoutShoppingItem(
            title: "Men's Jacket",
            variations: ["Green", "Grey"],
            selectedVariation: "Green",
            rating: "4.7",
            numericRating: 4,
            price: "$45.00",
            discountLabel: "upto 28% off",
            originalPrice: "$67.00",
            orderCount: 1,
            imageName: "mentwo",
            fallbackSymbol: "tshirt.fill"
        )
    ]
    
    // Alerts
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Exact Palette matched to Checkout.pdf & Stylish design system
    private let pageBg = Color(red: 0.99, green: 0.99, blue: 0.99)      // #FDFDFD
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)    // #F83758
    private let starGold = Color(red: 0.93, green: 0.70, blue: 0.09)    // #EDB317
    private let discountRed = Color(red: 0.92, green: 0.19, blue: 0.14) // #EB3024
    private let textPrimary = Color.black
    private let textMuted = Color(red: 0.45, green: 0.45, blue: 0.45)
    private let borderLight = Color(red: 0.85, green: 0.85, blue: 0.85)
    private let dividerColor = Color(red: 0.89, green: 0.89, blue: 0.89)
    
    var body: some View {
        ZStack {
            pageBg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Centered "Checkout")
                topNavBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Delivery Address Header
                        HStack(spacing: 8) {
                            Image(systemName: "mappin.and.ellipse")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(textPrimary)
                            
                            Text("Delivery Address")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(textPrimary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        
                        // 3. Delivery Address Card + Add "+" Card
                        HStack(spacing: 12) {
                            // Address Card
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(alignment: .top) {
                                    Text("Address:")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                    
                                    Spacer()
                                    
                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        triggerAlert(
                                            title: "Edit Address",
                                            message: "Update your delivery address and contact number."
                                        )
                                    } label: {
                                        Image(systemName: "square.and.pencil")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(textPrimary)
                                    }
                                    .buttonStyle(.plain)
                                }
                                
                                Text(addressText)
                                    .font(.system(size: 12.5))
                                    .foregroundColor(textPrimary.opacity(0.85))
                                    .lineLimit(2)
                                
                                Text("Contact: \(contactNumber)")
                                    .font(.system(size: 12.5))
                                    .foregroundColor(textPrimary.opacity(0.85))
                                    .padding(.top, 1)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 3)
                            
                            // Add Address "+" Card
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                triggerAlert(
                                    title: "Add Address",
                                    message: "Add a new delivery address."
                                )
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(Color.white)
                                        .frame(width: 78, height: 82)
                                        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 3)
                                    
                                    Image(systemName: "plus.circle")
                                        .font(.system(size: 24, weight: .light))
                                        .foregroundColor(textPrimary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        
                        // 4. Shopping List Header
                        Text("Shopping List")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 26)
                            .padding(.bottom, 12)
                        
                        // 5. Shopping List Item Cards
                        VStack(spacing: 16) {
                            ForEach($items) { $item in
                                shoppingItemCard(item: $item)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 34)
                    }
                }
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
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
    
    // MARK: - 5. Shopping Item Card
    private func shoppingItemCard(item: Binding<CheckoutShoppingItem>) -> some View {
        let current = item.wrappedValue
        
        return VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                // Product Thumbnail
                Group {
                    if UIImage(named: current.imageName) != nil {
                        Image(current.imageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color(red: 0.96, green: 0.96, blue: 0.97)
                            Image(systemName: current.fallbackSymbol)
                                .font(.system(size: 36))
                                .foregroundColor(brandRed.opacity(0.75))
                        }
                    }
                }
                .frame(width: 124, height: 128)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                
                // Product Details Column
                VStack(alignment: .leading, spacing: 8) {
                    Text(current.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .lineLimit(1)
                    
                    // Variations Row
                    HStack(spacing: 6) {
                        Text("Variations :")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(textPrimary)
                        
                        ForEach(current.variations, id: \.self) { variant in
                            let isSelected = current.selectedVariation == variant
                            Button {
                                item.wrappedValue.selectedVariation = variant
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            } label: {
                                Text(variant)
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundColor(isSelected ? .white : textPrimary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(isSelected ? brandRed : Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .stroke(isSelected ? brandRed : borderLight, lineWidth: 0.8)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    // Rating Row
                    HStack(spacing: 3) {
                        Text(current.rating)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(textPrimary)
                        
                        HStack(spacing: 2) {
                            ForEach(0..<5, id: \.self) { star in
                                Image(systemName: star < current.numericRating ? "star.fill" : "star.leadinghalf.filled")
                                    .font(.system(size: 10.5))
                                    .foregroundColor(starGold)
                            }
                        }
                    }
                    
                    // Price + Discount + Original Price Row
                    HStack(spacing: 8) {
                        Text(current.price)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .stroke(borderLight, lineWidth: 0.8)
                            )
                        
                        VStack(alignment: .leading, spacing: 1) {
                            Text(current.discountLabel)
                                .font(.system(size: 9.5, weight: .medium))
                                .foregroundColor(discountRed)
                            
                            Text(current.originalPrice)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(textMuted)
                                .strikethrough()
                        }
                    }
                }
                .padding(.top, 2)
                
                Spacer(minLength: 0)
            }
            .padding(12)
            
            // Subtle Divider
            Rectangle()
                .fill(dividerColor)
                .frame(height: 0.8)
                .padding(.horizontal, 12)
            
            // Total Order Footer Row
            HStack {
                Text("Total Order (\(current.orderCount)):")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Text(current.price)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(textPrimary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 3)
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
        StylishCheckoutView()
    }
}
