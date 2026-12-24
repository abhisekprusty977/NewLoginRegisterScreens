//
//  ShoppeProductFullView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct ProductFullVariation: Identifiable {
    let id = UUID()
    let colorName: String
    let size: String
    let imageName: String
    let fallbackColor: Color
}

struct ProductFullPopularItem: Identifiable {
    let id = UUID()
    let imageName: String
    let likes: String
    let tag: String
    let fallbackColor: Color
}

struct ProductFullLikeItem: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let price: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeProductFullView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional callbacks for navigation & cart flow
    var onShareTap: (() -> Void)? = nil
    var onVariationsArrowTap: ((ProductFullVariation) -> Void)? = nil
    var onSizeGuideTap: (() -> Void)? = nil
    var onViewAllReviewsTap: (() -> Void)? = nil
    var onSeeAllPopularTap: (() -> Void)? = nil
    var onProductTap: ((ProductFullLikeItem) -> Void)? = nil
    var onAddToCart: ((ProductFullVariation, DeliveryOption) -> Void)? = nil
    var onBuyNow: ((ProductFullVariation, DeliveryOption) -> Void)? = nil

    // Interactive State
    @State private var currentImageIndex: Int = 0
    @State private var selectedVariationIndex: Int = 0
    @State private var selectedDelivery: DeliveryOption = .standard
    @State private var isFavorite: Bool = false

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum DeliveryOption: String, CaseIterable {
        case standard = "Standart"
        case express = "Express"

        var eta: String {
            switch self {
            case .standard: return "5-7 days"
            case .express: return "1-2 days"
            }
        }

        var price: String {
            switch self {
            case .standard: return "$3,00"
            case .express: return "$12,00"
            }
        }
    }

    // Exact Palette matched to 37 Product Full.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let chipBg = Color(red: 0.97, green: 0.97, blue: 0.97)        // #F7F7F7
    private let specPinkBg = Color(red: 1.00, green: 0.93, blue: 0.93)    // #FFEDED
    private let shareBg = Color(red: 1.00, green: 0.93, blue: 0.94)       // #FFEDEF
    private let shareIcon = Color(red: 0.72, green: 0.62, blue: 0.64)     // #B89EA3
    private let starGold = Color(red: 0.96, green: 0.69, blue: 0.14)      // #F5B024
    private let darkButtonBg = Color(red: 0.13, green: 0.13, blue: 0.13)  // #202020
    private let inactiveDot = Color(red: 0.78, green: 0.84, blue: 0.98)   // #C7D6FA
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)

    // 5 Carousel Images (matching the 5 dots in 37 Product Full.pdf)
    private let heroImages: [(name: String, fallbackColor: Color)] = [
        ("second", Color(red: 0, green: 0, blue: 0)),
        ("yess", Color(red: 0, green: 0, blue: 0)),
        ("product_var_yellow", Color(red: 0, green: 0, blue: 0)),
        ("product_var_red", Color(red: 0, green: 0, blue: 0)),
        ("second", Color(red: 0, green: 0, blue: 0))
    ]

    // 3 Variation Cards
    private let variations: [ProductFullVariation] = [
        ProductFullVariation(
            colorName: "Pink",
            size: "M",
            imageName: "garliee",
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        ),
        ProductFullVariation(
            colorName: "Yellow",
            size: "L",
            imageName: "product_var_yellow",
            fallbackColor: Color(red: 0.96, green: 0.76, blue: 0.14)
        ),
        ProductFullVariation(
            colorName: "Red",
            size: "S",
            imageName: "product_var_red",
            fallbackColor: Color(red: 0.88, green: 0.12, blue: 0.16)
        )
    ]

    // Most Popular Items matched to 37 Product Full.pdf
    private let popularItems: [ProductFullPopularItem] = [
        ProductFullPopularItem(imageName: "pop_1", likes: "1780", tag: "New", fallbackColor: Color(red: 0.98, green: 0.84, blue: 0.88)),
        ProductFullPopularItem(imageName: "pop_2", likes: "1780", tag: "Sale", fallbackColor: Color(red: 0.90, green: 0.94, blue: 0.99)),
        ProductFullPopularItem(imageName: "pop_3", likes: "1780", tag: "Hot", fallbackColor: Color(red: 0.97, green: 0.88, blue: 0.78)),
        ProductFullPopularItem(imageName: "pop_4", likes: "178", tag: "New", fallbackColor: Color(red: 0.89, green: 0.96, blue: 0.91))
    ]

    // You Might Like Items matched to 37 Product Full.pdf
    private let youMightLikeItems: [ProductFullLikeItem] = [
        ProductFullLikeItem(
            imageName: "jfy_1",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            fallbackColor: Color(red: 0.90, green: 0.90, blue: 0.92)
        ),
        ProductFullLikeItem(
            imageName: "jfy_2",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.22)
        ),
        ProductFullLikeItem(
            imageName: "jfy_3",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            fallbackColor: Color(red: 0.95, green: 0.38, blue: 0.44)
        ),
        ProductFullLikeItem(
            imageName: "jfy_4",
            title: "Lorem ipsum dolor sit\namet consectetur",
            price: "$17,00",
            fallbackColor: Color(red: 0.92, green: 0.88, blue: 0.84)
        )
    ]

    private var selectedVariation: ProductFullVariation {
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

                    // 2. Price ("$17,00") & Share Icon
                    HStack(alignment: .center) {
                        Text("$17,00")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(textPrimary)

                        Spacer()

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onShareTap {
                                onShareTap()
                            } else {
                                triggerAlert(title: "Share", message: "Sharing product link.")
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(shareBg)
                                    .frame(width: 34, height: 34)

                                Image(systemName: "arrowshape.turn.up.right")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(shareIcon)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                    // 3. Description Copy
                    Text("Lorem ipsum dolor sit amet, consectetur\nadipiscing elit. Etiam arcu mauris, scelerisque eu\nmauris id, pretium pulvinar sapien.")
                        .font(.system(size: 14.5, weight: .regular))
                        .foregroundColor(textSecondary)
                        .lineSpacing(4)
                        .padding(.horizontal, 20)
                        .padding(.top, 10)

                    // 4. Variations Header ("Variations", "Pink", "M", Blue Arrow →)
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

                    // 5. 3 Rounded Square Variation Thumbnails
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

                    // 6. Specifications Section
                    specificationsSection
                        .padding(.horizontal, 20)
                        .padding(.top, 26)

                    // 7. Delivery Section
                    deliverySection
                        .padding(.horizontal, 20)
                        .padding(.top, 26)

                    // 8. Rating & Reviews Section
                    reviewsSection
                        .padding(.horizontal, 20)
                        .padding(.top, 28)

                    // 9. Most Popular Section
                    HStack {
                        Text("Most Popular")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)

                        Spacer()

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onSeeAllPopularTap {
                                onSeeAllPopularTap()
                            } else {
                                triggerAlert(title: "Most Popular", message: "Showing all popular items.")
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Text("See All")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(textPrimary)

                                ZStack {
                                    Circle()
                                        .fill(brandBlue)
                                        .frame(width: 28, height: 28)

                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 28)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(popularItems) { item in
                                popularCard(item)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    }

                    // 10. You Might Like Section (2-Column Grid)
                    Text("You Might Like")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 20)
                        .padding(.top, 28)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ],
                        spacing: 16
                    ) {
                        ForEach(youMightLikeItems) { item in
                            youMightLikeCard(item)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .padding(.bottom, 118)
                }
            }
            .ignoresSafeArea(edges: .top)

            // 11. Fixed Bottom Action Bar (Heart, "Add to cart", "Buy now")
            bottomActionBar
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Hero Image Carousel
    private var heroCarouselSection: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $currentImageIndex) {
                ForEach(0..<heroImages.count, id: \.self) { index in
                    let item = heroImages[index]
                    Rectangle()
                        .fill(item.fallbackColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 455)
                        .overlay(alignment: .top) {
                            if UIImage(named: item.name) != nil {
                                Image(item.name)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Image(systemName: "tshirt.fill")
                                    .font(.system(size: 72, weight: .light))
                                    .foregroundColor(.white.opacity(0.65))
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                        .clipped()
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 455)

            // 5-Dot Pagination Bar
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

    // MARK: - Variation Helpers
    private func variationChip(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13.5, weight: .medium))
            .foregroundColor(textPrimary)
            .padding(.horizontal, 14)
            .frame(height: 28)
            .background(chipBg)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    private func variationThumbnailCard(
        _ item: ProductFullVariation,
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

    // MARK: - 6. Specifications Section
    private var specificationsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Specifications")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)

            VStack(alignment: .leading, spacing: 8) {
                Text("Material")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(textPrimary)

                HStack(spacing: 8) {
                    specTag("Cotton 95%")
                    specTag("Nylon 5%")
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Origin")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(textPrimary)

                HStack {
                    Text("EU")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 14)
                        .frame(height: 28)
                        .background(softBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                    Spacer()
                }
            }

            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                if let onSizeGuideTap {
                    onSizeGuideTap()
                } else {
                    triggerAlert(title: "Size Guide", message: "Opening detailed size measurements.")
                }
            } label: {
                HStack {
                    Text("Size guide")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(textPrimary)

                    Spacer()

                    ZStack {
                        Circle()
                            .fill(brandBlue)
                            .frame(width: 28, height: 28)

                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
        }
    }

    private func specTag(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13.5, weight: .medium))
            .foregroundColor(textPrimary)
            .padding(.horizontal, 12)
            .frame(height: 28)
            .background(specPinkBg)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    // MARK: - 7. Delivery Section
    private var deliverySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Delivery")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)

            ForEach(DeliveryOption.allCases, id: \.self) { option in
                let isSelected = selectedDelivery == option

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.16)) {
                        selectedDelivery = option
                    }
                } label: {
                    HStack(spacing: 12) {
                        Text(option.rawValue)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(textPrimary)

                        Text(option.eta)
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(brandBlue)
                            .padding(.horizontal, 10)
                            .frame(height: 24)
                            .background(softBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                        Spacer()

                        Text(option.price)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(textPrimary)
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .background(isSelected ? softBlue.opacity(0.35) : Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(isSelected ? brandBlue : Color.black.opacity(0.12), lineWidth: isSelected ? 1.4 : 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 8. Rating & Reviews Section
    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Rating & Reviews")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)

            // 4/5 Star Row
            HStack(spacing: 6) {
                ForEach(0..<5, id: \.self) { index in
                    Image(systemName: index < 4 ? "star.fill" : "star")
                        .font(.system(size: 18))
                        .foregroundColor(starGold)
                }

                Text("4/5")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(textPrimary)
                    .padding(.horizontal, 10)
                    .frame(height: 24)
                    .background(softBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .padding(.leading, 4)
            }

            // Review Item (Veronika)
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.98, green: 0.72, blue: 0.80))
                        .frame(width: 44, height: 44)

                    if UIImage(named: "reviewer_veronika") != nil {
                        Image("reviewer_veronika")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 44, height: 44)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                }
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)

                VStack(alignment: .leading, spacing: 5) {
                    Text("Veronika")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(textPrimary)

                    HStack(spacing: 3) {
                        ForEach(0..<5, id: \.self) { index in
                            Image(systemName: index < 4 ? "star.fill" : "star")
                                .font(.system(size: 12))
                                .foregroundColor(starGold)
                        }
                    }

                    Text("Lorem ipsum dolor sit amet, consetetur sadipscing\nelitr, sed diam nonumy eirmod tempor invidunt ut\nlabore et dolore magna aliquyam erat, sed")
                        .font(.system(size: 12.5))
                        .foregroundColor(textSecondary)
                        .lineSpacing(3)
                }
            }

            // View All Reviews Button
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                if let onViewAllReviewsTap {
                    onViewAllReviewsTap()
                } else {
                    triggerAlert(title: "Reviews", message: "Showing all customer reviews.")
                }
            } label: {
                Text("View All Reviews")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
    }

    // MARK: - 9. Most Popular Card
    private func popularCard(_ item: ProductFullPopularItem) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            triggerAlert(title: "Most Popular", message: "\(item.likes) likes • \(item.tag)")
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(item.fallbackColor)
                    .frame(width: 102, height: 108)
                    .overlay(alignment: .top) {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "sparkles")
                                .font(.system(size: 28, weight: .light))
                                .foregroundColor(.white.opacity(0.7))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                HStack(spacing: 4) {
                    Text(item.likes)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(textPrimary)

                    Image(systemName: "heart.fill")
                        .font(.system(size: 11))
                        .foregroundColor(brandBlue)

                    Spacer()

                    Text(item.tag)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(textPrimary.opacity(0.8))
                }
                .padding(.horizontal, 2)
            }
            .padding(5)
            .frame(width: 112)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 10. You Might Like Card
    private func youMightLikeCard(_ item: ProductFullLikeItem) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(title: item.price, message: item.title)
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(item.fallbackColor)
                    .aspectRatio(0.95, contentMode: .fit)
                    .overlay(alignment: .top) {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "sparkles")
                                .font(.system(size: 32, weight: .light))
                                .foregroundColor(.white.opacity(0.65))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .padding(4)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)

                Text(item.title)
                    .font(.system(size: 12))
                    .foregroundColor(textPrimary)
                    .lineLimit(2)

                Text(item.price)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(textPrimary)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - 11. Bottom Action Bar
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
                    onAddToCart(selectedVariation, selectedDelivery)
                } else {
                    triggerAlert(
                        title: "Added to Cart",
                        message: "\(selectedVariation.colorName) • Size \(selectedVariation.size) • \(selectedDelivery.rawValue) (\(selectedDelivery.price))"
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
                    onBuyNow(selectedVariation, selectedDelivery)
                } else {
                    triggerAlert(
                        title: "Buy Now",
                        message: "Checkout: \(selectedVariation.colorName), Size \(selectedVariation.size) via \(selectedDelivery.rawValue)."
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
        ShoppeProductFullView()
    }
}
