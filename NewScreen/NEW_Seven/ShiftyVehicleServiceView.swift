//
//  ShiftyVehicleServiceView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI

// MARK: - Vehicle Promo Banner Model
struct ShiftyVehiclePromoBanner: Identifiable {
    let id = UUID()
    let badgeIcon: String
    let badgeText: String
    let discountTitle: String
    let subtitle: String
    let backgroundColors: [Color]
    let imageName: String
}

// MARK: - Vehicle Option Model
struct ShiftyVehicleCardOption: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String // Optional asset in Assets.xcassets
    let fallbackSystemIcon: String
    var isCustomOrder: Bool = false
}

// MARK: - Main View
struct ShiftyVehicleServiceView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to proceed to Location / Schedule screen
    var onProceed: ((ShiftyVehicleCardOption) -> Void)?

    // Interactive State (matched verbatim to Vehicle.pdf)
    @State private var selectedVehicleIndex: Int = 0
    @State private var showCustomOrderSheet: Bool = false
    @State private var customTons: String = "8"
    @State private var customFeet: String = "20"
    @State private var customNotes: String = ""

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Promo Banners matched verbatim to Vehicle.pdf
    private let promoBanners: [ShiftyVehiclePromoBanner] = [
        ShiftyVehiclePromoBanner(
            badgeIcon: "tag.fill",
            badgeText: "Limited Offer",
            discountTitle: "20% OFF",
            subtitle: "On Vehicle Service",
            backgroundColors: [
                Color(red: 1.00, green: 0.44, blue: 0.14),
                Color(red: 0.90, green: 0.30, blue: 0.08)
            ],
            imageName: "vehicle_promo_orange"
        ),
        ShiftyVehiclePromoBanner(
            badgeIcon: "star.fill",
            badgeText: "New User",
            discountTitle: "10% OFF",
            subtitle: "Online Payment",
            backgroundColors: [
                Color(red: 0.34, green: 0.67, blue: 0.96),
                Color(red: 0.20, green: 0.54, blue: 0.88)
            ],
            imageName: "vehicle_promo_blue"
        )
    ]

    // 2x2 Vehicle Options matched verbatim to Vehicle.pdf
    @State private var vehicleOptions: [ShiftyVehicleCardOption] = [
        ShiftyVehicleCardOption(
            title: "Mini Truck",
            subtitle: "~1.8 Ton, 9 Feet",
            imageName: "mini_truck",
            fallbackSystemIcon: "box.truck.fill"
        ),
        ShiftyVehicleCardOption(
            title: "Pickup",
            subtitle: "~1.2 Ton, 7 Feet",
            imageName: "pickup_truck",
            fallbackSystemIcon: "truck.pickup.side.fill"
        ),
        ShiftyVehicleCardOption(
            title: "Large Truck",
            subtitle: "~ 5 Ton, 14 Feet",
            imageName: "large_truck",
            fallbackSystemIcon: "box.truck.fill"
        ),
        ShiftyVehicleCardOption(
            title: "Custom Order",
            subtitle: "+8 Ton, 20 Feet",
            imageName: "",
            fallbackSystemIcon: "plus",
            isCustomOrder: true
        )
    ]

    private let gridColumns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    // Color Palette matched to Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let softGrayBg = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let cardBorderGray = Color.gray.opacity(0.20)
    private let dividerGray = Color.gray.opacity(0.28)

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
                        VStack(alignment: .leading, spacing: 20) {
                            // Title Row: Orange Truck Icon + "Vehicle" & Subtitle
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(alignment: .center, spacing: 12) {
                                    Group {
                                        if UIImage(named: "vehicle_icon_orange") != nil {
                                            Image("vehicle_icon_orange")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 30, height: 30)
                                        } else {
                                            Image(systemName: "box.truck.fill")
                                                .font(.system(size: 24, weight: .semibold))
                                                .foregroundColor(accentOrange)
                                        }
                                    }
                                    .shadow(color: accentOrange.opacity(0.28), radius: 8, x: 0, y: 4)

                                    Text("Vehicle")
                                        .font(.system(size: 25, weight: .bold))
                                        .foregroundColor(darkBarColor)
                                }

                                Text("Choose vehicle type as your need, we’ll\ncalculate the cost for you.")
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(Color.gray.opacity(0.85))
                                    .lineSpacing(3.5)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 24)

                            // Horizontal Promo Banners Carousel
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(promoBanners) { banner in
                                        promoBannerCard(banner)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }

                            // 2x2 Vehicle Selection Grid (Mini Truck, Pickup, Large Truck, Custom Order)
                            LazyVGrid(columns: gridColumns, spacing: 16) {
                                ForEach(Array(vehicleOptions.enumerated()), id: \.element.id) { index, vehicle in
                                    let isSelected = selectedVehicleIndex == index

                                    Button {
                                        if vehicle.isCustomOrder {
                                            selectedVehicleIndex = index
                                            showCustomOrderSheet = true
                                        } else {
                                            withAnimation(.easeInOut(duration: 0.18)) {
                                                selectedVehicleIndex = index
                                            }
                                        }
                                    } label: {
                                        vehicleCard(vehicle: vehicle, isSelected: isSelected)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 4)
                            .padding(.bottom, 16)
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
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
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
        .sheet(isPresented: $showCustomOrderSheet) {
            customOrderSheetView
                .presentationDetents([.height(340)])
                .presentationCornerRadius(24)
        }
        .alert("Vehicle Service", isPresented: $showAlert) {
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

            Text("Vehicle Service")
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

    // MARK: - 2. Promo Banner Card
    private func promoBannerCard(_ banner: ShiftyVehiclePromoBanner) -> some View {
        ZStack(alignment: .trailing) {
            LinearGradient(
                colors: banner.backgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 140, height: 140)
                .offset(x: 24, y: 20)

            if UIImage(named: banner.imageName) != nil {
                Image(banner.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 140)
                    .padding(.trailing, 4)
            } else {
                Image(systemName: "box.truck.fill")
                    .font(.system(size: 58, weight: .light))
                    .foregroundColor(.white.opacity(0.22))
                    .padding(.trailing, 18)
            }

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)

                    Text("Shifty")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                }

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

                Text(banner.discountTitle)
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundColor(.white)

                Text(banner.subtitle)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.92))
            }
            .padding(.leading, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 304, height: 154)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: banner.backgroundColors.first?.opacity(0.22) ?? .clear, radius: 10, x: 0, y: 5)
    }

    // MARK: - 3. Vehicle Card (Matches Large Truck & Custom Order Screenshot Verbatim)
    private func vehicleCard(vehicle: ShiftyVehicleCardOption, isSelected: Bool) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 10)

            if vehicle.isCustomOrder {
                // Soft rounded square with centered orange "+" matching screenshot
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(softGrayBg)
                        .frame(width: 68, height: 68)

                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(accentOrange)
                }
                .frame(height: 86)
            } else {
                // Truck image / SF Symbol with subtle baseline divider below
                VStack(spacing: 10) {
                    if UIImage(named: vehicle.imageName) != nil {
                        Image(vehicle.imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 76)
                    } else {
                        Image(systemName: vehicle.fallbackSystemIcon)
                            .font(.system(size: 46, weight: .medium))
                            .foregroundColor(darkBarColor.opacity(0.85))
                            .frame(height: 76)
                    }

                    Rectangle()
                        .fill(dividerGray)
                        .frame(height: 1)
                        .padding(.horizontal, 14)
                }
                .frame(height: 86)
            }

            Spacer(minLength: 12)

            // Title & Capacity Subtitle
            VStack(spacing: 5) {
                Text(vehicle.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(darkBarColor)
                    .lineLimit(1)

                Text(vehicle.subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.gray.opacity(0.55))
                    .lineLimit(1)
            }
            .padding(.bottom, 18)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 184)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(isSelected ? accentOrange : cardBorderGray, lineWidth: isSelected ? 2 : 1.2)
        )
        .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 3)
    }

    // MARK: - 4. Custom Order Sheet
    private var customOrderSheetView: some View {
        VStack(spacing: 16) {
            Text("Custom Vehicle Order")
                .font(.system(size: 18, weight: .bold))
                .padding(.top, 20)

            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Capacity (Ton)")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(.gray)

                    TextField("8", text: $customTons)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 15, weight: .semibold))
                        .padding(.horizontal, 14)
                        .frame(height: 46)
                        .background(softGrayBg)
                        .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Length (Feet)")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(.gray)

                    TextField("20", text: $customFeet)
                        .keyboardType(.numberPad)
                        .font(.system(size: 15, weight: .semibold))
                        .padding(.horizontal, 14)
                        .frame(height: 46)
                        .background(softGrayBg)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal, 20)

            TextField("Optional notes (e.g. refrigerated, crane)", text: $customNotes)
                .font(.system(size: 14.5))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(softGrayBg)
                .cornerRadius(12)
                .padding(.horizontal, 20)

            Button {
                let tonText = customTons.trimmingCharacters(in: .whitespacesAndNewlines)
                let feetText = customFeet.trimmingCharacters(in: .whitespacesAndNewlines)
                if let customIndex = vehicleOptions.firstIndex(where: { $0.isCustomOrder }) {
                    vehicleOptions[customIndex] = ShiftyVehicleCardOption(
                        title: "Custom Order",
                        subtitle: "+\(tonText.isEmpty ? "8" : tonText) Ton, \(feetText.isEmpty ? "20" : feetText) Feet",
                        imageName: "",
                        fallbackSystemIcon: "plus",
                        isCustomOrder: true
                    )
                    selectedVehicleIndex = customIndex
                }
                showCustomOrderSheet = false
            } label: {
                Text("Save Custom Order")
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
        let selected = vehicleOptions[selectedVehicleIndex]
        if let onProceed = onProceed {
            onProceed(selected)
        } else {
            triggerAlert("Selected Vehicle: \(selected.title)\nCapacity: \(selected.subtitle)")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyVehicleServiceView()
}
