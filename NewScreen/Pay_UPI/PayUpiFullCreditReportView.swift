//
//  GPayFullCreditReportView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Impact Factor Model
struct CreditImpactFactor: Identifiable, Equatable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let rating: String
    let detailMessage: String
}

// MARK: - Main Single-Page View
struct PayUpiFullCreditReportView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Dynamic Score Input (300...900)
    var score: Int = 768
    var reportMonth: String = "Dec 2026"
    var nextRefreshDays: Int = 30
    
    private let minScore: Double = 300
    private let maxScore: Double = 900
    @State private var animatedProgress: CGFloat = 0
    
    // Interactive UI State
    @State private var showMenuSheet: Bool = false
    @State private var selectedFactor: CreditImpactFactor? = nil
    @State private var showAccountsSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Impact Factors (Matched verbatim to IMG_0375.PNG)
    private let impactFactors: [CreditImpactFactor] = [
        CreditImpactFactor(
            icon: "calendar.badge.checkmark",
            title: "Payment history",
            subtitle: "No delayed payments",
            rating: "Excellent",
            detailMessage: "You have no delayed or missed payments on record. Payment history has the highest impact on your CIBIL score."
        ),
        CreditImpactFactor(
            icon: "battery.100percent",
            title: "Credit usage",
            subtitle: "0.00% credit limit has been used",
            rating: "Excellent",
            detailMessage: "Your current credit utilization is 0.00%. Keeping utilization below 30% helps maintain a strong credit profile."
        ),
        CreditImpactFactor(
            icon: "paintpalette.fill",
            title: "Credit mix",
            subtitle: "1 card",
            rating: "Good",
            detailMessage: "You currently have 1 active credit card account. A balanced mix of credit products over time can gradually improve your score."
        ),
        CreditImpactFactor(
            icon: "doc.text.fill",
            title: "New enquiries",
            subtitle: "No recent enquiries",
            rating: "Excellent",
            detailMessage: "No recent hard credit enquiries were found. Avoiding frequent loan or card applications keeps your score stable."
        )
    ]
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let softCardBg = Color(red: 0.95, green: 0.97, blue: 1.00)
    private let pillDarkBlueText = Color(red: 0.02, green: 0.22, blue: 0.42)
    private let cibilBlue = Color(red: 0.00, green: 0.56, blue: 0.82)
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar
                
                // 2. Single-Page Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Dynamic, Unclipped 5-Segment Semicircular CIBIL Score Gauge
                        scoreGaugeSection
                            .padding(.top, 10)
                        
                        // "Next credit report in 30 days"
                        Text("Next credit report in \(nextRefreshDays) days")
                            .font(.system(size: 13.5))
                            .foregroundColor(textSecondary)
                            .padding(.top, 26)
                        
                        // "What's impacting your score?" Heading
                        Text("What’s impacting your score?")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundColor(textPrimary)
                            .padding(.top, 28)
                            .padding(.bottom, 12)
                        
                        // 4 Impact Factor Rows
                        VStack(spacing: 0) {
                            ForEach(impactFactors) { factor in
                                impactFactorRow(factor)
                            }
                        }
                        .padding(.top, 8)
                        
                        // "Show credit cards and loans" Action Button
                        Button {
                            showAccountsSheet = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "list.bullet")
                                    .font(.system(size: 17, weight: .semibold))
                                Text("Show credit cards and loans")
                                    .font(.system(size: 15, weight: .medium))
                            }
                            .foregroundColor(linkBlue)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 30)
                        
                        // "Powered by CIBIL / Part of TransUnion" Footer
                        poweredByCibilFooter
                            .padding(.top, 28)
                            .padding(.bottom, 40)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            updateProgress(for: score)
        }
        .onChange(of: score) { _, newValue in
            updateProgress(for: newValue)
        }
        .sheet(item: $selectedFactor) { factor in
            factorDetailSheet(factor)
                .presentationDetents([.height(260)])
                .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showAccountsSheet) {
            accountsSummarySheet
                .presentationDetents([.height(280)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Credit Report Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Download PDF report") {
                triggerAlert(title: "Download Report", message: "Preparing your \(reportMonth) CIBIL credit report PDF.")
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
    
    // MARK: - Dynamic CIBIL Score Band Helper
    private struct CIBILBand {
        let label: String
        let color: Color
        let description: String
    }
    
    private func band(for score: Int) -> CIBILBand {
        switch score {
        case 300..<670:
            return CIBILBand(
                label: "Needs work",
                color: Color(red: 0.90, green: 0.42, blue: 0.39),
                description: "Scores below 670 may limit loan or card approvals. Paying on time and reducing utilization helps raise it."
            )
        case 670..<725:
            return CIBILBand(
                label: "Below average",
                color: Color(red: 0.93, green: 0.62, blue: 0.60),
                description: "You're close to a fair score. Keep payments on time and avoid new credit inquiries for the next few months."
            )
        case 725..<780:
            return CIBILBand(
                label: "Fair",
                color: Color(red: 0.96, green: 0.64, blue: 0.02),
                description: "Scores between 300 and 900 reflect your credit health. At \(score), you are in a good position for most credit products."
            )
        case 780..<798:
            return CIBILBand(
                label: "Good",
                color: Color(red: 0.08, green: 0.64, blue: 0.32),
                description: "A strong credit profile that typically qualifies for competitive interest rates and higher credit limits."
            )
        default:
            return CIBILBand(
                label: "Excellent",
                color: Color(red: 0.08, green: 0.48, blue: 0.22),
                description: "Top-tier credit health. Lenders generally view this range as very low risk."
            )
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
    
    // MARK: - 2. Dynamic, Unclipped 5-Segment CIBIL Score Gauge (300 - 900)
    private var scoreGaugeSection: some View {
        let radius: CGFloat = 104
        let diameter: CGFloat = radius * 2
        let strokeWidth: CGFloat = 4.5
        let gap: CGFloat = 0.008
        
        let redEnd: CGFloat = 0.808
        let pinkStart: CGFloat = redEnd + gap
        let pinkEnd: CGFloat = 0.855
        let amberStart: CGFloat = pinkEnd + gap
        let amberEnd: CGFloat = 0.903
        let lightGreenStart: CGFloat = amberEnd + gap
        let lightGreenEnd: CGFloat = 0.916
        let darkGreenStart: CGFloat = lightGreenEnd + gap
        
        let currentBand = band(for: score)
        let dotFraction: CGFloat = 0.50 + animatedProgress * 0.50
        let markerAngle = Angle.degrees(Double(dotFraction) * 360.0)
        
        return VStack(spacing: 0) {
            ZStack {
                ZStack {
                    // 1. Coral Red (300 - 670)
                    Circle()
                        .trim(from: 0.50, to: redEnd)
                        .stroke(
                            Color(red: 0.90, green: 0.42, blue: 0.39),
                            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                        )
                        .frame(width: diameter, height: diameter)
                    
                    // 2. Soft Pink (670 - 725)
                    Circle()
                        .trim(from: pinkStart, to: pinkEnd)
                        .stroke(
                            Color(red: 0.93, green: 0.62, blue: 0.60),
                            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                        )
                        .frame(width: diameter, height: diameter)
                    
                    // 3. Amber (725 - 780)
                    Circle()
                        .trim(from: amberStart, to: amberEnd)
                        .stroke(
                            Color(red: 0.96, green: 0.64, blue: 0.02),
                            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                        )
                        .frame(width: diameter, height: diameter)
                    
                    // 4. Tiny Bright Green (780 - 798)
                    Circle()
                        .trim(from: lightGreenStart, to: lightGreenEnd)
                        .stroke(
                            Color(red: 0.08, green: 0.64, blue: 0.32),
                            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                        )
                        .frame(width: diameter, height: diameter)
                    
                    // 5. Dark Green (798 - 900)
                    Circle()
                        .trim(from: darkGreenStart, to: 1.00)
                        .stroke(
                            Color(red: 0.08, green: 0.48, blue: 0.22),
                            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                        )
                        .frame(width: diameter, height: diameter)
                    
                    // Dynamic Ring Dot
                    Circle()
                        .fill(Color.white)
                        .frame(width: 14, height: 14)
                        .overlay(
                            Circle()
                                .stroke(currentBand.color, lineWidth: 4.5)
                        )
                        .offset(
                            x: radius * cos(CGFloat(markerAngle.radians)),
                            y: radius * sin(CGFloat(markerAngle.radians))
                        )
                }
                .offset(y: radius / 2)
                
                // Center Readout
                VStack(spacing: 4) {
                    Text(reportMonth)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(textSecondary)
                    
                    Text("\(score)")
                        .font(.system(size: 48, weight: .regular))
                        .foregroundColor(textPrimary)
                        .tracking(-0.5)
                    
                    Button {
                        triggerAlert(
                            title: "\(currentBand.label) Score (\(score))",
                            message: currentBand.description
                        )
                    } label: {
                        HStack(spacing: 5) {
                            Text(currentBand.label)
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
                .offset(y: 26)
            }
            .frame(width: diameter + 24, height: radius + 24)
            .padding(.top, 22)
            
            // Min ("300") and Max ("900") Labels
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
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - 3. Impact Factor Row
    private func impactFactorRow(_ factor: CreditImpactFactor) -> some View {
        Button {
            selectedFactor = factor
        } label: {
            HStack(alignment: .center, spacing: 18) {
                Image(systemName: factor.icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(linkBlue)
                    .frame(width: 28, alignment: .center)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(factor.title)
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    
                    Text(factor.subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                }
                
                Spacer()
                
                HStack(spacing: 10) {
                    Text(factor.rating)
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(textPrimary)
                }
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 4. Powered by CIBIL Footer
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
    
    // MARK: - Interactive Sheets
    private func factorDetailSheet(_ factor: CreditImpactFactor) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: factor.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(linkBlue)
                Text(factor.title)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(textPrimary)
                Spacer()
                Text(factor.rating)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(Color(red: 0.08, green: 0.48, blue: 0.22))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(red: 0.88, green: 0.96, blue: 0.90))
                    .clipShape(Capsule())
            }
            .padding(.top, 24)
            
            Text(factor.subtitle)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(textPrimary)
            
            Text(factor.detailMessage)
                .font(.system(size: 14))
                .foregroundColor(textSecondary)
                .lineSpacing(3.5)
            
            Spacer()
            
            Button {
                selectedFactor = nil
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
    
    private var accountsSummarySheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Credit cards and loans")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            HStack(spacing: 14) {
                Image(systemName: "creditcard.fill")
                    .font(.system(size: 20))
                    .foregroundColor(linkBlue)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Active Credit Card")
                        .font(.system(size: 15.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    Text("1 active account • 0.00% utilized")
                        .font(.system(size: 13.5))
                        .foregroundColor(textSecondary)
                }
                Spacer()
            }
            .padding(14)
            .background(softCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            
            Spacer()
            
            Button {
                showAccountsSheet = false
            } label: {
                Text("Close")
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
    
    // MARK: - Helpers
    private func updateProgress(for value: Int) {
        let clamped = min(max(Double(value), minScore), maxScore)
        withAnimation(.spring(response: 0.75, dampingFraction: 0.82)) {
            animatedProgress = CGFloat((clamped - minScore) / (maxScore - minScore))
        }
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiFullCreditReportView()
}
