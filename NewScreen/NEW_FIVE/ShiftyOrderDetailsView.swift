//
//  ShiftyOrderDetailsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

//
//  ScreenThirtyNine.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI
import MapKit
import CoreLocation

// MARK: - Payment Method Enum
enum ShiftyPaymentMethod: String, CaseIterable {
    case online = "Online Payment"
    case cash = "Cash"

    var icon: String {
        switch self {
        case .online: return "creditcard.fill"
        case .cash: return "wallet.pass.fill"
        }
    }
}

// MARK: - Order Feature Row Model
struct ShiftyOrderFeatureItem: Identifiable {
    let id = UUID()
    let emoji: String
    let badgeBackground: Color
    let title: String
    let subtitle: String
    let price: Int
}

// MARK: - Main View
struct ShiftyOrderDetailsView: View {
    @Environment(\.dismiss) private var dismiss

    // Reuse managers from ScreenThirtySeven.swift
    @StateObject private var locationManager = ShiftyLocationManager()
    @StateObject private var searchManager = ShiftyPlaceSearchManager()

    // Editable Route Addresses (matched verbatim to screenshot)
    @State private var pickupAddress: String = "2045 Lodgeville Street, Eagan"
    @State private var destinationAddress: String = "3329 Joyce Stree, PA, USA"
    @State private var pickupCoordinate: CLLocationCoordinate2D? = CLLocationCoordinate2D(latitude: 44.8080, longitude: -93.1710)
    @State private var destinationCoordinate: CLLocationCoordinate2D? = CLLocationCoordinate2D(latitude: 44.8025, longitude: -93.1620)
    @State private var distanceBadgeText: String = "847m"
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 44.8052, longitude: -93.1665),
            span: MKCoordinateSpan(latitudeDelta: 0.018, longitudeDelta: 0.018)
        )
    )

    // Reliable focus tracking so autocomplete hints appear immediately while typing
    @FocusState private var focusedField: AddressField?
    enum AddressField {
        case pickup
        case destination
    }

    // Promo Code State
    @State private var appliedPromoCode: String? = "A9CCXJP"
    @State private var promoInputText: String = ""
    @State private var promoDiscount: Int = 20

    // Payment & Alert State
    @State private var selectedPayment: ShiftyPaymentMethod = .online
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched strictly to Screenshot
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let successGreen = Color(red: 0.27, green: 0.77, blue: 0.41)
    private let pinYellow = Color(red: 1.00, green: 0.84, blue: 0.00)
    private let homePinBlue = Color(red: 0.56, green: 0.82, blue: 0.99)
    private let promoBlueBg = Color(red: 0.82, green: 0.89, blue: 1.00)
    private let promoBlueText = Color(red: 0.12, green: 0.42, blue: 0.88)

    // 3 Feature Rows matched verbatim to Screenshot
    private let featureItems: [ShiftyOrderFeatureItem] = [
        ShiftyOrderFeatureItem(
            emoji: "🏠",
            badgeBackground: Color(red: 0.91, green: 0.96, blue: 0.99),
            title: "3 Bedrooms, 1 Kitchen",
            subtitle: "+$5 for baby room",
            price: 22
        ),
        ShiftyOrderFeatureItem(
            emoji: "🛋️",
            badgeBackground: Color(red: 0.98, green: 0.92, blue: 0.97),
            title: "8 Furniture, 6 Boxes",
            subtitle: "+$5 for additional box",
            price: 30
        ),
        ShiftyOrderFeatureItem(
            emoji: "👷",
            badgeBackground: Color(red: 0.99, green: 0.93, blue: 0.98),
            title: "3 Worker, 1 Electrician",
            subtitle: "+$5 for additional person",
            price: 15
        )
    ]

    // Computed total matching prototype ($56 with promo applied)
    private var totalAmount: Int {
        let basePrototypeTotal = 56
        return appliedPromoCode != nil ? basePrototypeTotal : basePrototypeTotal + promoDiscount
    }

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Header
                headerSection

                // 2. Rounded Light-Gray Canvas containing Cards
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 18) {
                            // Top Card: Map Preview + Editable Addresses
                            mapAndAddressCard

                            // Middle Card: Order Details Breakdown
                            orderDetailsCard

                            // Bottom Row: Online Payment / Cash Cards
                            paymentCardsRow

                            // Confirm Button
                            Button {
                                handleConfirmOrder()
                            } label: {
                                Text("Confirm ($\(totalAmount))")
                                    .font(.system(size: 16.5, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(accentOrange)
                                    .cornerRadius(16)
                                    .shadow(color: accentOrange.opacity(0.28), radius: 8, x: 0, y: 4)
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 4)
                            .padding(.bottom, 28)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                    }
                }
                .background(sheetBackground)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            locationManager.requestLocation()
        }
        .alert("Order Confirmation", isPresented: $showAlert) {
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

            Text("Order Details")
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
        .padding(.bottom, 16)
        .background(darkBarColor)
    }

    // MARK: - 2. Top Card: Embedded Map Preview + Address Rows
    private var mapAndAddressCard: some View {
        VStack(spacing: 0) {
            // Embedded Interactive Map with Yellow Pin, Blue Home Pin & "847m" Pill
            ZStack(alignment: .topTrailing) {
                Map(position: $cameraPosition) {
                    if let pickup = pickupCoordinate {
                        Annotation("Pickup", coordinate: pickup) {
                            yellowPinMarker
                        }
                    }
                    if let drop = destinationCoordinate {
                        Annotation("Drop", coordinate: drop) {
                            blueHomePinMarker
                        }
                    }
                }
                .mapStyle(.standard(elevation: .flat, emphasis: .muted))
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 10)
                .padding(.top, 10)

                // Floating "847m" Capsule Badge
                Text(distanceBadgeText)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(.primary)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.10), radius: 8, x: 0, y: 3)
                    .padding(.top, 22)
                    .padding(.trailing, 22)
            }

            // Address Rows with Green Dotted Connector
            HStack(alignment: .center, spacing: 14) {
                VStack(spacing: 3) {
                    // Black ring with white center dot
                    ZStack {
                        Circle()
                            .fill(darkBarColor)
                            .frame(width: 22, height: 22)
                        Circle()
                            .fill(Color.white)
                            .frame(width: 8, height: 8)
                    }

                    // Green dotted line
                    VStack(spacing: 3.5) {
                        ForEach(0..<4, id: \.self) { _ in
                            Circle()
                                .fill(successGreen)
                                .frame(width: 3, height: 3)
                        }
                    }

                    // Green circle with white star
                    ZStack {
                        Circle()
                            .fill(successGreen)
                            .frame(width: 22, height: 22)
                        Image(systemName: "star.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }

                VStack(spacing: 12) {
                    HStack {
                        TextField("Pickup address", text: $pickupAddress)
                            .font(.system(size: 14.5, weight: .medium))
                            .foregroundColor(.primary)
                            .focused($focusedField, equals: .pickup)
                            .autocorrectionDisabled(true)
                            .submitLabel(.search)
                            .onChange(of: pickupAddress) { _, newValue in
                                if focusedField == .pickup {
                                    searchManager.updateQuery(newValue, forPickup: true)
                                }
                            }

                        if focusedField == .pickup && !pickupAddress.isEmpty {
                            Button {
                                pickupAddress = ""
                                searchManager.clearSuggestions()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.gray)
                                    .frame(width: 24, height: 24)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Divider()
                        .background(Color.gray.opacity(0.15))

                    HStack {
                        TextField("Destination address", text: $destinationAddress)
                            .font(.system(size: 14.5, weight: .medium))
                            .foregroundColor(.primary)
                            .focused($focusedField, equals: .destination)
                            .autocorrectionDisabled(true)
                            .submitLabel(.search)
                            .onChange(of: destinationAddress) { _, newValue in
                                if focusedField == .destination {
                                    searchManager.updateQuery(newValue, forPickup: false)
                                }
                            }

                        if focusedField == .destination && !destinationAddress.isEmpty {
                            Button {
                                destinationAddress = ""
                                searchManager.clearSuggestions()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.gray)
                                    .frame(width: 24, height: 24)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 18)

            // Live Autocomplete Suggestions Dropdown
            if !searchManager.suggestions.isEmpty {
                Divider()
                    .background(Color.gray.opacity(0.12))

                VStack(spacing: 0) {
                    ForEach(searchManager.suggestions, id: \.self) { suggestion in
                        Button {
                            selectSuggestion(suggestion)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.system(size: 17))
                                    .foregroundColor(accentOrange)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(suggestion.title)
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundColor(.primary)
                                        .lineLimit(1)

                                    if !suggestion.subtitle.isEmpty {
                                        Text(suggestion.subtitle)
                                            .font(.system(size: 11.5))
                                            .foregroundColor(.gray)
                                            .lineLimit(1)
                                    }
                                }

                                Spacer()
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if suggestion != searchManager.suggestions.last {
                            Divider()
                                .padding(.leading, 46)
                        }
                    }
                }
                .padding(.bottom, 6)
            }
        }
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.03), radius: 10, x: 0, y: 4)
    }

    private var yellowPinMarker: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 34, height: 34)
                .shadow(color: .black.opacity(0.16), radius: 5, x: 0, y: 2)
            Circle()
                .fill(pinYellow)
                .frame(width: 26, height: 26)
            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
        }
    }

    private var blueHomePinMarker: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 32, height: 32)
                .shadow(color: .black.opacity(0.14), radius: 5, x: 0, y: 2)
            Circle()
                .fill(homePinBlue)
                .frame(width: 24, height: 24)
            Image(systemName: "house.fill")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)
        }
    }

    // MARK: - 3. Middle Card: Order Details Breakdown
    private var orderDetailsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Card Header: "Order Details" + Edit Icon
            HStack {
                Text("Order Details")
                    .font(.system(size: 15.5, weight: .bold))
                    .foregroundColor(.primary)

                Spacer()

                Button {
                    triggerAlert("Edit order details tapped")
                } label: {
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)

            Divider()
                .background(Color.gray.opacity(0.12))

            // 3 Pastel Feature Rows
            ForEach(Array(featureItems.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(item.badgeBackground)
                            .frame(width: 68, height: 68)

                        Text(item.emoji)
                            .font(.system(size: 32))
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(item.title)
                            .font(.system(size: 16.5, weight: .bold))
                            .foregroundColor(.primary)

                        HStack {
                            Text(item.subtitle)
                                .font(.system(size: 12.5))
                                .foregroundColor(.gray.opacity(0.7))

                            Spacer()

                            Text("$\(item.price)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(accentOrange)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 18)

                if index < featureItems.count - 1 {
                    Divider()
                        .background(Color.gray.opacity(0.12))
                }
            }

            Divider()
                .background(Color.gray.opacity(0.12))

            // Vehicle (Mini Truck) Row
            HStack {
                Text("Vehcile (Mini Truck)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.primary)

                Spacer()

                Text("$20")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray.opacity(0.75))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)

            Divider()
                .background(Color.gray.opacity(0.12))

            // Service Charge + Promo Code
            VStack(spacing: 16) {
                HStack {
                    Text("Service Charge")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.primary)

                    Spacer()

                    Text("$2")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.gray.opacity(0.75))
                }

                HStack {
                    Text("Promo Code")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.primary)

                    if let code = appliedPromoCode {
                        HStack(spacing: 8) {
                            Text(code)
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundColor(promoBlueText)

                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    appliedPromoCode = nil
                                }
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 10.5, weight: .bold))
                                    .foregroundColor(promoBlueText)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(promoBlueBg)
                        .cornerRadius(8)
                        .padding(.leading, 8)

                        Spacer()

                        Text("-$\(promoDiscount)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray.opacity(0.75))
                    } else {
                        Spacer()

                        HStack(spacing: 8) {
                            TextField("Code", text: $promoInputText)
                                .font(.system(size: 13))
                                .textInputAutocapitalization(.characters)
                                .frame(width: 82)
                                .padding(.horizontal, 10)
                                .frame(height: 32)
                                .background(sheetBackground)
                                .cornerRadius(8)

                            Button {
                                let trimmed = promoInputText.trimmingCharacters(in: .whitespacesAndNewlines)
                                if !trimmed.isEmpty {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        appliedPromoCode = trimmed.uppercased()
                                        promoInputText = ""
                                    }
                                }
                            } label: {
                                Text("Apply")
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .frame(height: 32)
                                    .background(darkBarColor)
                                    .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)

            Divider()
                .background(Color.gray.opacity(0.12))
                .padding(.horizontal, 20)

            // Total (Estimated Cost) Row
            HStack(alignment: .firstTextBaseline) {
                HStack(spacing: 6) {
                    Text("Total")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.primary)

                    Text("(Estimated Cost)")
                        .font(.system(size: 11))
                        .foregroundColor(.gray.opacity(0.65))
                }

                Spacer()

                Text("$\(totalAmount)")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(accentOrange)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
        }
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.03), radius: 10, x: 0, y: 4)
    }

    // MARK: - 4. Side-by-Side Payment Method Cards
    private var paymentCardsRow: some View {
        HStack(spacing: 16) {
            ForEach(ShiftyPaymentMethod.allCases, id: \.self) { method in
                let isSelected = selectedPayment == method

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedPayment = method
                    }
                } label: {
                    ZStack(alignment: .topTrailing) {
                        VStack(spacing: 10) {
                            Image(systemName: method.icon)
                                .font(.system(size: 26, weight: .medium))
                                .foregroundColor(isSelected ? darkBarColor : Color.gray.opacity(0.35))

                            Text(method.rawValue)
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(isSelected ? .primary : Color.gray.opacity(0.45))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 114)
                        .background(Color.white)
                        .cornerRadius(22)
                        .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 3)

                        // Top-right Checkmark / Empty Ring
                        Group {
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(accentOrange)
                            } else {
                                Circle()
                                    .stroke(Color.gray.opacity(0.28), lineWidth: 1.5)
                                    .frame(width: 21, height: 21)
                            }
                        }
                        .padding(14)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Search & Map Helpers
    private func selectSuggestion(_ suggestion: MKLocalSearchCompletion) {
        let isPickup = searchManager.isSearchingPickup
        focusedField = nil
        searchManager.clearSuggestions()

        searchManager.resolveCoordinate(for: suggestion) { coordinate, fullName in
            DispatchQueue.main.async {
                if isPickup {
                    pickupAddress = fullName
                    pickupCoordinate = coordinate
                } else {
                    destinationAddress = fullName
                    destinationCoordinate = coordinate
                }
                updateMapAndDistance()
            }
        }
    }

    private func updateMapAndDistance() {
        guard let start = pickupCoordinate, let end = destinationCoordinate else { return }

        let loc1 = CLLocation(latitude: start.latitude, longitude: start.longitude)
        let loc2 = CLLocation(latitude: end.latitude, longitude: end.longitude)
        let meters = loc1.distance(from: loc2)

        distanceBadgeText = meters < 1000
            ? "\(Int(meters))m"
            : String(format: "%.1f km", meters / 1000.0)

        let centerLat = (start.latitude + end.latitude) / 2
        let centerLon = (start.longitude + end.longitude) / 2
        let latDelta = max(abs(start.latitude - end.latitude) * 2.2, 0.015)
        let lonDelta = max(abs(start.longitude - end.longitude) * 2.2, 0.015)

        withAnimation(.easeInOut(duration: 0.45)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
                    span: MKCoordinateSpan(latitudeDelta: latDelta, longitudeDelta: lonDelta)
                )
            )
        }
    }

    private func handleConfirmOrder() {
        triggerAlert("Order confirmed!\nPayment: \(selectedPayment.rawValue)\nTotal: $\(totalAmount)\nFrom: \(pickupAddress)\nTo: \(destinationAddress)")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyOrderDetailsView()
}
