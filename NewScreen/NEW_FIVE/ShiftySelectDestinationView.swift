//
//  ShiftySelectDestinationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

//
//  ScreenThirtyEight.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI
import MapKit
import CoreLocation

// MARK: - Pin Teardrop Shape (Matches Map View.pdf)
struct MapPinTeardropShape: Shape {
    func path(in rect: CGRect) -> Path {
        let width = rect.width
        let height = rect.height
        let centerX = width / 2
        let circleRadius = width * 0.48
        let circleCenterY = circleRadius

        var path = Path()
        // Bottom pointed tip
        path.move(to: CGPoint(x: centerX, y: height))

        // Left curve up to circle
        path.addQuadCurve(
            to: CGPoint(x: centerX - circleRadius * 0.86, y: circleCenterY + circleRadius * 0.5),
            control: CGPoint(x: centerX - circleRadius * 0.45, y: height * 0.72)
        )

        // Top circular arc
        path.addArc(
            center: CGPoint(x: centerX, y: circleCenterY),
            radius: circleRadius,
            startAngle: .degrees(150),
            endAngle: .degrees(30),
            clockwise: false
        )

        // Right curve down to tip
        path.addQuadCurve(
            to: CGPoint(x: centerX, y: height),
            control: CGPoint(x: centerX + circleRadius * 0.45, y: height * 0.72)
        )

        path.closeSubpath()
        return path
    }
}

// MARK: - Main View
struct ShiftySelectDestinationView: View {
    @Environment(\.dismiss) private var dismiss

    // Reuse managers from ScreenThirtySeven.swift
    @StateObject private var locationManager = ShiftyLocationManager()
    @StateObject private var searchManager = ShiftyPlaceSearchManager()

    // Callback to return confirmed address & coordinate to ShiftyLocationView
    var onConfirm: ((String, CLLocationCoordinate2D) -> Void)?

