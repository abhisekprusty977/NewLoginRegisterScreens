//
//  ShiftyLocationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI
import MapKit
import CoreLocation
internal import Combine

// MARK: - Vehicle Option Model
struct ShiftyVehicleOption: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let capacity: String
    let icon: String
    let imageName: String
}

// MARK: - Autocomplete Search Manager (MKLocalSearchCompleter)
final class ShiftyPlaceSearchManager: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    private let completer = MKLocalSearchCompleter()

    @Published var suggestions: [MKLocalSearchCompletion] = []
    @Published var isSearchingPickup: Bool = true

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = [.address, .pointOfInterest, .query]
    }

    func updateQuery(_ query: String, forPickup: Bool) {
        isSearchingPickup = forPickup
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            suggestions = []
            return
        }
        completer.queryFragment = trimmed
    }

    func clearSuggestions() {
        suggestions = []
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        DispatchQueue.main.async {
            self.suggestions = Array(completer.results.prefix(5))
        }
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.suggestions = []
        }
    }

    func resolveCoordinate(for completion: MKLocalSearchCompletion, completionHandler: @escaping (CLLocationCoordinate2D?, String) -> Void) {
        let request = MKLocalSearch.Request(completion: completion)
        let search = MKLocalSearch(request: request)
        search.start { response, _ in
            guard let item = response?.mapItems.first else {
                completionHandler(nil, completion.title)
                return
            }
            let name = completion.subtitle.isEmpty
                ? completion.title
                : "\(completion.title), \(completion.subtitle)"
            completionHandler(item.placemark.coordinate, name)
        }
    }
}

// MARK: - Real CoreLocation Manager
final class ShiftyLocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    @Published var userCoordinate: CLLocationCoordinate2D?
    @Published var currentAddress: String = ""
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        authorizationStatus = manager.authorizationStatus
    }

    func requestLocation() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            break
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            self.authorizationStatus = manager.authorizationStatus
            if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
                manager.requestLocation()
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        DispatchQueue.main.async {
            self.userCoordinate = location.coordinate
        }

        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, _ in
            guard let placemark = placemarks?.first else { return }
            let components = [
                placemark.subLocality,
                placemark.locality,
                placemark.administrativeArea
            ].compactMap { $0 }

            DispatchQueue.main.async {
                self?.currentAddress = components.isEmpty
                    ? "Current Location"
                    : components.joined(separator: ", ")
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}

