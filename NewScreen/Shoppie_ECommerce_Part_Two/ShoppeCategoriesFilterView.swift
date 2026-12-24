//
//  ShoppeCategoriesFilterView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct FilterCategorySection: Identifiable {
    let id = UUID()
    let title: String
    let imageName: String
    let fallbackSymbol: String
    let tint: Color
    let subcategories: [String]
}

// MARK: - Main View
struct ShoppeCategoriesFilterView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional navigation callbacks
    var onClose: (() -> Void)? = nil
    var onSelectSubcategory: ((String, String, GenderFilter) -> Void)? = nil // (category, subcategory, gender)
    var onJustForYouTap: (() -> Void)? = nil

    // Interactive State
    @State private var selectedGender: GenderFilter = .female
    @State private var expandedCategoryTitle: String? = "Clothing"
    @State private var selectedSubcategory: String? = nil

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum GenderFilter: String, CaseIterable {
        case all = "All"
        case female = "Female"
        case male = "Male"
    }

    // Exact Palette matched to 27 Categories Filter.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let segmentBg = Color(red: 0.96, green: 0.96, blue: 0.97)     // #F5F5F7
    private let subBorder = Color(red: 0.98, green: 0.88, blue: 0.89)     // #FAE0E3
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let cardShadow = Color.black.opacity(0.06)

    // Categories matched to 27 Categories Filter.pdf
    private let categories: [FilterCategorySection] = [
        FilterCategorySection(
            title: "Clothing",
            imageName: "cat_filter_clothing",
            fallbackSymbol: "tshirt.fill",
            tint: Color(red: 0.98, green: 0.84, blue: 0.88),
            subcategories: [
                "Dresses", "Pants",
                "Skirts", "Shorts",
                "Jackets", "Hoodies",
                "Shirts", "Polo",
                "T-Shirts", "Tunics"
            ]
        ),
        FilterCategorySection(
            title: "Shoes",
            imageName: "cat_filter_shoes",
            fallbackSymbol: "shoeprints.fill",
            tint: Color(red: 0.92, green: 0.94, blue: 0.98),
            subcategories: ["Sneakers", "Boots", "Heels", "Flats", "Sandals", "Loafers"]
        ),
        FilterCategorySection(
            title: "Bags",
            imageName: "cat_filter_bags",
            fallbackSymbol: "bag.fill",
            tint: Color(red: 0.98, green: 0.89, blue: 0.84),
            subcategories: ["Totes", "Crossbody", "Backpacks", "Clutches", "Shoulder", "Mini Bags"]
        ),
        FilterCategorySection(
            title: "Lingerie",
            imageName: "cat_filter_lingerie",
            fallbackSymbol: "sparkles",
            tint: Color(red: 0.99, green: 0.86, blue: 0.90),
            subcategories: ["Sets", "Sleepwear", "Bodysuits", "Robes"]
        ),
        FilterCategorySection(
            title: "Accessories",
            imageName: "cat_filter_accessories",
            fallbackSymbol: "eyeglasses",
            tint: Color(red: 0.91, green: 0.93, blue: 0.97),
            subcategories: ["Watches", "Sunglasses", "Jewelry", "Belts", "Hats", "Scarves"]
        )
    ]

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Header ("All Categories" + Close "×")
                HStack {
                    Text("All Categories")
                        .font(.system(size: 26, weight: .bold))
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
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(textPrimary)
                            .frame(width: 34, height: 34)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 16)

                // 2. Scrollable Filter Content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        // Gender Segmented Filter ("All", "Female", "Male")
                        genderSegmentControl
                            .padding(.bottom, 4)

                        // Expandable Category Accordion Cards
                        ForEach(categories) { category in
                            categoryAccordionCard(category)
                        }

                        // "Just for You ★" Card Button
                        justForYouRow
                            .padding(.top, 2)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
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

    // MARK: - 1. Gender Segmented Filter Bar
    private var genderSegmentControl: some View {
        HStack(spacing: 8) {
            ForEach(GenderFilter.allCases, id: \.self) { gender in
                let isSelected = selectedGender == gender

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedGender = gender
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    Text(gender.rawValue)
                        .font(.system(size: 15, weight: isSelected ? .semibold : .medium))
                        .foregroundColor(isSelected ? brandBlue : textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .background(isSelected ? softBlue : segmentBg)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(isSelected ? brandBlue : .clear, lineWidth: 1.4)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 2. Category Accordion Card
    private func categoryAccordionCard(_ category: FilterCategorySection) -> some View {
        let isExpanded = expandedCategoryTitle == category.title

        return VStack(spacing: 0) {
            // Header Row
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.easeInOut(duration: 0.22)) {
                    expandedCategoryTitle = isExpanded ? nil : category.title
                }
            } label: {
                HStack(spacing: 14) {
                    // Thumbnail Image
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(category.tint)
                        .frame(width: 44, height: 44)
                        .overlay(alignment: .top) {
                            if UIImage(named: category.imageName) != nil {
                                Image(category.imageName)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Image(systemName: category.fallbackSymbol)
                                    .font(.system(size: 18))
                                    .foregroundColor(textPrimary.opacity(0.65))
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    Text(category.title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(textPrimary)

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(isExpanded ? brandBlue : textPrimary.opacity(0.7))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: cardShadow, radius: 6, x: 0, y: 2)
            }
            .buttonStyle(.plain)

            // Expandable 2-Column Subcategory Grid
            if isExpanded {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10)
                    ],
                    spacing: 10
                ) {
                    ForEach(category.subcategories, id: \.self) { sub in
                        let isSelected = selectedSubcategory == sub

                        Button {
                            selectedSubcategory = sub
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let onSelectSubcategory {
                                onSelectSubcategory(category.title, sub, selectedGender)
                            } else {
                                triggerAlert(
                                    title: sub,
                                    message: "Filtering \(category.title) → \(sub) (\(selectedGender.rawValue))."
                                )
                            }
                        } label: {
                            Text(sub)
                                .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                                .foregroundColor(isSelected ? brandBlue : textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 38)
                                .background(isSelected ? softBlue : Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(isSelected ? brandBlue : subBorder, lineWidth: 1.2)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 12)
                .padding(.horizontal, 2)
                .padding(.bottom, 6)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    // MARK: - 3. Just for You ★ Row
    private var justForYouRow: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onJustForYouTap {
                onJustForYouTap()
            } else {
                triggerAlert(title: "Just for You", message: "Showing personalized picks for you.")
            }
        } label: {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(softBlue)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "star.fill")
                            .font(.system(size: 18))
                            .foregroundColor(brandBlue)
                    )

                HStack(spacing: 6) {
                    Text("Just for You")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(textPrimary)

                    Image(systemName: "star.fill")
                        .font(.system(size: 14))
                        .foregroundColor(brandBlue)
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(brandBlue)
                        .frame(width: 30, height: 30)

                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .shadow(color: cardShadow, radius: 6, x: 0, y: 2)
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
        ShoppeCategoriesFilterView()
    }
}
