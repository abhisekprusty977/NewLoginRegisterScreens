//
//  ProductDetail5View.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct BurgerAddonItem: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let imageName: String
    let fallbackSymbol: String
    let extraPrice: Double
    var isSelected: Bool = false
}

struct ProductDetail5View: View {
    @Environment(\.dismiss) private var dismiss

    // Optional asset name for the hero burger image on the left
    var heroBurgerAssetName: String = "productfive"

    // Base pricing matching product 5.pdf ($16.49)
    var basePrice: Double = 16.49

    // Interactive State
    @State private var spicyLevel: Double = 0.65 // 0.0 (Mild) to 1.0 (Hot)
    @State private var portionCount: Int = 2
    @State private var showOrderAlert: Bool = false
    @State private var showSearchAlert: Bool = false

    @State private var toppings: [BurgerAddonItem] = [
        BurgerAddonItem(name: "Tomato", imageName: "tomato", fallbackSymbol: "circle.fill", extraPrice: 0.50),
        BurgerAddonItem(name: "Onions", imageName: "Onions", fallbackSymbol: "circle.dashed", extraPrice: 0.40),
        BurgerAddonItem(name: "Pickles", imageName: "Pickles", fallbackSymbol: "leaf.fill", extraPrice: 0.45),
        BurgerAddonItem(name: "Bacons", imageName: "Bacons", fallbackSymbol: "flame.fill", extraPrice: 1.25)
    ]

    @State private var sideOptions: [BurgerAddonItem] = [
        BurgerAddonItem(name: "Fries", imageName: "Fries", fallbackSymbol: "takeoutbag.fill", extraPrice: 2.50),
        BurgerAddonItem(name: "Coleslaw", imageName: "Coleslaw", fallbackSymbol: "bowl.fill", extraPrice: 1.80),
        BurgerAddonItem(name: "Salad", imageName: "Salad", fallbackSymbol: "leaf.circle.fill", extraPrice: 2.20),
        BurgerAddonItem(name: "Onion", imageName: "Onion", fallbackSymbol: "circle.hexagongrid.fill", extraPrice: 1.90)
    ]

    // Design System Colors (Foodgo signature palette)
    private let brandRed = Color(red: 0.94, green: 0.16, blue: 0.22)     // #EF2A39
    private let darkCharcoal = Color(red: 0.24, green: 0.18, blue: 0.18) // #3C2F2F
    private let textMuted = Color(red: 0.42, green: 0.42, blue: 0.42)
    private let trackInactive = Color(red: 0.95, green: 0.95, blue: 0.95)
    private let mildGreen = Color(red: 0.11, green: 0.69, blue: 0.15)
    private let cardDarkBg = Color(red: 0.24, green: 0.18, blue: 0.18)

    private var extrasTotal: Double {
        let toppingCost = toppings.filter(\.isSelected).reduce(0) { $0 + $1.extraPrice }
        let sideCost = sideOptions.filter(\.isSelected).reduce(0) { $0 + $1.extraPrice }
        return toppingCost + sideCost
    }