// MARK: - Main View
struct ShiftyLocationView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var locationManager = ShiftyLocationManager()
    @StateObject private var searchManager = ShiftyPlaceSearchManager()

    // Address Text Fields
    @State private var pickupAddress: String = "Chandigarh"
    @State private var destinationAddress: String = "Delhi"

    // Resolved Coordinates & Route
    @State private var pickupCoordinate: CLLocationCoordinate2D? = CLLocationCoordinate2D(latitude: 30.7333, longitude: 76.7794)
    @State private var destinationCoordinate: CLLocationCoordinate2D? = CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090)
    @State private var route: MKRoute?
    @State private var distanceText: String = ""

    @State private var selectedVehicleIndex: Int = 0
    @State private var activeField: ActiveField? = nil
    @State private var cameraPosition: MapCameraPosition = .automatic

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    enum ActiveField {
        case pickup
        case destination
    }

    // Color Palette matched to Shifty prototype
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let pinYellow = Color(red: 1.00, green: 0.84, blue: 0.00)
    private let successGreen = Color(red: 0.27, green: 0.77, blue: 0.41)
    private let borderGray = Color.gray.opacity(0.24)

    private let vehicles: [ShiftyVehicleOption] = [
        ShiftyVehicleOption(
            name: "Mini Truck",
            capacity: "~ 1.8 Ton",
            icon: "box.truck.fill",
            imageName: "mini_truck"
        ),
        ShiftyVehicleOption(
            name: "Pickup",
            capacity: "~ 1.2 Ton",
            icon: "truck.pickup.side.fill",
            imageName: "pickup_truck"
        ),
        ShiftyVehicleOption(
            name: "Large",
            capacity: "~ 5 Ton",
            icon: "box.truck.badge.clock.fill",
            imageName: "large_truck"
        )
    ]

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Rounded Header
                headerSection

                // 2. Main Map + Floating Summary + Curved Bottom Sheet
                ZStack(alignment: .bottom) {
                    Map(position: $cameraPosition) {
                        UserAnnotation()

                        // Pickup Pin (Yellow)
                        if let pickupCoord = pickupCoordinate {
                            Annotation("Pickup", coordinate: pickupCoord) {
                                yellowMapPinBadge
                            }
                        }

                        // Destination Pin (Green Star)
                        if let destCoord = destinationCoordinate {
                            Annotation("Drop", coordinate: destCoord) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 34, height: 34)
                                        .shadow(color: .black.opacity(0.16), radius: 6, x: 0, y: 3)
                                    Circle()
                                        .fill(successGreen)
                                        .frame(width: 26, height: 26)
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                        }

                        // Driving Route Polyline
                        if let route = route {
                            MapPolyline(route.polyline)
                                .stroke(accentOrange, lineWidth: 4.5)
                        }
                    }
                    .mapStyle(.standard(elevation: .flat, emphasis: .muted))
                    .onAppear {
                        calculateRoute()
                    }
                    .onChange(of: locationManager.userCoordinate?.latitude) { _, _ in
                        if activeField == .pickup, let coord = locationManager.userCoordinate {
                            pickupCoordinate = coord
                            calculateRoute()
                        }
                    }
                    .onChange(of: locationManager.currentAddress) { _, newAddress in
                        if activeField == .pickup && !newAddress.isEmpty {
                            pickupAddress = newAddress
                        }
                    }

                    // Top Floating Capsule Summary Bar
                    VStack(spacing: 8) {
                        orderSummaryCapsule
                            .padding(.horizontal, 12)
                            .padding(.top, 10)

                        if !distanceText.isEmpty {
                            Text(distanceText)
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(darkBarColor.opacity(0.92))
                                .clipShape(Capsule())
                                .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)
                        }

                        Spacer()
                    }

                    // Bottom White Sheet with floating GPS target button above it
                    VStack(spacing: 14) {
                        HStack {
                            Spacer()
                            Button {
                                activeField = .pickup
                                locationManager.requestLocation()
                                if let coord = locationManager.userCoordinate {
                                    pickupCoordinate = coord
                                    calculateRoute()
                                }
                            } label: {
                                Image(systemName: "scope")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .frame(width: 46, height: 46)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.14), radius: 8, x: 0, y: 3)
                            }
                            .buttonStyle(.plain)
                            .padding(.trailing, 18)
                        }

                        bottomBookingSheet
                    }
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert("Route Details", isPresented: $showAlert) {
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

            Text("Select Location")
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
        .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
    }

    // MARK: - 2. Floating Capsule Summary Bar
    private var orderSummaryCapsule: some View {
        HStack(spacing: 0) {
            HStack(spacing: 6) {
                Text("🏡")
                    .font(.system(size: 22))
                VStack(alignment: .leading, spacing: 1) {
                    Text("2 Bedrooms")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(.primary)
                    Text("1 Kitchen")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(.primary)
                }
            }
            .frame(maxWidth: .infinity)

            verticalDivider

            HStack(spacing: 6) {
                Image(systemName: "chair.lounge.fill")
                    .font(.system(size: 18))
                    .foregroundColor(Color(red: 0.96, green: 0.38, blue: 0.44))
                Text("12 Furniture")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)

            verticalDivider

            HStack(spacing: 6) {
                ZStack(alignment: .topTrailing) {
                    Text("📦")
                        .font(.system(size: 22))
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 11))
                        .foregroundColor(Color(red: 0.18, green: 0.60, blue: 0.98))
                        .background(Circle().fill(Color.white).frame(width: 9, height: 9))
                        .offset(x: 3, y: -2)
                }
                Text("10 Boxs")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 14)
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 6)
    }

    private var verticalDivider: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.18))
            .frame(width: 1, height: 28)
    }

    // MARK: - 3. Yellow Map Pin
    private var yellowMapPinBadge: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 48, height: 48)
                .shadow(color: .black.opacity(0.16), radius: 8, x: 0, y: 4)

            Circle()
                .fill(pinYellow)
                .frame(width: 36, height: 36)

            Image(systemName: "mappin.and.ellipse")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
        }
    }

    // MARK: - 4. Curved White Bottom Booking Sheet
    private var bottomBookingSheet: some View {
        VStack(spacing: 16) {
            Capsule()
                .fill(Color.gray.opacity(0.24))
                .frame(width: 36, height: 4)
                .padding(.top, 10)

            // Pickup & Destination Fields with Green Dotted Connector
            HStack(alignment: .center, spacing: 14) {
                VStack(spacing: 3) {
                    ZStack {
                        Circle()
                            .fill(darkBarColor)
                            .frame(width: 22, height: 22)
                        Circle()
                            .fill(Color.white)
                            .frame(width: 8, height: 8)
                    }

                    VStack(spacing: 4) {
                        ForEach(0..<5, id: \.self) { _ in
                            Circle()
                                .fill(successGreen)
                                .frame(width: 3.5, height: 3.5)
                        }
                    }

                    ZStack {
                        Circle()
                            .fill(successGreen)
                            .frame(width: 22, height: 22)
                        Image(systemName: "star.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .padding(.vertical, 2)

                VStack(spacing: 12) {
                    // Pickup Search Field
                    HStack {
                        TextField("Enter pickup city or address", text: $pickupAddress)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.primary)
                            .onTapGesture {
                                activeField = .pickup
                            }
                            .onChange(of: pickupAddress) { _, newValue in
                                if activeField == .pickup {
                                    searchManager.updateQuery(newValue, forPickup: true)
                                }
                            }

                        if !pickupAddress.isEmpty {
                            Button {
                                pickupAddress = ""
                                pickupCoordinate = nil
                                route = nil
                                distanceText = ""
                                activeField = .pickup
                                searchManager.clearSuggestions()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .frame(width: 28, height: 28)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Divider()
                        .background(Color.gray.opacity(0.18))

                    // Destination Search Field
                    HStack {
                        TextField("Enter destination (e.g. Delhi, Odisha)", text: $destinationAddress)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.primary)
                            .onTapGesture {
                                activeField = .destination
                            }
                            .onChange(of: destinationAddress) { _, newValue in
                                if activeField == .destination {
                                    searchManager.updateQuery(newValue, forPickup: false)
                                }
                            }

                        if !destinationAddress.isEmpty {
                            Button {
                                destinationAddress = ""
                                destinationCoordinate = nil
                                route = nil
                                distanceText = ""
                                activeField = .destination
                                searchManager.clearSuggestions()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.primary)
                                    .frame(width: 28, height: 28)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 22)

            // Live Autocomplete Suggestions List
            if !searchManager.suggestions.isEmpty {
                VStack(spacing: 0) {
                    ForEach(searchManager.suggestions, id: \.self) { suggestion in
                        Button {
                            selectSuggestion(suggestion)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(accentOrange)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(suggestion.title)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.primary)
                                        .lineLimit(1)

                                    if !suggestion.subtitle.isEmpty {
                                        Text(suggestion.subtitle)
                                            .font(.system(size: 12))
                                            .foregroundColor(.gray)
                                            .lineLimit(1)
                                    }
                                }

                                Spacer()
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Divider()
                            .padding(.leading, 50)
                    }
                }
                .background(Color(red: 0.98, green: 0.98, blue: 0.99))
                .cornerRadius(14)
                .padding(.horizontal, 16)
            }

            // Vehicle Cards
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(Array(vehicles.enumerated()), id: \.element.id) { index, vehicle in
                        let isSelected = selectedVehicleIndex == index

                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedVehicleIndex = index
                            }
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                VStack(spacing: 0) {
                                    ZStack {
                                        if UIImage(named: vehicle.imageName) != nil {
                                            Image(vehicle.imageName)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(height: 68)
                                        } else {
                                            Image(systemName: vehicle.icon)
                                                .font(.system(size: 38, weight: .medium))
                                                .foregroundColor(isSelected ? .white : darkBarColor)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 82)
                                    .background(isSelected ? darkBarColor : Color.white)

                                    Divider()
                                        .background(isSelected ? Color.white.opacity(0.14) : borderGray)

                                    VStack(spacing: 2) {
                                        Text(vehicle.name)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(isSelected ? .white : .primary)

                                        Text(vehicle.capacity)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(isSelected ? .white.opacity(0.7) : .gray)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(isSelected ? darkBarColor : Color.white)
                                }
                                .frame(width: 122)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(isSelected ? darkBarColor : borderGray, lineWidth: 1.2)
                                )

                                if isSelected {
                                    ZStack {
                                        Circle()
                                            .fill(successGreen)
                                            .frame(width: 30, height: 30)
                                        Image(systemName: "bolt.fill")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                    .offset(x: 8, y: -10)
                                }
                            }
                            .padding(.top, 10)
                            .padding(.trailing, 8)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }

            // Proceed Button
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
            .padding(.bottom, 26)
        }
        .background(Color.white)
        .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
        .shadow(color: .black.opacity(0.10), radius: 18, x: 0, y: -4)
    }

    // MARK: - Search & Route Helpers
    private func selectSuggestion(_ suggestion: MKLocalSearchCompletion) {
        let isPickup = searchManager.isSearchingPickup
        searchManager.clearSuggestions()
        activeField = nil

        searchManager.resolveCoordinate(for: suggestion) { coordinate, fullName in
            DispatchQueue.main.async {
                if isPickup {
                    pickupAddress = fullName
                    pickupCoordinate = coordinate
                } else {
                    destinationAddress = fullName
                    destinationCoordinate = coordinate
                }
                calculateRoute()
            }
        }
    }

    private func calculateRoute() {
        guard let start = pickupCoordinate, let end = destinationCoordinate else { return }

        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: start))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: end))
        request.transportType = .automobile

        let directions = MKDirections(request: request)
        directions.calculate { response, _ in
            guard let calculatedRoute = response?.routes.first else { return }

            let km = calculatedRoute.distance / 1000.0
            let hours = Int(calculatedRoute.expectedTravelTime) / 3600
            let minutes = (Int(calculatedRoute.expectedTravelTime) % 3600) / 60
            let etaString = hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes) min"

            DispatchQueue.main.async {
                self.route = calculatedRoute
                self.distanceText = String(format: "%.0f km • %@", km, etaString)

                var rect = calculatedRoute.polyline.boundingMapRect
                rect = rect.insetBy(dx: -rect.size.width * 0.25, dy: -rect.size.height * 0.35)
                withAnimation(.easeInOut(duration: 0.45)) {
                    self.cameraPosition = .rect(rect)
                }
            }
        }
    }

    private func handleProceed() {
        let vehicle = vehicles[selectedVehicleIndex]
        let routeInfo = distanceText.isEmpty ? "" : "\nRoute: \(distanceText)"
        triggerAlert("Vehicle: \(vehicle.name) (\(vehicle.capacity))\nFrom: \(pickupAddress)\nTo: \(destinationAddress)\(routeInfo)")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyLocationView()
}
