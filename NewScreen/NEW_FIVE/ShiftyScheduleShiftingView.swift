//
//  ShiftyScheduleShiftingView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Main View
struct ShiftyScheduleShiftingView: View {
    @Environment(\.dismiss) private var dismiss

    // Interactive State
//    @State private var currentMonthTitle: String = "July, 2021"
//    @State private var selectedDay: Int = 15
    @State private var selectedTime: String = "11:00 AM"
    @State private var workersCount: Int = 0
    @State private var electricianCount: Int = 0
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    
    @State private var currentMonthTitle: String = "December, 2026"
    @State private var selectedDay: Int = 19 // Today: Dec 19, 2026
    private let todayDay: Int = 19

    // December 1, 2026 is a Tuesday (1 leading empty slot for Mo)
    private let calendarDays: [Int?] = [nil] + Array(1...31).map { Optional($0) }

    // Color Palette matched to previous Shifty screens
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let borderGray = Color.gray.opacity(0.22)
    private let pillGrayBackground = Color(red: 0.96, green: 0.96, blue: 0.97)
    private let separatorGray = Color(red: 0.94, green: 0.94, blue: 0.95)

    private let weekdays = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
    private let daysInMonth: [Int] = Array(1...31)
    private let timeSlots: [String] = ["07:00 AM", "11:00 AM", "12:00", "02:00 PM", "04:00 PM"]

    private let calendarColumns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Rounded Top Navigation Bar
                headerSection

                // MARK: - 2. White Rounded Content Sheet (Flush, Non-Overlapping Summary Bar)
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            // Summary Bar sits directly at the top with edge-to-edge white rounded corners
                            orderSummarySection
                                .padding(.horizontal, 16)
                                .padding(.top, 14)
                                .padding(.bottom, 16)

                            sectionSeparator

                            // Calendar Section (July, 2021)
                            calendarSection
                                .padding(.horizontal, 20)
                                .padding(.vertical, 20)

                            sectionSeparator

                            // Pick Time Section
                            pickTimeSection
                                .padding(.horizontal, 20)
                                .padding(.vertical, 20)

                            sectionSeparator

                            // Workers & Electrician Add-On Steppers
                            VStack(spacing: 18) {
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
                            .padding(.vertical, 20)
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
        .alert("Schedule Shifting", isPresented: $showAlert) {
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

            // Center: Schedule Shifting Title
            Text("Schedule Shifting")
                .font(.system(size: 18.5, weight: .semibold))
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
        .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
    }

    // MARK: - 2. Floating Capsule Order Summary Bar (Matching Mockup)
    private var orderSummarySection: some View {
        HStack(spacing: 0) {
            // Item 1: 2 Bedrooms / 1 Kitchen
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.96, green: 0.62, blue: 0.36).opacity(0.28))
                        .frame(width: 28, height: 14)
                        .blur(radius: 8)
                        .offset(y: 12)

                    Text("🏡")
                        .font(.system(size: 26))
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text("2 Bedrooms")
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    Text("1 Kitchen")
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)

            // Vertical Divider
            Rectangle()
                .fill(Color.gray.opacity(0.18))
                .frame(width: 1, height: 32)

            // Item 2: 12 Furniture
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.96, green: 0.38, blue: 0.38).opacity(0.28))
                        .frame(width: 28, height: 14)
                        .blur(radius: 8)
                        .offset(y: 12)

                    Image(systemName: "chair.lounge.fill")
                        .font(.system(size: 22))
                        .foregroundColor(Color(red: 0.96, green: 0.38, blue: 0.44))
                }

                Text("12 Furniture")
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)

            // Vertical Divider
            Rectangle()
                .fill(Color.gray.opacity(0.18))
                .frame(width: 1, height: 32)

            // Item 3: 10 Boxs
            HStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 1.00, green: 0.65, blue: 0.16).opacity(0.32))
                            .frame(width: 28, height: 14)
                            .blur(radius: 8)
                            .offset(y: 12)

                        Text("📦")
                            .font(.system(size: 26))
                    }

                    // Blue Checkmark Badge
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundColor(Color(red: 0.18, green: 0.60, blue: 0.98))
                        .background(Circle().fill(Color.white).frame(width: 11, height: 11))
                        .offset(x: 4, y: -2)
                }

                Text("10 Boxs")
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 16)
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 6)
    }

    private func summaryChip(icon: String, text: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(accentOrange)

            Text(text)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(pillGrayBackground)
        .cornerRadius(12)
    }

    // MARK: - 3. Calendar Section (December, 2026 — Matching Prototype)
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

            // Weekday Headers in Orange (Mo Tu We Th Fr Sa Su)
            LazyVGrid(columns: calendarColumns, spacing: 10) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(accentOrange)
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
                                    : (isPast ? Color.gray.opacity(0.55) : .primary)
                                )
                                .frame(width: 38, height: 42)
                                .background(isSelected ? accentOrange : Color.clear)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    } else {
                        // Empty cell for Monday before Dec 1, 2026
                        Color.clear
                            .frame(width: 38, height: 42)
                    }
                }
            }
        }
    }

    // MARK: - 4. Pick Time Horizontal Selector
    private var pickTimeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pick time")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.primary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(timeSlots, id: \.self) { time in
                        let isSelected = selectedTime == time
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                selectedTime = time
                            }
                        } label: {
                            Text(time)
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(isSelected ? .white : .primary)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 11)
                                .background(isSelected ? accentOrange : pillGrayBackground)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(isSelected ? accentOrange : borderGray, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - 5. Workers & Electrician Stepper Row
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
                        .background(pillGrayBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text("\(count.wrappedValue)")
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(minWidth: 18)

                Button {
                    count.wrappedValue += 1
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 34, height: 34)
                        .background(pillGrayBackground)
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

    // MARK: - Helpers
    private func handleProceed() {
        let workerCost = workersCount * 5
        let electricianCost = electricianCount * 10
        triggerAlert("Scheduled: \(selectedDay) \(currentMonthTitle) at \(selectedTime)\nWorkers: \(workersCount) ($\(workerCost)/hr) • Electrician: \(electricianCount) ($\(electricianCost)/hr)")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyScheduleShiftingView()
}
