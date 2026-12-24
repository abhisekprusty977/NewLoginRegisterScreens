//
//  ShoppeProductSaleView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI
internal import Combine

// MARK: - Model
struct ProductSaleVariationOption: Identifiable {
    let id = UUID()
    let colorName: String
    let size: String
    let imageName: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeProductSaleView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional callbacks for navigation & cart flow
    var onShareTap: (() -> Void)? = nil
    var onVariationsArrowTap: ((ProductSaleVariationOption) -> Void)? = nil
    var onAddToCart: ((ProductSaleVariationOption) -> Void)? = nil
    var onBuyNow: ((ProductSaleVariationOption) -> Void)? = nil

    // Interactive State
    @State private var currentImageIndex: Int = 0
    @State private var selectedVariationIndex: Int = 0
    @State private var isFavorite: Bool = false
    @State private var saleSeconds: Int = (0 * 3600) + (36 * 60) + 58 // 00:36:58

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    // Exact Palette matched to 36 Product Sale.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let chipBg = Color(red: 0.97, green: 0.97, blue: 0.97)        // #F7F7F7
    private let shareBg = Color(red: 1.00, green: 0.93, blue: 0.94)       // #FFEDEF
    private let shareIcon = Color(red: 0.72, green: 0.62, blue: 0.64)     // #B89EA3
    private let flashPink = Color(red: 0.97, green: 0.07, blue: 0.35)     // #F81159
    private let strikeRed = Color(red: 0.95, green: 0.65, blue: 0.68)     // #F2A6AD
    private let timerBoxBg = Color(red: 1.00, green: 0.92, blue: 0.93)    // #FFEBEF
    private let darkButtonBg = Color(red: 0.13, green: 0.13, blue: 0.13)  // #202020
    private let inactiveDot = Color(red: 0.78, green: 0.84, blue: 0.98)   // #C7D6FA
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)

    // 5 Carousel Images (matching the 5 dots in 36 Product Sale.pdf)
    private let heroImages: [(name: String, fallbackColor: Color)] = [
        ("story_dots_heroeten", Color(red: 0, green: 0, blue: 0)),
        ("second", Color(red: 0, green: 0, blue: 0)),
        ("yess", Color(red: 0, green: 0, blue: 0)),
        ("product_var_red", Color(red: 0, green: 0, blue: 0)),
        ("story_dots_heroeten", Color(red: 0, green: 0, blue: 0))
    ]

    // 3 Variation Cards matched to 36 Product Sale.pdf
    private let variations: [ProductSaleVariationOption] = [
        ProductSaleVariationOption(
            colorName: "Pink",
            size: "M",
            imageName: "garliee",
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        ),
        ProductSaleVariationOption(
            colorName: "Yellow",
            size: "L",
            imageName: "product_var_yellow",
            fallbackColor: Color(red: 0.96, green: 0.76, blue: 0.14)
        ),
        ProductSaleVariationOption(
            colorName: "Red",
            size: "S",
            imageName: "product_var_red",
            fallbackColor: Color(red: 0.88, green: 0.12, blue: 0.16)
        )
    ]

    private var selectedVariation: ProductSaleVariationOption {
        variations[selectedVariationIndex]
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Full-Width Hero Image Carousel + 5 Pagination Dots
                    heroCarouselSection

                    // 2. Price ("$24,00"), Live Countdown ("00 36 58") & Share Icon
                    priceAndTimerRow
                        .padding(.horizontal, 20)
                        .padding(.top, 18)

                    // 3. Original Strikethrough Price ("$30,00") & "-20%" Badge
                    HStack(spacing: 8) {
                        Text("$30,00")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(strikeRed)
                            .strikethrough(true, color: strikeRed)

                        Text("-20%")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(flashPink)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 4)

                    // 4. Product Description
                    Text("Lorem ipsum dolor sit amet, consectetur\nadipiscing elit. Etiam arcu mauris, scelerisque eu\nmauris id, pretium pulvinar sapien.")
                        .font(.system(size: 14.5, weight: .regular))
                        .foregroundColor(textSecondary)
                        .lineSpacing(4)
                        .padding(.horizontal, 20)
                        .padding(.top, 12)

                    // 5. Variations Header ("Variations", "Pink", "M", Blue Arrow →)
                    HStack(spacing: 10) {
                        Text("Variations")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)

                        variationChip(selectedVariation.colorName)
                        variationChip(selectedVariation.size)

                        Spacer()

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onVariationsArrowTap {
                                onVariationsArrowTap(selectedVariation)
                            } else {
                                triggerAlert(
                                    title: "Variations",
                                    message: "Selected: \(selectedVariation.colorName), Size \(selectedVariation.size)"
                                )
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(brandBlue)
                                    .frame(width: 32, height: 32)

                                Image(systemName: "arrow.right")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)

                    // 6. 3 Rounded Square Variation Thumbnails
                    HStack(spacing: 10) {
                        ForEach(Array(variations.enumerated()), id: \.element.id) { index, item in
                            variationThumbnailCard(item, isSelected: selectedVariationIndex == index) {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedVariationIndex = index
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .padding(.bottom, 118)
                }
            }
            .ignoresSafeArea(edges: .top)

            // 7. Fixed Bottom Action Bar (Heart, "Add to cart", "Buy now")
            bottomActionBar
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onReceive(timer) { _ in
            if saleSeconds > 0 {
                saleSeconds -= 1
            } else {
                saleSeconds = (0 * 3600) + (36 * 60) + 58
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Hero Image Carousel with Overlay Dots
    private var heroCarouselSection: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $currentImageIndex) {
                ForEach(0..<heroImages.count, id: \.self) { index in
                    let item = heroImages[index]
                    Rectangle()
                        .fill(item.fallbackColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 445)
                        .overlay(alignment: .top) {
                            if UIImage(named: item.name) != nil {
                                Image(item.name)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Image(systemName: "bag.fill")
                                    .font(.system(size: 72, weight: .light))
                                    .foregroundColor(.white.opacity(0.60))
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                        .clipped()
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 445)

            // 5-Dot Pagination Bar (Matches 36 Product Sale.pdf)
            HStack(spacing: 10) {
                ForEach(0..<heroImages.count, id: \.self) { index in
                    let isActive = currentImageIndex == index
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            currentImageIndex = index
                        }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        if isActive {
                            Capsule()
                                .fill(brandBlue)
                                .frame(width: 34, height: 10)
                        } else {
                            Circle()
                                .fill(inactiveDot.opacity(0.85))
                                .frame(width: 10, height: 10)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 16)
        }
    }

    // MARK: - 2. Price, Live Countdown Timer & Share Button
    private var priceAndTimerRow: some View {
        let hours = saleSeconds / 3600
        let minutes = (saleSeconds % 3600) / 60
        let seconds = saleSeconds % 60

        return HStack(alignment: .center, spacing: 10) {
            Text("$24,00")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(textPrimary)

            Spacer()

            // Live Countdown Timer ("00 36 58")
            HStack(spacing: 5) {
                Image(systemName: "clock")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(brandBlue)

                timerBox(String(format: "%02d", hours))
                timerBox(String(format: "%02d", minutes))
                timerBox(String(format: "%02d", seconds))
            }

            // Share Icon Button
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                if let onShareTap {
                    onShareTap()
                } else {
                    triggerAlert(title: "Share", message: "Sharing sale product link.")
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(shareBg)
                        .frame(width: 32, height: 32)

                    Image(systemName: "arrowshape.turn.up.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(shareIcon)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func timerBox(_ value: String) -> some View {
        Text(value)
            .font(.system(size: 13.5, weight: .bold))
            .foregroundColor(textPrimary)
            .frame(width: 26, height: 24)
            .background(timerBoxBg)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    // MARK: - Variation Pill Chip ("Pink", "M")
    private func variationChip(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13.5, weight: .medium))
            .foregroundColor(textPrimary)
            .padding(.horizontal, 14)
            .frame(height: 28)
            .background(chipBg)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    // MARK: - Variation Thumbnail Card (Locked Equal Square Size)
    private func variationThumbnailCard(
        _ item: ProductSaleVariationOption,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(item.fallbackColor)
                .frame(width: 78, height: 78)
                .overlay(alignment: .top) {
                    if UIImage(named: item.imageName) != nil {
                        Image(item.imageName)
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
        }
        .buttonStyle(.plain)
    }

    // MARK: - 7. Bottom Action Bar (Heart, "Add to cart", "Buy now")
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
                    onAddToCart(selectedVariation)
                } else {
                    triggerAlert(
                        title: "Added to Cart",
                        message: "\(selectedVariation.colorName) • Size \(selectedVariation.size) ($24,00 • -20%)"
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
                    onBuyNow(selectedVariation)
                } else {
                    triggerAlert(
                        title: "Buy Now",
                        message: "Proceeding to checkout with \(selectedVariation.colorName), Size \(selectedVariation.size) at $24,00."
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
        .padding(.bottom, 26)
        .background(Color.white.shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: -3))
        .ignoresSafeArea(edges: .bottom)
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
        ShoppeProductSaleView()
    }
}
