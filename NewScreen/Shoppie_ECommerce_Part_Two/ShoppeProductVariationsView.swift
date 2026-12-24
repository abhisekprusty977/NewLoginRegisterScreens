//
//  ShoppeProductVariationsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Model
struct VariationColorOption: Identifiable {
    let id = UUID()
    let name: String
    let imageName: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeProductVariationsView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional callbacks for navigation & cart flow
    var onDismiss: (() -> Void)? = nil
    var onAddToCart: ((String, String, Int) -> Void)? = nil // (color, size, quantity)
    var onBuyNow: ((String, String, Int) -> Void)? = nil
    
    // Interactive State
    @State private var selectedColorIndex: Int = 0
    @State private var selectedSize: String = "M"
    @State private var quantity: Int = 1
    @State private var isFavorite: Bool = false
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Exact Palette matched to 38 Product Variations.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let chipBg = Color(red: 0.97, green: 0.97, blue: 0.97)        // #F7F7F7
    private let disabledBg = Color(red: 0.97, green: 0.97, blue: 0.98)    // #F7F7FA
    private let darkButtonBg = Color(red: 0.13, green: 0.13, blue: 0.13)  // #202020
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textMuted = Color(red: 0.72, green: 0.72, blue: 0.76)
    
    private let colorOptions: [VariationColorOption] = [
        VariationColorOption(
            name: "Pink",
            imageName: "garliee",
            fallbackColor: Color(red: 0.92, green: 0.92, blue: 0.94)
        ),
        VariationColorOption(
            name: "Rose",
            imageName: "yess",
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        ),
        VariationColorOption(
            name: "Yellow",
            imageName: "product_var_yellow",
            fallbackColor: Color(red: 0.96, green: 0.76, blue: 0.14)
        ),
        VariationColorOption(
            name: "Red",
            imageName: "product_var_red",
            fallbackColor: Color(red: 0.88, green: 0.12, blue: 0.16)
        )
    ]
    
    private let sizeOptions = ["S", "M", "L", "XL", "XXL", "XXXL"]
    private let unavailableSizes: Set<String> = ["XXL", "XXXL"]
    
    private var selectedColor: VariationColorOption {
        colorOptions[selectedColorIndex]
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // 1. Blurred Hero Background (Top Half Only, White Underneath)
            VStack(spacing: 0) {
                GeometryReader { proxy in
                    Rectangle()
                        .fill(Color(red: 0.96, green: 0.78, blue: 0.14))
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .overlay(alignment: .top) {
                            if UIImage(named: "story_dots_hero 1") != nil {
                                Image("story_dots_hero 1")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: proxy.size.width, height: proxy.size.height)
                                    .clipped()
                            } else {
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.96, green: 0.78, blue: 0.14),
                                        Color(red: 0.88, green: 0.68, blue: 0.10)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            }
                        }
                        .blur(radius: 10)
                        .scaleEffect(1.05)
                }
                .frame(maxHeight: .infinity)
                
