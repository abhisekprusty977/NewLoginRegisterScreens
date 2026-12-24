//
//  ShoppeCreateAccountView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI
import PhotosUI

struct ShoppeCountryCode: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let flag: String
    let dialCode: String
}

struct ShoppeCreateAccountView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional callbacks for navigation flow
    var onDoneSuccess: ((String, String) -> Void)? = nil
    var onCancel: (() -> Void)? = nil

    // Photo Picker State
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var profileUIImage: UIImage? = nil

    // Form State
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var phoneNumber: String = ""
    @State private var selectedCountry: ShoppeCountryCode = ShoppeCountryCode(name: "United Kingdom", flag: "🇬🇧", dialCode: "+44")

    // Pickers, Focus & Alert State
    @State private var showCountryPicker: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var focusedField: Field?

    private enum Field {
        case email, password, phone
    }

    private let countries: [ShoppeCountryCode] = [
        ShoppeCountryCode(name: "United Kingdom", flag: "🇬🇧", dialCode: "+44"),
        ShoppeCountryCode(name: "India", flag: "🇮🇳", dialCode: "+91"),
        ShoppeCountryCode(name: "United States", flag: "🇺🇸", dialCode: "+1"),
        ShoppeCountryCode(name: "Canada", flag: "🇨🇦", dialCode: "+1"),
        ShoppeCountryCode(name: "Australia", flag: "🇦🇺", dialCode: "+61")
    ]

    // Exact Palette matched to 02 Create Account.pdf & ShoppeStartView
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)      // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.94, blue: 1.00)       // #E6F0FF
    private let fieldBg = Color(red: 0.97, green: 0.97, blue: 0.97)        // #F7F7F7
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)    // #202020
    private let placeholderColor = Color(red: 0.78, green: 0.78, blue: 0.78)

    var body: some View {
        ZStack {
            // Pure white background
            Color.white
                .ignoresSafeArea()
                .onTapGesture {
                    focusedField = nil
                }

            // Decorative Organic Background Blobs (Top-Left Light Blue & Top-Right Royal Blue)
            backgroundBlobs
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Headline ("Create Account")
                    Text("Create\nAccount")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(textPrimary)
                        .lineSpacing(2)
                        .padding(.top, 58)

                    // 2. Dashed Circular Photo Upload Button (PhotosPicker)
                    PhotosPicker(
                        selection: $selectedPhotoItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        ZStack {
                            if let profileUIImage {
                                Image(uiImage: profileUIImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 92, height: 92)
                                    .clipShape(Circle())
                                    .overlay(
                                        Circle()
                                            .stroke(brandBlue, lineWidth: 2)
                                    )
                            } else {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 92, height: 92)
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                brandBlue,
                                                style: StrokeStyle(lineWidth: 2, dash: [7, 5])
                                            )
                                    )

                                Image(systemName: "camera")
                                    .font(.system(size: 28, weight: .regular))
                                    .foregroundColor(brandBlue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 44)
                    .onChange(of: selectedPhotoItem) { _, newItem in
                        guard let newItem else { return }
                        Task {
                            if let data = try? await newItem.loadTransferable(type: Data.self),
                               let uiImage = UIImage(data: data) {
                                await MainActor.run {
                                    profileUIImage = uiImage
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                }
                            }
                        }
                    }

                    // 3. Input Fields Stack (Email, Password, Phone Number)
                    VStack(spacing: 12) {
                        // Email Field
                        TextField("Email", text: $email)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(textPrimary)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .focused($focusedField, equals: .email)
                            .submitLabel(.next)
                            .onSubmit {
                                focusedField = .password
                            }
                            .padding(.horizontal, 20)
                            .frame(height: 56)
                            .background(fieldBg)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(focusedField == .email ? brandBlue : .clear, lineWidth: 1.5)
                            )

                        // Password Field with Visibility Toggle
                        HStack(spacing: 10) {
                            Group {
                                if isPasswordVisible {
                                    TextField("Password", text: $password)
                                } else {
                                    SecureField("Password", text: $password)
                                }
                            }
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(textPrimary)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .focused($focusedField, equals: .password)
                            .submitLabel(.next)
                            .onSubmit {
                                focusedField = .phone
                            }

                            Button {
                                isPasswordVisible.toggle()
                            } label: {
                                Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                                    .font(.system(size: 17))
                                    .foregroundColor(textPrimary.opacity(0.85))
                                    .frame(width: 28, height: 28)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)
                        .frame(height: 56)
                        .background(fieldBg)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(focusedField == .password ? brandBlue : .clear, lineWidth: 1.5)
                        )

                        // Phone Number Field with Country Flag Picker
                        HStack(spacing: 12) {
                            Button {
                                focusedField = nil
                                showCountryPicker = true
                            } label: {
                                HStack(spacing: 6) {
                                    Text(selectedCountry.flag)
                                        .font(.system(size: 20))
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(textPrimary)
                                }
                            }
                            .buttonStyle(.plain)

                            Rectangle()
                                .fill(textPrimary.opacity(0.45))
                                .frame(width: 1, height: 24)

                            TextField("Your number", text: $phoneNumber)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(textPrimary)
                                .keyboardType(.phonePad)
                                .focused($focusedField, equals: .phone)
                        }
                        .padding(.horizontal, 20)
                        .frame(height: 56)
                        .background(fieldBg)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(focusedField == .phone ? brandBlue : .clear, lineWidth: 1.5)
                        )
                    }
                    .padding(.top, 34)

                    // 4. Primary "Done" Button
                    Button {
                        handleDone()
                    } label: {
                        Text("Done")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(brandBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: brandBlue.opacity(0.26), radius: 12, x: 0, y: 6)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 46)

                    // 5. Secondary "Cancel" Button
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        if let onCancel {
                            onCancel()
                        } else {
                            dismiss()
                        }
                    } label: {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(textPrimary.opacity(0.78))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 14)
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 22)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .confirmationDialog("Select Country", isPresented: $showCountryPicker, titleVisibility: .visible) {
            ForEach(countries) { country in
                Button("\(country.flag)  \(country.name) (\(country.dialCode))") {
                    selectedCountry = country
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

    // MARK: - Decorative Background Blobs (From Bubbles.png Asset)
        private var backgroundBlobs: some View {
            VStack(spacing: 0) {
                if UIImage(named: "bubbles") != nil {
                    Image("bubbles")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                } else {
                    // Clean SwiftUI Fallback
                    ZStack {
                        Ellipse()
                            .fill(softBlue)
                            .frame(width: 280, height: 210)
                            .rotationEffect(.degrees(-22))
                            .offset(x: -110, y: -60)

                        Circle()
                            .fill(brandBlue)
                            .frame(width: 190, height: 190)
                            .offset(x: 205, y: 40)
                    }
                }

                Spacer()
            }
            .ignoresSafeArea(edges: .top)
        }

    // MARK: - Validation & Done Action
    private func handleDone() {
        focusedField = nil
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPhone = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedEmail.isEmpty else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(title: "Missing Email", message: "Please enter your email address.")
            return
        }

        guard isValidEmail(trimmedEmail) else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(title: "Invalid Email", message: "Please enter a valid email address.")
            return
        }

        guard password.count >= 6 else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(title: "Weak Password", message: "Password must be at least 6 characters.")
            return
        }

        guard !trimmedPhone.isEmpty else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            triggerAlert(title: "Missing Number", message: "Please enter your phone number.")
            return
        }

        let fullPhone = "\(selectedCountry.dialCode) \(trimmedPhone)"
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        if let onDoneSuccess {
            onDoneSuccess(trimmedEmail, fullPhone)
        } else {
            triggerAlert(
                title: "Account Created",
                message: "Registered \(trimmedEmail) with phone \(fullPhone)."
            )
        }
    }

    private func isValidEmail(_ value: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$"#
        return value.range(of: pattern, options: .regularExpression) != nil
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
        ShoppeCreateAccountView()
    }
}
