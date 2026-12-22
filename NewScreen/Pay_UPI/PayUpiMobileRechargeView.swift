//
//  GPayMobileRechargeView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI
import ContactsUI

// MARK: - Models
struct GPayRecentRecharge: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let phoneNumber: String
    let rawDigits: String
    let validityText: String?
    let avatarLetter: String
    let avatarColor: Color
    let provider: ProviderType
    
    enum ProviderType: String {
        case airtel = "airtel"
        case jio = "Jio"
    }
}

struct GPayMobileOperator: Identifiable {
    let id = UUID()
    let name: String
    let type: OperatorType
    
    enum OperatorType {
        case jio
        case airtel
        case vi
        case bsnl
        case mtnl
    }
}

// MARK: - Main Single-Page View
struct PayUpiMobileRechargeView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Phone Input & Validation State
    @State private var phoneDigits: String = ""
    @FocusState private var isPhoneFocused: Bool
    @State private var showMenuSheet: Bool = false
    @State private var showContactPickerAlert: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Recent Recharges (matched verbatim to IMG_0352.PNG)
    private let recentRecharges: [GPayRecentRecharge] = [
        GPayRecentRecharge(
            name: "Abhisek",
            phoneNumber: "+91 7567456345",
            rawDigits: "7567456345",
            validityText: "Plan valid till 10 Jan 2027",
            avatarLetter: "A",
            avatarColor: Color(red: 0.67, green: 0.28, blue: 0.74),
            provider: .airtel
        ),
        GPayRecentRecharge(
            name: "Akshaya Das",
            phoneNumber: "+91 8765456789",
            rawDigits: "8765456789",
            validityText: nil,
            avatarLetter: "A",
            avatarColor: Color(red: 0.75, green: 0.11, blue: 0.34),
            provider: .jio
        )
    ]
    
    // Mobile Operators (matched verbatim to IMG_0352.PNG)
    private let operators: [GPayMobileOperator] = [
        GPayMobileOperator(name: "Jio Prepaid", type: .jio),
        GPayMobileOperator(name: "Airtel Prepaid", type: .airtel),
        GPayMobileOperator(name: "Vi Prepaid", type: .vi),
        GPayMobileOperator(name: "BSNL Prepaid", type: .bsnl),
        GPayMobileOperator(name: "MTNL Mumbai Prepaid", type: .mtnl)
    ]
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let airtelRed = Color(red: 0.90, green: 0.00, blue: 0.00)
    private let jioBlue = Color(red: 0.04, green: 0.31, blue: 0.65)
    private let viRed = Color(red: 0.90, green: 0.08, blue: 0.16)
    private let mtnlGreen = Color(red: 0.06, green: 0.50, blue: 0.26)
    
    // Formatted Display ("83399 34221")
    private var formattedPhoneBinding: Binding<String> {
        Binding(
            get: { formatIndianPhone(phoneDigits) },
            set: { newValue in
                let digits = newValue.filter { $0.isNumber }
                phoneDigits = String(digits.prefix(10))
            }
        )
    }
    
    private var isValidNumber: Bool {
        phoneDigits.count == 10
    }
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar
                
                // 2. Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Enter Mobile Number Input Section
                        enterMobileNumberSection
                            .padding(.horizontal, 20)
                            .padding(.top, 22)
                        
                        // My Recharges Section
                        myRechargesSection
                            .padding(.horizontal, 20)
                            .padding(.top, 30)
                        
                        // Mobile Operators Section
                        mobileOperatorsSection
                            .padding(.horizontal, 20)
                            .padding(.top, 32)
                            .padding(.bottom, 36)
                    }
                }
                .onTapGesture {
                    isPhoneFocused = false
                }
            }
        }
        .navigationBarHidden(true)
        .confirmationDialog("Mobile Recharge Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Recharge history") {
                triggerAlert(title: "Recharge History", message: "Viewing your recent prepaid mobile recharges.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Need help with a pending or failed recharge?")
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Navigation Header Bar
    private var headerBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Text("Mobile recharge")
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(textPrimary)
            
            Spacer()
            
            Button {
                showMenuSheet = true
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.white)
    }
    
    // MARK: - 2. Enter Mobile Number Section
    private var enterMobileNumberSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Enter mobile number")
                .font(.system(size: 16.5, weight: .medium))
                .foregroundColor(textPrimary)
            
            HStack(spacing: 14) {
                // Outlined Rounded Input Box
                HStack(spacing: 10) {
                    // Indian Flag Icon
                    indianFlagView
                        .padding(.leading, 2)
                    
                    Text("+91")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundColor(textPrimary)
                    
                    TextField("00000 00000", text: formattedPhoneBinding)
                        .font(.system(size: 22, weight: .regular))
                        .foregroundColor(textPrimary)
                        .keyboardType(.numberPad)
                        .focused($isPhoneFocused)
                        .onChange(of: phoneDigits) { _, newValue in
                            if newValue.count == 10 {
                                isPhoneFocused = false
                            }
                        }
                    
                    if !phoneDigits.isEmpty {
                        Button {
                            phoneDigits = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.gray.opacity(0.55))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 58)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(
                            isPhoneFocused ? linkBlue : Color.gray.opacity(0.62),
                            lineWidth: isPhoneFocused ? 1.6 : 1.0
                        )
                )
                
                // Right Contact Picker Icon (Blue person silhouette)
                Button {
                    triggerAlert(
                        title: "Select Contact",
                        message: "Tap a recent recharge below or grant Contacts access to pick a phone number."
                    )
                } label: {
                    Image(systemName: "person.fill")
                        .font(.system(size: 22))
                        .foregroundColor(linkBlue)
                        .frame(width: 34, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            
            // Validation Helper / Continue CTA
            HStack {
                Text(
                    isValidNumber
                    ? "Valid mobile number • Ready to browse plans"
                    : "Ensure this is a valid mobile number"
                )
                .font(.system(size: 12.5))
                .foregroundColor(isValidNumber ? Color(red: 0.08, green: 0.48, blue: 0.22) : textPrimary)
                
                Spacer()
                
                if isValidNumber {
                    Button {
                        triggerAlert(
                            title: "Browse Plans",
                            message: "Loading prepaid recharge plans for +91 \(formatIndianPhone(phoneDigits))."
                        )
                    } label: {
                        Text("Continue")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(linkBlue)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - 3. My Recharges Section
    private var myRechargesSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("My recharges")
                .font(.system(size: 16.5, weight: .medium))
                .foregroundColor(textPrimary)
            
            VStack(spacing: 24) {
                ForEach(recentRecharges) { item in
                    Button {
                        phoneDigits = item.rawDigits
                        triggerAlert(
                            title: item.name,
                            message: "Selected \(item.phoneNumber) (\(item.provider.rawValue.capitalized)).\nFetching prepaid plans..."
                        )
                    } label: {
                        HStack(alignment: .top, spacing: 16) {
                            // Avatar Circle with Overlapping Provider Badge
                            ZStack(alignment: .bottomTrailing) {
                                Circle()
                                    .fill(item.avatarColor)
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Text(item.avatarLetter)
                                            .font(.system(size: 21, weight: .regular))
                                            .foregroundColor(.white)
                                    )
                                
                                ZStack {
                                    Circle()
                                        .fill(item.provider == .airtel ? airtelRed : jioBlue)
                                        .frame(width: 20, height: 20)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white, lineWidth: 1.5)
                                        )
                                    
                                    Text(item.provider.rawValue)
                                        .font(.system(size: item.provider == .jio ? 7.5 : 5.5, weight: .heavy, design: .rounded))
                                        .foregroundColor(.white)
                                }
                                .offset(x: 4, y: 2)
                            }
                            .frame(width: 48, height: 48)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(textPrimary)
                                
                                Text(item.phoneNumber)
                                    .font(.system(size: 14))
                                    .foregroundColor(textSecondary)
                                
                                if let validity = item.validityText {
                                    Text(validity)
                                        .font(.system(size: 13.5))
                                        .foregroundColor(textSecondary)
                                }
                            }
                            
                            Spacer()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - 4. Mobile Operators Section
    private var mobileOperatorsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Mobile operators")
                .font(.system(size: 16.5, weight: .medium))
                .foregroundColor(textPrimary)
            
            VStack(spacing: 20) {
                ForEach(operators) { op in
                    Button {
                        triggerAlert(
                            title: op.name,
                            message: isValidNumber
                            ? "Opening \(op.name) plans for +91 \(formatIndianPhone(phoneDigits))."
                            : "Enter a 10-digit mobile number to view \(op.name) plans."
                        )
                    } label: {
                        HStack(spacing: 16) {
                            operatorLogoView(for: op.type)
                            
                            Text(op.name)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(textPrimary)
                            
                            Spacer()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - Native Indian Flag & Operator Logos
    private var indianFlagView: some View {
        VStack(spacing: 0) {
            Color(red: 1.00, green: 0.60, blue: 0.20)
            ZStack {
                Color.white
                Circle()
                    .stroke(Color(red: 0.00, green: 0.00, blue: 0.50), lineWidth: 1)
                    .frame(width: 5, height: 5)
            }
            Color(red: 0.07, green: 0.53, blue: 0.03)
        }
        .frame(width: 28, height: 19)
        .clipShape(RoundedRectangle(cornerRadius: 2))
        .overlay(
            RoundedRectangle(cornerRadius: 2)
                .stroke(Color.gray.opacity(0.35), lineWidth: 0.6)
        )
    }
    
    @ViewBuilder
    private func operatorLogoView(for type: GPayMobileOperator.OperatorType) -> some View {
        switch type {
        case .jio:
            ZStack {
                Circle()
                    .fill(jioBlue)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.25), lineWidth: 0.8))
                Text("Jio")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
            }
        case .airtel:
            ZStack {
                Circle()
                    .fill(airtelRed)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.25), lineWidth: 0.8))
                Text("airtel")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
            }
        case .vi:
            ZStack {
                Circle()
                    .fill(viRed)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.25), lineWidth: 0.8))
                ZStack(alignment: .topTrailing) {
                    Text("VI")
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Circle()
                        .fill(Color(red: 1.00, green: 0.80, blue: 0.08))
                        .frame(width: 6, height: 6)
                        .offset(x: 2, y: 1)
                }
            }
        case .bsnl:
            ZStack {
                Circle()
                    .fill(Color(red: 0.96, green: 0.97, blue: 0.98))
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                HStack(spacing: -2) {
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.red)
                    Image(systemName: "arrow.down.left")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.blue)
                }
            }
        case .mtnl:
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color.gray.opacity(0.32), lineWidth: 1))
                VStack(spacing: 1) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(mtnlGreen)
                    Text("MTNL")
                        .font(.system(size: 8.5, weight: .heavy))
                        .foregroundColor(textPrimary)
                }
            }
        }
    }
    
    // MARK: - Helpers
    private func formatIndianPhone(_ digits: String) -> String {
        let cleaned = String(digits.prefix(10))
        if cleaned.count <= 5 {
            return cleaned
        }
        let first = cleaned.prefix(5)
        let second = cleaned.dropFirst(5)
        return "\(first) \(second)"
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiMobileRechargeView()
}
