//
//  StylishProfileView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI
import PhotosUI

struct StylishProfileView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Optional asset name for the profile avatar from Profile.pdf
    var avatarAssetName: String = "stylish_profile_avatar"
    
    // Optional callbacks for navigation flow
    var onChangePassword: (() -> Void)? = nil
    var onSaveSuccess: (() -> Void)? = nil
    
    // Personal Details (defaults match Profile.pdf)
    @State private var emailAddress: String = "aashifa@gmail.com"
    @State private var password: String = "***********"
    
    // Business Address Details (defaults match Profile.pdf)
    @State private var pincode: String = "450116"
    @State private var address: String = "216 St Paul's Rd,"
    @State private var city: String = "London"
    @State private var stateRegion: String = "N1 2LL,"
    @State private var country: String = "United Kingdom"
    
    // Photo Selection State
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var selectedUIImage: UIImage? = nil
    
    // Bank Account Details (defaults match Profile.pdf)
    @State private var bankAccountNumber: String = "204356XXXXXXX"
    @State private var accountHolderName: String = "Abhiraj Sisodiya"
    @State private var ifscCode: String = "SBIN00428"
    
    // UI State
    @State private var showStatePicker: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var focusedField: Field?
    
    private enum Field {
        case email, password, pincode, address, city, country, bankAccount, holderName, ifsc
    }
    
    private let stateOptions = ["N1 2LL,", "SW1A 1AA,", "EC1A 1BB,", "W1A 1AA,", "E1 6AN,"]
    
    // Exact Palette matched to Profile.pdf & Stylish design system
    private let pageBg = Color(red: 0.99, green: 0.99, blue: 0.99)      // #FDFDFD
    private let brandRed = Color(red: 0.97, green: 0.22, blue: 0.35)    // #F83758
    private let editBlue = Color(red: 0.26, green: 0.57, blue: 0.98)    // #4392F9
    private let avatarCoral = Color(red: 0.85, green: 0.40, blue: 0.42)
    private let borderLight = Color(red: 0.78, green: 0.78, blue: 0.78) // #C8C8C8
    private let dividerColor = Color(red: 0.86, green: 0.86, blue: 0.86)
    private let textPrimary = Color.black
    
    var body: some View {
        ZStack {
            pageBg
                .ignoresSafeArea()
                .onTapGesture {
                    focusedField = nil
                }
            
            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Centered "Checkout")
                topNavBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // 2. Centered Profile Avatar with Blue Pencil Badge
                        profileAvatarSection
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 10)
                            .padding(.bottom, 26)
                        
                        // 3. Personal Details
                        sectionHeader("Personal Details")
                        
                        labeledTextField(
                            label: "Email Address",
                            text: $emailAddress,
                            field: .email,
                            keyboard: .emailAddress
                        )
                        .padding(.top, 16)
                        
                        VStack(alignment: .trailing, spacing: 10) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Password")
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundColor(textPrimary)
                                
                                SecureField("", text: $password)
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundColor(textPrimary)
                                    .focused($focusedField, equals: .password)
                                    .padding(.horizontal, 16)
                                    .frame(height: 48)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .stroke(focusedField == .password ? brandRed : borderLight, lineWidth: 1)
                                    )
                            }
                            
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                if let onChangePassword {
                                    onChangePassword()
                                } else {
                                    triggerAlert(
                                        title: "Change Password",
                                        message: "Navigating to the Change Password screen."
                                    )
                                }
                            } label: {
                                Text("Change Password")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(brandRed)
                                    .underline()
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, 20)
                        
                        sectionDivider
                        
                        // 4. Business Address Details
                        sectionHeader("Business Address Details")
                        
                        labeledTextField(
                            label: "Pincode",
                            text: $pincode,
                            field: .pincode,
                            keyboard: .numberPad
                        )
                        .padding(.top, 16)
                        
                        labeledTextField(
                            label: "Address",
                            text: $address,
                            field: .address,
                            keyboard: .default
                        )
                        .padding(.top, 20)
                        
                        labeledTextField(
                            label: "City",
                            text: $city,
                            field: .city,
                            keyboard: .default
                        )
                        .padding(.top, 20)
                        
                        // State Dropdown Row
                        VStack(alignment: .leading, spacing: 10) {
                            Text("State")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(textPrimary)
                            
                            Button {
                                focusedField = nil
                                showStatePicker = true
                            } label: {
                                HStack {
                                    Text(stateRegion)
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(Color.gray)
                                }
                                .padding(.horizontal, 16)
                                .frame(height: 48)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(borderLight, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, 20)
                        
                        labeledTextField(
                            label: "Country",
                            text: $country,
                            field: .country,
                            keyboard: .default
                        )
                        .padding(.top, 20)
                        
                        sectionDivider
                        
                        // 5. Bank Account Details
                        sectionHeader("Bank Account Details")
                        
                        labeledTextField(
                            label: "Bank Account Number",
                            text: $bankAccountNumber,
                            field: .bankAccount,
                            keyboard: .asciiCapable
                        )
                        .padding(.top, 16)
                        
                        labeledTextField(
                            label: "Account Holder’s Name",
                            text: $accountHolderName,
                            field: .holderName,
                            keyboard: .default
                        )
                        .padding(.top, 20)
                        
                        labeledTextField(
                            label: "IFSC Code",
                            text: $ifscCode,
                            field: .ifsc,
                            keyboard: .asciiCapable
                        )
                        .padding(.top, 20)
                        
                        // 6. Primary "Save" Button
                        Button {
                            handleSave()
                        } label: {
                            Text("Save")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(brandRed)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .shadow(color: brandRed.opacity(0.24), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 30)
                        .padding(.bottom, 34)
                    }
                    .padding(.horizontal, 22)
                }
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .confirmationDialog("Select State", isPresented: $showStatePicker, titleVisibility: .visible) {
            ForEach(stateOptions, id: \.self) { option in
                Button(option) {
                    stateRegion = option
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - 1. Top Navigation Bar
    private var topNavBar: some View {
        ZStack {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(textPrimary)
                        .frame(width: 36, height: 36, alignment: .leading)
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            
            Text("Checkout")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(textPrimary)
        }
    }
    
    // MARK: - 2. Profile Avatar with Edit Badge (Select Picture)
    private var profileAvatarSection: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if let selectedUIImage {
                    Image(uiImage: selectedUIImage)
                        .resizable()
                        .scaledToFill()
                } else if UIImage(named: avatarAssetName) != nil {
                    Image(avatarAssetName)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        avatarCoral
                        Image(systemName: "person.fill")
                            .font(.system(size: 52))
                            .foregroundColor(.white.opacity(0.92))
                    }
                }
            }
            .frame(width: 96, height: 96)
            .clipShape(Circle())
            
            PhotosPicker(
                selection: $selectedPhotoItem,
                matching: .images,
                photoLibrary: .shared()
            ) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 32, height: 32)
                    
                    Circle()
                        .fill(editBlue)
                        .frame(width: 26, height: 26)
                    
                    Image(systemName: "pencil")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .offset(x: 2, y: 2)
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    await MainActor.run {
                        selectedUIImage = uiImage
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }
            }
        }
    }
    
    // MARK: - Reusable Helpers
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(textPrimary)
    }
    
    private var sectionDivider: some View {
        Rectangle()
            .fill(dividerColor)
            .frame(height: 0.8)
            .padding(.vertical, 26)
    }
    
    private func labeledTextField(
        label: String,
        text: Binding<String>,
        field: Field,
        keyboard: UIKeyboardType
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(label)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(textPrimary)
            
            TextField("", text: text)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(textPrimary)
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .emailAddress || keyboard == .asciiCapable ? .never : .words)
                .autocorrectionDisabled(keyboard == .emailAddress || keyboard == .asciiCapable)
                .focused($focusedField, equals: field)
                .padding(.horizontal, 16)
                .frame(height: 48)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(focusedField == field ? brandRed : borderLight, lineWidth: 1)
                )
        }
    }
    
    // MARK: - Save Action & Validation
    private func handleSave() {
        focusedField = nil
        
        let trimmedEmail = emailAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(title: "Missing Email", message: "Please enter your email address.")
            return
        }
        
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        if let onSaveSuccess {
            onSaveSuccess()
        } else {
            triggerAlert(
                title: "Saved",
                message: "Your personal, address, and bank account details have been updated."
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
    NavigationStack {
        StylishProfileView()
    }
}
