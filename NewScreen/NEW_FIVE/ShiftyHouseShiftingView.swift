//
//  ShiftyHouseShiftingView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - House Size Option Model
struct HouseSizeOption: Identifiable, Equatable {
    let id = UUID()
    let bedrooms: String
    let kitchen: String
    let emoji: String
    let backgroundColor: Color
    let glowColor: Color
}

// MARK: - Furniture Item Model
struct FurnitureItem: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let circleColor: Color
    let iconColor: Color
    var count: Int
    var isAddButton: Bool = false
}

// MARK: - Main View
struct ShiftyHouseShiftingView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var selectedHouseIndex: Int = 0
    @State private var packedBoxesCount: Int = 0
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to House Shifting 1.pdf & previous Shifty screens
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let borderGray = Color.gray.opacity(0.22)
    private let pillGrayBackground = Color(red: 0.96, green: 0.96, blue: 0.97)

    private let houseSizes: [HouseSizeOption] = [
        HouseSizeOption(
            bedrooms: "2 Bedrooms",
            kitchen: "1 Kitchen",
            emoji: "🏡",
            backgroundColor: Color(red: 1.00, green: 0.93, blue: 0.87), // Soft Peach
            glowColor: Color(red: 0.96, green: 0.62, blue: 0.36)
        ),
        HouseSizeOption(
            bedrooms: "3 Bedrooms",
            kitchen: "1 Kitchen",
            emoji: "🏠",
            backgroundColor: Color(red: 0.91, green: 0.96, blue: 0.99), // Soft Sky Blue
            glowColor: Color(red: 0.82, green: 0.72, blue: 0.56)
        ),
        HouseSizeOption(
            bedrooms: "4 Bedrooms",
            kitchen: "1 Kitchen",
            emoji: "🏘️",
            backgroundColor: Color(red: 1.00, green: 0.92, blue: 0.91), // Soft Blush Pink
            glowColor: Color(red: 0.95, green: 0.58, blue: 0.42)
        )
    ]
    
    private var sectionSeparator: some View {
        Rectangle()
            .fill(Color(red: 0.94, green: 0.94, blue: 0.95))
            .frame(height: 8)
            .frame(maxWidth: .infinity)
    }

    // Pre-filled counts (Bed: 3, Sofa: 1) matched verbatim to House Shifting 1.pdf
    @State private var furnitures: [FurnitureItem] = [
        FurnitureItem(
            name: "Bed",
            icon: "bed.double.fill",
            circleColor: Color(red: 0.92, green: 0.93, blue: 1.00),
            iconColor: Color(red: 0.45, green: 0.50, blue: 0.96),
            count: 3
        ),
        FurnitureItem(
            name: "Sofa",
            icon: "sofa.fill",
            circleColor: Color(red: 1.00, green: 0.94, blue: 0.90),
            iconColor: Color(red: 1.00, green: 0.52, blue: 0.22),
            count: 1
        ),
        FurnitureItem(
            name: "Chair",
            icon: "chair.lounge.fill",
            circleColor: Color(red: 0.90, green: 0.96, blue: 1.00),
            iconColor: Color(red: 0.42, green: 0.72, blue: 0.98),
            count: 0
        ),
        FurnitureItem(
            name: "Almira",
            icon: "cabinet.fill",
            circleColor: Color(red: 1.00, green: 0.94, blue: 0.90),
            iconColor: Color(red: 0.98, green: 0.60, blue: 0.36),
            count: 0
        ),
        FurnitureItem(
            name: "AC",
            icon: "air.conditioner.horizontal.fill",
            circleColor: Color(red: 1.00, green: 0.92, blue: 0.92),
            iconColor: Color(red: 0.96, green: 0.38, blue: 0.38),
            count: 0
        ),
        FurnitureItem(
            name: "Fridge",
            icon: "refrigerator.fill",
            circleColor: Color(red: 0.91, green: 0.98, blue: 0.99),
            iconColor: Color(red: 0.42, green: 0.80, blue: 0.95),
            count: 0
        ),
        FurnitureItem(
            name: "Oven",
            icon: "stove.fill",
            circleColor: Color(red: 1.00, green: 0.97, blue: 0.89),
            iconColor: Color(red: 0.99, green: 0.80, blue: 0.28),
            count: 0
        ),
        FurnitureItem(
            name: "TV",
            icon: "tv.fill",
            circleColor: Color(red: 0.92, green: 0.99, blue: 0.93),
            iconColor: Color(red: 0.35, green: 0.92, blue: 0.40),
            count: 0
        ),
        FurnitureItem(
            name: "Wardrobe",
            icon: "rectangle.split.2x2.fill",
            circleColor: Color(red: 0.99, green: 0.92, blue: 0.97),
            iconColor: Color(red: 0.96, green: 0.48, blue: 0.82),
            count: 0
        ),
        FurnitureItem(
            name: "Add",
            icon: "plus",
            circleColor: Color(red: 1.00, green: 0.96, blue: 0.90),
            iconColor: Color(red: 0.99, green: 0.72, blue: 0.28),
            count: 0,
            isAddButton: true
        )
    ]

    private let furnitureColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)

    // Number of distinct selected furniture types (shows "2 Item x" matching prototype)
    private var selectedFurnitureTypesCount: Int {
        furnitures.filter { !$0.isAddButton && $0.count > 0 }.count
    }

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            // House Size Section
                            houseSizeSection
                                .padding(.horizontal, 20)
                                .padding(.top, 24)
                                .padding(.bottom, 22)

                            sectionSeparator

                            // Furnitures 5x2 Grid Section
                            furnituresSection
                                .padding(.horizontal, 20)
                                .padding(.vertical, 22)

                            sectionSeparator

                            // Packed Boxes Stepper Section
                            packedBoxesSection
                                .padding(.horizontal, 20)
                                .padding(.vertical, 22)
                        }
                    }

                    // Bottom Full-Width Orange Proceed Button
                    VStack(spacing: 0) {
                        Button {
                            handleProceed()
                        } label: {
                            Text("Proceed")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(accentOrange)
                                .cornerRadius(16)
                                .shadow(color: accentOrange.opacity(0.28), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 30)
                    }
                    .background(Color.white)
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert("House Shifting", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section Matching Mockup
    private var headerSection: some View {
        HStack {
            // Left: Back Arrow
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer()

            // Center: House Shifting Service Title
            Text("House Shifting Service")
                .font(.system(size: 18.5, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right: Bell Icon with Gray Clapper & Orange Notification Dot
            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    ZStack(alignment: .bottom) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)

                        // Subtle gray clapper matching the screenshot
                        Circle()
                            .fill(Color.gray.opacity(0.75))
                            .frame(width: 5, height: 5)
                            .offset(y: 1)
                    }

                    // Orange notification dot
                    Circle()
                        .fill(accentOrange)
                        .frame(width: 6.5, height: 6.5)
                        .offset(x: 3, y: -3)
                }
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .background(darkBarColor)
        .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
    }

    // MARK: - 2. House Size Section Matching Mockup
    private var houseSizeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("House Size")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(.primary)

                Spacer()

                Button {
                    triggerAlert("Add custom house size tapped")
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 11.5, weight: .bold))
                        Text("Custom")
                            .font(.system(size: 12.5, weight: .semibold))
                    }
                    .foregroundColor(accentOrange)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(accentOrange.opacity(0.10))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            Text("Select your house rooms and kitchen in order\nto measure the total cost.")
                .font(.system(size: 13.5))
                .foregroundColor(.gray)
                .lineSpacing(3)

            // 3-Column Pastel Square Cards with Labels Underneath
            HStack(spacing: 14) {
                ForEach(Array(houseSizes.enumerated()), id: \.element.id) { index, option in
                    let isSelected = selectedHouseIndex == index

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedHouseIndex = index
                        }
                    } label: {
                        VStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(option.backgroundColor)
                                    .frame(height: 100)
                                    .frame(maxWidth: .infinity)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(isSelected ? accentOrange : Color.clear, lineWidth: 1.8)
                                    )

                                // Soft warm drop shadow glow under the emoji
                                Circle()
                                    .fill(option.glowColor.opacity(0.32))
                                    .frame(width: 44, height: 22)
                                    .blur(radius: 12)
                                    .offset(y: 18)

                                Text(option.emoji)
                                    .font(.system(size: 40))
                                    .offset(y: -2)
                            }

                            VStack(spacing: 2) {
                                Text(option.bedrooms)
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundColor(.primary)

                                Text(option.kitchen)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.primary.opacity(0.88))
                            }
                            .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 4)
        }
    }

    // MARK: - 3. Furnitures 5x2 Grid Section
    private var furnituresSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Furnitures")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)

                    HStack(spacing: 6) {
                        Text("Approximate furnitures")
                            .font(.system(size: 13.5))
                            .foregroundColor(.gray.opacity(0.8))

                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.gray.opacity(0.45))
                    }
                }

                Spacer()

                // "2 Item x" Clearable Pill Badge
                if selectedFurnitureTypesCount > 0 {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            clearAllFurnitures()
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text("\(selectedFurnitureTypesCount) Item")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(.primary)

                            Image(systemName: "xmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.primary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(pillGrayBackground)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            // 5x2 Circular Pastel Icon Grid
            LazyVGrid(columns: furnitureColumns, spacing: 18) {
                ForEach($furnitures) { $item in
                    FurnitureGridCell(
                        item: $item,
                        accentOrange: accentOrange
                    ) {
                        if item.isAddButton {
                            triggerAlert("Add custom furniture item tapped")
                        } else {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                                item.count += 1
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - 4. Packed Boxes Section Matching Mockup
    private var packedBoxesSection: some View {
        HStack(spacing: 14) {
            // Left: Soft Circle Badge + Orange Box Icon with Warm Glow
            ZStack {
                Circle()
                    .fill(Color(red: 0.98, green: 0.98, blue: 0.99))
                    .frame(width: 58, height: 58)

                // Soft orange glow underneath the icon
                Circle()
                    .fill(accentOrange.opacity(0.28))
                    .frame(width: 30, height: 14)
                    .blur(radius: 10)
                    .offset(y: 12)

                Image(systemName: "shippingbox.and.arrow.backward.fill")
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundColor(accentOrange)
            }

            // Middle: Title & Subtitle
            VStack(alignment: .leading, spacing: 3) {
                Text("Packed Boxes")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(.primary)

                Text("Weight below 10 Kg")
                    .font(.system(size: 13))
                    .foregroundColor(.gray.opacity(0.75))
            }

            Spacer()

            // Right: Soft Gray Circular - / 0 / + Stepper
            HStack(spacing: 12) {
                Button {
                    if packedBoxesCount > 0 {
                        packedBoxesCount -= 1
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 38, height: 38)
                        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text("\(packedBoxesCount)")
                    .font(.system(size: 16.5, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(minWidth: 20)

                Button {
                    packedBoxesCount += 1
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 38, height: 38)
                        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 6)
    }
    
    // MARK: - Helpers
    private func clearAllFurnitures() {
        for index in furnitures.indices {
            furnitures[index].count = 0
        }
    }

    private func handleProceed() {
        let selectedHouse = houseSizes[selectedHouseIndex].bedrooms
        let totalItems = furnitures.reduce(0) { $0 + $1.count }
        triggerAlert("Selected: \(selectedHouse) • \(totalItems) furniture item(s) • \(packedBoxesCount) packed box(es).")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Furniture Circular Icon Cell
struct FurnitureGridCell: View {
    @Binding var item: FurnitureItem
    let accentOrange: Color
    let onTap: () -> Void

    private var isSelected: Bool {
        !item.isAddButton && item.count > 0
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(item.circleColor)
                        .frame(width: 58, height: 58)
                        .overlay(
                            Circle()
                                .stroke(isSelected ? item.iconColor : Color.clear, lineWidth: 1.4)
                        )
                        .overlay(
                            Group {
                                if item.isAddButton {
                                    ZStack {
                                        Circle()
                                            .fill(item.iconColor)
                                            .frame(width: 30, height: 30)
                                        Image(systemName: "plus")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                } else {
                                    Image(systemName: item.icon)
                                        .font(.system(size: 22, weight: .medium))
                                        .foregroundColor(item.iconColor)
                                }
                            }
                        )

                    // Orange Count Badge (e.g., 3 on Bed, 1 on Sofa)
                    if isSelected {
                        Text("\(item.count)")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 22, height: 22)
                            .background(accentOrange)
                            .clipShape(Circle())
                            .offset(x: 3, y: -3)
                    }
                }

                Text(item.name)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    ShiftyHouseShiftingView()
}
