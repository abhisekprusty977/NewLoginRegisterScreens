//
//  ShiftyHistoryView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI
import MapKit

// MARK: - History Status Enum
enum BookingStatus: String {
    case active = "Active"
    case cancelled = "Cancelled"
    case done = "Done"

    var badgeColor: Color {
        switch self {
        case .active:
            return Color(red: 0.25, green: 0.76, blue: 0.35) // Green
        case .cancelled:
            return Color(red: 1.00, green: 0.44, blue: 0.14) // Orange
        case .done:
            return Color(red: 0.11, green: 0.12, blue: 0.14) // Dark Charcoal
        }
    }
}

// MARK: - History Item Model
struct ServiceHistoryItem: Identifiable {
    let id = UUID()
    let title: String
    let dateString: String
    let address: String
    let status: BookingStatus
    let coordinate: CLLocationCoordinate2D
}

// MARK: - Main View
struct ShiftyHistoryView: View {
    @State private var selectedBottomTab: Int = 1 // History tab active
    @State private var isGridView: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.97, green: 0.97, blue: 0.98)

    // Sample data matching History.pdf with real coordinates (PA, USA area)
    private let historyItems: [ServiceHistoryItem] = [
        ServiceHistoryItem(
            title: "House Shifting Service",
            dateString: "Friday, May 11, 2021",
            address: "3329  Joyce Stree, PA, USA",
            status: .active,
            coordinate: CLLocationCoordinate2D(latitude: 40.4406, longitude: -79.9959)
        ),
        ServiceHistoryItem(
            title: "Painting Service",
            dateString: "Friday, May 11, 2021",
            address: "3329  Joyce Stree, PA, USA",
            status: .cancelled,
            coordinate: CLLocationCoordinate2D(latitude: 40.4510, longitude: -79.9780)
        ),
        ServiceHistoryItem(
            title: "Cleaning Service",
            dateString: "Sunday, Janurary 03, 2021",
            address: "3329  Joyce Stree, PA, USA",
            status: .done,
            coordinate: CLLocationCoordinate2D(latitude: 40.4320, longitude: -80.0080)
        )
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Navigation Bar
                topHeaderBar

                // 2. Rounded White Sheet Container
                VStack(spacing: 0) {
                    // Sub-header: "This Month" + Filter & Grid Toggle Icons
                    filterHeaderRow

                    Divider()
                        .background(Color.gray.opacity(0.18))

                    // Scrollable List of History Cards with Original MapKit Maps
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 18) {
                            ForEach(historyItems) { item in
                                HistoryBookingCard(item: item) {
                                    triggerAlert("\(item.title) (\(item.status.rawValue)) selected")
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 120) // Space for custom bottom tab bar
                    }
                    .background(sheetBackground)
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }

            // 3. Custom Curved Dark Bottom Tab Bar (History Elevated)
            CurvedHistoryTabBar(
                selectedTab: $selectedBottomTab,
                accentOrange: accentOrange,
                barColor: darkBarColor
            )
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .alert("Shifty", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Top Header Bar
    private var topHeaderBar: some View {
        HStack {
            Button {
                triggerAlert("Menu grid tapped")
            } label: {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)

            Spacer()

            Text("History")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)

                    Circle()
                        .fill(accentOrange)
                        .frame(width: 8, height: 8)
                        .offset(x: 2, y: -2)
                }
                .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    // MARK: - Filter Header Row
    private var filterHeaderRow: some View {
        HStack {
            Text("This Month")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.primary)

            Spacer()

            HStack(spacing: 18) {
                Button {
                    triggerAlert("Filter options tapped")
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.primary)
                }
                .buttonStyle(.plain)

                Rectangle()
                    .fill(Color.gray.opacity(0.25))
                    .frame(width: 1, height: 22)

                Button {
                    isGridView.toggle()
                    triggerAlert(isGridView ? "Switched to Grid view" : "Switched to List view")
                } label: {
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.primary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }

    // MARK: - Helper
    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - History Booking Card (With Original MapKit Map)
struct HistoryBookingCard: View {
    let item: ServiceHistoryItem
    let onTap: () -> Void

    @State private var position: MapCameraPosition

    init(item: ServiceHistoryItem, onTap: @escaping () -> Void) {
        self.item = item
        self.onTap = onTap
        let region = MKCoordinateRegion(
            center: item.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
        _position = State(initialValue: .region(region))
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                // 1. Original Interactive MapKit Map Snapshot Area
                ZStack(alignment: .topLeading) {
                    Map(position: $position, interactionModes: []) {
                        Annotation("", coordinate: item.coordinate) {
                            YellowMapPin()
                        }
                    }
                    .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
                    .frame(height: 122)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Status Pill Badge (Active / Cancelled / Done)
                    Text(item.status.rawValue)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 9)
                        .background(item.status.badgeColor)
                        .clipShape(Capsule())
                        .padding(.top, 10)
                        .padding(.leading, 8)
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)

                // 2. Service Title & Date
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.system(size: 17.5, weight: .bold))
                        .foregroundColor(.primary)

                    Text(item.dateString)
                        .font(.system(size: 13.5))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)

                // Subtle Divider
                Divider()
                    .background(Color.gray.opacity(0.18))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)

                // 3. Address Row with Green Star Pin
                HStack(spacing: 10) {
                    ZStack {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color(red: 0.25, green: 0.76, blue: 0.35))
                            .rotationEffect(.degrees(180))

                        Image(systemName: "star.fill")
                            .font(.system(size: 7.5))
                            .foregroundColor(.white)
                            .offset(y: -2)
                    }

                    Text(item.address)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 14)
            }
            .background(Color.white)
            .cornerRadius(22)
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Custom Yellow Map Pin
struct YellowMapPin: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 1.00, green: 0.85, blue: 0.20).opacity(0.30))
                .frame(width: 44, height: 44)

            ZStack {
                Image(systemName: "drop.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Color(red: 1.00, green: 0.82, blue: 0.16))
                    .rotationEffect(.degrees(180))
                    .shadow(color: .black.opacity(0.15), radius: 2, x: 0, y: 1)

                Circle()
                    .fill(Color.white)
                    .frame(width: 10, height: 10)
                    .offset(y: -3)
            }
        }
    }
}

