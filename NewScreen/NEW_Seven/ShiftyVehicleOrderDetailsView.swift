//
//  ShiftyVehicleOrderDetailsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI
import MapKit
import CoreLocation

// MARK: - Active Address Field Enum
private enum VehicleOrderAddressField {
    case loading
    case unloading
}

// MARK: - Main View
struct ShiftyVehicleOrderDetailsView: View {
    @Environment(\.dismiss) private var dismiss

    // Reuse managers from ScreenThirtySeven.swift
    @StateObject private var locationManager = ShiftyLocationManager()
    @StateObject private var searchManager = ShiftyPlaceSearchManager()

    // Callback to proceed to Order Placed / Payment
    var onConfirm: ((String, CLLocationCoordinate2D, String, CLLocationCoordinate2D, ShiftyPaymentMethod, Int) -> Void)?

    // Editable Pickup & Drop Locations (matched verbatim to Order Details-2.pdf)
    @State private var loadingAddress: String = "2045 Lodgeville Street, Eagan"
    @State private var loadingCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 44.8041, longitude: -93.1669)

    @State private var unloadingAddress: String = "3329 Joyce Stree, PA, USA"
    @State private var unloadingCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 44.8125, longitude: -93.1550)

    @State private var vehicleCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 44.8095, longitude: -93.1585)
    @State private var distanceBadgeText: String = "1.2km"

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 44.8080, longitude: -93.1610),
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
    )
    @State private var isProgrammaticMove: Bool = false

    @FocusState private var activeField: VehicleOrderAddressField?

    // Promo Code State (matched verbatim to Order Details-2.pdf)
    @State private var appliedPromoCode: String? = "A9CCXJP"
    @State private var promoInputText: String = ""
    @State private var promoDiscount: Int = 20

    // Pricing State (matched verbatim to Order Details-2.pdf)
    private let vehicleBasePrice: Int = 22
    private let workerPrice: Int = 20
    private let serviceCharge: Int = 2
    private let workerCount: Int = 2
    private let buttonConfirmText: String = "Confirm ($15)"

    // Payment & Alert State
    @State private var selectedPayment: ShiftyPaymentMethod = .online
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let geocoder = CLGeocoder()

    // Color Palette matched strictly to Order Details-2.pdf & Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let starGreen = Color(red: 0.25, green: 0.72, blue: 0.36)
    private let purpleBadge = Color(red: 0.46, green: 0.26, blue: 0.88)
    private let pastelPurpleBg = Color(red: 0.94, green: 0.88, blue: 1.00)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let promoBlueBg = Color(red: 0.82, green: 0.89, blue: 1.00)
    private let promoBlueText = Color(red: 0.12, green: 0.42, blue: 0.88)
    private let borderGray = Color.gray.opacity(0.18)

    private var displayedTotal: Int {
        let prototypeTotal = 56
        return appliedPromoCode != nil ? prototypeTotal : prototypeTotal + promoDiscount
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
                            // Top Card: Embedded Map Preview + Loading / Unloading Inputs
                            mapAndLocationsCard

                            // Middle Card: Order Details Breakdown
                            orderDetailsCard

                            // Bottom Row: Online Payment / Cash Cards
                            paymentCardsRow

                            // Full-Width Orange Confirm Button
                            Button {
                                handleConfirmOrder()
                            } label: {
                                Text(buttonConfirmText)
                                    .font(.system(size: 16.5, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(accentOrange)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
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
            updateDistanceBadge()
        }
        .alert("Order Details", isPresented: $showAlert) {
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

    // MARK: - 2. Top Card: Embedded Map Preview + Loading/Unloading Fields
    private var mapAndLocationsCard: some View {
        VStack(spacing: 0) {
            // Embedded Map with Orange Pin, Purple Vehicle Icon, "1.2km" Badge & GPS Button
            ZStack {
                Map(position: $cameraPosition) {
                    UserAnnotation()

                    // Pickup / Loading Orange Teardrop Pin
                    Annotation("", coordinate: loadingCoordinate, anchor: .bottom) {
                        orangePinMarker
                    }

                    // Vehicle Purple Circle Marker
                    Annotation("", coordinate: vehicleCoordinate, anchor: .center) {
                        purpleVehicleMarker
                    }
                }
                .mapStyle(.standard(elevation: .flat, emphasis: .muted))
                .frame(height: 158)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .onMapCameraChange(frequency: .onEnd) { context in
                    if isProgrammaticMove {
                        isProgrammaticMove = false
                        return
                    }
                    if activeField == nil {
                        loadingCoordinate = context.region.center
                        reverseGeocode(coordinate: context.region.center, forLoading: true)
                        updateDistanceBadge()
                    }
                }

                // Floating "1.2km" Distance Badge (Top-Right)
                VStack {
                    HStack {
                        Spacer()
                        Text(distanceBadgeText)
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundColor(darkBarColor)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.white)
                            .clipShape(Capsule())
                            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 3)
                    }
                    Spacer()
                }
                .padding(10)

                // Floating Current Location GPS Button (Bottom-Right)
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            activeField = nil
                            searchManager.clearSuggestions()
                            locationManager.requestLocation()
                            if let coord = locationManager.userCoordinate {
                                loadingCoordinate = coord
                                moveCamera(to: coord, zoomSpan: 0.018)
                                reverseGeocode(coordinate: coord, forLoading: true)
                                updateDistanceBadge()
                            }
                        } label: {
                            Image(systemName: "scope")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(darkBarColor)
                                .frame(width: 34, height: 34)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.14), radius: 6, x: 0, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(10)
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)

            // Editable Loading Point & Unloading Point Rows with Dotted Green Connector
            HStack(alignment: .center, spacing: 14) {
                // Vertical Icon Column (Dark Ring -> Dotted Green Line -> Green Star Pin)
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .fill(darkBarColor)
                            .frame(width: 22, height: 22)
                        Circle()
                            .fill(Color.white)
                            .frame(width: 9, height: 9)
                    }

                    VStack(spacing: 3) {
                        ForEach(0..<4, id: \.self) { _ in
                            Circle()
                                .fill(starGreen)
                                .frame(width: 2.5, height: 2.5)
                        }
                    }

                    ZStack {
                        MapPinTeardropShape()
                            .fill(starGreen)
                            .frame(width: 20, height: 24)
                        Image(systemName: "star.fill")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(.white)
                            .offset(y: -3.5)
                    }
                }
                .padding(.vertical, 4)

                // Text Fields Column
                VStack(spacing: 0) {
                    HStack {
                        TextField("Loading point...", text: $loadingAddress)
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundColor(darkBarColor)
                            .focused($activeField, equals: .loading)
                            .autocorrectionDisabled(true)
                            .submitLabel(.search)
                            .onChange(of: loadingAddress) { _, newValue in
                                if activeField == .loading {
                                    searchManager.updateQuery(newValue, forPickup: true)
                                }
                            }
                            .onSubmit {
                                searchDirectAddress(loadingAddress, forLoading: true)
                            }

                        if activeField == .loading && !loadingAddress.isEmpty {
                            Button {
                                loadingAddress = ""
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
                    .frame(height: 44)

                    Divider()
                        .background(Color.gray.opacity(0.16))

                    HStack {
                        TextField("Unloading point...", text: $unloadingAddress)
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundColor(darkBarColor)
                            .focused($activeField, equals: .unloading)
                            .autocorrectionDisabled(true)
                            .submitLabel(.search)
                            .onChange(of: unloadingAddress) { _, newValue in
                                if activeField == .unloading {
                                    searchManager.updateQuery(newValue, forPickup: false)
                                }
                            }
                            .onSubmit {
                                searchDirectAddress(unloadingAddress, forLoading: false)
                            }

                        if activeField == .unloading && !unloadingAddress.isEmpty {
                            Button {
                                unloadingAddress = ""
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
                    .frame(height: 44)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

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
                                        .foregroundColor(activeField == .loading ? accentOrange : starGreen)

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

    private var orangePinMarker: some View {
        ZStack {
            MapPinTeardropShape()
                .fill(Color.white)
                .frame(width: 42, height: 50)
                .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 4)

            MapPinTeardropShape()
                .fill(accentOrange)
                .frame(width: 33, height: 39)
                .offset(y: -1)

            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .offset(y: -5)
        }
    }

    private var purpleVehicleMarker: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 34, height: 34)
                .shadow(color: .black.opacity(0.16), radius: 6, x: 0, y: 3)

            Circle()
                .fill(purpleBadge)
                .frame(width: 26, height: 26)

            Image(systemName: "car.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
        }
    }

    // MARK: - 3. Middle Card: Order Details Breakdown
    private var orderDetailsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header: "Order Details" + Edit Icon
            HStack {
                Text("Order Details")
                    .font(.system(size: 15.5, weight: .bold))
                    .foregroundColor(darkBarColor)

                Spacer()

                Button {
                    triggerAlert("Edit vehicle order tapped")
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

            // Mini Truck Row (Pastel Purple Badge)
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(pastelPurpleBg)
                        .frame(width: 72, height: 72)

                    if UIImage(named: "mini_truck") != nil {
                        Image("mini_truck")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 58, height: 58)
                    } else {
                        Image(systemName: "box.truck.fill")
                            .font(.system(size: 30, weight: .medium))
                            .foregroundColor(darkBarColor)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Mini Truck")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(darkBarColor)

                    HStack {
                        Text("~ 1.8 Ton, 9 Feet")
                            .font(.system(size: 13))
                            .foregroundColor(.gray.opacity(0.70))

                        Spacer()

                        Text("$\(vehicleBasePrice)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(accentOrange)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)

            Divider()
                .background(Color.gray.opacity(0.12))

            // Worker/Labours (2) Row
            HStack {
                HStack(spacing: 6) {
                    Text("Worker/Labours")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(darkBarColor)

                    Text("(\(workerCount))")
                        .font(.system(size: 12))
                        .foregroundColor(.gray.opacity(0.65))
                }

                Spacer()

                Text("$\(workerPrice)")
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
                        .foregroundColor(darkBarColor)

                    Spacer()

                    Text("$\(serviceCharge)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.gray.opacity(0.75))
                }

                HStack {
                    Text("Promo Code")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(darkBarColor)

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
                        .foregroundColor(darkBarColor)

                    Text("(Estimated Cost)")
                        .font(.system(size: 11))
                        .foregroundColor(.gray.opacity(0.65))
                }

                Spacer()

                Text("$\(displayedTotal)")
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

    // MARK: - Map, Search & Distance Helpers
    private func searchDirectAddress(_ query: String, forLoading: Bool) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        activeField = nil
        searchManager.clearSuggestions()

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed
        let search = MKLocalSearch(request: request)
        search.start { response, _ in
            guard let item = response?.mapItems.first else { return }
            let coord = item.placemark.coordinate
            let title = item.placemark.title ?? trimmed
            let span = item.placemark.thoroughfare == nil ? 0.08 : 0.018

            DispatchQueue.main.async {
                if forLoading {
                    loadingAddress = title
                    loadingCoordinate = coord
                } else {
                    unloadingAddress = title
                    unloadingCoordinate = coord
                }
                moveCamera(to: coord, zoomSpan: span)
                updateDistanceBadge()
            }
        }
    }

    private func selectSuggestion(_ suggestion: MKLocalSearchCompletion) {
        let isPickup = activeField == .loading
        activeField = nil
        searchManager.clearSuggestions()

        searchManager.resolveCoordinate(for: suggestion) { coordinate, fullName in
            DispatchQueue.main.async {
                if isPickup {
                    loadingAddress = fullName
                    if let coord = coordinate {
                        loadingCoordinate = coord
                        moveCamera(to: coord, zoomSpan: 0.03)
                    }
                } else {
                    unloadingAddress = fullName
                    if let coord = coordinate {
                        unloadingCoordinate = coord
                        moveCamera(to: coord, zoomSpan: 0.03)
                    }
                }
                updateDistanceBadge()
            }
        }
    }

    private func moveCamera(to coordinate: CLLocationCoordinate2D, zoomSpan: Double = 0.02) {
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

    private func updateDistanceBadge() {
        let start = CLLocation(latitude: loadingCoordinate.latitude, longitude: loadingCoordinate.longitude)
        let end = CLLocation(latitude: unloadingCoordinate.latitude, longitude: unloadingCoordinate.longitude)
        let km = start.distance(from: end) / 1000.0
        distanceBadgeText = km >= 0.1 ? String(format: "%.1fkm", km) : "1.2km"
    }

    private func reverseGeocode(coordinate: CLLocationCoordinate2D, forLoading: Bool) {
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
                    let formatted = parts.joined(separator: ", ")
                    if forLoading {
                        loadingAddress = formatted
                    } else {
                        unloadingAddress = formatted
                    }
                }
            }
        }
    }

    private func handleConfirmOrder() {
        if let onConfirm = onConfirm {
            onConfirm(loadingAddress, loadingCoordinate, unloadingAddress, unloadingCoordinate, selectedPayment, displayedTotal)
        } else {
            triggerAlert("Vehicle order confirmed!\nPayment: \(selectedPayment.rawValue)\nTotal: $\(displayedTotal)\nFrom: \(loadingAddress)\nTo: \(unloadingAddress)")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyVehicleOrderDetailsView()
}
