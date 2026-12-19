//
//  ShiftyCommercialShiftingView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ShiftyCommercialShiftingView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to proceed to Schedule Shifting / Location screen
    var onProceed: (() -> Void)?

    // Interactive State (pre-filled verbatim from Commercial Shifting.pdf)
    @State private var selectedFloorSize: String = "Large (200 Sqft+)"
    @State private var selectedIndustryType: String = "Chemical Supplier"
    @State private var notesText: String = ""

    @State private var heavyItemsCount: Int = 3
    @State private var workersCount: Int = 1
    @State private var electricianCount: Int = 1

    @State private var showAddIndustrySheet: Bool = false
    @State private var customIndustryInput: String = ""

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Dropdown Options
    private let floorSizes: [String] = [
        "Small (Below 100 Sqft)",
        "Medium (100 - 200 Sqft)",
        "Large (200 Sqft+)",
        "Warehouse (500 Sqft+)"
    ]

    @State private var industryTypes: [String] = [
        "Chemical Supplier",
        "Manufacturing Plant",
        "Logistics & Warehouse",
        "Retail & Wholesale",
        "Food & Beverage",
        "IT & Electronics"
    ]

    // Color Palette matched strictly to Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let fieldBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let borderGray = Color.gray.opacity(0.18)
    private let separatorGray = Color(red: 0.94, green: 0.94, blue: 0.95)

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
                            // Industry Size & Form Section
                            industrySizeSection
                                .padding(.horizontal, 20)
                                .padding(.top, 24)
                                .padding(.bottom, 22)

                            sectionSeparator

                            // Heavy Item, Workers & Electrician Steppers
                            VStack(spacing: 18) {
                                serviceAddonRow(
                                    icon: "shippingbox.fill",
                                    iconBackground: Color(red: 0.92, green: 0.93, blue: 0.99),
                                    iconColor: Color(red: 0.45, green: 0.52, blue: 0.96),
                                    title: "Heavy Item",
                                    subtitle: "For automated machines\nwe charge $10 per item",
                                    count: $heavyItemsCount
                                )

                                Divider()
                                    .background(Color.gray.opacity(0.14))
                                    .padding(.leading, 68)

                                serviceAddonRow(
                                    icon: "person.2.fill",
                                    iconBackground: Color(red: 1.00, green: 0.94, blue: 0.90),
                                    iconColor: accentOrange,
                                    title: "Workers",
                                    subtitle: "Regular cost is $5/hr. Total\ncost will be calculated later",
                                    count: $workersCount
                                )

                                Divider()
                                    .background(Color.gray.opacity(0.14))
                                    .padding(.leading, 68)

                                serviceAddonRow(
                                    icon: "bolt.fill",
                                    iconBackground: Color(red: 0.91, green: 0.96, blue: 1.00),
                                    iconColor: Color(red: 0.14, green: 0.58, blue: 0.96),
                                    title: "Electrician",
                                    subtitle: "Regular cost is $10/hr. Total\ncost will be calculated later",
                                    count: $electricianCount
                                )
                            }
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
                                .cornerRadius(16)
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
        .sheet(isPresented: $showAddIndustrySheet) {
            addIndustrySheetView
                .presentationDetents([.height(240)])
                .presentationCornerRadius(24)
        }
        .alert("Commercial Shifting", isPresented: $showAlert) {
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

            // Center: Commercial Shifting Service Title
            Text("Commercial Shifting Service")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.9)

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
        .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
    }

    // MARK: - 2. Industry Size & Form Section
    private var industrySizeSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Title Row: "Industry Size" + "+ Add" Pill
            HStack(alignment: .center) {
                Text("Industry Size")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)

                Spacer()

                Button {
                    showAddIndustrySheet = true
                } label: {
                    Text("+ Add")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(accentOrange)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 7)
                        .background(accentOrange.opacity(0.10))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            // Description Copy
            Text("Select your business type and instruments in\norder to measure the approximate cost.")
                .font(.system(size: 13.5))
                .foregroundColor(.gray.opacity(0.85))
                .lineSpacing(3)

            // FLOOR SIZE Picker
            VStack(alignment: .leading, spacing: 8) {
                Text("FLOOR SIZE")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(.gray.opacity(0.85))
                    .tracking(0.6)

                Menu {
                    ForEach(floorSizes, id: \.self) { size in
                        Button(size) {
                            selectedFloorSize = size
                        }
                    }
                } label: {
                    HStack {
                        Text(selectedFloorSize)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.primary)

                        Spacer()

                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 52)
                    .background(fieldBackground)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(borderGray, lineWidth: 1)
                    )
                }
            }

            // INDUSTRY TYPE Dropdown Picker
            VStack(alignment: .leading, spacing: 8) {
                Text("INDUSTRY TYPE")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(.gray.opacity(0.85))
                    .tracking(0.6)

                Menu {
                    ForEach(industryTypes, id: \.self) { industry in
                        Button(industry) {
                            selectedIndustryType = industry
                        }
                    }
                } label: {
                    HStack {
                        Text(selectedIndustryType)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.primary)

                        Spacer()

                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 52)
                    .background(fieldBackground)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(borderGray, lineWidth: 1)
                    )
                }
            }

            // NOTES Multiline Text Field
            VStack(alignment: .leading, spacing: 8) {
                Text("NOTES")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(.gray.opacity(0.85))
                    .tracking(0.6)

                ZStack(alignment: .topLeading) {
                    if notesText.isEmpty {
                        Text("Type here...")
                            .font(.system(size: 14.5))
                            .foregroundColor(.gray.opacity(0.55))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                    }

                    TextEditor(text: $notesText)
                        .font(.system(size: 14.5))
                        .foregroundColor(.primary)
                        .scrollContentBackground(.hidden)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                }
                .frame(height: 96)
                .background(fieldBackground)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(borderGray, lineWidth: 1)
                )
            }
        }
    }

    // MARK: - 3. Heavy Item, Workers & Electrician Stepper Row
    private func serviceAddonRow(
        icon: String,
        iconBackground: Color,
        iconColor: Color,
        title: String,
        subtitle: String,
        count: Binding<Int>
    ) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(iconBackground)
                    .frame(width: 52, height: 52)

                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(iconColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)

                Text(subtitle)
                    .font(.system(size: 12.5))
                    .foregroundColor(.gray.opacity(0.85))
                    .lineSpacing(2)
            }

            Spacer()

            HStack(spacing: 10) {
                Button {
                    if count.wrappedValue > 0 {
                        count.wrappedValue -= 1
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 34, height: 34)
                        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text("\(count.wrappedValue)")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.primary)
                    .frame(minWidth: 20)

                Button {
                    count.wrappedValue += 1
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 34, height: 34)
                        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Section Separator (Edge-to-Edge Gray Band)
    private var sectionSeparator: some View {
        Rectangle()
            .fill(separatorGray)
            .frame(height: 8)
            .frame(maxWidth: .infinity)
    }

    // MARK: - Add Custom Industry Sheet
    private var addIndustrySheetView: some View {
        VStack(spacing: 18) {
            Text("Add Industry Type")
                .font(.system(size: 18, weight: .bold))
                .padding(.top, 20)

            TextField("e.g. Pharmaceutical, Textile Mill", text: $customIndustryInput)
                .font(.system(size: 15))
                .padding(.horizontal, 16)
                .frame(height: 48)
                .background(fieldBackground)
                .cornerRadius(12)
                .padding(.horizontal, 20)

            Button {
                let trimmed = customIndustryInput.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    industryTypes.append(trimmed)
                    selectedIndustryType = trimmed
                    customIndustryInput = ""
                }
                showAddIndustrySheet = false
            } label: {
                Text("Add Industry")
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
        if let onProceed = onProceed {
            onProceed()
        } else {
            triggerAlert("Floor Size: \(selectedFloorSize)\nIndustry: \(selectedIndustryType)\nHeavy Items: \(heavyItemsCount)\nWorkers: \(workersCount) • Electrician: \(electricianCount)")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyCommercialShiftingView()
}