// MARK: - Custom Curved Dark Bottom Tab Bar (History Elevated)
struct CurvedHistoryTabBar: View {
    @Binding var selectedTab: Int
    let accentOrange: Color
    let barColor: Color

    var body: some View {
        ZStack(alignment: .top) {
            // Dark Bar Body
            Rectangle()
                .fill(barColor)
                .frame(height: 82)
                .overlay(
                    HStack(spacing: 0) {
                        // Home Tab
                        tabButton(index: 0, icon: "house.fill")

                        // History Elevated Placeholder Slot
                        VStack(spacing: 4) {
                            Spacer()
                            Text("History")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(selectedTab == 1 ? .white : .gray)
                                .padding(.bottom, 18)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedTab = 1
                        }

                        // Offers / Ticket Tab
                        tabButton(index: 2, icon: "ticket.fill")

                        // Profile Tab
                        tabButton(index: 3, icon: "person.fill")
                    }
                )

            // Elevated White History Circle
            HStack(spacing: 0) {
                Spacer().frame(maxWidth: .infinity)

                Button {
                    selectedTab = 1
                } label: {
                    ZStack {
                        Circle()
                            .fill(barColor)
                            .frame(width: 72, height: 72)

                        Circle()
                            .fill(Color.white)
                            .frame(width: 56, height: 56)
                            .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)

                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(accentOrange)
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)

                Spacer().frame(maxWidth: .infinity)
                Spacer().frame(maxWidth: .infinity)
            }
            .offset(y: -26)
        }
    }

    private func tabButton(index: Int, icon: String) -> some View {
        Button {
            selectedTab = index
        } label: {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(selectedTab == index ? accentOrange : .white.opacity(0.85))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, 14)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Selective Rounded Corner Shape
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview
#Preview {
    ShiftyHistoryView()
}