                // Guarantees the bottom area behind the sheet & home indicator is ALWAYS pure white
                Color.white
                    .frame(height: 160)
            }
            .ignoresSafeArea()
            .onTapGesture {
                if let onDismiss {
                    onDismiss()
                } else {
                    dismiss()
                }
            }
            
            // 2. White Rounded Bottom Sheet Container
            VStack(alignment: .leading, spacing: 0) {
                // Header: Product Thumbnail + Price ("$17,00") + Selected Chips ("Pink", "M")
                HStack(alignment: .center, spacing: 14) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(selectedColor.fallbackColor)
                        .frame(width: 74, height: 74)
                        .overlay(alignment: .top) {
                            if UIImage(named: selectedColor.imageName) != nil {
                                Image(selectedColor.imageName)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Image(systemName: "tshirt.fill")
                                    .font(.system(size: 28, weight: .light))
                                    .foregroundColor(.white.opacity(0.7))
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("$17,00")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(textPrimary)
                        
                        HStack(spacing: 8) {
                            selectedTagChip(selectedColor.name)
                            selectedTagChip(selectedSize)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 18)
                .background(softBlue.opacity(0.32))
                
                // Sheet Body
                VStack(alignment: .leading, spacing: 0) {
                    // Color Options
                    Text("Color Options")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 20)
                        .padding(.top, 22)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Array(colorOptions.enumerated()), id: \.element.id) { index, option in
                                colorOptionCard(option, isSelected: selectedColorIndex == index) {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    withAnimation(.easeInOut(duration: 0.18)) {
                                        selectedColorIndex = index
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    }
                    
                    // Size Section
                    Text("Size")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(sizeOptions, id: \.self) { size in
                                sizeChip(size)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    }
                    
                    // Quantity Stepper Section
                    HStack {
                        Text("Quantity")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(textPrimary)
                        
                        Spacer()
                        
                        HStack(spacing: 10) {
                            Button {
                                if quantity > 1 {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    quantity -= 1
                                }
                            } label: {
                                Circle()
                                    .stroke(quantity > 1 ? brandBlue : brandBlue.opacity(0.4), lineWidth: 1.5)
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Image(systemName: "minus")
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(quantity > 1 ? brandBlue : brandBlue.opacity(0.4))
                                    )
                            }
                            .buttonStyle(.plain)
                            .disabled(quantity <= 1)
                            
                            Text("\(quantity)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)
                                .monospacedDigit()
                                .frame(width: 68, height: 44)
                                .background(softBlue)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                quantity += 1
                            } label: {
                                Circle()
                                    .stroke(brandBlue, lineWidth: 1.5)
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Image(systemName: "plus")
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(brandBlue)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 26)
                    .padding(.bottom, 22)
                    
                    // Bottom Action Bar
                    bottomActionBar
                }
                .background(Color.white)
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: 20,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 20,
                    style: .continuous
                )
            )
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
    
    // MARK: - Selected Tag Chip ("Pink", "M")
    private func selectedTagChip(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(textPrimary)
            .padding(.horizontal, 14)
            .frame(height: 28)
            .background(softBlue)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
    
    // MARK: - Color Option Thumbnail Card
    private func colorOptionCard(
        _ option: VariationColorOption,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(option.fallbackColor)
                    .frame(width: 78, height: 78)
                    .overlay(alignment: .top) {
                        if UIImage(named: option.imageName) != nil {
                            Image(option.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "bag.fill")
                                .font(.system(size: 24, weight: .light))
                                .foregroundColor(.white.opacity(0.75))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(isSelected ? brandBlue : .clear, lineWidth: 2)
                    )
                
                if isSelected {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 22, height: 22)
                        
                        Circle()
                            .fill(brandBlue)
                            .frame(width: 18, height: 18)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(6)
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Size Chip
    private func sizeChip(_ size: String) -> some View {
        let isSelected = selectedSize == size
        let isUnavailable = unavailableSizes.contains(size)
        
        return Button {
            guard !isUnavailable else { return }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.easeInOut(duration: 0.16)) {
                selectedSize = size
            }
        } label: {
            Text(size)
                .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                .foregroundColor(isUnavailable ? textMuted : (isSelected ? brandBlue : textPrimary))
                .frame(minWidth: 50)
                .padding(.horizontal, 10)
                .frame(height: 30)
                .background(isSelected ? softBlue : (isUnavailable ? disabledBg : chipBg))
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(isSelected ? brandBlue : .clear, lineWidth: 1.4)
                )
        }
        .buttonStyle(.plain)
        .disabled(isUnavailable)
    }
    
    // MARK: - Bottom Action Bar (Pure White Background)
    private var bottomActionBar: some View {
        HStack(spacing: 12) {
            // Favorite Heart Button
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                    isFavorite.toggle()
                }
            } label: {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(chipBg)
                    .frame(width: 50, height: 48)
                    .overlay(
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 21, weight: .regular))
                            .foregroundColor(isFavorite ? Color(red: 0.97, green: 0.22, blue: 0.35) : textPrimary)
                    )
            }
            .buttonStyle(.plain)
            
            // Dark "Add to cart" Button
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                if let onAddToCart {
                    onAddToCart(selectedColor.name, selectedSize, quantity)
                } else {
                    triggerAlert(
                        title: "Added to Cart",
                        message: "\(quantity)× \(selectedColor.name) • Size \(selectedSize) ($\(17 * quantity),00)"
                    )
                }
            } label: {
                Text("Add to cart")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(darkButtonBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
            
            // Royal-Blue "Buy now" Button
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                if let onBuyNow {
                    onBuyNow(selectedColor.name, selectedSize, quantity)
                } else {
                    triggerAlert(
                        title: "Buy Now",
                        message: "Checkout: \(quantity)× \(selectedColor.name), Size \(selectedSize)."
                    )
                }
            } label: {
                Text("Buy now")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 34)
        .frame(maxWidth: .infinity)
        .background(Color.white)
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
        ShoppeProductVariationsView()
    }
}
