//
//  NectarSignInView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 02/01/27.
//

import SwiftUI

// MARK: - Models
struct NectarCountryCode: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let dialCode: String
    let flag: String
}

// MARK: - Main View
struct NectarSignInView: View {
    /// Optional navigation callbacks
    var onPhoneContinue: ((String) -> Void)? = nil
    var onGoogleSignIn: (() -> Void)? = nil
    var onFacebookSignIn: (() -> Void)? = nil
    
    // Interactive State
    @State private var selectedCountry = NectarCountryCode(
        name: "India",
        dialCode: "+91",
        flag: "🇮🇳"
    )
    @State private var phoneNumber: String = ""
    @State private var showCountryPicker: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var isPhoneFocused: Bool
    
    // Exact Nectar Palette matched to Sing in.pdf
    private let textPrimary = Color(red: 0.01, green: 0.01, blue: 0.01)      // #030303
    private let textSecondary = Color(red: 0.51, green: 0.51, blue: 0.51)    // #828282
    private let dividerColor = Color(red: 0.89, green: 0.89, blue: 0.89)     // #E2E2E2
    private let googleBlue = Color(red: 83 / 255, green: 131 / 255, blue: 236 / 255)   // #5383EC
    private let facebookBlue = Color(red: 74 / 255, green: 102 / 255, blue: 172 / 255) // #4A66AC
    
    private let countries: [NectarCountryCode] = [
        NectarCountryCode(name: "Bangladesh", dialCode: "+880", flag: "🇧🇩"),
        NectarCountryCode(name: "India", dialCode: "+91", flag: "🇮🇳"),
        NectarCountryCode(name: "United States", dialCode: "+1", flag: "🇺🇸"),
        NectarCountryCode(name: "United Kingdom", dialCode: "+44", flag: "🇬🇧"),
        NectarCountryCode(name: "Canada", dialCode: "+1", flag: "🇨🇦"),
        NectarCountryCode(name: "Australia", dialCode: "+61", flag: "🇦🇺")
    ]
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                // 1. Top Hero Grocery Bag Image
                heroImageSection
                
                // 2. Main Sign-In Content
                VStack(alignment: .leading, spacing: 0) {
                    Text("Get your groceries\nwith nectar")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .lineSpacing(4)
                        .padding(.top, 10)
                        .padding(.bottom, 28)
                    
                    // Phone Number Row (Flag + Dial Code + TextField)
                    phoneInputRow
                        .padding(.bottom, 34)
                    
                    // Social Media Label
                    Text("Or connect with social media")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(textSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom, 26)
                    
                    // Continue with Google
                    socialButton(
                        title: "Continue with Google",
                        backgroundColor: googleBlue,
                        leadingIcon: {
                            Text("G")
                                .font(.system(size: 23, weight: .bold))
                                .foregroundColor(.white)
                        }
                    ) {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        if let onGoogleSignIn {
                            onGoogleSignIn()
                        } else {
                            triggerAlert(title: "Google Sign-In", message: "Connected with Google account.")
                        }
                    }
                    .padding(.bottom, 18)
                    
                    // Continue with Facebook
                    socialButton(
                        title: "Continue with Facebook",
                        backgroundColor: facebookBlue,
                        leadingIcon: {
                            Text("f")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                    ) {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        if let onFacebookSignIn {
                            onFacebookSignIn()
                        } else {
                            triggerAlert(title: "Facebook Sign-In", message: "Connected with Facebook account.")
                        }
                    }
                }
                .padding(.horizontal, 25)
                .padding(.bottom, 44)
            }
        }
        .background(Color.white.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onTapGesture {
            isPhoneFocused = false
        }
        .sheet(isPresented: $showCountryPicker) {
            countryPickerSheet
                .presentationDetents([.medium])
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Hero Image
    private var heroImageSection: some View {
        GeometryReader { geo in
            Group {
                if UIImage(named: "c3") != nil {
                    Image("c3")
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        LinearGradient(
                            colors: [
                                Color.white,
                                Color(red: 0.97, green: 0.98, blue: 0.97)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        
                        // Clean placeholder representing the top-right grocery bag
                        VStack(alignment: .trailing) {
                            HStack {
                                Spacer()
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color(red: 0.78, green: 0.62, blue: 0.45).opacity(0.28))
                                    .frame(width: 190, height: 150)
                                    .overlay(
                                        VStack(spacing: 6) {
                                            Image(systemName: "bag.fill")
                                                .font(.system(size: 40))
                                                .foregroundColor(Color(red: 0.66, green: 0.49, blue: 0.33))
                                            Text("nectar")
                                                .font(.system(size: 20, weight: .semibold, design: .rounded))
                                                .foregroundColor(Color(red: 0.25, green: 0.25, blue: 0.25))
                                        }
                                    )
                                    .rotationEffect(.degrees(28))
                                    .offset(x: 24, y: -24)
                            }
                            Spacer()
                        }
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .frame(height: 360)
    }
    
    // MARK: - 2. Phone Input Row
    private var phoneInputRow: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Country Flag & Dial Code Picker Trigger
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    showCountryPicker = true
                } label: {
                    HStack(spacing: 8) {
                        Text(selectedCountry.flag)
                            .font(.system(size: 24))
                            .frame(width: 32, height: 22)
                        
                        Text(selectedCountry.dialCode)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(textPrimary)
                    }
                }
                .buttonStyle(.plain)
                
                // Mobile Number Field
                TextField("", text: $phoneNumber)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(textPrimary)
                    .keyboardType(.numberPad)
                    .focused($isPhoneFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        submitPhone()
                    }
            }
            
            Rectangle()
                .fill(dividerColor)
                .frame(height: 1)
        }
    }
    
    // MARK: - 3. Social Sign-In Button
    private func socialButton<Icon: View>(
        title: String,
        backgroundColor: Color,
        @ViewBuilder leadingIcon: () -> Icon,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 0) {
                leadingIcon()
                    .frame(width: 32, alignment: .center)
                    .padding(.leading, 24)
                
                Spacer()
                
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                // Balance spacer to keep title visually centered
                Color.clear
                    .frame(width: 32)
                    .padding(.trailing, 24)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 4. Country Code Picker Sheet
    private var countryPickerSheet: some View {
        NavigationStack {
            List(countries) { country in
                Button {
                    selectedCountry = country
                    showCountryPicker = false
                } label: {
                    HStack(spacing: 12) {
                        Text(country.flag)
                            .font(.system(size: 24))
                        Text(country.name)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(textPrimary)
                        Spacer()
                        Text(country.dialCode)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(textSecondary)
                        if selectedCountry.id == country.id {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(googleBlue)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            .navigationTitle("Select Country Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { showCountryPicker = false }
                }
            }
        }
    }
    
    // MARK: - Helpers
    private func submitPhone() {
        let trimmed = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let fullNumber = "\(selectedCountry.dialCode) \(trimmed)"
        if let onPhoneContinue {
            onPhoneContinue(fullNumber)
        } else {
            triggerAlert(title: "Continue", message: "Proceeding with \(fullNumber).")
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
    NectarSignInView()
}
