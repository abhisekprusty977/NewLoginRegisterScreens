//
//  ShiftyOfficeShiftingView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Office Size Option Model
struct ShiftyOfficeSizeOption: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let cardBackground: Color
    let iconColor: Color
    let shadowColor: Color
    let imageName: String // Optional asset from Assets.xcassets
    let fallbackSystemIcon: String
}

// MARK: - Office Item Model
struct ShiftyOfficeItem: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let icon: String
    let bgColor: Color
    let iconColor: Color
    var isAddButton: Bool = false
    var isSelected: Bool = false
}

// MARK: - Main View
struct ShiftyOfficeShiftingView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to proceed to Schedule Shifting / Location screen
    var onProceed: (() -> Void)?

    // Interactive State
    @State private var selectedSizeIndex: Int = 0
    @State private var customRoomsCount: Int = 2
    @State private var showCustomSizeSheet: Bool = false
    @State private var showAddItemSheet: Bool = false
    @State private var customItemName: String = ""

    @State private var packedBoxesCount: Int = 0
    @State private var workersCount: Int = 0
    @State private var electricianCount: Int = 0

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Office Items matched verbatim to Office Shifting.pdf
    @State private var officeItems: [ShiftyOfficeItem] = [
        ShiftyOfficeItem(
            name: "Table",
            icon: "bed.double.fill",
            bgColor: Color(red: 0.92, green: 0.93, blue: 0.99),
            iconColor: Color(red: 0.45, green: 0.52, blue: 0.96)
        ),
        ShiftyOfficeItem(
            name: "Sofa",
            icon: "sofa.fill",
            bgColor: Color(red: 1.00, green: 0.94, blue: 0.90),
            iconColor: Color(red: 0.98, green: 0.58, blue: 0.34)
        ),
        ShiftyOfficeItem(
            name: "Chair",
            icon: "chair.lounge.fill",
            bgColor: Color(red: 0.90, green: 0.96, blue: 0.99),
            iconColor: Color(red: 0.36, green: 0.72, blue: 0.96)
        ),
        ShiftyOfficeItem(
            name: "AC",
            icon: "air.conditioner.horizontal.fill",
            bgColor: Color(red: 0.99, green: 0.92, blue: 0.92),
            iconColor: Color(red: 0.96, green: 0.36, blue: 0.36)
        ),
        ShiftyOfficeItem(
            name: "Add",
            icon: "plus",
            bgColor: Color(red: 1.00, green: 0.95, blue: 0.88),
            iconColor: Color(red: 1.00, green: 0.62, blue: 0.14),
            isAddButton: true
        )
    ]

    private let officeSizes: [ShiftyOfficeSizeOption] = [
        ShiftyOfficeSizeOption(
            title: "Small Office",
            subtitle: "2 or less rooms",
            cardBackground: Color(red: 0.88, green: 0.96, blue: 1.00),
            iconColor: Color(red: 0.05, green: 0.34, blue: 0.45),
            shadowColor: Color(red: 0.05, green: 0.34, blue: 0.45).opacity(0.22),
            imageName: "small_office",
            fallbackSystemIcon: "building.fill"
        ),
        ShiftyOfficeSizeOption(
            title: "Large Office",
            subtitle: "3 rooms",
            cardBackground: Color(red: 1.00, green: 0.96, blue: 0.84),
            iconColor: Color(red: 0.98, green: 0.66, blue: 0.04),
            shadowColor: Color(red: 0.95, green: 0.56, blue: 0.05).opacity(0.25),
            imageName: "large_office",
            fallbackSystemIcon: "building.2.fill"
        ),
        ShiftyOfficeSizeOption(
            title: "Multiple Office",
            subtitle: "4 or more rooms",
            cardBackground: Color(red: 1.00, green: 0.90, blue: 0.87),
            iconColor: Color(red: 0.95, green: 0.46, blue: 0.30),
            shadowColor: Color(red: 0.86, green: 0.58, blue: 0.24).opacity(0.24),
            imageName: "multiple_office",
            fallbackSystemIcon: "building.columns.fill"
        )
    ]

    // Color Palette matched to Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let borderGray = Color.gray.opacity(0.20)
    private let pillGrayBackground = Color(red: 0.92, green: 0.92, blue: 0.93)
    private let separatorGray = Color(red: 0.94, green: 0.94, blue: 0.95)

    private var selectedItemsCount: Int {
        officeItems.filter { $0.isSelected && !$0.isAddButton }.count
    }

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Rounded Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            // Office Size Section
                            officeSizeSection
                                .padding(.horizontal, 20)
                                .padding(.top, 24)
                                .padding(.bottom, 22)

                            sectionSeparator

                            // Office Items Section (Matched verbatim to screenshot)
                            officeItemsSection
                                .padding(.horizontal, 20)
                                .padding(.vertical, 22)

                            sectionSeparator

                            // Packed Boxes Stepper Section
                            packedBoxesSection
                                .padding(.horizontal, 20)
                                .padding(.vertical, 22)

                            sectionSeparator

                            // Workers & Electrician Add-On Steppers
                            VStack(spacing: 18) {
                                serviceAddonRow(
                                    icon: "person.2.fill",
                                    iconBackground: Color(red: 1.00, green: 0.94, blue: 0.90),
                                    iconColor: accentOrange,
                                    title: "Workers",
                                    subtitle: "Regular cost is $5/hr. Total\ncost will be calculated later",
                                    count: $workersCount
                                )

                                Divider()
                                    .background(Color.gray.opacity(0.14))
                                    .padding(.leading, 68)

                                serviceAddonRow(
                                    icon: "bolt.fill",
                                    iconBackground: Color(red: 0.91, green: 0.96, blue: 1.00),
                                    iconColor: Color(red: 0.14, green: 0.58, blue: 0.96),
                                    title: "Electrician",
                                    subtitle: "Regular cost is $10/hr. Total\ncost will be calculated later",
                                    count: $electricianCount
                                )
                            }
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
        .sheet(isPresented: $showCustomSizeSheet) {
            customSizeSheetView
                .presentationDetents([.height(260)])
                .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showAddItemSheet) {
            addItemSheetView
                .presentationDetents([.height(240)])
                .presentationCornerRadius(24)
        }
        .alert("Office Shifting", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section
    private var headerSection: some View {
        HStack {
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

            Text("Office Shifting Service")
                .font(.system(size: 18.5, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    ZStack(alignment: .bottom) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)

                        Circle()
                            .fill(Color.gray.opacity(0.75))
                            .frame(width: 5, height: 5)
                            .offset(y: 1)
                    }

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

    // MARK: - 2. Office Size Section (Matching Screenshot Verbatim)
    private var officeSizeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                Text("Office Size")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)

                Spacer()

                Button {
                    showCustomSizeSheet = true
                } label: {
                    Text("+ Custom")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(accentOrange)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(accentOrange.opacity(0.10))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            Text("Select your Office rooms and boxes in order\nto measure the total cost.")
                .font(.system(size: 13.5))
                .foregroundColor(.gray.opacity(0.85))
                .lineSpacing(3)

            // 3 Pastel Square Cards Row
            HStack(alignment: .top, spacing: 14) {
                ForEach(Array(officeSizes.enumerated()), id: \.element.id) { index, size in
                    let isSelected = selectedSizeIndex == index

                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedSizeIndex = index
                        }
                    } label: {
                        VStack(spacing: 12) {
                            // Pastel Rounded Square with Soft Shadowed Icon
                            ZStack {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(size.cardBackground)
                                    .frame(maxWidth: .infinity)
                                    .aspectRatio(1, contentMode: .fit)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .stroke(isSelected ? accentOrange : Color.clear, lineWidth: 2)
                                    )

                                if UIImage(named: size.imageName) != nil {
                                    Image(size.imageName)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 54, height: 54)
                                        .shadow(color: size.shadowColor, radius: 10, x: 0, y: 8)
                                } else {
                                    Image(systemName: size.fallbackSystemIcon)
                                        .font(.system(size: 38, weight: .medium))
                                        .foregroundColor(size.iconColor)
                                        .shadow(color: size.shadowColor, radius: 10, x: 0, y: 8)
                                }
                            }

                            // Centered Title & Muted Subtitle
                            VStack(spacing: 4) {
                                Text(size.title)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.primary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)

                                Text(size.subtitle)
                                    .font(.system(size: 12))
                                    .foregroundColor(Color.gray.opacity(0.55))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 4)
        }
    }

    // MARK: - 3. Office Items Section (Matched verbatim to Office Shifting.pdf)
    private var officeItemsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Office Items")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)

                    HStack(spacing: 6) {
                        Text("Approximate furnitures")
                            .font(.system(size: 13.5))
                            .foregroundColor(.gray.opacity(0.70))

                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.gray.opacity(0.42))
                    }
                }

                Spacer()

                // "0 Selected" Pill Badge
                Text("\(selectedItemsCount) Selected")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(pillGrayBackground)
                    .clipShape(Capsule())
            }

            // 5 Pastel Circular Buttons: Table, Sofa, Chair, AC, Add
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach($officeItems) { $item in
                        Button {
                            if item.isAddButton {
                                showAddItemSheet = true
                            } else {
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    item.isSelected.toggle()
                                }
                            }
                        } label: {
                            VStack(spacing: 10) {
                                ZStack(alignment: .topTrailing) {
                                    ZStack {
                                        Circle()
                                            .fill(item.bgColor)
                                            .frame(width: 62, height: 62)

                                        if item.isAddButton {
                                            Circle()
                                                .fill(Color(red: 1.00, green: 0.62, blue: 0.14))
                                                .frame(width: 34, height: 34)
                                                .overlay(
                                                    Image(systemName: "plus")
                                                        .font(.system(size: 16, weight: .bold))
                                                        .foregroundColor(.white)
                                                )
                                        } else {
                                            Image(systemName: item.icon)
                                                .font(.system(size: 23, weight: .semibold))
                                                .foregroundColor(item.iconColor)
                                        }
                                    }
                                    .overlay(
                                        Circle()
                                            .stroke(item.isSelected ? accentOrange : Color.clear, lineWidth: 2)
                                    )

                                    if item.isSelected {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 17))
                                            .foregroundColor(accentOrange)
                                            .background(Circle().fill(Color.white).frame(width: 14, height: 14))
                                            .offset(x: 2, y: -2)
                                    }
                                }

                                Text(item.name)
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - 4. Packed Boxes Stepper Section
    private var packedBoxesSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Packed Boxes")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.primary)

                Text("Weight below 10 Kg")
                    .font(.system(size: 13))
                    .foregroundColor(.gray.opacity(0.8))
            }

            Spacer()

            HStack(spacing: 12) {
                Button {
                    if packedBoxesCount > 0 {
                        packedBoxesCount -= 1
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 36, height: 36)
                        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text("\(packedBoxesCount)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)
                    .frame(minWidth: 20)

                Button {
                    packedBoxesCount += 1
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 36, height: 36)
                        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 5. Workers & Electrician Stepper Row
    private func serviceAddonRow(
        icon: String,
        iconBackground: Color,
        iconColor: Color,
        title: String,
        subtitle: String,
        count: Binding<Int>
    ) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(iconBackground)
                    .frame(width: 52, height: 52)

                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(iconColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)

                Text(subtitle)
                    .font(.system(size: 12.5))
                    .foregroundColor(.gray.opacity(0.85))
                    .lineSpacing(2)
            }

            Spacer()

            HStack(spacing: 10) {
                Button {
                    if count.wrappedValue > 0 {
                        count.wrappedValue -= 1
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 34, height: 34)
                        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text("+\(count.wrappedValue)")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(minWidth: 24)

                Button {
                    count.wrappedValue += 1
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 34, height: 34)
                        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Section Separator (Edge-to-Edge Gray Band)
    private var sectionSeparator: some View {
        Rectangle()
            .fill(separatorGray)
            .frame(height: 8)
            .frame(maxWidth: .infinity)
    }

    // MARK: - Custom Office Size Sheet
    private var customSizeSheetView: some View {
        VStack(spacing: 20) {
            Text("Custom Office Rooms")
                .font(.system(size: 18, weight: .bold))
                .padding(.top, 20)

            HStack(spacing: 24) {
                Button {
                    if customRoomsCount > 1 { customRoomsCount -= 1 }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 34))
                        .foregroundColor(darkBarColor)
                }

                Text("\(customRoomsCount) Rooms")
                    .font(.system(size: 20, weight: .bold))
                    .frame(minWidth: 100)

                Button {
                    customRoomsCount += 1
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 34))
                        .foregroundColor(accentOrange)
                }
            }

            Button {
                showCustomSizeSheet = false
            } label: {
                Text("Apply")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(accentOrange)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 20)
            Spacer()
        }
    }

    // MARK: - Add Custom Office Item Sheet
    private var addItemSheetView: some View {
        VStack(spacing: 18) {
            Text("Add Office Item")
                .font(.system(size: 18, weight: .bold))
                .padding(.top, 20)

            TextField("e.g. Printer, Desk, Cabinet", text: $customItemName)
                .font(.system(size: 15))
                .padding(.horizontal, 16)
                .frame(height: 48)
                .background(Color(red: 0.96, green: 0.97, blue: 0.98))
                .cornerRadius(12)
                .padding(.horizontal, 20)

            Button {
                let trimmed = customItemName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    let newItem = ShiftyOfficeItem(
                        name: trimmed,
                        icon: "desktopcomputer",
                        bgColor: Color(red: 0.93, green: 0.95, blue: 0.99),
                        iconColor: darkBarColor,
                        isSelected: true
                    )
                    // Insert right before the "Add" button
                    officeItems.insert(newItem, at: max(officeItems.count - 1, 0))
                    customItemName = ""
                }
                showAddItemSheet = false
            } label: {
                Text("Add Item")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(accentOrange)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 20)
            Spacer()
        }
    }

    // MARK: - Helpers
    private func handleProceed() {
        if let onProceed = onProceed {
            onProceed()
        } else {
            let size = officeSizes[selectedSizeIndex].title
            triggerAlert("Office: \(size)\nItems Selected: \(selectedItemsCount)\nPacked Boxes: \(packedBoxesCount)\nWorkers: \(workersCount) • Electrician: \(electricianCount)")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyOfficeShiftingView()
}