    private var totalPrice: Double {
        (basePrice + extrasTotal) * Double(portionCount)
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
                        // 2. Hero Split Section (Burger Left + Title / Spicy / Portion Right)
                        heroSection
                            .padding(.top, 12)

                        // 3. Toppings Section
                        addonSectionHeader("Toppings")
                            .padding(.horizontal, 20)
                            .padding(.top, 28)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach($toppings) { $item in
                                    addonCard(item: $item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                        }

                        // 4. Side Options Section
                        addonSectionHeader("Side options")
                            .padding(.horizontal, 20)
                            .padding(.top, 18)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach($sideOptions) { $item in
                                    addonCard(item: $item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                        }
                        .padding(.bottom, 24)
                    }
                }

                // 5. Bottom Total & ORDER NOW Bar
                bottomOrderBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
                    .background(Color.white)
            }
        }
        .navigationBarHidden(true)
        .alert("Order Confirmed!", isPresented: $showOrderAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(orderSummaryMessage)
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

    // MARK: - 2. Hero Split Section
    private var heroSection: some View {
        HStack(alignment: .top, spacing: 14) {
            // Left: Custom Burger Artwork
            Group {
                if UIImage(named: heroBurgerAssetName) != nil {
                    Image(heroBurgerAssetName)
                        .resizable()
                        .scaledToFit()
                } else {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.99, green: 0.94, blue: 0.90))
                            .frame(width: 155, height: 155)
                        Image(systemName: "takeoutbag.and.cup.and.straw.fill")
                            .font(.system(size: 68))
                            .foregroundColor(brandRed.opacity(0.88))
                    }
                }
            }
            .frame(width: 170, height: 245)
            .offset(x: -10)

            // Right: Copy + Spicy Slider + Portion Stepper
            VStack(alignment: .leading, spacing: 0) {
                (
                    Text("Customize ")
                        .fontWeight(.bold)
                    + Text("Your Burger to Your Tastes. Ultimate Experience")
                        .fontWeight(.regular)
                )
                .font(.system(size: 16))
                .foregroundColor(darkCharcoal)
                .lineSpacing(4)
                .padding(.top, 8)

                // Spicy Slider
                VStack(alignment: .leading, spacing: 10) {
                    Text("Spicy")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(darkCharcoal)

                    spicySlider

                    HStack {
                        Text("Mild")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(mildGreen)
                        Spacer()
                        Text("Hot")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(brandRed)
                    }
                }
                .padding(.top, 22)

                // Portion Stepper
                VStack(alignment: .leading, spacing: 10) {
                    Text("Portion")
                        .font(.system(size: 14.5, weight: .semibold))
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
                            .frame(minWidth: 18)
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
                .padding(.top, 20)
            }
            .padding(.trailing, 20)
        }
    }

    // MARK: - 3. Section Header
    private func addonSectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(darkCharcoal)
    }

    // MARK: - 4. Add-on Card (Toppings & Side options)
    private func addonCard(item: Binding<BurgerAddonItem>) -> some View {
        let addon = item.wrappedValue
        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.72)) {
                item.wrappedValue.isSelected.toggle()
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: 0) {
                // Upper White Image Container
                ZStack {
                    Color.white
                    if UIImage(named: addon.imageName) != nil {
                        Image(addon.imageName)
                            .resizable()
                            .scaledToFit()
                            .padding(8)
                    } else {
                        Image(systemName: addon.fallbackSymbol)
                            .font(.system(size: 30))
                            .foregroundColor(brandRed.opacity(0.85))
                    }
                }
                .frame(width: 96, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                // Lower Dark Footer with Name + Red "+" / Checkmark Badge
                HStack(spacing: 4) {
                    Text(addon.name)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    Spacer(minLength: 2)

                    ZStack {
                        Circle()
                            .fill(addon.isSelected ? mildGreen : brandRed)
                            .frame(width: 18, height: 18)

                        Image(systemName: addon.isSelected ? "checkmark" : "plus")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 8)
                .frame(height: 36)
            }
            .frame(width: 96)
            .background(cardDarkBg)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(addon.isSelected ? brandRed : Color.clear, lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.10), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 5. Custom Red Spicy Slider
    private var spicySlider: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let thumbSize: CGFloat = 16
            let usableWidth = max(width - thumbSize, 1)
            let thumbOffset = usableWidth * CGFloat(spicyLevel)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(trackInactive)
                    .frame(height: 5.5)

                Capsule()
                    .fill(brandRed)
                    .frame(width: max(thumbOffset + thumbSize / 2, 6), height: 5.5)

                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(brandRed)
                    .frame(width: thumbSize, height: thumbSize)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .stroke(Color.white, lineWidth: 2)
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
        .frame(height: 16)
    }

    // MARK: - 6. Portion Stepper Button
    private func stepperButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 38, height: 38)
                .background(brandRed)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .shadow(color: brandRed.opacity(0.28), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 7. Bottom Total & ORDER NOW Bar
    private var bottomOrderBar: some View {
        HStack(alignment: .center, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total")
                    .font(.system(size: 15.5, weight: .medium))
                    .foregroundColor(darkCharcoal)

                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text("$")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(brandRed)

                    Text(String(format: "%.2f", totalPrice))
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(darkCharcoal)
                        .contentTransition(.numericText())
                }
            }

            Spacer()

            Button {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                showOrderAlert = true
            } label: {
                Text("ORDER NOW")
                    .font(.system(size: 16.5, weight: .bold))
                    .tracking(0.6)
                    .foregroundColor(.white)
                    .frame(width: 196, height: 62)
                    .background(brandRed)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: brandRed.opacity(0.30), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(.plain)
        }
    }

    private var orderSummaryMessage: String {
        let selectedToppings = toppings.filter(\.isSelected).map(\.name)
        let selectedSides = sideOptions.filter(\.isSelected).map(\.name)
        let toppingsText = selectedToppings.isEmpty ? "None" : selectedToppings.joined(separator: ", ")
        let sidesText = selectedSides.isEmpty ? "None" : selectedSides.joined(separator: ", ")
        return "\(portionCount)× Custom Burger (\(spiceLabel))\nToppings: \(toppingsText)\nSides: \(sidesText)\nTotal: \(formattedTotalPrice)"
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ProductDetail5View()
    }
}
