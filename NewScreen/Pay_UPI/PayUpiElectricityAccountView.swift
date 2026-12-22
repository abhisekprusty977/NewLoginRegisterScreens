//
//  GPayElectricityAccountView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Main Single-Page View
struct PayUpiElectricityAccountView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Configurable Supplier Info (defaults verbatim to IMG_0357.PNG)
    var supplierName: String = "Hubli Electricity (HESCOM)"
    var onContinue: ((String, String) -> Void)?
    
    // Form State
    @State private var accountID: String = ""
    @State private var nickname: String = ""
    @FocusState private var focusedField: Field?
    
    @State private var showAccountIDError: Bool = false
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    private enum Field {
        case accountID
        case nickname
    }
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.36, green: 0.38, blue: 0.41)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let hescomCyan = Color(red: 0.54, green: 0.85, blue: 0.90)
    private let hescomRed = Color(red: 0.72, green: 0.16, blue: 0.16)
    private let errorRed = Color(red: 0.82, green: 0.16, blue: 0.16)
    
    private var isAccountIDValid: Bool {
        accountID.trimmingCharacters(in: .whitespacesAndNewlines).count >= 4
    }
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar
                
                // 2. Scrollable Form Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Enter account details")
                            .font(.system(size: 21, weight: .medium))
                            .foregroundColor(textPrimary)
                            .padding(.top, 22)
                        
                        // Account ID Input
                        outlinedTextField(
                            placeholder: "Account ID",
                            text: $accountID,
                            field: .accountID,
                            helperText: showAccountIDError
                            ? "Please enter a valid Account ID (min 4 characters)"
                            : "Enter your Account Id or Acc Id",
                            isError: showAccountIDError
                        )
                        .padding(.top, 22)
                        .onChange(of: accountID) { _, _ in
                            if showAccountIDError && isAccountIDValid {
                                showAccountIDError = false
                            }
                        }
                        
                        // Nickname (Optional) Input
                        outlinedTextField(
                            placeholder: "Nickname (Optional)",
                            text: $nickname,
                            field: .nickname,
                            helperText: "E.g., Home or Family",
                            isError: false
                        )
                        .padding(.top, 24)
                        
                        // Consent Copy (Verbatim from IMG_0357.PNG)
                        Text("This allows Google Pay to fetch your current and future bills so that you can view and pay them.")
                            .font(.system(size: 14.5))
                            .foregroundColor(textPrimary.opacity(0.92))
                            .lineSpacing(3)
                            .padding(.top, 28)
                        
                        // Centered Bharat Connect Badge
                        bharatConnectBadge
                            .padding(.top, 30)
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 24)
                }
                .onTapGesture {
                    focusedField = nil
                }
                
                // 3. Pinned Bottom "Continue" Pill Button
                VStack(spacing: 0) {
                    Button {
                        handleContinue()
                    } label: {
                        Text("Continue")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(primaryBlue)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 22)
                    .padding(.top, 12)
                    .padding(.bottom, 26)
                }
                .background(Color.white)
            }
        }
        .navigationBarHidden(true)
        .confirmationDialog("Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Where to find Account ID?") {
                triggerAlert(
                    title: "Find Your Account ID",
                    message: "Look at the top-right corner of your latest electricity bill for your 10-digit Account ID or Consumer Number."
                )
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Contact Google Pay support for bill-fetch issues.")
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
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 34, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            // Circular HESCOM Logo
            hescomLogoView
            
            VStack(alignment: .leading, spacing: 2) {
                Text(supplierName)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)
                
                Text("Bharat Connect")
                    .font(.system(size: 13.5))
                    .foregroundColor(textSecondary)
            }
            
            Spacer()
            
            Button {
                showMenuSheet = true
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 32, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white)
    }
    
    // MARK: - HESCOM Circular Logo
    private var hescomLogoView: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 42, height: 42)
                .overlay(
                    Circle()
                        .stroke(Color.gray.opacity(0.32), lineWidth: 1)
                )
            
            Circle()
                .fill(hescomCyan)
                .frame(width: 30, height: 30)
                .overlay(
                    Circle()
                        .stroke(textPrimary.opacity(0.75), lineWidth: 1)
                )
            
            VStack(spacing: 0) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(hescomRed)
                Text("HESCOM")
                    .font(.system(size: 5, weight: .heavy))
                    .foregroundColor(textPrimary)
            }
        }
    }
    
    // MARK: - Reusable Outlined Text Field
    private func outlinedTextField(
        placeholder: String,
        text: Binding<String>,
        field: Field,
        helperText: String,
        isError: Bool
    ) -> some View {
        let isFocused = focusedField == field
        
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                TextField(placeholder, text: text)
                    .font(.system(size: 16.5))
                    .foregroundColor(textPrimary)
                    .focused($focusedField, equals: field)
                    .autocorrectionDisabled(true)
                    .textInputAutocapitalization(field == .accountID ? .characters : .words)
                    .submitLabel(field == .accountID ? .next : .done)
                    .onSubmit {
                        if field == .accountID {
                            focusedField = .nickname
                        } else {
                            focusedField = nil
                        }
                    }
                
                if !text.wrappedValue.isEmpty {
                    Button {
                        text.wrappedValue = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 17))
                            .foregroundColor(.gray.opacity(0.55))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 54)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(
                        isError ? errorRed : (isFocused ? linkBlue : Color.gray.opacity(0.55)),
                        lineWidth: (isFocused || isError) ? 1.5 : 1.0
                    )
            )
            
            Text(helperText)
                .font(.system(size: 12.5))
                .foregroundColor(isError ? errorRed : textSecondary)
                .padding(.leading, 14)
        }
    }
    
    // MARK: - Centered Bharat Connect Badge
    private var bharatConnectBadge: some View {
        HStack(spacing: 6) {
            Spacer()
            Image(systemName: "arrow.left.arrow.right.square.fill")
                .font(.system(size: 20))
                .foregroundColor(textPrimary.opacity(0.85))
            VStack(alignment: .leading, spacing: -2) {
                Text("Bharat")
                    .font(.system(size: 12.5, weight: .bold))
                Text("Connect")
                    .font(.system(size: 12.5, weight: .semibold))
            }
            .foregroundColor(textPrimary.opacity(0.85))
            Spacer()
        }
    }
    
    // MARK: - Actions
    private func handleContinue() {
        focusedField = nil
        let trimmedID = accountID.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNickname = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard isAccountIDValid else {
            withAnimation(.easeInOut(duration: 0.18)) {
                showAccountIDError = true
            }
            return
        }
        
        if let onContinue = onContinue {
            onContinue(trimmedID, trimmedNickname)
        } else {
            let nickNote = trimmedNickname.isEmpty ? "None" : trimmedNickname
            triggerAlert(
                title: "Fetching Bill",
                message: "Supplier: \(supplierName)\nAccount ID: \(trimmedID)\nNickname: \(nickNote)"
            )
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
    PayUpiElectricityAccountView()
}
