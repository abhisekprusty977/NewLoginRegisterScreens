//
//  ShiftyCleaningLocationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI
import MapKit
import CoreLocation

// MARK: - Saved Location Shortcut Model
struct ShiftySavedPlace: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let address: String
    let icon: String
    let coordinate: CLLocationCoordinate2D
    var isAddButton: Bool = false

    static func == (lhs: ShiftySavedPlace, rhs: ShiftySavedPlace) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Main View
struct ShiftyCleaningLocationView: View {
    @Environment(\.dismiss) private var dismiss

    // Reuse managers from ScreenThirtySeven.swift
    @StateObject private var locationManager = ShiftyLocationManager()
    @StateObject private var searchManager = ShiftyPlaceSearchManager()

    // Callback to proceed to next screen (Order Details / Confirmation)
    var onProceed: ((String, CLLocationCoordinate2D) -> Void)?

    // Dynamic Summary Labels (passed from Cleaning Service screen)
    var roomsSummary: String = "3 Bedrooms, 1 Kitchen"
    var personSummary: String = "1 Person"

    // Map & Address State (pre-filled verbatim from prototype)
    @State private var selectedAddress: String = "3329 Joyce Stree, CA, USA"
    @State private var selectedCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
            span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
        )
    )

    // Reliable focus state so autocomplete hints appear immediately while typing
    @FocusState private var isAddressFocused: Bool

    // Saved Place Shortcuts: Home, Work, Add New
    @State private var savedPlaces: [ShiftySavedPlace] = [
        ShiftySavedPlace(
            title: "Home",
            address: "3329 Joyce Stree, CA, USA",
            icon: "house.fill",
            coordinate: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194)
        ),
        ShiftySavedPlace(
            title: "Work",
            address: "2045 Lodgeville Street, Eagan",
            icon: "briefcase.fill",
            coordinate: CLLocationCoordinate2D(latitude: 44.8041, longitude: -93.1669)
        ),
        ShiftySavedPlace(
            title: "Add New",
            address: "",
            icon: "mappin.and.ellipse",
            coordinate: CLLocationCoordinate2D(latitude: 0, longitude: 0),
            isAddButton: true
        )
    ]

    @State private var selectedPlaceTitle: String = "Home"
    @State private var showAddPlaceSheet: Bool = false
    @State private var newPlaceTitle: String = ""
    @State private var newPlaceAddress: String = ""

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    
    @State private var isProgrammaticMove: Bool = false

    private let geocoder = CLGeocoder()

    // Color Palette matched strictly to Shifty Cleaning Theme
    private let cleaningGreen = Color(red: 0.25, green: 0.72, blue: 0.36)
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let circleBg = Color(red: 0.95, green: 0.96, blue: 0.97)
    private let borderGray = Color.gray.opacity(0.18)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Header Section (extra bottom padding so capsule overlaps cleanly)
                headerSection

                // 2. Map + Overlapping Summary Pill + Bottom Sheet
                ZStack(alignment: .bottom) {
                    
                    // Full-Bleed Interactive MapKit Map with Accurate Bottom-Anchored Pin
                    Map(position: $cameraPosition) {
                        UserAnnotation()

                        Annotation("", coordinate: selectedCoordinate, anchor: .bottom) {
                            centerGreenPin
                        }
                    }
                    .mapStyle(.standard(elevation: .flat, emphasis: .muted))
                    .ignoresSafeArea(edges: .bottom)
                    .onMapCameraChange(frequency: .onEnd) { context in
                        // Skip when the camera moved because of a search, suggestion tap, or GPS button
                        if isProgrammaticMove {
                            isProgrammaticMove = false
                            return
                        }

                        if !isAddressFocused {
                            selectedCoordinate = context.region.center
                            reverseGeocode(coordinate: context.region.center)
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

                    // Fixed Center Green Teardrop Pin
                    centerGreenPin
                        .offset(y: -120)
                        .allowsHitTesting(false)

                    // Top Floating Summary Capsule overlapping the dark header edge
                    VStack {
                        summaryCapsule
                            .offset(y: -28)
                        Spacer()
                    }
                    .zIndex(2)

                    // Bottom Sheet + Floating GPS Current Location Button
                    VStack(spacing: 14) {
                        // Floating GPS Target Button (Bottom-Right above sheet)
                        HStack {
                            Spacer()
                            Button {
                                isAddressFocused = false
                                searchManager.clearSuggestions()
                                locationManager.requestLocation()
                                if let coord = locationManager.userCoordinate {
                                    moveCamera(to: coord)
                                    reverseGeocode(coordinate: coord)
                                }
                            } label: {
                                Image(systemName: "scope")
                                    .font(.system(size: 21, weight: .medium))
                                    .foregroundColor(darkBarColor)
                                    .frame(width: 48, height: 48)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.14), radius: 10, x: 0, y: 4)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 18)

                        // White Rounded Bottom Sheet with Unclipped Handle
                        bottomSheetSection
                    }
                    .zIndex(3)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddPlaceSheet) {
            addNewPlaceSheet
                .presentationDetents([.height(280)])
                .presentationCornerRadius(24)
        }
        .alert("Location", isPresented: $showAlert) {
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

            Text("Location")
                .font(.system(size: 19, weight: .semibold))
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
        .padding(.bottom, 40) // Extra space for overlapping summary capsule
        .background(darkBarColor)
    }

    // MARK: - 2. Top Floating Summary Capsule
    private var summaryCapsule: some View {
        HStack(spacing: 0) {
            // Left: House Icon + Rooms Summary
            HStack(spacing: 10) {
                Text("🏡")
                    .font(.system(size: 24))

                Text(roomsSummary)
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(darkBarColor)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)

            // Subtle vertical divider
            Rectangle()
                .fill(Color.gray.opacity(0.18))
                .frame(width: 1, height: 24)

            // Right: Green Worker Icon + Person Summary
            HStack(spacing: 8) {
                Image(systemName: "person.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(cleaningGreen)

                Text(personSummary)
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(darkBarColor)
                    .lineLimit(1)
            }
            .frame(width: 120)
        }
        .padding(.horizontal, 14)
        .frame(height: 60)
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.10), radius: 14, x: 0, y: 6)
        .padding(.horizontal, 4)
    }

    // MARK: - 3. Center Green Teardrop Map Pin
    private var centerGreenPin: some View {
        ZStack {
            MapPinTeardropShape()
                .fill(Color.white)
                .frame(width: 54, height: 64)
                .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 6)

            MapPinTeardropShape()
                .fill(cleaningGreen)
                .frame(width: 42, height: 50)
                .offset(y: -1)

            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .offset(y: -6)
        }
    }

    // MARK: - 4. White Rounded Bottom Sheet (Unclipped Top Notch Handle)
    private var bottomSheetSection: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 18) {
                Spacer()
                    .frame(height: 16) // Clearance for floating notch handle

                // Address Input Row + Autocomplete Hints
                VStack(spacing: 8) {
                    HStack(spacing: 12) {
                        // Green Circle with White Star
                        ZStack {
                            Circle()
                                .fill(cleaningGreen)
                                .frame(width: 24, height: 24)
                            Image(systemName: "star.fill")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                        }

                        TextField("Search location...", text: $selectedAddress)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(darkBarColor)
                            .focused($isAddressFocused)
                            .autocorrectionDisabled(true)
                            .submitLabel(.search)
                            .onChange(of: selectedAddress) { _, newValue in
                                if isAddressFocused {
                                    searchManager.updateQuery(newValue, forPickup: false)
                                }
                            }
                            .onSubmit {
                                isAddressFocused = false
                                searchDirectAddress(selectedAddress)
                            }

                        if !selectedAddress.isEmpty {
                            Button {
                                selectedAddress = ""
                                searchManager.clearSuggestions()
                                isAddressFocused = true
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(darkBarColor)
                                    .frame(width: 28, height: 28)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 10)
                    .overlay(
                        Rectangle()
                            .fill(Color.gray.opacity(0.18))
                            .frame(height: 1),
                        alignment: .bottom
                    )

                    // Live Autocomplete Hints Dropdown
                    if !searchManager.suggestions.isEmpty {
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
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 10)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)

                                    if suggestion != searchManager.suggestions.last {
                                        Divider()
                                            .padding(.leading, 40)
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: 150)
                        .background(circleBg)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(borderGray, lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal, 22)

                // Shortcut Circles: Home (green), Work (black), Add New (solid black teardrop pin + white +)
                HStack(spacing: 28) {
                    ForEach(savedPlaces) { place in
                        let isSelected = selectedPlaceTitle == place.title && !place.isAddButton

                        Button {
                            if place.isAddButton {
                                showAddPlaceSheet = true
                            } else {
                                isAddressFocused = false
                                searchManager.clearSuggestions()
                                selectedPlaceTitle = place.title
                                selectedAddress = place.address
                                selectedCoordinate = place.coordinate
                                moveCamera(to: place.coordinate)
                            }
                        } label: {
                            VStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(circleBg)
                                        .frame(width: 66, height: 66)

                                    if place.isAddButton {
                                        ZStack {
                                            MapPinTeardropShape()
                                                .fill(darkBarColor)
                                                .frame(width: 24, height: 28)

                                            Image(systemName: "plus")
                                                .font(.system(size: 11, weight: .heavy))
                                                .foregroundColor(.white)
                                                .offset(y: -4)
                                        }
                                    } else {
                                        Image(systemName: place.icon)
                                            .font(.system(size: 25, weight: .semibold))
                                            .foregroundColor(
                                                (place.title == "Home" || isSelected) ? cleaningGreen : darkBarColor
                                            )
                                    }
                                }

                                Text(place.title)
                                    .font(.system(size: 13.5, weight: .bold))
                                    .foregroundColor(darkBarColor)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 4)

                // Full-Width Green Proceed Button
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
                .padding(.top, 6)
                .padding(.bottom, 30)
            }
            .background(Color.white)
            .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: -4)

            // Unclipped Floating White Notch Handle
            ZStack {
                Capsule()
                    .fill(Color.white)
                    .frame(width: 44, height: 14)
                    .shadow(color: .black.opacity(0.10), radius: 4, x: 0, y: 2)

                Capsule()
                    .fill(Color.gray.opacity(0.28))
                    .frame(width: 24, height: 3.5)
            }
            .offset(y: -7)
        }
    }

    // MARK: - Add New Saved Place Sheet
    private var addNewPlaceSheet: some View {
        VStack(spacing: 16) {
            Text("Add Saved Location")
                .font(.system(size: 18, weight: .bold))
                .padding(.top, 20)

            TextField("Label (e.g. Gym, Parents)", text: $newPlaceTitle)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(circleBg)
                .cornerRadius(12)
                .padding(.horizontal, 20)

            TextField("Address", text: $newPlaceAddress)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(circleBg)
                .cornerRadius(12)
                .padding(.horizontal, 20)

            Button {
                let title = newPlaceTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                let address = newPlaceAddress.trimmingCharacters(in: .whitespacesAndNewlines)
                if !title.isEmpty && !address.isEmpty {
                    let place = ShiftySavedPlace(
                        title: title,
                        address: address,
                        icon: "mappin.circle.fill",
                        coordinate: selectedCoordinate
                    )
                    savedPlaces.insert(place, at: max(savedPlaces.count - 1, 0))
                    selectedPlaceTitle = title
                    selectedAddress = address
                    newPlaceTitle = ""
                    newPlaceAddress = ""
                }
                showAddPlaceSheet = false
            } label: {
                Text("Save Place")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(cleaningGreen)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 20)
            Spacer()
        }
    }

    // MARK: - Map & Geocoding Helpers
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

    private func moveCamera(to coordinate: CLLocationCoordinate2D, zoomSpan: Double = 0.05) {
        isProgrammaticMove = true

        // Shift camera slightly south so the pin (at the exact coordinate) sits in the visible upper area above the bottom sheet
        let shiftedCenter = CLLocationCoordinate2D(
            latitude: coordinate.latitude - (zoomSpan * 0.28),
            longitude: coordinate.longitude
        )

        withAnimation(.easeInOut(duration: 0.45)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: shiftedCenter,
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

    private func handleProceed() {
        isAddressFocused = false
        if let onProceed = onProceed {
            onProceed(selectedAddress, selectedCoordinate)
        } else {
            triggerAlert("Location Confirmed!\n\(selectedAddress)\n(\(String(format: "%.4f", selectedCoordinate.latitude)), \(String(format: "%.4f", selectedCoordinate.longitude)))")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyCleaningLocationView()
}
