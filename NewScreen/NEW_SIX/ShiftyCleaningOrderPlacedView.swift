//
//  ShiftyCleaningOrderPlacedView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI
import EventKit

// MARK: - Main View
struct ShiftyCleaningOrderPlacedView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to pop back to the root/home screen
    var onGoToHomepage: (() -> Void)?

    // Prototype values (matched verbatim to Confirmation_2.pdf)
    var scheduleText: String = "Tomorrow at 8 AM"
    var supportPhoneDisplay: String = "(+1) 999 999 999"
    var supportPhoneDial: String = "+1999999999"

    // State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = "Order Placed"
    @State private var alertMessage: String = ""
    @State private var addedToCalendar: Bool = false

    // Color Palette matched strictly to Confirmation_2.pdf & Shifty Cleaning Theme
    private let cleaningGreen = Color(red: 0.25, green: 0.72, blue: 0.36)
    private let shieldDarkGreen = Color(red: 0.14, green: 0.68, blue: 0.28)
    private let shieldBrightGreen = Color(red: 0.38, green: 0.86, blue: 0.34)
    private let shieldMintGreen = Color(red: 0.76, green: 0.94, blue: 0.78)
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let softGrayRingOuter = Color(red: 0.96, green: 0.96, blue: 0.97)
    private let softGrayRingInner = Color(red: 0.92, green: 0.92, blue: 0.93)
    private let borderGray = Color.gray.opacity(0.16)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Rounded Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    Spacer()

                    // Layered Concentric Gray Rings + Double Green Checkmark Shield
                    verifiedShieldIllustration
                        .padding(.bottom, 28)

                    // Title & Description Copy (Verbatim from Confirmation_2.pdf)
                    VStack(spacing: 12) {
                        Text("Order Placed")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(darkBarColor)

                        Text("Your order has been Successfully placed,\nOur logistic team will contact with you soon.")
                            .font(.system(size: 14.5, weight: .regular))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)

                        // Tappable Help Phone Number
                        HStack(spacing: 4) {
                            Text("For any help please call")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)

                            Button {
                                dialSupportNumber()
                            } label: {
                                Text(supportPhoneDisplay)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(darkBarColor)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, 2)
                    }
                    .padding(.horizontal, 28)

                    // Schedule Card: "Tomorrow at 8 AM" + "ADD TO CALENDER"
                    VStack(spacing: 12) {
                        Text(scheduleText)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(darkBarColor)

                        Button {
                            addEventToCalendar()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: addedToCalendar ? "checkmark.circle.fill" : "calendar.badge.plus")
                                    .font(.system(size: 14, weight: .semibold))
                                Text(addedToCalendar ? "ADDED TO CALENDAR" : "ADD TO CALENDER")
                                    .font(.system(size: 13, weight: .bold))
                                    .tracking(0.5)
                            }
                            .foregroundColor(cleaningGreen)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(cleaningGreen.opacity(0.10))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 22)
                    .padding(.horizontal, 20)
                    .background(sheetBackground)
                    .cornerRadius(22)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(borderGray, lineWidth: 1)
                    )
                    .padding(.horizontal, 24)
                    .padding(.top, 30)

                    Spacer()

                    // Full-Width Green "Go to Homepage →" Button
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
                        .background(cleaningGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: cleaningGreen.opacity(0.24), radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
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

            Text("Order Placed")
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

    // MARK: - 2. Native Double Green Shield Checkmark Illustration
    private var verifiedShieldIllustration: some View {
        ZStack {
            // Outer Soft Gray Ring
            Circle()
                .fill(softGrayRingOuter)
                .frame(width: 210, height: 210)

            // Inner Soft Gray Ring
            Circle()
                .fill(softGrayRingInner.opacity(0.65))
                .frame(width: 158, height: 158)

            // Back Tilted Darker Green Shield
            RoundedShieldShape()
                .fill(
                    LinearGradient(
                        colors: [shieldDarkGreen, shieldBrightGreen],
                        startPoint: .bottomLeading,
                        endPoint: .topTrailing
                    )
                )
                .frame(width: 80, height: 96)
                .rotationEffect(.degrees(-22))
                .offset(x: -22, y: -8)

            // Front Glossy Translucent Green Shield with Checkmark
            ZStack {
                RoundedShieldShape()
                    .fill(
                        LinearGradient(
                            colors: [shieldMintGreen.opacity(0.92), shieldBrightGreen.opacity(0.88)],
                            startPoint: .bottomTrailing,
                            endPoint: .topLeading
                        )
                    )
                    .frame(width: 96, height: 112)
                    .overlay(
                        RoundedShieldShape()
                            .stroke(Color.white.opacity(0.65), lineWidth: 1.5)
                    )
                    .shadow(color: cleaningGreen.opacity(0.18), radius: 12, x: 0, y: 8)

                // White Checkmark inside Front Shield
                Image(systemName: "checkmark")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white.opacity(0.92))
                    .offset(y: -4)
            }
            .rotationEffect(.degrees(8))
            .offset(x: 16, y: 8)
        }
    }

    // MARK: - Functional Helpers
    private func dialSupportNumber() {
        guard let url = URL(string: "tel://\(supportPhoneDial)") else { return }
        #if os(iOS)
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            triggerAlert(title: "Support Helpline", message: "Call \(supportPhoneDisplay) for assistance.")
        }
        #endif
    }

    private func addEventToCalendar() {
        let eventStore = EKEventStore()

        let createEvent: () -> Void = {
            let event = EKEvent(eventStore: eventStore)
            event.title = "Shifty Cleaning Service"
            event.notes = "Scheduled cleaning service. Support: \(supportPhoneDisplay)"
            event.calendar = eventStore.defaultCalendarForNewEvents

            // Set to tomorrow at 8:00 AM
            let calendar = Calendar.current
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
            let startDate = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: tomorrow) ?? tomorrow
            event.startDate = startDate
            event.endDate = startDate.addingTimeInterval(3600 * 2)

            do {
                try eventStore.save(event, span: .thisEvent)
                DispatchQueue.main.async {
                    addedToCalendar = true
                    triggerAlert(title: "Added to Calendar", message: "Cleaning service scheduled for \(scheduleText).")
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
                        triggerAlert(title: "Permission Required", message: "Enable Calendar access in Settings to add this schedule.")
                    }
                }
            }
        } else {
            eventStore.requestAccess(to: .event) { granted, _ in
                if granted {
                    createEvent()
                } else {
                    DispatchQueue.main.async {
                        triggerAlert(title: "Permission Required", message: "Enable Calendar access in Settings to add this schedule.")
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

// MARK: - Custom Rounded Shield Shape
private struct RoundedShieldShape: Shape {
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
    ShiftyCleaningOrderPlacedView()
}
