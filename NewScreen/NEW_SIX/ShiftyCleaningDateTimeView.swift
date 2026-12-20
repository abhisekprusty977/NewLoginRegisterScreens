//
//  ShiftyCleaningDateTimeView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI

// MARK: - Cleaning Time Slot Model
struct ShiftyCleaningTimeSlot: Identifiable, Equatable {
    let id = UUID()
    let period: String
    let time: String
    let icon: String
}

// MARK: - Main View
struct ShiftyCleaningDateTimeView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to proceed to next screen (Location / Order Summary)
    var onProceed: ((String, ShiftyCleaningTimeSlot, Bool) -> Void)?

    // Calendar State (Set to current month: December, 2026)
    @State private var currentMonthTitle: String = "December, 2026"
    @State private var selectedDay: Int = 20 // Today: Dec 20, 2026
    private let todayDay: Int = 20

    // Time Slot & Toggle State (matched verbatim to Date & Time.pdf)
    @State private var selectedTimeIndex: Int = 0
    @State private var includeInstruments: Bool = false

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let weekdays: [String] = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
    private let calendarColumns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    // December 1, 2026 is a Tuesday (1 leading empty slot for Mo)
    private let calendarDays: [Int?] = [nil] + Array(1...31).map { Optional($0) }

    private let timeSlots: [ShiftyCleaningTimeSlot] = [
        ShiftyCleaningTimeSlot(period: "Late Morning", time: "07:00 AM", icon: "sun.haze.fill"),
        ShiftyCleaningTimeSlot(period: "Afternoon", time: "11:00 AM", icon: "sun.max.fill"),
        ShiftyCleaningTimeSlot(period: "Midday", time: "12:00 PM", icon: "clock.fill")
    ]

    // Color Palette matched to Shifty Cleaning Theme
    private let cleaningGreen = Color(red: 0.25, green: 0.72, blue: 0.36)
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let fieldBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let borderGray = Color.gray.opacity(0.20)
    private let separatorGray = Color(red: 0.94, green: 0.94, blue: 0.95)
    
    // Period & Time Pill Selection (matching screenshot verbatim)
    private let periods: [String] = ["Afternoon", "Late Morning"]
    private let times: [String] = ["07:00 AM", "11:00 AM", "12:00 PM"]

    @State private var selectedPeriodIndex: Int = 0   // "Afternoon" highlighted green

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
                            // Calendar Section (December, 2026)
                            calendarSection
                                .padding(.horizontal, 20)
                                .padding(.top, 24)
                                .padding(.bottom, 22)

                            sectionSeparator

                            // Pick Time Horizontal Cards
                            pickTimeSection
                                .padding(.vertical, 22)

                            sectionSeparator

                            // Include cleaning Instruments Toggle Row
                            includeInstrumentsRow
                                .padding(.horizontal, 20)
                                .padding(.vertical, 20)
                        }
                    }

                    // Bottom Full-Width Green Proceed Button
                    VStack(spacing: 0) {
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
        .alert("Schedule Confirmed", isPresented: $showAlert) {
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

            Text("Cleaning Service")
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

    // MARK: - 2. Calendar Section (December, 2026)
    private var calendarSection: some View {
        VStack(spacing: 18) {
            // Month Header with White Circular Prev / Next Arrow Buttons
            HStack {
                Text(currentMonthTitle)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)

                Spacer()

                HStack(spacing: 10) {
                    Button {
                        currentMonthTitle = "November, 2026"
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.primary)
                            .frame(width: 36, height: 36)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)

                    Button {
                        currentMonthTitle = "January, 2027"
                    } label: {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.primary)
                            .frame(width: 36, height: 36)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Weekday Headers in Cleaning Green (Mo Tu We Th Fr Sa Su)
            LazyVGrid(columns: calendarColumns, spacing: 10) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(cleaningGreen)
                        .frame(maxWidth: .infinity)
                }
            }

            // Days 1 - 31 Grid (Dec 1 starts on Tuesday)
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
                                    : (isPast ? Color.gray.opacity(0.50) : .primary)
                                )
                                .frame(width: 38, height: 42)
                                .background(isSelected ? cleaningGreen : Color.clear)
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

    // MARK: - 3. Pick Time Section (Two-Row Pill Layout — Matching Screenshot)
    private var pickTimeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pick time")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.gray.opacity(0.65))
                .padding(.horizontal, 20)

            // Row 1: Period Pills ("Afternoon" selected green, "Late Morning" outlined)
            HStack(spacing: 12) {
                ForEach(Array(periods.enumerated()), id: \.offset) { index, period in
                    let isSelected = selectedPeriodIndex == index

                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedPeriodIndex = index
                        }
                    } label: {
                        Text(period)
                            .font(.system(size: 15.5, weight: .bold))
                            .foregroundColor(isSelected ? .white : darkBarColor)
                            .padding(.horizontal, 28)
                            .frame(height: 52)
                            .background(isSelected ? cleaningGreen : Color.white)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(
                                        isSelected ? Color.clear : Color.gray.opacity(0.22),
                                        lineWidth: 1.2
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, 20)

            // Row 2: Scrollable Time Pills ("07:00 AM", "11:00 AM", "12:00 PM")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(times.enumerated()), id: \.offset) { index, time in
                        let isSelected = selectedTimeIndex == index

                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                selectedTimeIndex = index
                            }
                        } label: {
                            Text(time)
                                .font(.system(size: 15.5, weight: .bold))
                                .foregroundColor(darkBarColor)
                                .padding(.horizontal, 28)
                                .frame(height: 52)
                                .background(Color.white)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(
                                            isSelected ? cleaningGreen : Color.gray.opacity(0.22),
                                            lineWidth: isSelected ? 1.5 : 1.2
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - 4. Include Cleaning Instruments Toggle Row
    private var includeInstrumentsRow: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(fieldBackground)
                    .frame(width: 48, height: 48)

                Image(systemName: "bubbles.and.sparkles.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(cleaningGreen)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Include cleaning Instruments")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.primary)

                Text("Mop, vacuum & eco-friendly liquids")
                    .font(.system(size: 12.5))
                    .foregroundColor(.gray.opacity(0.8))
            }

            Spacer()

            Toggle("", isOn: $includeInstruments)
                .labelsHidden()
                .tint(cleaningGreen)
        }
    }

    // MARK: - Section Separator (Edge-to-Edge Gray Band)
    private var sectionSeparator: some View {
        Rectangle()
            .fill(separatorGray)
            .frame(height: 8)
            .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers
    private func handleProceed() {
        let slot = timeSlots[selectedTimeIndex]
        let dateString = "\(currentMonthTitle.replacingOccurrences(of: ",", with: "")) \(selectedDay)"
        if let onProceed = onProceed {
            onProceed(dateString, slot, includeInstruments)
        } else {
            triggerAlert("Date: \(dateString)\nTime: \(slot.period) (\(slot.time))\nInstruments Included: \(includeInstruments ? "Yes" : "No")")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyCleaningDateTimeView()
}
