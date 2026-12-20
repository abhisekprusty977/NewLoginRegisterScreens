//
//  ShiftyCleaningOrderConfirmationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI
import MapKit
import CoreLocation

// MARK: - Cleaning Order Feature Row Model
struct ShiftyCleaningOrderFeature: Identifiable {
    let id = UUID()
    let emoji: String
    let badgeBackground: Color
    let title: String
    let subtitle: String
    let rateText: String
}

// MARK: - Main View
struct ShiftyCleaningOrderConfirmationView: View {
    @Environment(\.dismiss) private var dismiss

    // Reuse managers from ScreenThirtySeven.swift
    @StateObject private var locationManager = ShiftyLocationManager()
    @StateObject private var searchManager = ShiftyPlaceSearchManager()

    // Callback to proceed to Payment / Order Placed
    var onConfirm: ((String, CLLocationCoordinate2D, ShiftyPaymentMethod, Int) -> Void)?

    // Editable Location & Map State (pre-filled verbatim from Order Details.pdf)
    @State private var selectedAddress: String = "4958 Bassel Street, District of Columbia.."
    @State private var selectedCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 38.9072, longitude: -77.0369)
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 38.9072, longitude: -77.0369),
            span: MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
        )
    )
    @State private var isProgrammaticMove: Bool = false
    @FocusState private var isAddressFocused: Bool

    // Promo Code State (matched verbatim to Order Details.pdf)
    @State private var appliedPromoCode: String? = "A9CCXJP"
    @State private var promoInputText: String = ""
    @State private var promoDiscount: Int = 10

    // Payment & Alert State
    @State private var selectedPayment: ShiftyPaymentMethod = .online
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let geocoder = CLGeocoder()

    // Color Palette matched strictly to Order Details.pdf & Shifty Cleaning Theme
    private let cleaningGreen = Color(red: 0.25, green: 0.72, blue: 0.36)
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let promoBlueBg = Color(red: 0.82, green: 0.89, blue: 1.00)
    private let promoBlueText = Color(red: 0.12, green: 0.42, blue: 0.88)
    private let borderGray = Color.gray.opacity(0.18)

    // Feature Rows matched verbatim to Order Details.pdf
    private let featureItems: [ShiftyCleaningOrderFeature] = [
        ShiftyCleaningOrderFeature(
            emoji: "🏠",
            badgeBackground: Color(red: 0.91, green: 0.96, blue: 0.99),
            title: "3 Bedrooms, 1 Kitchen",
            subtitle: "+$5 for baby room",
            rateText: "$10/hr"
        ),
        ShiftyCleaningOrderFeature(
            emoji: "👷",
            badgeBackground: Color(red: 0.99, green: 0.93, blue: 0.98),
            title: "2 Cleaner",
            subtitle: "+$5 for additional",
            rateText: "$5/hr"
        )
    ]

    // Computed total matching prototype ($15 with promo applied, $25 without)
    private var totalAmount: Int {
        let basePrototypeTotal = 15
        return appliedPromoCode != nil ? basePrototypeTotal : basePrototypeTotal + promoDiscount
    }

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Header Section
                headerSection

                // 2. Rounded Light-Gray Canvas containing Cards
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 18) {
                            // Top Card: Embedded Map Preview + Editable Address with Autocomplete
                            mapAndAddressCard

                            // Middle Card: Order Details Breakdown
                            orderDetailsCard

                            // Bottom Row: Online Payment / Cash Cards
                            paymentCardsRow

                            // Full-Width Green Confirm Button
                            Button {
                                handleConfirmOrder()
                            } label: {
                                Text("Confirm ($\(totalAmount))")
                                    .font(.system(size: 16.5, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(cleaningGreen)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .shadow(color: cleaningGreen.opacity(0.24), radius: 8, x: 0, y: 4)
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

            Text("Confirmation")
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

    // MARK: - 2. Top Card: Embedded Map Preview + Address Search
    private var mapAndAddressCard: some View {
        VStack(spacing: 0) {
            // Embedded Interactive Map with Green Pin & GPS Target Button
            ZStack(alignment: .bottomTrailing) {
                Map(position: $cameraPosition) {
                    UserAnnotation()

                    Annotation("", coordinate: selectedCoordinate, anchor: .bottom) {
                        greenPinMarker
                    }
                }
                .mapStyle(.standard(elevation: .flat, emphasis: .muted))
                .frame(height: 148)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .onMapCameraChange(frequency: .onEnd) { context in
                    if isProgrammaticMove {
                        isProgrammaticMove = false
                        return
                    }
                    if !isAddressFocused {
                        selectedCoordinate = context.region.center
                        reverseGeocode(coordinate: context.region.center)
                    }
                }

                // Current Location GPS Button inside map preview
                Button {
                    isAddressFocused = false
                    searchManager.clearSuggestions()
                    locationManager.requestLocation()
                    if let coord = locationManager.userCoordinate {
                        selectedCoordinate = coord
                        moveCamera(to: coord, zoomSpan: 0.015)
                        reverseGeocode(coordinate: coord)
                    }
                } label: {
                    Image(systemName: "scope")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(darkBarColor)
                        .frame(width: 36, height: 36)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.14), radius: 6, x: 0, y: 2)
                }
                .buttonStyle(.plain)
                .padding(10)
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)

            // Editable Location Row (Green Star Circle + Address TextField)
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(cleaningGreen)
                        .frame(width: 24, height: 24)
                    Image(systemName: "star.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                }

                TextField("Search location...", text: $selectedAddress)
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(.primary)
                    .focused($isAddressFocused)
                    .autocorrectionDisabled(true)
                    .submitLabel(.search)
                    .onChange(of: selectedAddress) { _, newValue in
                        if isAddressFocused {
                            searchManager.updateQuery(newValue, forPickup: false)
                        }
                    }
                    .onSubmit {
                        searchDirectAddress(selectedAddress)
                    }

                if isAddressFocused && !selectedAddress.isEmpty {
                    Button {
                        selectedAddress = ""
                        searchManager.clearSuggestions()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(.gray)
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)

            // Live Autocomplete Hints Dropdown
            if !searchManager.suggestions.isEmpty {
                Divider()
                    .background(Color.gray.opacity(0.12))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(searchManager.suggestions, id: \.self) { suggestion in
                            Button {
                                selectSuggestion(suggestion)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "mappin.circle.fill")
                                        .font(.system(size: 17))
                                        .foregroundColor(cleaningGreen)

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
                                .padding(.horizontal, 16)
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
                }
                .frame(maxHeight: 160)
                .padding(.bottom, 6)
            }
        }
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.03), radius: 10, x: 0, y: 4)
    }

    private var greenPinMarker: some View {
        ZStack {
            MapPinTeardropShape()
                .fill(Color.white)
                .frame(width: 40, height: 48)
                .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 4)

            MapPinTeardropShape()
                .fill(cleaningGreen)
                .frame(width: 31, height: 37)
                .offset(y: -1)

            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
                .offset(y: -5)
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

            // 2 Pastel Feature Rows (3 Bedrooms, 1 Kitchen / 2 Cleaner)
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

                            Text(item.rateText)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(cleaningGreen)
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

            // Working Hour (2 Hours) Row
            HStack {
                HStack(spacing: 6) {
                    Text("Working Hour")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.primary)

                    Text("(2 Hours)")
                        .font(.system(size: 11.5))
                        .foregroundColor(.gray.opacity(0.65))
                }

                Spacer()

                Text("$10")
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

                    Text("$0")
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
                    .foregroundColor(cleaningGreen)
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

                        Group {
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(cleaningGreen)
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
    private func searchDirectAddress(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        isAddressFocused = false
        searchManager.clearSuggestions()

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed
        let search = MKLocalSearch(request: request)
        search.start { response, _ in
            guard let item = response?.mapItems.first else { return }
            let coord = item.placemark.coordinate
            let title = item.placemark.title ?? trimmed
            let span = item.placemark.thoroughfare == nil ? 0.08 : 0.015

            DispatchQueue.main.async {
                selectedAddress = title
                selectedCoordinate = coord
                moveCamera(to: coord, zoomSpan: span)
            }
        }
    }

    private func selectSuggestion(_ suggestion: MKLocalSearchCompletion) {
        isAddressFocused = false
        searchManager.clearSuggestions()

        searchManager.resolveCoordinate(for: suggestion) { coordinate, fullName in
            DispatchQueue.main.async {
                selectedAddress = fullName
                if let coord = coordinate {
                    selectedCoordinate = coord
                    moveCamera(to: coord, zoomSpan: 0.05)
                }
            }
        }
    }

    private func moveCamera(to coordinate: CLLocationCoordinate2D, zoomSpan: Double = 0.015) {
        isProgrammaticMove = true
        withAnimation(.easeInOut(duration: 0.45)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(latitudeDelta: zoomSpan, longitudeDelta: zoomSpan)
                )
            )
        }
    }

    private func reverseGeocode(coordinate: CLLocationCoordinate2D) {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        geocoder.cancelGeocode()
        geocoder.reverseGeocodeLocation(location) { placemarks, _ in
            guard let placemark = placemarks?.first else { return }
            let street = [placemark.subThoroughfare, placemark.thoroughfare]
                .compactMap { $0 }
                .joined(separator: " ")
            let parts = [street.isEmpty ? nil : street, placemark.locality, placemark.administrativeArea]
                .compactMap { $0 }

            DispatchQueue.main.async {
                if !parts.isEmpty {
                    selectedAddress = parts.joined(separator: ", ")
                }
            }
        }
    }

    private func handleConfirmOrder() {
        if let onConfirm = onConfirm {
            onConfirm(selectedAddress, selectedCoordinate, selectedPayment, totalAmount)
        } else {
            triggerAlert("Cleaning order confirmed!\nPayment: \(selectedPayment.rawValue)\nTotal: $\(totalAmount)\nAddress: \(selectedAddress)")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyCleaningOrderConfirmationView()
}