    // State
    @State private var selectedAddress: String = "2045 Lodgeville Street, Eagan"
    @State private var selectedCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 44.8041, longitude: -93.1669)
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 44.8041, longitude: -93.1669),
            span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
        )
    )
    @FocusState private var isSearchFocused: Bool
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let geocoder = CLGeocoder()

    // Color Palette matched strictly to Map View.pdf & Shifty design system
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let pinYellow = Color(red: 1.00, green: 0.84, blue: 0.00)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Header Section
                headerSection

                // 2. White Rounded Map Container
                ZStack {
                    // Full-bleed Interactive MapKit Map
                    Map(position: $cameraPosition) {
                        UserAnnotation()
                    }
                    .mapStyle(.standard(elevation: .flat, emphasis: .muted))
                    .onMapCameraChange(frequency: .onEnd) { context in
                        let newCenter = context.region.center
                        selectedCoordinate = newCenter
                        if !isSearchFocused {
                            reverseGeocode(coordinate: newCenter)
                        }
                    }
                    .onAppear {
                        locationManager.requestLocation()
                    }
                    .onChange(of: locationManager.userCoordinate?.latitude) { _, _ in
                        if let coord = locationManager.userCoordinate {
                            moveCamera(to: coord)
                        }
                    }

                    // Fixed Center Yellow Teardrop Pin (Pan map underneath to pick any location)
                    centerYellowPin
                        .offset(y: -24) // Align tip exactly with map center
                        .allowsHitTesting(false)

                    // Top Floating White Search Capsule + Autocomplete Suggestions
                    VStack(spacing: 8) {
                        floatingSearchCapsule

                        if !searchManager.suggestions.isEmpty {
                            autocompleteList
                        }

                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 26)
                    .zIndex(2) // Keep dropdown always above map and pin

                    // Bottom Controls: GPS Target Button + Full-Width Confirm Button
                    VStack(spacing: 22) {
                        Spacer()

                        // Bottom-Right Floating GPS Target Button
                        HStack {
                            Spacer()
                            Button {
                                isSearchFocused = false
                                searchManager.clearSuggestions()
                                locationManager.requestLocation()
                                if let coord = locationManager.userCoordinate {
                                    moveCamera(to: coord)
                                    reverseGeocode(coordinate: coord)
                                }
                            } label: {
                                Image(systemName: "scope")
                                    .font(.system(size: 22, weight: .medium))
                                    .foregroundColor(darkBarColor)
                                    .frame(width: 54, height: 54)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.14), radius: 10, x: 0, y: 4)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 24)

                        // Full-Width Orange Confirm Button
                        Button {
                            handleConfirm()
                        } label: {
                            Text("Confirm")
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
                        .padding(.bottom, 30)
                    }
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert("Destination Selected", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section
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

            // Center: Select Destination Title
            Text("Select Destination")
                .font(.system(size: 19, weight: .semibold))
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
    }

    // MARK: - 2. Floating White Address Capsule
    private var floatingSearchCapsule: some View {
        HStack(spacing: 14) {
            // Black Ring with White Center Dot
            ZStack {
                Circle()
                    .fill(darkBarColor)
                    .frame(width: 24, height: 24)
                Circle()
                    .fill(Color.white)
                    .frame(width: 9, height: 9)
            }

            TextField("Search destination (e.g. Delhi, Haryana)", text: $selectedAddress)
                .font(.system(size: 15.5, weight: .medium))
                .foregroundColor(.primary)
                .focused($isSearchFocused)
                .submitLabel(.search)
                .autocorrectionDisabled(true)
                .onChange(of: selectedAddress) { _, newValue in
                    if isSearchFocused {
                        searchManager.updateQuery(newValue, forPickup: false)
                    }
                }
                .onSubmit {
                    isSearchFocused = false
                    searchDirectAddress(selectedAddress)
                }

            if isSearchFocused && !selectedAddress.isEmpty {
                Button {
                    selectedAddress = ""
                    searchManager.clearSuggestions()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.gray)
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 58)
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 6)
    }

    // MARK: - 3. Live Autocomplete Dropdown
    private var autocompleteList: some View {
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
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if suggestion != searchManager.suggestions.last {
                    Divider()
                        .padding(.leading, 46)
                }
            }
        }
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.10), radius: 12, x: 0, y: 4)
    }

    // MARK: - 4. Center Yellow Teardrop Pin
    private var centerYellowPin: some View {
        ZStack {
            // Outer white teardrop border with shadow
            MapPinTeardropShape()
                .fill(Color.white)
                .frame(width: 54, height: 64)
                .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 6)

            // Inner yellow teardrop fill
            MapPinTeardropShape()
                .fill(pinYellow)
                .frame(width: 42, height: 50)
                .offset(y: -1)

            // Inner white pin glyph
            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .offset(y: -6)
        }
    }

    // MARK: - Map & Geocoding Helpers
    private func searchDirectAddress(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        isSearchFocused = false
        searchManager.clearSuggestions()

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed
        let search = MKLocalSearch(request: request)
        search.start { response, _ in
            guard let item = response?.mapItems.first else { return }
            let coord = item.placemark.coordinate
            let title = item.placemark.title ?? trimmed

            DispatchQueue.main.async {
                selectedAddress = title
                selectedCoordinate = coord
                moveCamera(to: coord)
            }
        }
    }

    private func selectSuggestion(_ suggestion: MKLocalSearchCompletion) {
        isSearchFocused = false
        searchManager.clearSuggestions()

        searchManager.resolveCoordinate(for: suggestion) { coordinate, fullName in
            DispatchQueue.main.async {
                selectedAddress = fullName
                if let coord = coordinate {
                    selectedCoordinate = coord
                    moveCamera(to: coord)
                }
            }
        }
    }

    private func moveCamera(to coordinate: CLLocationCoordinate2D) {
        withAnimation(.easeInOut(duration: 0.45)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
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
            let parts = [street.isEmpty ? nil : street, placemark.locality]
                .compactMap { $0 }

            DispatchQueue.main.async {
                if !parts.isEmpty {
                    selectedAddress = parts.joined(separator: ", ")
                }
            }
        }
    }

    private func handleConfirm() {
        isSearchFocused = false
        onConfirm?(selectedAddress, selectedCoordinate)
        if onConfirm != nil {
            dismiss()
        } else {
            triggerAlert("\(selectedAddress)\n(\(String(format: "%.4f", selectedCoordinate.latitude)), \(String(format: "%.4f", selectedCoordinate.longitude)))")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftySelectDestinationView()
}
