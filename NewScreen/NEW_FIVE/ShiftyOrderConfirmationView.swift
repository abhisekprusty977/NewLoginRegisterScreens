//
//  ShiftyOrderConfirmationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI
import EventKit

// MARK: - Main View
struct ShiftyOrderConfirmationView: View {
    @Environment(\.dismiss) private var dismiss

    // Callback to pop back to the root/home screen
    var onGoToHomepage: (() -> Void)?

    // Prototype values (matched verbatim to Confirmation.pdf)
    var scheduleText: String = "Friday, May 11, 2021 @ 8 AM"
    var supportPhoneDisplay: String = "(+1) 999 999 999"
    var supportPhoneDial: String = "+1999999999"

    // State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = "Confirmation"
    @State private var alertMessage: String = ""
    @State private var addedToCalendar: Bool = false

    // Color Palette matched strictly to Confirmation.pdf & Shifty Design System
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let sheetBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    private let softGreenRing1 = Color(red: 0.92, green: 0.98, blue: 0.93)
    private let softGreenRing2 = Color(red: 0.84, green: 0.96, blue: 0.86)
    private let softGreenRing3 = Color(red: 0.74, green: 0.93, blue: 0.77)
    private let popperLightGreen = Color(red: 0.68, green: 0.95, blue: 0.16)
    private let popperDarkGreen = Color(red: 0.18, green: 0.76, blue: 0.34)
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

                    // Concentric Green Confetti Party Popper Illustration
                    partyPopperIllustration
                        .padding(.bottom, 28)

                    // Title & Description Copy (Verbatim from Confirmation.pdf)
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
                            Text("For any help, call")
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

                    // Schedule Card + Add to Calendar Button
                    VStack(spacing: 12) {
                        Text("SCHEDULE")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(.gray.opacity(0.85))
                            .tracking(1.1)

                        Text(scheduleText)
                            .font(.system(size: 16.5, weight: .bold))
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
                            .foregroundColor(addedToCalendar ? popperDarkGreen : accentOrange)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(
                                (addedToCalendar ? popperDarkGreen : accentOrange)
                                    .opacity(0.10)
                            )
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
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

                    // Full-Width Orange "Go to Homepage" Button
                    Button {
                        if let onGoToHomepage = onGoToHomepage {
                            onGoToHomepage()
                        } else {
                            dismiss()
                        }
                    } label: {
                        Text("Go to Homepage")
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

            // Center: Order Confirmation Title
            Text("Order Confirmation")
                .font(.system(size: 18.5, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right: Bell Icon with Gray Clapper & Orange Notification Dot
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

    // MARK: - 2. Native Concentric Green Party Popper Illustration
    private var partyPopperIllustration: some View {
        ZStack {
            // Concentric soft green background rings matching Confirmation.pdf
            Circle()
                .fill(softGreenRing1)
                .frame(width: 196, height: 196)

            Circle()
                .fill(softGreenRing2)
                .frame(width: 152, height: 152)

            Circle()
                .fill(softGreenRing3)
                .frame(width: 112, height: 112)

            // Main Party Popper Cone (Tilted)
            ZStack {
                // Green Gradient Cone
                ConeShape()
                    .fill(
                        LinearGradient(
                            colors: [popperDarkGreen, popperLightGreen],
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        )
                    )
                    .frame(width: 82, height: 92)

                // Inner rim oval opening
                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.72, green: 0.85, blue: 0.82), .white],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .frame(width: 78, height: 26)
                    .offset(y: -44)
            }
            .rotationEffect(.degrees(38))
            .offset(x: -10, y: 12)

            // White Curly Ribbon Streamer
            Image(systemName: "scribble.variable")
                .font(.system(size: 36, weight: .heavy))
                .foregroundColor(.white)
                .rotationEffect(.degrees(-20))
                .offset(x: 24, y: -22)

            // Confetti Triangles & Dots
            TriangleShape()
                .fill(popperLightGreen)
                .frame(width: 16, height: 16)
                .rotationEffect(.degrees(-14))
                .offset(x: 8, y: -56)

            TriangleShape()
                .fill(popperDarkGreen)
                .frame(width: 14, height: 14)
                .rotationEffect(.degrees(22))
                .offset(x: 62, y: -42)

            Circle()
                .fill(popperLightGreen)
                .frame(width: 11, height: 11)
                .offset(x: 42, y: -62)

            Circle()
                .fill(popperDarkGreen.opacity(0.85))
                .frame(width: 12, height: 12)
                .offset(x: 40, y: -2)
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
            event.title = "Shifty House Shifting"
            event.notes = "Scheduled moving service. Support: \(supportPhoneDisplay)"
            event.calendar = eventStore.defaultCalendarForNewEvents

            // Parse prototype schedule date ("Friday, May 11, 2021 @ 8 AM") or default to tomorrow 8 AM
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "EEEE, MMM d, yyyy '@' h a"
            let startDate = formatter.date(from: scheduleText) ?? Date().addingTimeInterval(86400)
            event.startDate = startDate
            event.endDate = startDate.addingTimeInterval(3600 * 2)

            do {
                try eventStore.save(event, span: .thisEvent)
                DispatchQueue.main.async {
                    addedToCalendar = true
                    triggerAlert(title: "Added to Calendar", message: "Shifty shifting scheduled for \(scheduleText).")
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

// MARK: - Custom Shapes for Confetti Illustration
private struct ConeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Preview
#Preview {
    ShiftyOrderConfirmationView()
}
