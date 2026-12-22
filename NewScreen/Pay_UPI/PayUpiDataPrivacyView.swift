//
//  GPayDataPrivacyView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Main Single-Page View
struct PayUpiDataPrivacyView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Interactive State
    @State private var isPersonalisationEnabled: Bool = true
    @State private var isReadMoreExpanded: Bool = false
    @State private var showDeleteConfirmation: Bool = false
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.30, green: 0.32, blue: 0.35)
    private let softCardBg = Color(red: 0.95, green: 0.97, blue: 1.00)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar
                
                // 2. Scrollable Content Cards
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Personalisation Card
                        personalisationCard
                        
                        // CIBIL data Card
                        cibilDataCard
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 32)
                }
            }
        }
        .navigationBarHidden(true)
        .confirmationDialog(
            "Delete CIBIL data?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete permanently", role: .destructive) {
                triggerAlert(
                    title: "CIBIL Data Deleted",
                    message: "Your CIBIL score and credit report data have been permanently removed from Google Pay."
                )
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete your CIBIL score and credit report from Google Pay. This process cannot be reversed.")
        }
        .confirmationDialog("Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Privacy policy") {
                triggerAlert(
                    title: "Privacy Policy",
                    message: "Learn how Google Pay protects and handles your credit report data."
                )
            }
            Button("Get help") {
                triggerAlert(
                    title: "Help & Support",
                    message: "Contact Google Pay support for questions about data & privacy."
                )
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
            
            Text("Data & privacy")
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
    
    // MARK: - 2. Personalisation Card
    private var personalisationCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                Text("Personalisation")
                    .font(.system(size: 18.5, weight: .medium))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Toggle("", isOn: $isPersonalisationEnabled)
                    .labelsHidden()
                    .tint(primaryBlue)
                    .onChange(of: isPersonalisationEnabled) { _, newValue in
                        triggerAlert(
                            title: newValue ? "Personalisation Enabled" : "Personalisation Turned Off",
                            message: newValue
                            ? "Your CIBIL score and credit report may be used to personalise loan offers."
                            : "Google Pay will no longer use your CIBIL score to personalise product offers."
                        )
                    }
            }
            
            Text("Use your CIBIL score and credit report to personalise product experience and loan offers from partner financial institutions")
                .font(.system(size: 14.5))
                .foregroundColor(textSecondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
            
            if isReadMoreExpanded {
                Text("When turned on, partner lenders may tailor eligibility, interest rates, and credit card recommendations using your credit summary. Turning this off stops future personalised offers without deleting your existing report.")
                    .font(.system(size: 13.5))
                    .foregroundColor(textSecondary)
                    .lineSpacing(3)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            
            Button {
                withAnimation(.easeInOut(duration: 0.22)) {
                    isReadMoreExpanded.toggle()
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13.5, weight: .semibold))
                        .rotationEffect(.degrees(isReadMoreExpanded ? 180 : 0))
                    Text(isReadMoreExpanded ? "Read less" : "Read more")
                        .font(.system(size: 14.5, weight: .medium))
                }
                .foregroundColor(linkBlue)
                .padding(.top, 4)
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(softCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    // MARK: - 3. CIBIL data Card
    private var cibilDataCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("CIBIL data")
                .font(.system(size: 18.5, weight: .medium))
                .foregroundColor(textPrimary)
            
            Text("Delete your CIBIL data from Google Pay permanently. This process cannot be reversed.")
                .font(.system(size: 14.5))
                .foregroundColor(textSecondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
            
            Button {
                showDeleteConfirmation = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .medium))
                    Text("Delete CIBIL data")
                        .font(.system(size: 14.5, weight: .medium))
                }
                .foregroundColor(linkBlue)
                .padding(.top, 6)
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(softCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiDataPrivacyView()
}
