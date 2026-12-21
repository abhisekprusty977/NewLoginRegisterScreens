//
//  ShiftyPaintingServiceView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Painting Promo Banner Model
struct ShiftyPaintingPromoBanner: Identifiable {
    let id = UUID()
    let badgeIcon: String
    let badgeText: String
    let discountTitle: String
    let subtitle: String
    let backgroundColors: [Color]
    let imageName: String
}

// MARK: - Painting Package Option Model
struct ShiftyPaintingOption: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let emoji: String
    let badgeBackground: Color
    var isCustom: Bool = false
}

// MARK: - Paint Color Swatch Model
struct ShiftyPaintColor: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let color: Color
}

// MARK: - Main View
struct ShiftyPaintingServiceView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Callback to proceed to Location / Schedule screen
    var onProceed: ((ShiftyPaintingOption, ShiftyPaintColor, Int) -> Void)?
    
    // Interactive State (matched verbatim to Painting.pdf)
    @State private var selectedOptionIndex: Int = 0
    @State private var requiredPersons: Int = 0
    @State private var showCustomSheet: Bool = false
    @State private var showColorSheet: Bool = false
    @State private var customTitle: String = ""
    @State private var customSubtitle: String = ""
    
    // Color Selection State
    private let paintColors: [ShiftyPaintColor] = [
        ShiftyPaintColor(name: "Pure White", color: Color(red: 0.97, green: 0.97, blue: 0.98)),
        ShiftyPaintColor(name: "Warm Cream", color: Color(red: 0.98, green: 0.94, blue: 0.84)),
        ShiftyPaintColor(name: "Sky Blue", color: Color(red: 0.72, green: 0.87, blue: 0.98)),
        ShiftyPaintColor(name: "Mint Green", color: Color(red: 0.74, green: 0.92, blue: 0.80)),
        ShiftyPaintColor(name: "Soft Peach", color: Color(red: 0.99, green: 0.82, blue: 0.72)),
        ShiftyPaintColor(name: "Lavender", color: Color(red: 0.87, green: 0.82, blue: 0.98)),
        ShiftyPaintColor(name: "Sunny Yellow", color: Color(red: 1.00, green: 0.91, blue: 0.56)),
        ShiftyPaintColor(name: "Slate Gray", color: Color(red: 0.65, green: 0.69, blue: 0.74))
    ]
    @State private var selectedColor: ShiftyPaintColor = ShiftyPaintColor(
        name: "Warm Cream",
        color: Color(red: 0.98, green: 0.94, blue: 0.84)
    )
    
    // Alerts
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    
    // Promo Banners matched verbatim to Painting.pdf
    private let promoBanners: [ShiftyPaintingPromoBanner] = [
        ShiftyPaintingPromoBanner(
            badgeIcon: "bolt.fill",
            badgeText: "Limited Offer",
            discountTitle: "40% OFF",
            subtitle: "On First Cleaning Service",
            backgroundColors: [
                Color(red: 1.00, green: 0.78, blue: 0.14),
                Color(red: 1.00, green: 0.58, blue: 0.16)
            ],
            imageName: "painting_promo_yellow"
        ),
        ShiftyPaintingPromoBanner(
            badgeIcon: "star.fill",
            badgeText: "New User",
            discountTitle: "10% OFF",
            subtitle: "Online Payment",
            backgroundColors: [
                Color(red: 0.93, green: 0.29, blue: 0.08),
                Color(red: 0.82, green: 0.20, blue: 0.04)
            ],
            imageName: "painting_promo_red"
        )
    ]
    
    // Painting Options matched verbatim to Painting.pdf
    @State private var paintingOptions: [ShiftyPaintingOption] = [
        ShiftyPaintingOption(
            title: "Full House",
            subtitle: "3 room, 1 Kitchen",
            emoji: "🏠",
            badgeBackground: Color(red: 0.92, green: 0.96, blue: 1.00)
        ),
        ShiftyPaintingOption(
            title: "Large House",
            subtitle: "4 room, 2 Kitchen",
            emoji: "🏡",
            badgeBackground: Color(red: 1.00, green: 0.95, blue: 0.88)
        ),
        ShiftyPaintingOption(
            title: "Others",
            subtitle: "Backyeard & Garage",
            emoji: "🖌️",
            badgeBackground: Color(red: 0.96, green: 0.92, blue: 1.00)
        )
    ]
    
    // Color Palette matched to Painting.pdf & Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let paintingYellow = Color(red: 1.00, green: 0.68, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let softGrayBg = Color(red: 0.96, green: 0.97, blue: 0.98)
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
                        VStack(alignment: .leading, spacing: 20) {
                            // Title Row: "Painting" + "+ Custom" button & Subtitle
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .center) {
                                    HStack(spacing: 10) {
                                        Image(systemName: "paintbrush.pointed.fill")
                                            .font(.system(size: 22, weight: .semibold))
                                            .foregroundColor(paintingYellow)
                                            .shadow(color: paintingYellow.opacity(0.32), radius: 6, x: 0, y: 3)
                                        
                                        Text("Painting")
                                            .font(.system(size: 24, weight: .bold))
                                            .foregroundColor(darkBarColor)
                                    }
                                    
                                    Spacer()
                                    
                                    Button {
                                        showCustomSheet = true
                                    } label: {
                                        HStack(spacing: 5) {
                                            Image(systemName: "plus")
                                                .font(.system(size: 12, weight: .bold))
                                            Text("Custom")
                                                .font(.system(size: 13.5, weight: .semibold))
                                        }
                                        .foregroundColor(accentOrange)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(accentOrange.opacity(0.10))
                                        .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                                
                                Text("Select your rooms and place correctly in order\nto measure estimated cost.")
                                    .font(.system(size: 13.5))
                                    .foregroundColor(.gray.opacity(0.85))
                                    .lineSpacing(3)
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
                            
                            // Painting Options Cards + Choose Color Trigger
                            VStack(spacing: 14) {
                                ForEach(Array(paintingOptions.enumerated()), id: \.element.id) { index, option in
                                    let isSelected = selectedOptionIndex == index
                                    
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.18)) {
                                            selectedOptionIndex = index
                                        }
                                    } label: {
                                        paintingOptionCard(option: option, isSelected: isSelected)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 20)
                            
                            Divider()
                                .background(Color.gray.opacity(0.14))
                                .padding(.horizontal, 20)
                            
                            // Required Person Stepper Row
                            requiredPersonSection
                                .padding(.horizontal, 20)
                                .padding(.bottom, 16)
                        }
                    }
                    
                    // Bottom Full-Width Yellow Proceed Button (Matching Screenshot Verbatim)
                    VStack(spacing: 0) {
                        Button {
                            handleProceed()
                        } label: {
                            Text("Proceed")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Color(red: 0.99, green: 0.72, blue: 0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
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
        .sheet(isPresented: $showColorSheet) {
            colorPickerSheet
                .presentationDetents([.height(340)])
                .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showCustomSheet) {
            customOrderSheet
                .presentationDetents([.height(300)])
                .presentationCornerRadius(24)
        }
        .alert("Painting Service", isPresented: $showAlert) {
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
            
            Text("Painting Service")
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
    private func promoBannerCard(_ banner: ShiftyPaintingPromoBanner) -> some View {
        ZStack(alignment: .trailing) {
            LinearGradient(
                colors: banner.backgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            Circle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 140, height: 140)
                .offset(x: 24, y: 20)
            
            if UIImage(named: banner.imageName) != nil {
                Image(banner.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 150)
                    .padding(.trailing, 4)
            } else {
                Image(systemName: "paintroller.fill")
                    .font(.system(size: 62, weight: .light))
                    .foregroundColor(.white.opacity(0.24))
                    .padding(.trailing, 20)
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
    
    // MARK: - 3. Painting Option Card (Full House / Large House / Others)
    private func paintingOptionCard(option: ShiftyPaintingOption, isSelected: Bool) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(option.badgeBackground)
                    .frame(width: 60, height: 60)
                
                Text(option.emoji)
                    .font(.system(size: 28))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(option.title)
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(darkBarColor)
                
                Text(option.subtitle)
                    .font(.system(size: 12.5))
                    .foregroundColor(.gray.opacity(0.75))
            }
            
            Spacer()
            
            if isSelected {
                Button {
                    showColorSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(selectedColor.color)
                            .frame(width: 14, height: 14)
                            .overlay(Circle().stroke(Color.gray.opacity(0.35), lineWidth: 1))
                        
                        Text("Choose Color")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(darkBarColor)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(softGrayBg)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            } else {
                Circle()
                    .stroke(Color.gray.opacity(0.28), lineWidth: 1.5)
                    .frame(width: 22, height: 22)
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(isSelected ? accentOrange : borderGray, lineWidth: isSelected ? 1.8 : 1.1)
        )
        .shadow(color: .black.opacity(0.03), radius: 8, x: 0, y: 3)
    }
    
    // MARK: - 4. Required Person Stepper Row
    private var requiredPersonSection: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(softGrayBg)
                    .frame(width: 52, height: 52)
                
                if UIImage(named: "person 1") != nil {
                    Image("person 1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 52, height: 52)
                        .clipShape(Circle())
                } else {
                    // Fallback matching golden-yellow worker silhouette
                    Image(systemName: "person.fill")
                        .font(.system(size: 23, weight: .semibold))
                        .foregroundColor(Color(red: 0.99, green: 0.72, blue: 0.15))
                }
            }
            
            VStack(alignment: .leading, spacing: 3) {
                Text("Required Person")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(darkBarColor)
                
                Text("Regular cost is $5/hr Total\ncost will be calculated later")
                    .font(.system(size: 12.5))
                    .foregroundColor(.gray.opacity(0.85))
                    .lineSpacing(2)
            }
            
            Spacer()
            
            HStack(spacing: 10) {
                Button {
                    if requiredPersons > 0 {
                        requiredPersons -= 1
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
                
                Text("\(requiredPersons)")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(darkBarColor)
                    .frame(minWidth: 20)
                
                Button {
                    requiredPersons += 1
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
    
    // MARK: - 5. Choose Color Sheet
    private var colorPickerSheet: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 4)
        
        return VStack(spacing: 18) {
            Text("Choose Paint Color")
                .font(.system(size: 18, weight: .bold))
                .padding(.top, 20)
            
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(paintColors) { swatch in
                    let isChosen = swatch.id == selectedColor.id
                    Button {
                        selectedColor = swatch
                        showColorSheet = false
                    } label: {
                        VStack(spacing: 6) {
                            Circle()
                                .fill(swatch.color)
                                .frame(width: 48, height: 48)
                                .overlay(
                                    Circle()
                                        .stroke(isChosen ? accentOrange : Color.gray.opacity(0.28), lineWidth: isChosen ? 2.5 : 1)
                                )
                                .overlay(
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(darkBarColor)
                                        .opacity(isChosen ? 1 : 0)
                                )
                            
                            Text(swatch.name)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(darkBarColor)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
        }
    }
    
    // MARK: - 6. Custom Order Sheet
    private var customOrderSheet: some View {
        VStack(spacing: 16) {
            Text("Add Custom Painting Area")
                .font(.system(size: 18, weight: .bold))
                .padding(.top, 20)
            
            TextField("Title (e.g. Office Room, Balcony)", text: $customTitle)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(softGrayBg)
                .cornerRadius(12)
                .padding(.horizontal, 20)
            
            TextField("Details (e.g. 2 walls, 1 ceiling)", text: $customSubtitle)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(softGrayBg)
                .cornerRadius(12)
                .padding(.horizontal, 20)
            
            Button {
                let title = customTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                let subtitle = customSubtitle.trimmingCharacters(in: .whitespacesAndNewlines)
                if !title.isEmpty {
                    let option = ShiftyPaintingOption(
                        title: title,
                        subtitle: subtitle.isEmpty ? "Custom area" : subtitle,
                        emoji: "🎨",
                        badgeBackground: Color(red: 0.96, green: 0.97, blue: 0.98),
                        isCustom: true
                    )
                    paintingOptions.append(option)
                    selectedOptionIndex = paintingOptions.count - 1
                    customTitle = ""
                    customSubtitle = ""
                }
                showCustomSheet = false
            } label: {
                Text("Add Area")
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
        let selected = paintingOptions[selectedOptionIndex]
        if let onProceed = onProceed {
            onProceed(selected, selectedColor, requiredPersons)
        } else {
            triggerAlert(
                "Selected: \(selected.title) (\(selected.subtitle))\n" +
                "Color: \(selectedColor.name)\n" +
                "Required Person: \(requiredPersons)"
            )
        }
    }
    
    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyPaintingServiceView()
}
