//
//  ShiftyVehicleOrderPlacedView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI
import EventKit

// MARK: - Main View
struct ShiftyVehicleOrderPlacedView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to pop back to the root/home screen or open chat
    var onGoToHomepage: (() -> Void)?
    var onOpenChat: ((String) -> Void)?

    // Prototype values (matched verbatim to Confirmation-2.pdf)
    var driverName: String = "Gabriel Payne"
    var driverReviewsCount: Int = 32
    var driverRating: Int = 4 // 4 filled amber stars + 1 gray star
    var driverWorkingHour: String = "Working Hour : 7PM - 9AM"
    var driverPhoneDial: String = "+1999999999"
    var supportPhoneDisplay: String = "(+1) 999 999 999"
    var supportPhoneDial: String = "+1999999999"

    // State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = "Order Placed"
    @State private var alertMessage: String = ""
    @State private var addedToCalendar: Bool = false

    // Color Palette matched strictly to Confirmation-2.pdf & Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let shieldDarkOrange = Color(red: 0.94, green: 0.34, blue: 0.08)
    private let shieldBrightOrange = Color(red: 1.00, green: 0.56, blue: 0.24)
    private let shieldPeach = Color(red: 1.00, green: 0.82, blue: 0.68)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let navyText = Color(red: 0.08, green: 0.12, blue: 0.22)
    private let sheetBackground = Color(red: 0.97, green: 0.97, blue: 0.98)
    private let softGrayRingOuter = Color(red: 0.96, green: 0.96, blue: 0.97)
    private let softGrayRingInner = Color(red: 0.92, green: 0.92, blue: 0.93)
    private let starAmber = Color(red: 1.00, green: 0.72, blue: 0.18)

    // Driver Action Pastel Colors (matched verbatim to screenshot)
    private let callBg = Color(red: 1.00, green: 0.96, blue: 0.89)
    private let callIcon = Color(red: 0.95, green: 0.69, blue: 0.24)
    private let chatBg = Color(red: 0.91, green: 0.95, blue: 1.00)
    private let chatIcon = Color(red: 0.15, green: 0.49, blue: 0.98)
    private let scheduleBg = Color(red: 0.96, green: 0.91, blue: 1.00)
    private let scheduleIcon = Color(red: 0.72, green: 0.24, blue: 0.92)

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
                        VStack(spacing: 0) {
                            // Concentric Rings + Double Orange Checkmark Shield
                            verifiedShieldIllustration
                                .padding(.top, 26)
                                .padding(.bottom, 22)

                            // Title & Description Copy (Verbatim from Confirmation-2.pdf)
                            VStack(spacing: 10) {
                                Text("Order Placed")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(darkBarColor)

                                Text("Your order has been Successfully placed,")
                                    .font(.system(size: 14.5))
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)

                                HStack(spacing: 4) {
                                    Text("For any info call")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)

                                    Button {
                                        dialPhone(supportPhoneDial, displayLabel: supportPhoneDisplay)
                                    } label: {
                                        Text(supportPhoneDisplay)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(darkBarColor)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 28)

                            // "YOUR DRIVER" Label + Driver Card (Matching Screenshot Verbatim)
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("YOUR DRIVER")
                                        .font(.system(size: 11.5, weight: .bold))
                                        .foregroundColor(.gray.opacity(0.75))
                                        .tracking(0.8)

                                    Spacer()

                                    Text(driverWorkingHour)
                                        .font(.system(size: 11.5, weight: .medium))
                                        .foregroundColor(.gray.opacity(0.8))
                                }
                                .padding(.horizontal, 4)

                                driverCard
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 28)
                            .padding(.bottom, 24)
                        }
                    }

                    // Bottom Full-Width Orange "Go to Homepage →" Button
                    VStack(spacing: 0) {
                        Button {
                            if let onGoToHomepage = onGoToHomepage {
                                onGoToHomepage()
                            } else {
                                dismiss()
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Text("Go to Homepage")
                                    .font(.system(size: 16.5, weight: .semibold))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .semibold))
                            }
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
        .alert(alertTitle, isPresented: $showAlert) {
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

            Text("Confirmation")
                .font(.system(size: 18.5, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            Button {
                triggerAlert(title: "Notifications", message: "No new notifications.")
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

    // MARK: - 2. Native Double Orange Shield Checkmark Illustration
    private var verifiedShieldIllustration: some View {
        ZStack {
            Circle()
                .fill(softGrayRingOuter)
                .frame(width: 196, height: 196)

            Circle()
                .fill(softGrayRingInner.opacity(0.65))
                .frame(width: 146, height: 146)

            // Back Tilted Darker Orange Shield
            VehicleShieldShape()
                .fill(
                    LinearGradient(
                        colors: [shieldDarkOrange, shieldBrightOrange],
                        startPoint: .bottomLeading,
                        endPoint: .topTrailing
                    )
                )
                .frame(width: 74, height: 88)
                .rotationEffect(.degrees(-22))
                .offset(x: -20, y: -6)

            // Front Glossy Translucent Orange Shield with Checkmark
            ZStack {
                VehicleShieldShape()
                    .fill(
                        LinearGradient(
                            colors: [shieldPeach.opacity(0.92), shieldBrightOrange.opacity(0.90)],
                            startPoint: .bottomTrailing,
                            endPoint: .topLeading
                        )
                    )
                    .frame(width: 88, height: 104)
                    .overlay(
                        VehicleShieldShape()
                            .stroke(Color.white.opacity(0.65), lineWidth: 1.5)
                    )
                    .shadow(color: accentOrange.opacity(0.20), radius: 12, x: 0, y: 8)

                Image(systemName: "checkmark")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white.opacity(0.95))
                    .offset(y: -4)
            }
            .rotationEffect(.degrees(8))
            .offset(x: 14, y: 8)
        }
    }

    // MARK: - 3. Driver Card (Matching Screenshot Verbatim)
    private var driverCard: some View {
        VStack(spacing: 0) {
            // Top Row: Avatar + Name + Star Rating
            HStack(spacing: 16) {
                // Rounded-Square Driver Avatar
                Group {
                    if UIImage(named: "driver_gabriel") != nil {
                        Image("driver_gabriel")
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color(red: 0.96, green: 0.85, blue: 0.65)
                            Image(systemName: "person.fill")
                                .font(.system(size: 30, weight: .semibold))
                                .foregroundColor(navyText.opacity(0.85))
                        }
                    }
                }
                .frame(width: 68, height: 68)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                // Driver Name + Stars + Review Count
                VStack(alignment: .leading, spacing: 8) {
                    Text(driverName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(navyText)

                    HStack(spacing: 4) {
                        ForEach(1...5, id: \.self) { index in
                            Image(systemName: "star.fill")
                                .font(.system(size: 13))
                                .foregroundColor(index <= driverRating ? starAmber : Color.gray.opacity(0.32))
                        }

                        Text("(\(driverReviewsCount) reviews)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.gray.opacity(0.75))
                            .padding(.leading, 4)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 22)

            Divider()
                .background(Color.gray.opacity(0.14))

            // Bottom Row: 3 Pastel Action Buttons (Call, Chat, Add to Calendar)
            HStack(spacing: 0) {
                Spacer()

                // Call Driver Button
                Button {
                    dialPhone(driverPhoneDial, displayLabel: driverName)
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(callBg)
                            .frame(width: 62, height: 62)

                        Image(systemName: "phone")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(callIcon)
                    }
                }
                .buttonStyle(.plain)

                Spacer()

                // Chat with Driver Button
                Button {
                    if let onOpenChat = onOpenChat {
                        onOpenChat(driverName)
                    } else {
                        triggerAlert(title: "Chat", message: "Starting chat with \(driverName)...")
                    }
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(chatBg)
                            .frame(width: 62, height: 62)

                        Image(systemName: "bubble.left")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(chatIcon)
                    }
                }
                .buttonStyle(.plain)

                Spacer()

                // Add Schedule to Calendar Button
                Button {
                    addEventToCalendar()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(scheduleBg)
                            .frame(width: 62, height: 62)

                        Image(systemName: addedToCalendar ? "calendar.badge.checkmark" : "checklist")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(scheduleIcon)
                    }
                }
                .buttonStyle(.plain)

                Spacer()
            }
            .padding(.vertical, 22)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.gray.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 14, x: 0, y: 6)
    }

    // MARK: - Functional Helpers
    private func dialPhone(_ number: String, displayLabel: String) {
        guard let url = URL(string: "tel://\(number)") else { return }
        #if os(iOS)
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            triggerAlert(title: "Call", message: "Calling \(displayLabel) (\(number))...")
        }
        #endif
    }

    private func addEventToCalendar() {
        let eventStore = EKEventStore()

        let createEvent: () -> Void = {
            let event = EKEvent(eventStore: eventStore)
            event.title = "Shifty Vehicle Service — Driver: \(driverName)"
            event.notes = "\(driverWorkingHour). Support: \(supportPhoneDisplay)"
            event.calendar = eventStore.defaultCalendarForNewEvents

            let calendar = Calendar.current
            let startDate = calendar.date(bySettingHour: 19, minute: 0, second: 0, of: Date()) ?? Date()
            event.startDate = startDate
            event.endDate = startDate.addingTimeInterval(3600 * 2)

            do {
                try eventStore.save(event, span: .thisEvent)
                DispatchQueue.main.async {
                    addedToCalendar = true
                    triggerAlert(title: "Added to Calendar", message: "Vehicle service with \(driverName) saved to your calendar.")
                }
            } catch {
                DispatchQueue.main.async {
                    triggerAlert(title: "Calendar Error", message: "Unable to save event to calendar.")
                }
            }
        }

        if #available(iOS 17.0, *) {
            eventStore.requestWriteOnlyAccessToEvents { granted, _ in
                if granted {
                    createEvent()
                } else {
                    DispatchQueue.main.async {
                        triggerAlert(title: "Permission Required", message: "Enable Calendar access in Settings to save this booking.")
                    }
                }
            }
        } else {
            eventStore.requestAccess(to: .event) { granted, _ in
                if granted {
                    createEvent()
                } else {
                    DispatchQueue.main.async {
                        triggerAlert(title: "Permission Required", message: "Enable Calendar access in Settings to save this booking.")
                    }
                }
            }
        }
    }

    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Custom Rounded Shield Shape (Local to avoid redeclaration)
private struct VehicleShieldShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()

        path.move(to: CGPoint(x: w * 0.5, y: 0))
        path.addQuadCurve(to: CGPoint(x: w, y: h * 0.18), control: CGPoint(x: w * 0.92, y: h * 0.04))
        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h),
            control1: CGPoint(x: w, y: h * 0.62),
            control2: CGPoint(x: w * 0.72, y: h * 0.90)
        )
        path.addCurve(
            to: CGPoint(x: 0, y: h * 0.18),
            control1: CGPoint(x: w * 0.28, y: h * 0.90),
            control2: CGPoint(x: 0, y: h * 0.62)
        )
        path.addQuadCurve(to: CGPoint(x: w * 0.5, y: 0), control: CGPoint(x: w * 0.08, y: h * 0.04))
        path.closeSubpath()

        return path
    }
}

// MARK: - Preview
#Preview {
    ShiftyVehicleOrderPlacedView()
}
