//
//  ShiftyFAQView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - FAQ Item Model
struct FAQItem: Identifiable {
    let id = UUID()
    let question: String
    let answer: String
}

// MARK: - Main View
struct ShiftyFAQView: View {
    @Environment(\.dismiss) private var dismiss

    // Pre-expanded to match FAQ.pdf prototype state
    @State private var expandedQuestion: String? = "Can I Cancel the order after one week?"
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Color Palette matched to FAQ.pdf & previous Shifty screens
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let borderGray = Color.gray.opacity(0.20)

    private let generalFAQs: [FAQItem] = [
        FAQItem(
            question: "How to contact with riders ?",
            answer: "Once a rider is assigned to your booking, you can call or message them directly from the active order details inside the History tab."
        ),
        FAQItem(
            question: "How to change my selected furniture ?",
            answer: "Open your active booking from the History tab and tap Edit Order to add, remove, or update your selected furniture items before pickup."
        ),
        FAQItem(
            question: "What is cost of each item?",
            answer: "Item pricing depends on size, weight, and distance. You will see a complete itemized cost breakdown before confirming your booking."
        )
    ]

    private let contactFAQs: [FAQItem] = [
        FAQItem(
            question: "What is the customer care number?",
            answer: "You can reach our 24x7 support team through the Call Center option in Contact Us or start an instant Support Chat inside the app."
        ),
        FAQItem(
            question: "Can I Cancel the order after one week?",
            answer: "Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium."
        ),
        FAQItem(
            question: "How to call any service now?",
            answer: "Select any shifting, cleaning, or painting service from the Home dashboard, choose your preferred schedule, and tap Book Now."
        )
    ]

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 26) {
                            // Title & Subtitle
                            VStack(alignment: .leading, spacing: 8) {
                                Text("FAQS")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.primary)

                                Text("Find important information and update about\nany recent changes and fees here.")
                                    .font(.system(size: 14.5))
                                    .foregroundColor(.gray)
                                    .lineSpacing(4)
                            }
                            .padding(.top, 28)

                            // General Section
                            faqSection(title: "General", items: generalFAQs)

                            // Contact Section
                            faqSection(title: "Contact", items: contactFAQs)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }

                    // Bottom Full-Width Orange Button
                    VStack(spacing: 0) {
                        Button {
                            handleGoToHomepage()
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
        .alert("FAQ", isPresented: $showAlert) {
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

            // Center: FAQ Title
            Text("FAQ")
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
    }

    // MARK: - 2. FAQ Section Builder
    private func faqSection(title: String, items: [FAQItem]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(.primary)

            VStack(spacing: 12) {
                ForEach(items) { item in
                    FAQAccordionCard(
                        item: item,
                        isExpanded: expandedQuestion == item.question,
                        borderColor: borderGray,
                        accentColor: accentOrange
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            if expandedQuestion == item.question {
                                expandedQuestion = nil
                            } else {
                                expandedQuestion = item.question
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Helpers
    private func handleGoToHomepage() {
        // Hook this up to your NavigationPath or root tab state to return to ShiftyDashboardView
        triggerAlert("Navigating to Homepage...")
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Expandable FAQ Accordion Card
struct FAQAccordionCard: View {
    let item: FAQItem
    let isExpanded: Bool
    let borderColor: Color
    let accentColor: Color
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onTap) {
                HStack(spacing: 12) {
                    Text(item.question)
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(isExpanded ? accentColor : .primary)
                        .multilineTextAlignment(.leading)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(isExpanded ? accentColor : .gray)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider()
                    .background(borderColor)
                    .padding(.horizontal, 16)

                Text(item.answer)
                    .font(.system(size: 13.5))
                    .foregroundColor(.gray)
                    .lineSpacing(4)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isExpanded ? accentColor.opacity(0.45) : borderColor, lineWidth: 1.1)
        )
    }
}

// MARK: - Preview
#Preview {
    ShiftyFAQView()
}
