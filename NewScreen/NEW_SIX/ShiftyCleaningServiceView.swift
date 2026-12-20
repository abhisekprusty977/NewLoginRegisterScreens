//
//  ShiftyCleaningServiceView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI

// MARK: - Promo Banner Model
struct ShiftyCleaningPromoBanner: Identifiable {
    let id = UUID()
    let badgeIcon: String
    let badgeText: String
    let discountTitle: String
    let subtitle: String
    let backgroundColors: [Color]
    let imageName: String // Optional asset in Assets.xcassets
}

// MARK: - Cleaning Room Size Model
struct ShiftyCleaningRoomOption: Identifiable, Equatable {
    let id = UUID()
    let bedrooms: String
    let kitchen: String
    let icon: String
    let cardBackground: Color
    let iconColor: Color
}

// MARK: - Main View
struct ShiftyCleaningServiceView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to proceed to Schedule Shifting / Location screen
    var onProceed: (() -> Void)?

    // Interactive State (matched verbatim to Cleaning.pdf)
    @State private var selectedRoomIndex: Int = 0
    @State private var requiredPersonCount: Int = 0
    @State private var workingHoursCount: Int = 2

    @State private var showCustomSheet: Bool = false
    @State private var customBedrooms: Int = 2
    @State private var customKitchens: Int = 1

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    
    private let cleaningGreen = Color(red: 0.25, green: 0.72, blue: 0.36)
    private let customPillBg = Color(red: 0.95, green: 0.96, blue: 0.97)

    // Promo Banners matched verbatim to Cleaning.pdf
    private let promoBanners: [ShiftyCleaningPromoBanner] = [
        ShiftyCleaningPromoBanner(
            badgeIcon: "flame.fill",
            badgeText: "Hot Deal",
            discountTitle: "40% OFF",
            subtitle: "On First Cleaning Service",
            backgroundColors: [
                Color(red: 0.04, green: 0.65, blue: 0.35),
                Color(red: 0.02, green: 0.52, blue: 0.28)
            ],
            imageName: "cleaning_promo_green"
        ),
        ShiftyCleaningPromoBanner(
            badgeIcon: "star.fill",
            badgeText: "New User",
            discountTitle: "10% OFF",
            subtitle: "Online Payment",
            backgroundColors: [
                Color(red: 0.34, green: 0.67, blue: 0.96),
                Color(red: 0.20, green: 0.54, blue: 0.88)
            ],
            imageName: "cleaning_promo_blue"
        )
    ]

    // Room Options matched verbatim to Cleaning.pdf
    private let roomOptions: [ShiftyCleaningRoomOption] = [
        ShiftyCleaningRoomOption(
            bedrooms: "2 Bedrooms",
            kitchen: "1 Kitchen",
            icon: "house.fill",
            cardBackground: Color(red: 0.88, green: 0.96, blue: 1.00),
            iconColor: Color(red: 0.08, green: 0.45, blue: 0.68)
        ),
        ShiftyCleaningRoomOption(
            bedrooms: "3 Bedrooms",
            kitchen: "1 Kitchen",
            icon: "house.lodge.fill",
            cardBackground: Color(red: 1.00, green: 0.96, blue: 0.84),
            iconColor: Color(red: 0.96, green: 0.62, blue: 0.08)
        ),
        ShiftyCleaningRoomOption(
            bedrooms: "4 Bedrooms",
            kitchen: "1 Kitchen",
            icon: "building.2.fill",
            cardBackground: Color(red: 1.00, green: 0.90, blue: 0.87),
            iconColor: Color(red: 0.95, green: 0.46, blue: 0.30)
        )
    ]

    // Color Palette matched to Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let borderGray = Color.gray.opacity(0.20)
    private let separatorGray = Color(red: 0.94, green: 0.94, blue: 0.95)
    private let pillGray = Color(red: 0.96, green: 0.96, blue: 0.97)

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
                            // Promo Banners Carousel + Cleaning Title & Custom Pill
                            VStack(alignment: .leading, spacing: 18) {
                                // Title Row: Green Cleaning Icon + "Cleaning" + Soft Gray "+ Custom" Pill
                                HStack(alignment: .center, spacing: 10) {
                                    // Green Cleaning Icon (uses asset if added, otherwise SF Symbol with soft green glow)
                                    Group {
                                        if UIImage(named: "cleaning_icon_green") != nil {
                                            Image("cleaning_icon_green")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 28, height: 28)
                                        } else {
                                            Image(systemName: "bubbles.and.sparkles.fill")
                                                .font(.system(size: 24, weight: .semibold))
                                                .foregroundColor(cleaningGreen)
                                        }
                                    }
                                    .shadow(color: cleaningGreen.opacity(0.28), radius: 8, x: 0, y: 4)

                                    Text("Cleaning")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(darkBarColor)

                                    Spacer()

                                    // Soft Light-Gray Pill with Green "+ Custom"
                                    Button {
                                        showCustomSheet = true
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: "plus")
                                                .font(.system(size: 13, weight: .semibold))
                                            Text("Custom")
                                                .font(.system(size: 13.5, weight: .semibold))
                                        }
                                        .foregroundColor(cleaningGreen)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 9)
                                        .background(customPillBg)
                                        .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 20)

                                // Subtitle
                                Text("Select your house rooms and kitchen in order\nto measure estimated cleaning costs.")
                                    .font(.system(size: 13.5))
                                    .foregroundColor(.gray.opacity(0.85))
                                    .lineSpacing(3)
                                    .padding(.horizontal, 20)

                                // Horizontal Promo Banners Carousel
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 14) {
                                        ForEach(promoBanners) { banner in
                                            promoBannerCard(banner)
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                            }
                            .padding(.top, 24)
                            .padding(.bottom, 22)

                            sectionSeparator

                            // Room Size Selection Row (2, 3, 4 Bedrooms + 1 Kitchen)
                            roomSelectionSection
                                .padding(.horizontal, 20)
                                .padding(.vertical, 22)

                            sectionSeparator

                            // Required Person & Working Hour Stepper Rows (Matching Screenshot)
                            VStack(spacing: 18) {
                                cleaningStepperRow(
                                    icon: "person.fill",
                                    iconBackground: customPillBg, // Soft light-gray circle
                                    iconColor: cleaningGreen,     // Green icon
                                    title: "Required Person",
                                    subtitle: "Regular cost is $5/hr. Total\ncost will be calculated later",
                                    displayText: "+\(requiredPersonCount)",
                                    onDecrement: {
                                        if requiredPersonCount > 0 {
                                            requiredPersonCount -= 1
                                        }
                                    },
                                    onIncrement: {
                                        requiredPersonCount += 1
                                    }
                                )

                                Divider()
                                    .background(Color.gray.opacity(0.14))
                                    .padding(.leading, 68)

                                cleaningStepperRow(
                                    icon: "stopwatch.fill",
                                    iconBackground: customPillBg, // Soft light-gray circle
                                    iconColor: cleaningGreen,     // Green icon
                                    title: "Working Hour",
                                    subtitle: "Cost will increase after\n2 hrs of work.",
                                    displayText: "\(workingHoursCount)",
                                    onDecrement: {
                                        if workingHoursCount > 1 {
                                            workingHoursCount -= 1
                                        }
                                    },
                                    onIncrement: {
                                        workingHoursCount += 1
                                    }
                                )
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 22)
                        }
                    }

                    // Bottom Full-Width Green Proceed Button (Matching Screenshot)
                    VStack(spacing: 0) {
                        Button {
                            handleProceed()
                        } label: {
                            Text("Proceed")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(cleaningGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .shadow(color: cleaningGreen.opacity(0.24), radius: 8, x: 0, y: 4)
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
        .sheet(isPresented: $showCustomSheet) {
            customRoomSheetView
                .presentationDetents([.height(290)])
                .presentationCornerRadius(24)
        }
        .alert("Cleaning Service", isPresented: $showAlert) {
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

            Text("Cleaning Service")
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

    // MARK: - 2. Promo Banner Card (Shifty Hot Deal / New User)
    private func promoBannerCard(_ banner: ShiftyCleaningPromoBanner) -> some View {
        ZStack(alignment: .trailing) {
            // Gradient Background
            LinearGradient(
                colors: banner.backgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Decorative subtle circle glow
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 140, height: 140)
                .offset(x: 24, y: 20)

            // Optional Person / Promo Asset
            if UIImage(named: banner.imageName) != nil {
                Image(banner.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 148)
                    .padding(.trailing, 4)
            } else {
                Image(systemName: "sparkles")
                    .font(.system(size: 62, weight: .light))
                    .foregroundColor(.white.opacity(0.22))
                    .padding(.trailing, 22)
            }

            // Left Text Content
            VStack(alignment: .leading, spacing: 10) {
                // Shifty Brand Mark
                HStack(spacing: 6) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)

                    Text("Shifty")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                }

                // Badge Pill ("Hot Deal" / "New User")
                HStack(spacing: 5) {
                    Image(systemName: banner.badgeIcon)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)

                    Text(banner.badgeText)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.24))
                .clipShape(Capsule())

                // Big Discount Text
                Text(banner.discountTitle)
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundColor(.white)

                // Subtitle
                Text(banner.subtitle)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.92))
            }
            .padding(.leading, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 304, height: 156)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: banner.backgroundColors.first?.opacity(0.22) ?? .clear, radius: 10, x: 0, y: 5)
    }

    // MARK: - 3. Room Size Cards Section
    private var roomSelectionSection: some View {
        HStack(alignment: .top, spacing: 14) {
            ForEach(Array(roomOptions.enumerated()), id: \.element.id) { index, room in
                let isSelected = selectedRoomIndex == index

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedRoomIndex = index
                    }
                } label: {
                    VStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(room.cardBackground)
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .stroke(isSelected ? accentOrange : Color.clear, lineWidth: 2)
                                )

                            Image(systemName: room.icon)
                                .font(.system(size: 34, weight: .medium))
                                .foregroundColor(room.iconColor)
                                .shadow(color: room.iconColor.opacity(0.22), radius: 8, x: 0, y: 6)
                        }

                        VStack(spacing: 3) {
                            Text(room.bedrooms)
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundColor(.primary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)

                            Text(room.kitchen)
                                .font(.system(size: 12))
                                .foregroundColor(Color.gray.opacity(0.65))
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 4. Reusable Stepper Row (Required Person & Working Hour)
    private func cleaningStepperRow(
        icon: String,
        iconBackground: Color,
        iconColor: Color,
        title: String,
        subtitle: String,
        displayText: String,
        onDecrement: @escaping () -> Void,
        onIncrement: @escaping () -> Void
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
                Button(action: onDecrement) {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 34, height: 34)
                        .background(pillGray)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text(displayText)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(minWidth: 24)

                Button(action: onIncrement) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 34, height: 34)
                        .background(pillGray)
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

    // MARK: - Custom Room Sheet
    private var customRoomSheetView: some View {
        VStack(spacing: 20) {
            Text("Custom Cleaning Size")
                .font(.system(size: 18, weight: .bold))
                .padding(.top, 20)

            HStack {
                Text("Bedrooms")
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                Stepper("\(customBedrooms)", value: $customBedrooms, in: 1...10)
                    .frame(width: 140)
            }
            .padding(.horizontal, 24)

            HStack {
                Text("Kitchens")
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                Stepper("\(customKitchens)", value: $customKitchens, in: 1...5)
                    .frame(width: 140)
            }
            .padding(.horizontal, 24)

            Button {
                showCustomSheet = false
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

    // MARK: - Helpers
    private func handleProceed() {
        if let onProceed = onProceed {
            onProceed()
        } else {
            let room = roomOptions[selectedRoomIndex]
            triggerAlert("Cleaning: \(room.bedrooms), \(room.kitchen)\nRequired Person: +\(requiredPersonCount)\nWorking Hour: \(workingHoursCount) hrs")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyCleaningServiceView()
}
