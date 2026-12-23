//
//  ProductDetailView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct ProductDetailView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Configurable product properties (defaults match product 1.pdf)
    var title: String = "Cheeseburger Wendy's Burger"
    var rating: String = "4.9"
    var prepTime: String = "26 mins"
    var descriptionText: String = "The Cheeseburger Wendy's Burger is a classic fast food burger that packs a punch of flavor in every bite. Made with a juicy beef patty cooked to perfection, it's topped with melted American cheese, crispy lettuce, ripe tomato, and crunchy pickles."
    var unitPrice: Double = 8.24
    var imageName: String = "product1"
    
    // Interactive State
    @State private var spicyLevel: Double = 0.62 // 0.0 (Mild) to 1.0 (Hot)
    @State private var portionCount: Int = 2
    @State private var showOrderAlert: Bool = false
    @State private var showSearchAlert: Bool = false
    
    // Design System Colors (Foodgo signature palette)
    private let brandRed = Color(red: 0.94, green: 0.16, blue: 0.22)     // #EF2A39
    private let darkCharcoal = Color(red: 0.24, green: 0.18, blue: 0.18) // #3C2F2F
    private let textMuted = Color(red: 0.42, green: 0.42, blue: 0.42)
    private let trackInactive = Color(red: 0.95, green: 0.95, blue: 0.95)
    private let starOrange = Color(red: 1.00, green: 0.59, blue: 0.20)
    private let mildGreen = Color(red: 0.11, green: 0.69, blue: 0.15)
    
    private var totalPrice: Double {
        unitPrice * Double(portionCount)
    }
    
    private var formattedTotalPrice: String {
        String(format: "$%.2f", totalPrice)
    }
    
    private var spiceLabel: String {
        if spicyLevel < 0.35 {
            return "Mild"
        } else if spicyLevel < 0.70 {
            return "Medium"
        } else {
            return "Hot"
        }
    }
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Search)
                topNavBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Large Centered Burger Image
                        productImage
                            .frame(maxWidth: .infinity)
                            .frame(height: 290)
                            .padding(.top, 6)
                        
                        // 3. Title
                        Text(title)
                            .font(.system(size: 25, weight: .bold))
                            .foregroundColor(darkCharcoal)
                            .padding(.top, 14)
                        
                        // 4. Rating & Time Row ("4.9  —  26 mins")
                        HStack(spacing: 8) {
                            HStack(spacing: 5) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(starOrange)
                                
                                Text(rating)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(textMuted)
                            }
                            
                            Text("—")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(textMuted.opacity(0.6))
                            
                            Text(prepTime)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(textMuted)
                        }
                        .padding(.top, 10)
                        
                        // 5. Description Paragraph
                        Text(descriptionText)
                            .font(.system(size: 15.5, weight: .regular))
                            .foregroundColor(textMuted)
                            .lineSpacing(6)
                            .padding(.top, 18)
                        
                        // 6. Spicy Slider & Portion Stepper Row
                        HStack(alignment: .top, spacing: 26) {
                            // Left: Spicy Slider
                            VStack(alignment: .leading, spacing: 14) {
                                Text("Spicy")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(darkCharcoal)
                                
                                spicySlider
                                
                                HStack {
                                    Text("Mild")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(mildGreen)
                                    
                                    Spacer()
                                    
                                    Text("Hot")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(brandRed)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            
                            // Right: Portion Stepper
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Portion")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(darkCharcoal)
                                
                                HStack(spacing: 14) {
                                    stepperButton(systemName: "minus") {
                                        if portionCount > 1 {
                                            withAnimation(.spring(response: 0.22, dampingFraction: 0.72)) {
                                                portionCount -= 1
                                            }
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        }
                                    }
                                    .opacity(portionCount > 1 ? 1.0 : 0.45)
                                    
                                    Text("\(portionCount)")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(darkCharcoal)
                                        .frame(minWidth: 20)
                                        .contentTransition(.numericText())
                                    
                                    stepperButton(systemName: "plus") {
                                        if portionCount < 20 {
                                            withAnimation(.spring(response: 0.22, dampingFraction: 0.72)) {
                                                portionCount += 1
                                            }
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.top, 28)
                        .padding(.bottom, 28)
                    }
                    .padding(.horizontal, 20)
                }
                
                // 7. Bottom Action Bar (Price Pill + ORDER NOW Button)
                bottomOrderBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
            }
        }
        .navigationBarHidden(true)
        .alert("Order Confirmed!", isPresented: $showOrderAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("\(portionCount)× \(title) (\(spiceLabel))\nTotal: \(formattedTotalPrice)")
        }
        .alert("Search", isPresented: $showSearchAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Search menu items from the Home screen.")
        }
    }
    
    // MARK: - 1. Top Navigation Bar
    private var topNavBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(darkCharcoal)
                    .frame(width: 40, height: 40, alignment: .leading)
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Button {
                showSearchAlert = true
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(darkCharcoal)
                    .frame(width: 40, height: 40, alignment: .trailing)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 2. Burger Image (Asset with SwiftUI Fallback)
    @ViewBuilder
    private var productImage: some View {
        if UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .shadow(color: .black.opacity(0.14), radius: 18, x: 0, y: 12)
        } else {
            ZStack {
                Circle()
                    .fill(Color(red: 0.99, green: 0.94, blue: 0.90))
                    .frame(width: 220, height: 220)
                Image(systemName: "takeoutbag.and.cup.and.straw.fill")
                    .font(.system(size: 86))
                    .foregroundColor(brandRed.opacity(0.88))
            }
        }
    }
    
    // MARK: - 3. Custom Red Spicy Slider
    private var spicySlider: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let thumbSize: CGFloat = 18
            let usableWidth = max(width - thumbSize, 1)
            let thumbOffset = usableWidth * CGFloat(spicyLevel)
            
            ZStack(alignment: .leading) {
                // Inactive track
                Capsule()
                    .fill(trackInactive)
                    .frame(height: 6)
                
                // Active red track
                Capsule()
                    .fill(brandRed)
                    .frame(width: max(thumbOffset + thumbSize / 2, 6), height: 6)
                
                // Red thumb with crisp white border
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(brandRed)
                    .frame(width: thumbSize, height: thumbSize)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .stroke(Color.white, lineWidth: 2.5)
                    )
                    .shadow(color: brandRed.opacity(0.32), radius: 4, x: 0, y: 2)
                    .offset(x: thumbOffset)
            }
            .frame(height: thumbSize)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let newValue = min(max(value.location.x / width, 0), 1)
                        spicyLevel = Double(newValue)
                    }
            )
        }
        .frame(height: 18)
    }
    
    // MARK: - 4. Portion Stepper Button
    private func stepperButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(brandRed)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: brandRed.opacity(0.28), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 5. Bottom Price Pill & ORDER NOW Button
    private var bottomOrderBar: some View {
        HStack(spacing: 18) {
            // Red Price Tag
            Text(formattedTotalPrice)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .contentTransition(.numericText())
                .frame(width: 108, height: 64)
                .background(brandRed)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: brandRed.opacity(0.28), radius: 10, x: 0, y: 5)
            
            // Dark Charcoal "ORDER NOW" Button
            Button {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                showOrderAlert = true
            } label: {
                Text("ORDER NOW")
                    .font(.system(size: 17, weight: .bold))
                    .tracking(0.6)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 64)
                    .background(darkCharcoal)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: darkCharcoal.opacity(0.26), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ProductDetailView()
    }
}
