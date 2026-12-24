//
//  ShoppeFilterView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct FilterCategoryCircle: Identifiable {
    let id = UUID()
    let name: String
    let imageName: String
    let fallbackSymbol: String
    let tint: Color
}

struct FilterColorOption: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
    let needsBorder: Bool
}

struct FilterSelectionResult {
    let selectedCategories: Set<String>
    let sizeType: ShoppeFilterView.SizeType
    let selectedSize: String
    let selectedColor: String
    let minPrice: Int
    let maxPrice: Int
    let sortOption: ShoppeFilterView.SortOption
}

// MARK: - Main View
struct ShoppeFilterView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional callbacks
    var onClose: (() -> Void)? = nil
    var onApply: ((FilterSelectionResult) -> Void)? = nil

    // Interactive State
    @State private var selectedCategories: Set<String> = ["Dresses", "Skirts"]
    @State private var selectedSizeType: SizeType = .clothes
    @State private var selectedSize: String = "M"
    @State private var selectedColorName: String = "White"
    @State private var minPrice: Double = 10
    @State private var maxPrice: Double = 150
    @State private var selectedSort: SortOption = .popular

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum SizeType: String, CaseIterable {
        case clothes = "Clothes"
        case shoes = "Shoes"
    }

    enum SortOption: String, CaseIterable {
        case popular = "Popular"
        case newest = "Newest"
        case priceHighToLow = "Price High to Low"
        case priceLowToHigh = "Price Low to High"
    }

    // Exact Palette matched to 34 Filter.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let pillBg = Color(red: 0.96, green: 0.96, blue: 0.98)        // #F5F5FA
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.45, green: 0.45, blue: 0.48)

    private let clothesSizes = ["XS", "S", "M", "L", "XL", "2XL"]
    private let shoeSizes = ["36", "37", "38", "39", "40", "41"]

    private var activeSizes: [String] {
        selectedSizeType == .clothes ? clothesSizes : shoeSizes
    }

    // Subcategory Rows (Matched to 34 Filter.pdf)
    private let topRowCategories: [FilterCategoryCircle] = [
        FilterCategoryCircle(name: "Dresses", imageName: "sub_dresses", fallbackSymbol: "figure.dress.line.vertical.figure", tint: Color(red: 0.98, green: 0.85, blue: 0.88)),
        FilterCategoryCircle(name: "Pants", imageName: "sub_pants", fallbackSymbol: "figure.walk", tint: Color(red: 0.92, green: 0.94, blue: 0.98)),
        FilterCategoryCircle(name: "Skirts", imageName: "sub_skirts", fallbackSymbol: "figure.stand.dress", tint: Color(red: 0.96, green: 0.89, blue: 0.84)),
        FilterCategoryCircle(name: "Shorts", imageName: "sub_shorts", fallbackSymbol: "figure.run", tint: Color(red: 0.90, green: 0.95, blue: 0.92)),
        FilterCategoryCircle(name: "Jackets", imageName: "sub_jackets", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.91, green: 0.91, blue: 0.94))
    ]

    private let bottomRowCategories: [FilterCategoryCircle] = [
        FilterCategoryCircle(name: "Hoodies", imageName: "sub_hoodies", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.94, green: 0.90, blue: 0.96)),
        FilterCategoryCircle(name: "Shirts", imageName: "sub_shirts", fallbackSymbol: "tshirt", tint: Color(red: 0.88, green: 0.94, blue: 0.98)),
        FilterCategoryCircle(name: "Polo", imageName: "sub_polo", fallbackSymbol: "tshirt.fill", tint: Color(red: 0.98, green: 0.93, blue: 0.84)),
        FilterCategoryCircle(name: "T-shirts", imageName: "sub_tshirts", fallbackSymbol: "tshirt", tint: Color(red: 0.95, green: 0.88, blue: 0.88)),
        FilterCategoryCircle(name: "Tunics", imageName: "sub_tunics", fallbackSymbol: "figure.dress.line.vertical.figure", tint: Color(red: 0.90, green: 0.93, blue: 0.96))
    ]

    private let colorOptions: [FilterColorOption] = [
        FilterColorOption(name: "White", color: .white, needsBorder: true),
        FilterColorOption(name: "Black", color: Color(red: 0.13, green: 0.13, blue: 0.13), needsBorder: false),
        FilterColorOption(name: "Blue", color: Color(red: 0.05, green: 0.35, blue: 0.85), needsBorder: false),
        FilterColorOption(name: "Red", color: Color(red: 0.65, green: 0.15, blue: 0.15), needsBorder: false),
        FilterColorOption(name: "Teal", color: Color(red: 0.06, green: 0.56, blue: 0.52), needsBorder: false),
        FilterColorOption(name: "Yellow", color: Color(red: 0.95, green: 0.72, blue: 0.12), needsBorder: false),
        FilterColorOption(name: "Purple", color: Color(red: 0.58, green: 0.24, blue: 0.68), needsBorder: false)
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Header ("Filter" + Close "×")
                HStack {
                    Text("Filter")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(textPrimary)

                    Spacer()

                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        if let onClose {
                            onClose()
                        } else {
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(textPrimary)
                            .frame(width: 34, height: 34)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 14)

                // 2. Scrollable Filter Body
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Category Row 1
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(topRowCategories) { item in
                                    categoryCircleButton(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 4)
                        }

                        // Category Row 2
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(bottomRowCategories) { item in
                                    categoryCircleButton(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                        }

                        // Size Section
                        HStack {
                            Text("Size")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)

                            Spacer()

                            HStack(spacing: 8) {
                                ForEach(SizeType.allCases, id: \.self) { type in
                                    let isSelected = selectedSizeType == type
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.18)) {
                                            selectedSizeType = type
                                            selectedSize = type == .clothes ? "M" : "38"
                                        }
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    } label: {
                                        Text(type.rawValue)
                                            .font(.system(size: 13.5, weight: .medium))
                                            .foregroundColor(isSelected ? brandBlue : textPrimary)
                                            .padding(.horizontal, 14)
                                            .frame(height: 28)
                                            .background(isSelected ? softBlue : Color(red: 0.99, green: 0.93, blue: 0.94))
                                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 26)

                        // Size Pill Bar
                        HStack(spacing: 0) {
                            ForEach(activeSizes, id: \.self) { size in
                                let isSelected = selectedSize == size
                                Button {
                                    withAnimation(.easeInOut(duration: 0.18)) {
                                        selectedSize = size
                                    }
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                } label: {
                                    Text(size)
                                        .font(.system(size: 13.5, weight: isSelected ? .bold : .semibold))
                                        .foregroundColor(isSelected ? brandBlue : textPrimary.opacity(0.65))
                                        .frame(width: isSelected ? 40 : 34, height: isSelected ? 40 : 32)
                                        .background(isSelected ? Color.white : Color.clear)
                                        .clipShape(Circle())
                                        .overlay(
                                            Circle()
                                                .stroke(isSelected ? softBlue : Color.clear, lineWidth: 2)
                                        )
                                        .shadow(color: isSelected ? Color.black.opacity(0.08) : .clear, radius: 4, x: 0, y: 2)
                                }
                                .buttonStyle(.plain)

                                if size != activeSizes.last {
                                    Spacer(minLength: 2)
                                }
                            }
                        }
                        .padding(.horizontal, 10)
                        .frame(height: 36)
                        .background(pillBg)
                        .clipShape(Capsule())
                        .padding(.horizontal, 20)
                        .padding(.top, 18)

                        // Color Section
                        Text("Color")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 26)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(colorOptions) { option in
                                    colorSwatchButton(option)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                            .padding(.bottom, 4)
                        }

                        // Price Section
                        HStack {
                            Text("Price")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(textPrimary)

                            Spacer()

                            Text("$\(Int(minPrice)) - $\(Int(maxPrice))")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(textPrimary)
                                .monospacedDigit()
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)

                        // Dual-Thumb Range Slider
                        DualRangeSlider(
                            minValue: $minPrice,
                            maxValue: $maxPrice,
                            bounds: 10...150,
                            activeColor: brandBlue,
                            trackColor: softBlue
                        )
                        .frame(height: 36)
                        .padding(.horizontal, 20)
                        .padding(.top, 14)

                        // Sort Grid (2×2)
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 10),
                                GridItem(.flexible(), spacing: 10)
                            ],
                            spacing: 12
                        ) {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                sortOptionButton(option)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 28)
                        .padding(.bottom, 106)
                    }
                }
            }

            // 3. Bottom Clear / Apply Action Bar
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

    // MARK: - Category Circle Button
    private func categoryCircleButton(_ item: FilterCategoryCircle) -> some View {
        let isSelected = selectedCategories.contains(item.name)

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if isSelected {
                selectedCategories.remove(item.name)
            } else {
                selectedCategories.insert(item.name)
            }
        } label: {
            VStack(spacing: 6) {
                ZStack(alignment: .topTrailing) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 60, height: 60)
                            .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)

                        Group {
                            if UIImage(named: item.imageName) != nil {
                                Image(item.imageName)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                ZStack {
                                    item.tint
                                    Image(systemName: item.fallbackSymbol)
                                        .font(.system(size: 20))
                                        .foregroundColor(textPrimary.opacity(0.65))
                                }
                            }
                        }
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                    }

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
                        .offset(x: 2, y: -1)
                    }
                }

                Text(item.name)
                    .font(.system(size: 12.5, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
            }
            .frame(width: 62)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Color Swatch Button
    private func colorSwatchButton(_ option: FilterColorOption) -> some View {
        let isSelected = selectedColorName == option.name

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            selectedColorName = option.name
        } label: {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(option.color)
                    .frame(width: 42, height: 42)
                    .overlay(
                        Circle()
                            .stroke(
                                isSelected ? brandBlue : (option.needsBorder ? Color.black.opacity(0.10) : .clear),
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)

                if isSelected {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 18, height: 18)

                        Circle()
                            .fill(brandBlue)
                            .frame(width: 14, height: 14)

                        Image(systemName: "checkmark")
                            .font(.system(size: 7, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .offset(x: 2, y: -2)
                }
            }
            .padding(.top, 2)
            .padding(.trailing, 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Sort Option Button
    private func sortOptionButton(_ option: SortOption) -> some View {
        let isSelected = selectedSort == option

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.easeInOut(duration: 0.16)) {
                selectedSort = option
            }
        } label: {
            HStack {
                Spacer()
                Text(option.rawValue)
                    .font(.system(size: 14.5, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? brandBlue : textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer()

                if isSelected {
                    ZStack {
                        Circle()
                            .fill(brandBlue)
                            .frame(width: 20, height: 20)

                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.trailing, 8)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background(isSelected ? softBlue : pillBg)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Bottom Action Bar ("Clear" & "Apply")
    private var bottomActionBar: some View {
        HStack(spacing: 12) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedCategories.removeAll()
                    selectedSizeType = .clothes
                    selectedSize = "M"
                    selectedColorName = "White"
                    minPrice = 10
                    maxPrice = 150
                    selectedSort = .popular
                }
            } label: {
                Text("Clear")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(brandBlue)
                    .frame(width: 104, height: 50)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(brandBlue, lineWidth: 1.5)
                    )
            }
            .buttonStyle(.plain)

            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                let result = FilterSelectionResult(
                    selectedCategories: selectedCategories,
                    sizeType: selectedSizeType,
                    selectedSize: selectedSize,
                    selectedColor: selectedColorName,
                    minPrice: Int(minPrice),
                    maxPrice: Int(maxPrice),
                    sortOption: selectedSort
                )
                if let onApply {
                    onApply(result)
                } else {
                    triggerAlert(
                        title: "Filters Applied",
                        message: "Size: \(selectedSize) • Color: \(selectedColorName) • Price: $\(Int(minPrice))-$\(Int(maxPrice)) • Sort: \(selectedSort.rawValue)"
                    )
                }
            } label: {
                Text("Apply")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: brandBlue.opacity(0.24), radius: 8, x: 0, y: 4)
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

// MARK: - Interactive Dual-Thumb Price Range Slider
private struct DualRangeSlider: View {
    @Binding var minValue: Double
    @Binding var maxValue: Double
    let bounds: ClosedRange<Double>
    let activeColor: Color
    let trackColor: Color

    private let thumbSize: CGFloat = 30
    private let minGap: Double = 10

    var body: some View {
        GeometryReader { proxy in
            let usableWidth = max(1, proxy.size.width - thumbSize)
            let range = bounds.upperBound - bounds.lowerBound

            let minX = CGFloat((minValue - bounds.lowerBound) / range) * usableWidth
            let maxX = CGFloat((maxValue - bounds.lowerBound) / range) * usableWidth

            ZStack(alignment: .leading) {
                // Full Inactive Track
                Capsule()
                    .fill(trackColor)
                    .frame(height: 3)
                    .padding(.horizontal, thumbSize / 2)

                // Active Highlighted Range Track
                Capsule()
                    .fill(activeColor)
                    .frame(width: max(0, maxX - minX), height: 3)
                    .offset(x: minX + thumbSize / 2)

                // Left Thumb (Min Price)
                Circle()
                    .fill(Color.white)
                    .frame(width: thumbSize, height: thumbSize)
                    .shadow(color: Color.black.opacity(0.14), radius: 6, x: 0, y: 2)
                    .offset(x: minX)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                let ratio = min(max(0, value.location.x / usableWidth), 1)
                                let newValue = bounds.lowerBound + Double(ratio) * range
                                minValue = min(newValue, maxValue - minGap)
                            }
                    )

                // Right Thumb (Max Price)
                Circle()
                    .fill(Color.white)
                    .frame(width: thumbSize, height: thumbSize)
                    .shadow(color: Color.black.opacity(0.14), radius: 6, x: 0, y: 2)
                    .offset(x: maxX)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                let ratio = min(max(0, value.location.x / usableWidth), 1)
                                let newValue = bounds.lowerBound + Double(ratio) * range
                                maxValue = max(newValue, minValue + minGap)
                            }
                    )
            }
            .frame(maxHeight: .infinity)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ShoppeFilterView()
    }
}
