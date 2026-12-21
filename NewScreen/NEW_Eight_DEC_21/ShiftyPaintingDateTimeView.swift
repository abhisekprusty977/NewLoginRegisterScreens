//
//  ShiftyPaintingDateTimeView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Main View
struct ShiftyPaintingDateTimeView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Callback to proceed to Painting Order Details / Confirmation
    var onProceed: ((String, String, String, Bool) -> Void)?
    
    // Calendar State (December, 2026 — Dec 1 starts on Tuesday)
    @State private var currentMonthTitle: String = "December, 2026"
    @State private var selectedDay: Int = 21
    private let todayDay: Int = 21
    private let weekdays: [String] = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
    private let calendarColumns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
    private let calendarDays: [Int?] = [nil] + Array(1...31).map { Optional($0) }
    
    // Pick Time State (2 rows matched verbatim to Painting-2.pdf)
    private let periodOptions: [String] = ["Afternoon", "Late Morning"]
    @State private var selectedPeriodIndex: Int = 0
    
    private let timeSlots: [String] = ["07:00 AM", "11:00 AM", "12:00 PM", "03:00 PM", "06:00 PM"]
    @State private var selectedTimeIndex: Int = 0
    
    // Include All Painting Instruments Checkbox
    @State private var includeInstruments: Bool = true
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    
    // Color Palette matched strictly to Painting-2.pdf & Shifty Painting theme
    private let paintingYellow = Color(red: 0.99, green: 0.72, blue: 0.15)
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let separatorGray = Color(red: 0.94, green: 0.94, blue: 0.95)
    private let borderGray = Color.gray.opacity(0.22)
    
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
                            // Calendar Section
                            calendarSection
                                .padding(.horizontal, 20)
                                .padding(.top, 24)
                                .padding(.bottom, 22)
                            
                            sectionSeparator
                            
                            // Pick Time Section (2-row capsule layout matching screenshot verbatim)
                            pickTimeSection
                                .padding(.vertical, 22)
                            
                            sectionSeparator
                            
                            // Include All Painting Instruments Row
                            includeInstrumentsSection
                                .padding(.horizontal, 20)
                                .padding(.vertical, 22)
                        }
                    }
                    
                    // Bottom Full-Width Golden-Yellow Proceed Button
                    VStack(spacing: 0) {
                        Button {
                            handleProceed()
                        } label: {
                            Text("Proceed")
                                .font(.system(size: 16.5, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(paintingYellow)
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
        .alert("Choose Date & Time", isPresented: $showAlert) {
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
            
            Text("Choose Date & Time")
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
    
    // MARK: - 2. Calendar Section
    private var calendarSection: some View {
        VStack(spacing: 18) {
            // Golden-Yellow Pill Month Selector Bar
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
                    .font(.system(size: 17, weight: .semibold))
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
            .background(paintingYellow)
            .clipShape(Capsule())
            
            // Weekday Headers
            LazyVGrid(columns: calendarColumns, spacing: 10) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(paintingYellow)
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
                                .background(isSelected ? paintingYellow : Color.clear)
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
    
    // MARK: - 3. Pick Time Section (2-Row Capsule Layout Matching Screenshot Verbatim)
    private var pickTimeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pick time")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(darkBarColor)
                .padding(.horizontal, 20)
            
            // Row 1: "Afternoon" & "Late Morning"
            HStack(spacing: 12) {
                ForEach(Array(periodOptions.enumerated()), id: \.offset) { index, period in
                    let isSelected = selectedPeriodIndex == index
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedPeriodIndex = index
                        }
                    } label: {
                        Text(period)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(isSelected ? .white : darkBarColor)
                            .frame(maxWidth: index == 0 ? 150 : .infinity)
                            .frame(height: 50)
                            .background(isSelected ? paintingYellow : Color.white)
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
            
            // Row 2: Scrollable Time Slots ("07:00 AM", "11:00 AM", "12:00 PM", ...)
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
                                .frame(height: 50)
                                .background(isSelected ? paintingYellow : Color.white)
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
    
    // MARK: - 4. Include All Painting Instruments Row
    private var includeInstrumentsSection: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.16)) {
                includeInstruments.toggle()
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(includeInstruments ? paintingYellow : Color.white)
                        .frame(width: 26, height: 26)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(includeInstruments ? paintingYellow : borderGray, lineWidth: 1.4)
                        )
                    
                    if includeInstruments {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                Text("Include All painting Instruments")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(darkBarColor)
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Section Separator
    private var sectionSeparator: some View {
        Rectangle()
            .fill(separatorGray)
            .frame(height: 8)
            .frame(maxWidth: .infinity)
    }
    
    // MARK: - Helpers
    private func handleProceed() {
        let dateText = "\(currentMonthTitle.replacingOccurrences(of: ",", with: "")) \(selectedDay)"
        let periodText = periodOptions[selectedPeriodIndex]
        let timeText = timeSlots[selectedTimeIndex]
        
        if let onProceed = onProceed {
            onProceed(dateText, periodText, timeText, includeInstruments)
        } else {
            triggerAlert(
                "Date: \(dateText)\n" +
                "Period: \(periodText)\n" +
                "Time: \(timeText)\n" +
                "Include Instruments: \(includeInstruments ? "Yes" : "No")"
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
    ShiftyPaintingDateTimeView()
}
