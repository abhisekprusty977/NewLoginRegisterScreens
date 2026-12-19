//
//  ShiftyOffersView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

//
//  ScreenTwentyFive.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Just For You Card Model
struct JustForYouOffer: Identifiable {
    let id = UUID()
    let title: String
    let discount: String
    let icon: String
    let gradientColors: [Color]
}

// MARK: - Main View
struct ShiftyOffersView: View {
    @State private var selectedBottomTab: Int = 2 // Offers tab active
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)

    private let justForYouOffers: [JustForYouOffer] = [
        JustForYouOffer(
            title: "Painting Service",
            discount: "Save 30%",
            icon: "paintbrush.fill",
            gradientColors: [
                Color(red: 0.42, green: 0.74, blue: 0.99),
                Color(red: 0.16, green: 0.57, blue: 0.92)
            ]
        ),
        JustForYouOffer(
            title: "Shifting Service",
            discount: "20% Off",
            icon: "house.fill",
            gradientColors: [
                Color(red: 0.08, green: 0.66, blue: 0.36),
                Color(red: 0.04, green: 0.50, blue: 0.28)
            ]
        ),
        JustForYouOffer(
            title: "Vehicle Service",
            discount: "Save 30%",
            icon: "box.truck.fill",
            gradientColors: [
                Color(red: 0.96, green: 0.32, blue: 0.50),
                Color(red: 0.86, green: 0.18, blue: 0.38)
            ]
        )
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Header Matching Mockup
                headerSection

                // 2. White Rounded Content Sheet
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 26) {
                        // Latest Offers Section (Horizontal Cards: HOME40 + Summer NEW50)
                        latestOffersSection
                            .padding(.top, 22)

                        // Limited Offer Section (Featured Orange Truck Banner: GO20)
                        limitedOfferSection

                        // Just For You Horizontal Row
                        justForYouSection
                    }
                    .padding(.bottom, 120) // Space for custom bottom tab bar
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }

            // 3. Custom Curved Dark Bottom Tab Bar (Offers Elevated)
            CurvedOffersTabBar(
                selectedTab: $selectedBottomTab,
                accentOrange: accentOrange,
                barColor: darkBarColor
            )
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .alert("Shifty Offers", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Matching Mockup
    private var headerSection: some View {
        HStack {
            // Left: 2x2 Grid Icon (Top-right square dimmed gray)
            Button {
                triggerAlert("Menu grid tapped")
            } label: {
                VStack(spacing: 4) {
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white)
                            .frame(width: 9, height: 9)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.45))
                            .frame(width: 9, height: 9)
                    }
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white)
                            .frame(width: 9, height: 9)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white)
                            .frame(width: 9, height: 9)
                    }
                }
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer()

            // Center: Offers Title
            Text("Offers")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right: Bell Icon with Orange Notification Dot
            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)

                    Circle()
                        .fill(accentOrange)
                        .frame(width: 7, height: 7)
                        .offset(x: 3, y: -3)
                }
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .background(darkBarColor)
    }

    // MARK: - 2. Latest Offers Section (Horizontal Carousel)
    private var latestOffersSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Latest Offers")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(.primary)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    // Card 1: Purple 40% OFF Cleaning Card (Code: HOME40)
                    Button {
                        UIPasteboard.general.string = "HOME40"
                        triggerAlert("Promo code HOME40 copied to clipboard!")
                    } label: {
                        ZStack(alignment: .leading) {
                            LinearGradient(
                                colors: [
                                    Color(red: 0.72, green: 0.45, blue: 1.00),
                                    Color(red: 0.56, green: 0.36, blue: 0.96)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )

                            // Right-side illustration placeholder
                            // Replace with Image("CleaningOfferWoman").resizable().scaledToFit() once added to Assets.xcassets
                            HStack {
                                Spacer()
                                Image(systemName: "person.fill")
                                    .font(.system(size: 68))
                                    .foregroundColor(.white.opacity(0.24))
                                    .padding(.trailing, 14)
                                    .offset(y: 12)
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                Text("40% OFF")
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundColor(.white)

                                Text("On First Cleaning Service")
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundColor(.white.opacity(0.95))

                                Spacer(minLength: 4)

                                HStack(spacing: 4) {
                                    Text("Code :")
                                        .font(.system(size: 13.5, weight: .regular))
                                        .foregroundColor(.white.opacity(0.9))
                                    Text("HOME40")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .padding(18)
                        }
                        .frame(width: 265, height: 134)
                        .cornerRadius(18)
                    }
                    .buttonStyle(.plain)

                    // Card 2: Yellow/Amber Summer New User Offer (Code: NEW50)
                    Button {
                        UIPasteboard.general.string = "NEW50"
                        triggerAlert("Promo code NEW50 copied to clipboard!")
                    } label: {
                        ZStack(alignment: .leading) {
                            LinearGradient(
                                colors: [
                                    Color(red: 1.00, green: 0.78, blue: 0.14),
                                    Color(red: 0.98, green: 0.65, blue: 0.08)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Summer")
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundColor(.white)

                                Text("New User Offer !!")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.95))

                                Spacer(minLength: 4)

                                HStack(spacing: 4) {
                                    Text("Code :")
                                        .font(.system(size: 13.5, weight: .regular))
                                        .foregroundColor(.white.opacity(0.9))
                                    Text("NEW50")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .padding(18)
                        }
                        .frame(width: 210, height: 134)
                        .cornerRadius(18)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - 3. Limited Offer Section (Featured Orange Truck Banner)
    private var limitedOfferSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Limited Offer")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(.primary)
                .padding(.horizontal, 20)

            Button {
                UIPasteboard.general.string = "GO20"
                triggerAlert("Promo code GO20 copied to clipboard!")
            } label: {
                ZStack(alignment: .leading) {
                    LinearGradient(
                        colors: [
                            Color(red: 1.00, green: 0.48, blue: 0.16),
                            Color(red: 0.96, green: 0.36, blue: 0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Soft decorative circle on right side behind truck
                    Circle()
                        .fill(Color.white.opacity(0.10))
                        .frame(width: 240, height: 240)
                        .offset(x: 150, y: 20)

                    // Right-side truck illustration placeholder
                    // Replace with Image("OfferTruck").resizable().scaledToFit() once added to Assets.xcassets
                    HStack {
                        Spacer()
                        Image(systemName: "box.truck.fill")
                            .font(.system(size: 92))
                            .foregroundColor(.white.opacity(0.26))
                            .padding(.trailing, 18)
                            .offset(y: 10)
                    }

                    VStack(alignment: .leading, spacing: 0) {
                        // Limited Offer Pill Badge
                        HStack(spacing: 5) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 10))
                            Text("Limited Offer")
                                .font(.system(size: 11.5, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.24))
                        .clipShape(Capsule())
                        .padding(.bottom, 14)
                        .padding(.top, 10)

                        Text("20% OFF")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)

                        Text("Online Payment")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.95))
                            .padding(.top, 2)

                        Spacer()

                        Text("Code :")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))

                        Text("GO20")
                            .font(.system(size: 28, weight: .heavy))
                            .foregroundColor(.white)
                    }
                    .padding(22)
                }
                .frame(height: 196)
                .cornerRadius(22)
                .shadow(color: accentOrange.opacity(0.28), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - 4. Just For You Section
    private var justForYouSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Just for you")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(.primary)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(justForYouOffers) { offer in
                        JustForYouOfferCard(offer: offer) {
                            triggerAlert("\(offer.title) — \(offer.discount) selected!")
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - Helper
    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Compact Promo Card (HOME40 / NEW50)
struct CompactPromoCard: View {
    let badge: String
    let title: String
    let subtitle: String
    let code: String
    let gradientColors: [Color]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                Text(badge)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.24))
                    .clipShape(Capsule())

                Text(title)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 2)

                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.9))

                Spacer()

                Text("Code: \(code)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.black.opacity(0.18))
                    .cornerRadius(8)
            }
            .padding(16)
            .frame(width: 220, height: 138, alignment: .leading)
            .background(
                LinearGradient(
                    colors: gradientColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(18)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Just For You Vertical Offer Card
struct JustForYouOfferCard: View {
    let offer: JustForYouOffer
    let action: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            // Circular Icon Badge
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 58, height: 58)

                Image(systemName: offer.icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
            }
            .padding(.top, 6)

            // Service Title & Discount
            VStack(spacing: 4) {
                Text(offer.title)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.92))
                    .lineLimit(1)

                Text(offer.discount)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }

            // ORDER NOW Pill Button
            Button(action: action) {
                Text("ORDER NOW")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(Color.white.opacity(0.24))
                    .cornerRadius(10)
            }
            .buttonStyle(.plain)
            .padding(.top, 6)
        }
        .padding(16)
        .frame(width: 152, height: 200)
        .background(
            LinearGradient(
                colors: offer.gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(22)
    }
}

// MARK: - Custom Curved Dark Bottom Tab Bar (Offers Elevated)
struct CurvedOffersTabBar: View {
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

                        // History Tab
                        tabButton(index: 1, icon: "doc.text.fill")

                        // Offers Elevated Placeholder Slot
                        VStack(spacing: 4) {
                            Spacer()
                            Text("Offers")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(selectedTab == 2 ? .white : .gray)
                                .padding(.bottom, 18)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedTab = 2
                        }

                        // Profile Tab
                        tabButton(index: 3, icon: "person.fill")
                    }
                )

            // Elevated White Offers Circle
            HStack(spacing: 0) {
                Spacer().frame(maxWidth: .infinity)
                Spacer().frame(maxWidth: .infinity)

                Button {
                    selectedTab = 2
                } label: {
                    ZStack {
                        Circle()
                            .fill(barColor)
                            .frame(width: 72, height: 72)

                        Circle()
                            .fill(Color.white)
                            .frame(width: 56, height: 56)
                            .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)

                        Image(systemName: "ticket.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(accentOrange)
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)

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

// MARK: - Preview
#Preview {
    ShiftyOffersView()
}
