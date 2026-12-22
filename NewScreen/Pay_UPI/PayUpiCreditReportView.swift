//
//  PayUpiCreditReportView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Models
struct CreditInsightCard: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let detailMessage: String
}

struct CreditPromptChip: Identifiable, Equatable {
    let id = UUID()
    let icon: String
    let question: String
    let answer: String
}

// MARK: - Main Single-Page View
struct PayUpiCreditReportView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Score & Interactive State
    private let score: Int = 768
    private let minScore: Double = 300
    private let maxScore: Double = 900
    @State private var animatedProgress: CGFloat = 0
    
    @State private var showMenuSheet: Bool = false
    @State private var showAskSheet: Bool = false
    @State private var customQuestion: String = ""
    @State private var selectedPrompt: CreditPromptChip? = nil
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Status Insight Cards (Matched verbatim to IMG_0373.PNG & IMG_0374.PNG)
    private let insightCards: [CreditInsightCard] = [
        CreditInsightCard(
            title: "No late payments",
            subtitle: "7/7 payments on time",
            detailMessage: "All 7 of your recent credit payments were completed on or before the due date. Keeping this streak up strongly supports your CIBIL score."
        ),
        CreditInsightCard(
            title: "No over-limit usage",
            subtitle: "Credit limit used wisely",
            detailMessage: "You have stayed well within your available credit limit across all active cards, which helps maintain a healthy credit utilization ratio."
        )
    ]
    
    // Two-Row Ask Prompts (Matched verbatim to IMG_0373.PNG & IMG_0374.PNG)
    private let promptRow1: [CreditPromptChip] = [
        CreditPromptChip(
            icon: "calendar",
            question: "Does checking CIBIL score often reduce it?",
            answer: "No. Checking your own CIBIL score through Google Pay is a soft inquiry and does not impact your credit score."
        ),
        CreditPromptChip(
            icon: "checklist",
            question: "What affects my CIBIL score?",
            answer: "Key factors include your payment history, credit utilization ratio, length of credit history, credit mix, and recent hard inquiries."
        )
    ]
    
    private let promptRow2: [CreditPromptChip] = [
        CreditPromptChip(
            icon: "31.calendar",
            question: "When does CIBIL update after payment?",
            answer: "Lenders typically report updates to CIBIL every 30 to 45 days. Your refreshed report on Google Pay appears every 30 days."
        ),
        CreditPromptChip(
            icon: "chart.line.uptrend.xyaxis",
            question: "How can I improve my CIBIL score?",
            answer: "Pay bills on time, keep credit card utilization below 30%, avoid multiple new loan applications in a short span, and monitor your report for errors."
        )
    ]
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let softCardBg = Color(red: 0.95, green: 0.97, blue: 1.00)
    private let pillLightBlue = Color(red: 0.78, green: 0.90, blue: 1.00)
    private let pillDarkBlueText = Color(red: 0.02, green: 0.22, blue: 0.42)
    private let successGreen = Color(red: 0.08, green: 0.48, blue: 0.20)
    private let cibilBlue = Color(red: 0.00, green: 0.56, blue: 0.82)
    private let gaugeRed = Color(red: 0.89, green: 0.43, blue: 0.41)
    private let gaugePink = Color(red: 0.93, green: 0.62, blue: 0.62)
    private let gaugeAmber = Color(red: 0.96, green: 0.68, blue: 0.08)
    private let gaugeGreen = Color(red: 0.08, green: 0.50, blue: 0.24)
    
    private var scoreFraction: CGFloat {
        CGFloat((Double(score) - minScore) / (maxScore - minScore))
    }
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar
                
                // 2. Single-Page Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Semicircular CIBIL Score Gauge
                        scoreGaugeSection
                            .padding(.top, 50)
                        
                        // Horizontal Status Insight Cards Carousel
                        insightCardsCarousel
                            .padding(.top, 26)
                        
                        // Check loan offer / See full report Buttons
                        actionButtonsRow
                            .padding(.horizontal, 20)
                            .padding(.top, 24)
                        
                        // Next credit report note
                        Text("Next credit report in 30 days")
                            .font(.system(size: 13.5))
                            .foregroundColor(textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 20)
                        
                        // Exclusively for you! Section
                        exclusivelyForYouSection
                            .padding(.horizontal, 20)
                            .padding(.top, 30)
                        
                        // Ask about your credit report Section
                        askAboutReportSection
                            .padding(.top, 30)
                        
                        // Light-blue "Ask a question" Pill Button
                        Button {
                            showAskSheet = true
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "sparkle.magnifyingglass")
                                    .font(.system(size: 17, weight: .semibold))
                                Text("Ask a question")
                                    .font(.system(size: 15, weight: .medium))
                            }
                            .foregroundColor(pillDarkBlueText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(pillLightBlue)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
                        .padding(.top, 22)
                        
                        // Powered by CIBIL / Part of TransUnion Footer
                        poweredByCibilFooter
                            .padding(.top, 28)
                            .padding(.bottom, 34)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.75, dampingFraction: 0.82)) {
                animatedProgress = scoreFraction
            }
        }
        .sheet(item: $selectedPrompt) { chip in
            promptAnswerSheet(chip)
                .presentationDetents([.height(270)])
                .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showAskSheet) {
            customQuestionSheet
                .presentationDetents([.height(280)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Credit Report Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Download PDF report") {
                triggerAlert(title: "Download Report", message: "Preparing your Dec 2026 CIBIL report PDF.")
            }
            Button("Report an error") {
                triggerAlert(title: "Dispute Center", message: "Contact TransUnion CIBIL to review or dispute an entry.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Sticky Top Navigation Bar
    private var headerBar: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 36, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            Text("Your credit report")
                .font(.system(size: 21, weight: .regular))
                .foregroundColor(textPrimary)
            
            Spacer()
            
            Button {
                showMenuSheet = true
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 36, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white)
    }
    // MARK: - 2. Pixel-Accurate Semicircular CIBIL Score Gauge (300 - 900)
    private var scoreGaugeSection: some View {
        let radius: CGFloat = 104
        let diameter: CGFloat = radius * 2
        let strokeWidth: CGFloat = 4.5
        let gap: CGFloat = 0.008 // crisp white gap between segments
        
        // Exact visual angles matching Screenshot 2026-12-21 at 8.50.17 PM.png
        // 0.50 = 180° (left / 300), 1.00 = 360° (right / 900)
        // Red (long) -> Soft Pink (short) -> Amber (with dot at 768) -> Short Light Green -> Dark Green
        let redEnd: CGFloat = 0.808
        let pinkStart: CGFloat = redEnd + gap
        let pinkEnd: CGFloat = 0.855
        let amberStart: CGFloat = pinkEnd + gap
        let amberEnd: CGFloat = 0.903
        let lightGreenStart: CGFloat = amberEnd + gap
        let lightGreenEnd: CGFloat = 0.916
        let darkGreenStart: CGFloat = lightGreenEnd + gap
        
        // Position the hollow amber ring dot right on the arc at 768
        // (Slightly before the end of the amber segment, matching the screenshot)
        let dotFraction: CGFloat = 0.50 + animatedProgress * 0.50
        let markerAngle = Angle.degrees(Double(dotFraction) * 360.0)
        
        return VStack(spacing: 0) {
            ZStack {
                // 1. Long Coral Red Segment (300 -> ~670)
                Circle()
                    .trim(from: 0.50, to: redEnd)
                    .stroke(
                        Color(red: 0.90, green: 0.42, blue: 0.39),
                        style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                    )
                    .frame(width: diameter, height: diameter)
                
                // 2. Short Soft Pink Segment (~670 -> ~725)
                Circle()
                    .trim(from: pinkStart, to: pinkEnd)
                    .stroke(
                        Color(red: 0.93, green: 0.62, blue: 0.60),
                        style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                    )
                    .frame(width: diameter, height: diameter)
                
                // 3. Amber / Orange Segment (~725 -> ~780)
                Circle()
                    .trim(from: amberStart, to: amberEnd)
                    .stroke(
                        Color(red: 0.96, green: 0.64, blue: 0.02),
                        style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                    )
                    .frame(width: diameter, height: diameter)
                
                // 4. Tiny Bright Green Segment (~780 -> ~798)
                Circle()
                    .trim(from: lightGreenStart, to: lightGreenEnd)
                    .stroke(
                        Color(red: 0.08, green: 0.64, blue: 0.32),
                        style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                    )
                    .frame(width: diameter, height: diameter)
                
                // 5. Long Dark Green Segment (~798 -> 900)
                Circle()
                    .trim(from: darkGreenStart, to: 1.00)
                    .stroke(
                        Color(red: 0.08, green: 0.48, blue: 0.22),
                        style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                    )
                    .frame(width: diameter, height: diameter)
                
                // Active Hollow Amber Ring Dot (at 768)
                Circle()
                    .fill(Color.white)
                    .frame(width: 14, height: 14)
                    .overlay(
                        Circle()
                            .stroke(Color(red: 0.96, green: 0.64, blue: 0.02), lineWidth: 4.5)
                    )
                    .offset(
                        x: radius * cos(CGFloat(markerAngle.radians)),
                        y: radius * sin(CGFloat(markerAngle.radians))
                    )
                
                // Center Readout ("Dec 2026" / "768" / "Fair (i)")
                VStack(spacing: 4) {
                    Text("Dec 2026")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(textSecondary)
                    
                    Text("\(score)")
                        .font(.system(size: 48, weight: .regular))
                        .foregroundColor(textPrimary)
                        .tracking(-0.5)
                    
                    Button {
                        triggerAlert(
                            title: "Fair Score (\(score))",
                            message: "Scores between 300 and 900 reflect your credit health. At \(score), you are in a good position for most credit products."
                        )
                    } label: {
                        HStack(spacing: 5) {
                            Text("Fair")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(pillDarkBlueText)
                            Image(systemName: "info.circle")
                                .font(.system(size: 13.5, weight: .medium))
                                .foregroundColor(pillDarkBlueText)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 30)
                        .background(softCardBg)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 2)
                }
                .offset(y: -26)
            }
            .frame(width: diameter + 24, height: radius + 24)
            
            // Min ("300") and Max ("900") Labels directly under arc ends
            HStack {
                Text("300")
                    .font(.system(size: 13.5, weight: .regular))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Text("900")
                    .font(.system(size: 13.5, weight: .regular))
                    .foregroundColor(textPrimary)
            }
            .frame(width: diameter + 18)
            .offset(y: -14)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - 3. Horizontal Insight Cards Carousel
    private var insightCardsCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(insightCards) { card in
                    Button {
                        triggerAlert(title: card.title, message: card.detailMessage)
                    } label: {
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(successGreen)
                                .padding(.top, 2)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(card.title)
                                        .font(.system(size: 16.5, weight: .medium))
                                        .foregroundColor(textPrimary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                }
                                
                                Text(card.subtitle)
                                    .font(.system(size: 14))
                                    .foregroundColor(textSecondary)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .padding(18)
                        .frame(width: 266, height: 96, alignment: .leading)
                        .background(softCardBg)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - 4. Action Buttons Row ("Check loan offer" / "See full report")
    private var actionButtonsRow: some View {
        HStack(spacing: 14) {
            Button {
                triggerAlert(
                    title: "Personal Loan Offers",
                    message: "With a CIBIL score of \(score), you may be eligible for pre-approved personal loan offers."
                )
            } label: {
                Text("Check loan offer")
                    .font(.system(size: 14.5, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            
            Button {
                triggerAlert(
                    title: "Full Credit Report",
                    message: "Showing your complete credit summary, open accounts, and payment history for Dec 2026."
                )
            } label: {
                Text("See full report")
                    .font(.system(size: 14.5, weight: .medium))
                    .foregroundColor(linkBlue)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(Color.gray.opacity(0.45), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 5. Exclusively for you! Card
    private var exclusivelyForYouSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Exclusively for you!")
                .font(.system(size: 22, weight: .regular))
                .foregroundColor(textPrimary)
            
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Get Flex by Google Pay")
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    
                    Text("Earn rewards on UPI payments with this UPI credit card")
                        .font(.system(size: 13.5))
                        .foregroundColor(textSecondary)
                        .lineSpacing(2)
                    
                    Spacer(minLength: 10)
                    
                    Button {
                        triggerAlert(
                            title: "Flex by Google Pay",
                            message: "Explore features, eligibility, and rewards for the Flex UPI credit card."
                        )
                    } label: {
                        Text("Explore")
                            .font(.system(size: 14.5, weight: .medium))
                            .foregroundColor(linkBlue)
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer(minLength: 4)
                
                // Right Pastel City / Hills Illustration Card
                ZStack(alignment: .bottom) {
                    LinearGradient(
                        colors: [
                            Color(red: 0.99, green: 0.94, blue: 0.98),
                            Color(red: 0.98, green: 0.95, blue: 0.84)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    
                    // White tall building silhouette
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                        .frame(width: 46, height: 68)
                        .overlay(
                            VStack(spacing: 5) {
                                ForEach(0..<4, id: \.self) { _ in
                                    HStack(spacing: 5) {
                                        RoundedRectangle(cornerRadius: 1).fill(Color.gray.opacity(0.22)).frame(width: 8, height: 6)
                                        RoundedRectangle(cornerRadius: 1).fill(Color.gray.opacity(0.22)).frame(width: 8, height: 6)
                                    }
                                }
                            }
                        )
                        .offset(x: 10, y: -12)
                    
                    // Small left house silhouette
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.92))
                        .frame(width: 24, height: 32)
                        .offset(x: -24, y: -14)
                    
                    // Soft blue water strip & green hill
                    Rectangle()
                        .fill(Color(red: 0.68, green: 0.89, blue: 0.96))
                        .frame(height: 16)
                    Ellipse()
                        .fill(Color(red: 0.66, green: 0.85, blue: 0.56))
                        .frame(width: 72, height: 26)
                        .offset(x: -24, y: 8)
                }
                .frame(width: 112, height: 116)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.gray.opacity(0.28), lineWidth: 1)
            )
        }
    }
    
    // MARK: - 6. Ask about your credit report (2-Row Horizontal Chips)
    private var askAboutReportSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ask about your credit report")
                .font(.system(size: 22, weight: .regular))
                .foregroundColor(textPrimary)
                .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 10) {
                    // Row 1
                    HStack(spacing: 10) {
                        ForEach(promptRow1) { chip in
                            promptChipButton(chip)
                        }
                    }
                    
                    // Row 2
                    HStack(spacing: 10) {
                        ForEach(promptRow2) { chip in
                            promptChipButton(chip)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    private func promptChipButton(_ chip: CreditPromptChip) -> some View {
        Button {
            selectedPrompt = chip
        } label: {
            HStack(spacing: 10) {
                Image(systemName: chip.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(linkBlue)
                
                Text(chip.question)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(Color.white)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.gray.opacity(0.32), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 7. Powered by CIBIL Footer
    private var poweredByCibilFooter: some View {
        VStack(spacing: 1) {
            Text("Powered by")
                .font(.system(size: 9.5))
                .foregroundColor(textSecondary)
            Text("CIBIL")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(cibilBlue)
                .tracking(0.6)
            Text("Part of TransUnion")
                .font(.system(size: 7.5))
                .foregroundColor(textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Sheets
    private func promptAnswerSheet(_ chip: CreditPromptChip) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: chip.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(linkBlue)
                Text("Credit Report Q&A")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(textSecondary)
            }
            .padding(.top, 24)
            
            Text(chip.question)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textPrimary)
            
            Text(chip.answer)
                .font(.system(size: 14.5))
                .foregroundColor(textSecondary)
                .lineSpacing(4)
            
            Spacer()
            
            Button {
                selectedPrompt = nil
            } label: {
                Text("Got it")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 22)
    }
    
    private var customQuestionSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ask about your credit report")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            TextField("Type your CIBIL or credit question...", text: $customQuestion)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(softCardBg)
                .cornerRadius(12)
            
            Spacer()
            
            Button {
                let q = customQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
                showAskSheet = false
                if !q.isEmpty {
                    customQuestion = ""
                    triggerAlert(
                        title: "Question Received",
                        message: "Checking guidance for: \"\(q)\""
                    )
                }
            } label: {
                Text("Ask")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(primaryBlue)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 22)
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiCreditReportView()
}
