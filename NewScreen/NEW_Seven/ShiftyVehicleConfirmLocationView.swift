//
//  ShiftyVehicleConfirmLocationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI
import MapKit
import CoreLocation

// MARK: - Picker Mode Enum
private enum VehicleLocationField: Identifiable {
    case loading
    case unloading

    var id: String {
        switch self {
        case .loading: return "loading"
        case .unloading: return "unloading"
        }
    }

    var title: String {
        switch self {
        case .loading: return "Loading Point"
        case .unloading: return "Unloading Point"
        }
    }
}

// MARK: - Main View
struct ShiftyVehicleConfirmLocationView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to proceed to next screen (Order Details / Confirmation)
    var onProceed: ((String, CLLocationCoordinate2D, String, CLLocationCoordinate2D, String, String, Int) -> Void)?

    // Locations State
    @State private var loadingAddress: String = ""
    @State private var loadingCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090)
    @State private var unloadingAddress: String = ""
    @State private var unloadingCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 28.5355, longitude: 77.3910)
    @State private var activeLocationField: VehicleLocationField?

    // Calendar State (December, 2026 — Dec 1 starts on Tuesday)
    @State private var currentMonthTitle: String = "December, 2026"
    @State private var selectedDay: Int = 20
    private let todayDay: Int = 20
    private let weekdays: [String] = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
    private let calendarColumns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
    private let calendarDays: [Int?] = [nil] + Array(1...31).map { Optional($0) }

    // Time Slots & Workers State
    private let timeSlots: [String] = ["07:00 AM", "11:00 AM", "12:00 PM", "03:00 PM", "06:00 PM"]
    @State private var selectedTimeIndex: Int = 0
    @State private var workersCount: Int = 1

    // Alerts
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Support Phone
    private let supportPhoneDisplay = "(+1) 999 999 999"
    private let supportPhoneDial = "+1999999999"

    // Shifty Design System Colors
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let cleaningGreen = Color(red: 0.25, green: 0.72, blue: 0.36)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let softGrayBg = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let separatorGray = Color(red: 0.94, green: 0.94, blue: 0.95)
    private let borderGray = Color.gray.opacity(0.20)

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
                            // Location Header + Loading / Unloading Point Card
                            locationSection
                                .padding(.horizontal, 20)
                                .padding(.top, 24)
                                .padding(.bottom, 22)

                            sectionSeparator

                            // Calendar Section (December, 2026)
                            calendarSection
                                .padding(.horizontal, 20)
                                .padding(.vertical, 22)

                            sectionSeparator

                            // Pick Time Pills
                            pickTimeSection
                                .padding(.vertical, 22)

                            sectionSeparator

                            // Workers Stepper Row
                            workersSection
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
        .fullScreenCover(item: $activeLocationField) { field in
            ShiftyVehicleMapPickerSheet(
                title: field.title,
                isUnloading: field == .unloading,
                initialAddress: field == .loading ? loadingAddress : unloadingAddress,
                initialCoordinate: field == .loading ? loadingCoordinate : unloadingCoordinate,
                accentColor: field == .unloading ? cleaningGreen : darkBarColor
            ) { address, coordinate in
                if field == .loading {
                    loadingAddress = address
                    loadingCoordinate = coordinate
                } else {
                    unloadingAddress = address
                    unloadingCoordinate = coordinate
                }
            }
        }
        .alert("Confirm Location", isPresented: $showAlert) {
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

            Text("Confirm Location")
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

    // MARK: - 2. Location Header + Loading / Unloading Card (Verbatim from Vehicle 2.pdf)
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Location")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(darkBarColor)

            // Subtitle with tappable phone number
            VStack(alignment: .leading, spacing: 2) {
                Text("Please choose your destination location")
                    .font(.system(size: 13.5))
                    .foregroundColor(.gray.opacity(0.85))

                HStack(spacing: 4) {
                    Text("accurately. For any info call")
                        .font(.system(size: 13.5))
                        .foregroundColor(.gray.opacity(0.85))

                    Button {
                        dialSupport()
                    } label: {
                        Text(supportPhoneDisplay)
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundColor(darkBarColor)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Rounded Loading Point / Unloading Point Selector Card
            VStack(spacing: 0) {
                // Row 1: Loading Point (Dark Circle Ring Icon)
                Button {
                    activeLocationField = .loading
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(darkBarColor)
                                .frame(width: 24, height: 24)
                            Circle()
                                .fill(Color.white)
                                .frame(width: 10, height: 10)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(loadingAddress.isEmpty ? "Loading Point" : loadingAddress)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(darkBarColor)
                                .lineLimit(1)

                            if !loadingAddress.isEmpty {
                                Text("Loading Point")
                                    .font(.system(size: 11.5))
                                    .foregroundColor(.gray)
                            }
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundColor(darkBarColor)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 18)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Divider()
                    .background(Color.gray.opacity(0.14))
                    .padding(.horizontal, 18)

                // Row 2: Unloading Point (Green Star Teardrop Pin)
                Button {
                    activeLocationField = .unloading
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            MapPinTeardropShape()
                                .fill(cleaningGreen)
                                .frame(width: 24, height: 28)
                            Image(systemName: "star.fill")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                                .offset(y: -4)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(unloadingAddress.isEmpty ? "Unloading Point" : unloadingAddress)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(darkBarColor)
                                .lineLimit(1)

                            if !unloadingAddress.isEmpty {
                                Text("Unloading Point")
                                    .font(.system(size: 11.5))
                                    .foregroundColor(.gray)
                            }
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundColor(darkBarColor)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 18)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(borderGray, lineWidth: 1.2)
            )
            .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 3)
            .padding(.top, 4)
        }
    }

    // MARK: - 3. Calendar Section (December, 2026)
    private var calendarSection: some View {
        VStack(spacing: 18) {
            HStack {
//                Text(currentMonthTitle)
//                    .font(.system(size: 22, weight: .bold))
//                    .foregroundColor(darkBarColor)
//
//                Spacer()

                // Orange Pill Month Selector Bar (Matching Screenshot Verbatim)
                HStack {
                    Button {
                        currentMonthTitle = "November, 2026"
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(currentMonthTitle)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(.white)

                    Spacer()

                    Button {
                        currentMonthTitle = "January, 2027"
                    } label: {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 10)
                .frame(height: 56)
                .background(accentOrange)
                .clipShape(Capsule())
            }

            // Weekday Headers
            LazyVGrid(columns: calendarColumns, spacing: 10) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(accentOrange)
                        .frame(maxWidth: .infinity)
                }
            }

            // Days 1 - 31 Grid
            LazyVGrid(columns: calendarColumns, spacing: 12) {
                ForEach(Array(calendarDays.enumerated()), id: \.offset) { _, day in
                    if let day = day {
                        let isSelected = selectedDay == day
                        let isPast = day < todayDay

                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                selectedDay = day
                            }
                        } label: {
                            Text("\(day)")
                                .font(.system(size: 15, weight: isSelected ? .bold : .medium))
                                .foregroundColor(
                                    isSelected
                                    ? .white
                                    : (isPast ? Color.gray.opacity(0.45) : darkBarColor)
                                )
                                .frame(width: 38, height: 42)
                                .background(isSelected ? accentOrange : Color.clear)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    } else {
                        Color.clear
                            .frame(width: 38, height: 42)
                    }
                }
            }
        }
    }

    // MARK: - 4. Pick Time Pills Section
    private var pickTimeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pick time")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(darkBarColor)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(timeSlots.enumerated()), id: \.offset) { index, time in
                        let isSelected = selectedTimeIndex == index

                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                selectedTimeIndex = index
                            }
                        } label: {
                            Text(time)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(isSelected ? .white : darkBarColor)
                                .padding(.horizontal, 24)
                                .frame(height: 48)
                                .background(isSelected ? accentOrange : Color.white)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(isSelected ? Color.clear : borderGray, lineWidth: 1.2)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - 5. Workers Stepper Row
    private var workersSection: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(accentOrange.opacity(0.10))
                    .frame(width: 52, height: 52)

                Image(systemName: "person.2.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(accentOrange)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Workers")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(darkBarColor)

                Text("Regular cost is $5/hr. Total\ncost will be calculated later")
                    .font(.system(size: 12.5))
                    .foregroundColor(.gray.opacity(0.85))
                    .lineSpacing(2)
            }

            Spacer()

            HStack(spacing: 10) {
                Button {
                    if workersCount > 0 {
                        workersCount -= 1
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(darkBarColor)
                        .frame(width: 34, height: 34)
                        .background(softGrayBg)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text("\(workersCount)")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(darkBarColor)
                    .frame(minWidth: 20)

                Button {
                    workersCount += 1
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(darkBarColor)
                        .frame(width: 34, height: 34)
                        .background(softGrayBg)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Section Separator
    private var sectionSeparator: some View {
        Rectangle()
            .fill(separatorGray)
            .frame(height: 8)
            .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers
    private func dialSupport() {
        guard let url = URL(string: "tel://\(supportPhoneDial)") else { return }
        #if os(iOS)
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            triggerAlert("Call \(supportPhoneDisplay) for assistance.")
        }
        #endif
    }

    private func handleProceed() {
        let dateText = "\(currentMonthTitle.replacingOccurrences(of: ",", with: "")) \(selectedDay)"
        let timeText = timeSlots[selectedTimeIndex]
        if let onProceed = onProceed {
            onProceed(loadingAddress, loadingCoordinate, unloadingAddress, unloadingCoordinate, dateText, timeText, workersCount)
        } else {
            triggerAlert(
                "Loading: \(loadingAddress.isEmpty ? "Not set" : loadingAddress)\n" +
                "Unloading: \(unloadingAddress.isEmpty ? "Not set" : unloadingAddress)\n" +
                "Schedule: \(dateText) at \(timeText)\n" +
                "Workers: \(workersCount)"
            )
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Full-Screen Interactive Map Picker Sheet (with GPS & Autocomplete Hints)
struct ShiftyVehicleMapPickerSheet: View {
    @Environment(\.dismiss) private var dismiss

    let title: String
    let isUnloading: Bool
    let initialAddress: String
    let initialCoordinate: CLLocationCoordinate2D
    let accentColor: Color
    let onConfirm: (String, CLLocationCoordinate2D) -> Void

    @StateObject private var locationManager = ShiftyLocationManager()
    @StateObject private var searchManager = ShiftyPlaceSearchManager()

    @State private var searchText: String = ""
    @State private var selectedCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090)
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090),
            span: MKCoordinateSpan(latitudeDelta: 0.04, longitudeDelta: 0.04)
        )
    )
    @State private var isProgrammaticMove: Bool = false
    @FocusState private var isSearchFocused: Bool

    private let geocoder = CLGeocoder()
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let softGrayBg = Color(red: 0.96, green: 0.97, blue: 0.98)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)

                    Spacer()

                    Color.clear
                        .frame(width: 40, height: 40)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(darkBarColor)

                // Map & Bottom Confirm Sheet
                ZStack(alignment: .bottom) {
                    Map(position: $cameraPosition) {
                        UserAnnotation()

                        Annotation("", coordinate: selectedCoordinate, anchor: .bottom) {
                            ZStack {
                                MapPinTeardropShape()
                                    .fill(Color.white)
                                    .frame(width: 48, height: 56)
                                    .shadow(color: .black.opacity(0.18), radius: 8, x: 0, y: 5)

                                MapPinTeardropShape()
                                    .fill(accentColor)
                                    .frame(width: 38, height: 45)
                                    .offset(y: -1)

                                Image(systemName: isUnloading ? "star.fill" : "circle.fill")
                                    .font(.system(size: isUnloading ? 14 : 11, weight: .bold))
                                    .foregroundColor(.white)
                                    .offset(y: -5)
                            }
                        }
                    }
                    .mapStyle(.standard(elevation: .flat, emphasis: .muted))
                    .ignoresSafeArea(edges: .bottom)
                    .onMapCameraChange(frequency: .onEnd) { context in
                        if isProgrammaticMove {
                            isProgrammaticMove = false
                            return
                        }
                        if !isSearchFocused {
                            selectedCoordinate = context.region.center
                            reverseGeocode(coordinate: context.region.center)
                        }
                    }

                    // GPS Button + Search & Confirm Sheet
                    VStack(spacing: 14) {
                        HStack {
                            Spacer()
                            Button {
                                isSearchFocused = false
                                searchManager.clearSuggestions()
                                locationManager.requestLocation()
                                if let coord = locationManager.userCoordinate {
                                    selectedCoordinate = coord
                                    moveCamera(to: coord, zoomSpan: 0.015)
                                    reverseGeocode(coordinate: coord)
                                }
                            } label: {
                                Image(systemName: "scope")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(darkBarColor)
                                    .frame(width: 48, height: 48)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.14), radius: 8, x: 0, y: 4)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 18)

                        VStack(spacing: 14) {
                            // Search Field
                            HStack(spacing: 12) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.gray)

                                TextField("Search \(title.lowercased())...", text: $searchText)
                                    .font(.system(size: 15, weight: .medium))
                                    .focused($isSearchFocused)
                                    .autocorrectionDisabled(true)
                                    .submitLabel(.search)
                                    .onChange(of: searchText) { _, newValue in
                                        if isSearchFocused {
                                            searchManager.updateQuery(newValue, forPickup: !isUnloading)
                                        }
                                    }
                                    .onSubmit {
                                        searchDirectAddress(searchText)
                                    }

                                if !searchText.isEmpty {
                                    Button {
                                        searchText = ""
                                        searchManager.clearSuggestions()
                                        isSearchFocused = true
                                    } label: {
                                        Image(systemName: "xmark")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.gray)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 14)
                            .frame(height: 48)
                            .background(softGrayBg)
                            .cornerRadius(14)

                            // Live Autocomplete Hints
                            if !searchManager.suggestions.isEmpty {
                                ScrollView(showsIndicators: false) {
                                    VStack(spacing: 0) {
                                        ForEach(searchManager.suggestions, id: \.self) { suggestion in
                                            Button {
                                                selectSuggestion(suggestion)
                                            } label: {
                                                HStack(spacing: 12) {
                                                    Image(systemName: "mappin.circle.fill")
                                                        .foregroundColor(accentColor)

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
                                                    .padding(.leading, 38)
                                            }
                                        }
                                    }
                                }
                                .frame(maxHeight: 160)
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.18), lineWidth: 1)
                                )
                            }

                            Button {
                                let finalAddress = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
                                onConfirm(finalAddress.isEmpty ? title : finalAddress, selectedCoordinate)
                                dismiss()
                            } label: {
                                Text("Confirm \(title)")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 52)
                                    .background(accentColor)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(20)
                        .padding(.bottom, 16)
                        .background(Color.white)
                        .clipShape(RoundedCorner(radius: 28, corners: [.topLeft, .topRight]))
                        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: -4)
                    }
                }
            }
        }
        .onAppear {
            searchText = initialAddress
            selectedCoordinate = initialCoordinate
            moveCamera(to: initialCoordinate, zoomSpan: 0.04)
            locationManager.requestLocation()
        }
    }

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
            let name = item.placemark.title ?? trimmed
            let span = item.placemark.thoroughfare == nil ? 0.08 : 0.015

            DispatchQueue.main.async {
                searchText = name
                selectedCoordinate = coord
                moveCamera(to: coord, zoomSpan: span)
            }
        }
    }

    private func selectSuggestion(_ suggestion: MKLocalSearchCompletion) {
        isSearchFocused = false
        searchManager.clearSuggestions()

        searchManager.resolveCoordinate(for: suggestion) { coordinate, fullName in
            DispatchQueue.main.async {
                searchText = fullName
                if let coord = coordinate {
                    selectedCoordinate = coord
                    moveCamera(to: coord, zoomSpan: 0.05)
                }
            }
        }
    }

    private func moveCamera(to coordinate: CLLocationCoordinate2D, zoomSpan: Double = 0.04) {
        isProgrammaticMove = true
        let shiftedCenter = CLLocationCoordinate2D(
            latitude: coordinate.latitude - (zoomSpan * 0.25),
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
                    searchText = parts.joined(separator: ", ")
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ShiftyVehicleConfirmLocationView()
}
