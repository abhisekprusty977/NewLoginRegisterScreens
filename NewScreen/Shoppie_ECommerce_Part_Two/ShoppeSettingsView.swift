//
//  ShoppeSettingsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

enum SettingsPage: Equatable {
    case main                // 87 Settings Full.pdf
    case profile             // 88 Settings Profile.pdf
    case paymentMethods      // 89, 92, 93 Payment Methods + History
    case shippingAddress     // 94, 95 Shipping Address / Edit
    case chooseCountry       // 96 Choose Your Country.pdf
    case chooseLanguage      // 97 Choose Your Language.pdf
    case chooseCurrency      // 98 Choose Your Currency.pdf
    case chooseSizes         // 99 Sizes Types.pdf
    case about               // 101 About.pdf
}

// MARK: - Models
struct PaymentCardItem: Identifiable, Equatable {
    let id = UUID()
    var cardHolder: String
    var last4: String
    var fullNumberMasked: String
    var expiry: String
    var cvv: String
    var brand: CardBrand

    enum CardBrand {
        case mastercard
        case visa
    }
}

struct PaymentTransaction: Identifiable {
    let id = UUID()
    let dateText: String
    let orderNumber: String
    let amount: String
}

// MARK: - Main View
struct ShoppeSettingsView: View {
    // Page Navigation Stack State
    @State private var currentPage: SettingsPage = .main
    @State private var countryReturnPage: SettingsPage = .main

    // Profile State (88 Settings Profile.pdf)
    @State private var profileName: String = "Romina"
    @State private var profileEmail: String = "gmail@example.com"
    @State private var profilePassword: String = "************"

    // Shop & Account State (87 Settings Full.pdf)
    @State private var selectedCountry: String = "Vietnam"
    @State private var selectedCurrency: String = "$ USD"
    @State private var selectedSize: String = "UK"
    @State private var selectedLanguage: String = "English"

    // Shipping Address State (94 & 95)
    @State private var shippingCountry: String = "Vietnam"
    @State private var shippingAddress: String = "Romina"
    @State private var shippingCity: String = "Banglore"
    @State private var shippingPostcode: String = "188886"
    @State private var shippingPhone: String = ""

    // Payment Cards State (89, 90, 91, 92, 93)
    @State private var cards: [PaymentCardItem] = [
        PaymentCardItem(
            cardHolder: "AMANDA MORGAN",
            last4: "1579",
            fullNumberMasked: "****  ****  ****  1579",
            expiry: "12/22",
            cvv: "209",
            brand: .mastercard
        )
    ]

    // Card Bottom Sheets (90 Add Card Pop-Up.pdf & 91 Edit Card.pdf)
    @State private var showAddCardSheet: Bool = false
    @State private var showEditCardSheet: Bool = false
    @State private var editingCardId: UUID? = nil

    // Delete Account Modal State (100 Deleting Account.pdf)
    @State private var showDeleteAccountModal: Bool = false

    // Form Draft Fields for Add / Edit Card
    @State private var draftHolder: String = ""
    @State private var draftNumber: String = ""
    @State private var draftValid: String = ""
    @State private var draftCVV: String = ""

    // Bottom Tab Bar State
    @State private var selectedBottomTab: BottomTab = .profile

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Palette matched to PDFs
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let cardBg = Color(red: 0.95, green: 0.96, blue: 1.00)        // #F2F5FF
    private let fieldBg = Color(red: 0.96, green: 0.96, blue: 0.98)       // #F5F5FA
    private let unselectedPink = Color(red: 0.97, green: 0.81, blue: 0.81) // #F7CECE
    private let dangerRed = Color(red: 0.89, green: 0.45, blue: 0.45)     // #E37373
    private let deleteCoral = Color(red: 0.94, green: 0.56, blue: 0.56)   // #F08F8F
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.45, green: 0.45, blue: 0.48)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Sample Payment History (92 & 93)
    private let paymentHistory: [PaymentTransaction] = [
        PaymentTransaction(dateText: "April, 19 2020 12:31", orderNumber: "Order #92287157", amount: "-$14,00"),
        PaymentTransaction(dateText: "April, 19 2020 12:31", orderNumber: "Order #92287157", amount: "-$37,00"),
        PaymentTransaction(dateText: "April, 19 2020 12:31", orderNumber: "Order #92287157", amount: "-$21,00"),
        PaymentTransaction(dateText: "April, 19 2020 12:31", orderNumber: "Order #92287157", amount: "-$75,00"),
        PaymentTransaction(dateText: "April, 19 2020 12:31", orderNumber: "Order #92287157", amount: "-$214,00"),
        PaymentTransaction(dateText: "April, 19 2020 12:31", orderNumber: "Order #92287157", amount: "-$53,00")
    ]

    // Lists for 96, 97, 98, 99
    private let countriesA: [String] = [
        "Afghanistan", "Albania", "Algeria", "Andorra", "Angola",
        "Antigua and Barbuda", "Argentina", "Armenia", "Aruba",
        "Australia", "Austria", "Azerbaijan"
    ]

    private let languages: [String] = [
        "English", "Français", "Русский", "Tiếng Việt"
    ]

    private let currencies: [String] = [
        "$ USD", "€ EURO", "₫ VND", "P RUB"
    ]

    private let sizeTypes: [String] = [
        "US", "EU", "UK"
    ]

    private var hasActiveOverlay: Bool {
        showAddCardSheet || showEditCardSheet || showDeleteAccountModal
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Page Content Router
                Group {
                    switch currentPage {
                    case .main:
                        settingsMainView
                    case .profile:
                        settingsProfileView
                    case .paymentMethods:
                        paymentMethodsView
                    case .shippingAddress:
                        shippingAddressView
                    case .chooseCountry:
                        chooseCountryView
                    case .chooseLanguage:
                        chooseLanguageView
                    case .chooseCurrency:
                        chooseCurrencyView
                    case .chooseSizes:
                        chooseSizesView
                    case .about:
                        aboutShoppeView
                    }
                }
                .blur(radius: hasActiveOverlay ? 4 : 0)
            }

            // Fixed Bottom Tab Bar
            bottomTabBar
                .blur(radius: hasActiveOverlay ? 4 : 0)

            // 90 Settings Add Card Pop-Up.pdf
            if showAddCardSheet {
                dimmedBackdrop {
                    showAddCardSheet = false
                }
                cardFormSheet(
                    title: "Add Card",
                    isEditing: false,
                    onSave: saveNewCard,
                    onClose: { showAddCardSheet = false }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // 91 Edit Card.pdf
            if showEditCardSheet {
                dimmedBackdrop {
                    showEditCardSheet = false
                }
                cardFormSheet(
                    title: "Edit Card",
                    isEditing: true,
                    onSave: saveEditedCard,
                    onClose: { showEditCardSheet = false }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // 100 Deleting Account.pdf
            if showDeleteAccountModal {
                ZStack {
                    Color.white.opacity(0.68)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showDeleteAccountModal = false
                            }
                        }

                    deleteAccountModalView
                        .transition(.scale(scale: 0.92).combined(with: .opacity))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Main Settings Screen (87 Settings Full.pdf)
    private var settingsMainView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Settings")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 18)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Section: Personal
                    sectionHeader("Personal")
                    settingsRow(title: "Profile") {
                        navigate(to: .profile)
                    }
                    settingsRow(title: "Shipping Address") {
                        navigate(to: .shippingAddress)
                    }
                    settingsRow(title: "Payment methods") {
                        navigate(to: .paymentMethods)
                    }

                    // Section: Shop
                    sectionHeader("Shop")
                        .padding(.top, 20)
                    settingsRow(title: "Country", trailingValue: selectedCountry) {
                        countryReturnPage = .main
                        navigate(to: .chooseCountry)
                    }
                    settingsRow(title: "Currency", trailingValue: selectedCurrency) {
                        navigate(to: .chooseCurrency)
                    }
                    settingsRow(title: "Sizes", trailingValue: selectedSize) {
                        navigate(to: .chooseSizes)
                    }
                    settingsRow(title: "Terms and Conditions") {
                        triggerAlert(title: "Terms & Conditions", message: "Viewing Slada Terms and Conditions.")
                    }

                    // Section: Account
                    sectionHeader("Account")
                        .padding(.top, 20)
                    settingsRow(title: "Language", trailingValue: selectedLanguage) {
                        navigate(to: .chooseLanguage)
                    }
                    settingsRow(title: "About Slada") {
                        //triggerAlert(title: "Slada", message: "Version 1.0 — April, 2020")
                        navigate(to: .about)
                    }

                    // Delete My Account -> Opens 100 Deleting Account.pdf modal
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            showDeleteAccountModal = true
                        }
                    } label: {
                        Text("Delete My Account")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(dangerRed)
                            .padding(.top, 22)
                            .padding(.bottom, 14)
                    }
                    .buttonStyle(.plain)

                    // App Version Footer
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Slada")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(textPrimary)
                        Text("Version 1.0 April, 2020")
                            .font(.system(size: 12))
                            .foregroundColor(textSecondary)
                    }
                    .padding(.top, 6)
                    .padding(.bottom, 110)
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - 2. Profile Sub-Page (88 Settings Profile.pdf)
    private var settingsProfileView: some View {
        VStack(alignment: .leading, spacing: 0) {
            subPageHeader(title: "Settings", subtitle: "Your Profile") {
                navigate(to: .main)
            }

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    ZStack(alignment: .topTrailing) {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 96, height: 96)
                            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 3)

                        Group {
                            if UIImage(named: "jfy_1") != nil {
                                Image("jfy_1")
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                ZStack {
                                    Color(red: 0.98, green: 0.72, blue: 0.76)
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .frame(width: 84, height: 84)
                        .clipShape(Circle())
                        .offset(x: -6, y: 6)

                        Circle()
                            .fill(brandBlue)
                            .frame(width: 28, height: 28)
                            .overlay(
                                Image(systemName: "pencil")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .offset(x: -2, y: 2)
                    }
                    .padding(.top, 6)

                    VStack(spacing: 12) {
                        roundedInputField(placeholder: "Name", text: $profileName)
                        roundedInputField(placeholder: "Email", text: $profileEmail)
                        roundedInputField(placeholder: "Password", text: $profilePassword, isSecure: true)
                    }

                    Spacer(minLength: 120)

                    primaryBlueButton(title: "Save Changes") {
                        triggerAlert(title: "Profile Saved", message: "Your profile details have been updated.")
                        navigate(to: .main)
                    }
                    .padding(.bottom, 108)
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - 3. Payment Methods + History (89, 92, 93)
    private var paymentMethodsView: some View {
        VStack(alignment: .leading, spacing: 0) {
            subPageHeader(title: "Settings", subtitle: "Payment Methods") {
                navigate(to: .main)
            }

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(cards) { card in
                                paymentCardTile(card)
                            }

                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                draftHolder = ""
                                draftNumber = ""
                                draftValid = ""
                                draftCVV = ""
                                withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                                    showAddCardSheet = true
                                }
                            } label: {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(brandBlue)
                                    .frame(width: 48, height: 150)
                                    .overlay(
                                        Image(systemName: "plus")
                                            .font(.system(size: 20, weight: .semibold))
                                            .foregroundColor(.white)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)
                    }

                    VStack(spacing: 12) {
                        ForEach(paymentHistory) { item in
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(softBlue)
                                    .frame(width: 34, height: 34)
                                    .overlay(
                                        Image(systemName: "bag")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(brandBlue)
                                    )

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.dateText)
                                        .font(.system(size: 11.5))
                                        .foregroundColor(textSecondary)
                                    Text(item.orderNumber)
                                        .font(.system(size: 13.5, weight: .bold))
                                        .foregroundColor(textPrimary)
                                }

                                Spacer()

                                Text(item.amount)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(textPrimary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(fieldBg)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 108)
                }
            }
        }
    }

    private func paymentCardTile(_ card: PaymentCardItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                if card.brand == .mastercard {
                    ZStack(alignment: .leading) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 26, height: 26)
                        Circle()
                            .fill(Color.orange.opacity(0.9))
                            .frame(width: 26, height: 26)
                            .offset(x: 16)
                    }
                    .frame(width: 44, alignment: .leading)
                } else {
                    Text("VISA")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(brandBlue)
                }

                Spacer()

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    editingCardId = card.id
                    draftHolder = card.cardHolder
                    draftNumber = card.fullNumberMasked
                    draftValid = card.expiry
                    draftCVV = card.cvv
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                        showEditCardSheet = true
                    }
                } label: {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 30, height: 30)
                        .overlay(
                            Image(systemName: "gearshape")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(brandBlue)
                        )
                }
                .buttonStyle(.plain)
            }

            Spacer()

            Text(card.fullNumberMasked)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundColor(textPrimary)
                .tracking(1.2)

            Spacer().frame(height: 16)

            HStack {
                Text(card.cardHolder)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .lineLimit(1)

                Spacer()

                Text(card.expiry)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(textPrimary)
            }
        }
        .padding(16)
        .frame(width: 270, height: 150)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - 4. Shipping Address Sub-Page (94 & 95)
    private var shippingAddressView: some View {
        VStack(alignment: .leading, spacing: 0) {
            subPageHeader(title: "Settings", subtitle: "Shipping Address") {
                navigate(to: .main)
            }

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Country")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(textSecondary)

                        Button {
                            countryReturnPage = .shippingAddress
                            navigate(to: .chooseCountry)
                        } label: {
                            HStack {
                                Text(shippingCountry.isEmpty ? "Choose your country" : shippingCountry)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(shippingCountry.isEmpty ? textSecondary : textPrimary)

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(brandBlue)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.bottom, 6)

                    labeledField(label: "Address", placeholder: "Required", text: $shippingAddress)
                    labeledField(label: "Town / City", placeholder: "Required", text: $shippingCity)
                    labeledField(label: "Postcode", placeholder: "Required", text: $shippingPostcode)
                    labeledField(label: "Phone Number", placeholder: "Required", text: $shippingPhone)

                    Spacer(minLength: 40)

                    primaryBlueButton(title: "Save Changes") {
                        triggerAlert(title: "Address Saved", message: "Your shipping address has been updated.")
                        navigate(to: .main)
                    }
                    .padding(.bottom, 108)
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - 5. Choose Your Country (96 Choose Your Country.pdf)
    private var chooseCountryView: some View {
        VStack(alignment: .leading, spacing: 0) {
            subPageHeader(title: "Settings", subtitle: "Country") {
                navigate(to: countryReturnPage)
            }

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    let activeCountry = countryReturnPage == .shippingAddress ? shippingCountry : selectedCountry
                    HStack {
                        Text(activeCountry)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(brandBlue)
                        Spacer()
                        Circle()
                            .fill(brandBlue)
                            .frame(width: 22, height: 22)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                            )
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .background(softBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Text("A")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(brandBlue)
                        .padding(.horizontal, 10)
                        .frame(height: 24)
                        .background(softBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .padding(.top, 6)

                    ForEach(countriesA, id: \.self) { country in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if countryReturnPage == .shippingAddress {
                                shippingCountry = country
                            } else {
                                selectedCountry = country
                            }
                            navigate(to: countryReturnPage)
                        } label: {
                            HStack {
                                Text(country)
                                    .font(.system(size: 15))
                                    .foregroundColor(textPrimary)
                                Spacer()
                            }
                            .padding(.vertical, 6)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 108)
            }
        }
    }

    // MARK: - 6. Choose Your Language (97 Choose Your Language.pdf)
    private var chooseLanguageView: some View {
        VStack(alignment: .leading, spacing: 0) {
            subPageHeader(title: "Settings", subtitle: "Language") {
                navigate(to: .main)
            }

            VStack(spacing: 12) {
                ForEach(languages, id: \.self) { language in
                    selectionPillRow(
                        title: language,
                        isSelected: selectedLanguage == language
                    ) {
                        selectedLanguage = language
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
        }
    }

    // MARK: - 7. Choose Your Currency (98 Choose Your Currency.pdf)
    private var chooseCurrencyView: some View {
        VStack(alignment: .leading, spacing: 0) {
            subPageHeader(title: "Settings", subtitle: "Currency") {
                navigate(to: .main)
            }

            VStack(spacing: 12) {
                ForEach(currencies, id: \.self) { currency in
                    selectionPillRow(
                        title: currency,
                        isSelected: selectedCurrency == currency
                    ) {
                        selectedCurrency = currency
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
        }
    }

    // MARK: - 8. Sizes Types (99 Sizes Types.pdf)
    private var chooseSizesView: some View {
        VStack(alignment: .leading, spacing: 0) {
            subPageHeader(title: "Settings", subtitle: "Sizes") {
                navigate(to: .main)
            }

            VStack(spacing: 12) {
                ForEach(sizeTypes, id: \.self) { size in
                    selectionPillRow(
                        title: size,
                        isSelected: selectedSize == size
                    ) {
                        selectedSize = size
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
        }
    }

    private func selectionPillRow(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.easeInOut(duration: 0.18)) {
                action()
            }
        } label: {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(textPrimary)

                Spacer()

                ZStack {
                    if isSelected {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 26, height: 26)
                            .shadow(color: Color.black.opacity(0.06), radius: 2, x: 0, y: 1)

                        Circle()
                            .fill(brandBlue)
                            .frame(width: 22, height: 22)

                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    } else {
                        Circle()
                            .fill(unselectedPink)
                            .frame(width: 24, height: 24)
                    }
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(isSelected ? softBlue : fieldBg)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 9. Delete Account Confirmation Modal (100 Deleting Account.pdf)
    private var deleteAccountModalView: some View {
        VStack(spacing: 0) {
            // Overlapping Circular Exclamation Badge
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 68, height: 68)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 3)

                Circle()
                    .fill(unselectedPink)
                    .frame(width: 52, height: 52)

                Text("!")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            .offset(y: -34)
            .padding(.bottom, -24)

            Text("You are going to delete\nyour account")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.horizontal, 20)

            Text("You won't be able to restore your data")
                .font(.system(size: 12.5))
                .foregroundColor(textSecondary)
                .padding(.top, 8)
                .padding(.bottom, 22)

            HStack(spacing: 12) {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showDeleteAccountModal = false
                    }
                } label: {
                    Text("Cancel")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(textPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showDeleteAccountModal = false
                    }
                    triggerAlert(title: "Account Deleted", message: "Your account deletion request has been processed.")
                } label: {
                    Text("Delete")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(deleteCoral)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 22)
        }
        .frame(width: 310)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.10), radius: 18, x: 0, y: 8)
        )
    }

    // MARK: - 10. Add / Edit Card Bottom Sheet (90 & 91)
    private func cardFormSheet(
        title: String,
        isEditing: Bool,
        onSave: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)

                Spacer()

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(textSecondary)
                        .frame(width: 28, height: 28)
                        .background(fieldBg)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 18)

            VStack(spacing: 12) {
                labeledField(label: "Card Holder", placeholder: "Required", text: $draftHolder)
                labeledField(label: "Card Number", placeholder: "Required", text: $draftNumber)

                HStack(spacing: 12) {
                    labeledField(label: "Valid", placeholder: "Required", text: $draftValid)
                    labeledField(label: "CVV", placeholder: "Required", text: $draftCVV)
                }
            }

            primaryBlueButton(title: "Save Changes", action: onSave)
                .padding(.top, 20)
                .padding(.bottom, 34)
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .frame(maxWidth: .infinity)
        .background(
            Color.white
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 20,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 20,
                        style: .continuous
                    )
                )
                .shadow(color: Color.black.opacity(0.08), radius: 14, x: 0, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    // MARK: - 8B. About Shoppe (101 About.pdf)
        private var aboutShoppeView: some View {
            VStack(alignment: .leading, spacing: 0) {
                // Back button row
                HStack {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        navigate(to: .main)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(textPrimary)
                            .frame(width: 28, height: 28)
                            .background(fieldBg)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Centered Layered Shopping Bag Logo (Matches 101 About.pdf)
                        HStack {
                            Spacer()
                            shoppeBagLogo
                                .frame(width: 96, height: 108)
                            Spacer()
                        }
                        .padding(.top, 36)
                        .padding(.bottom, 44)

                        // Title
                        Text("About Shoppe")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.bottom, 14)

                        // Description Paragraph
                        Text("Shoppe - Shopping UI kit\" is likely a user interface (UI) kit designed to facilitate the development of e-commerce or shopping-related applications. UI kits are collections of pre-designed elements, components, and templates that developers and designers can use to create consistent and visually appealing user interfaces.")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(textPrimary.opacity(0.88))
                            .lineSpacing(6)
                            .padding(.bottom, 22)

                        // Contact Helper Text
                        Text("If you need help or you have any questions, feel free to contact me by email.")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(textPrimary.opacity(0.88))
                            .lineSpacing(6)
                            .padding(.bottom, 10)

                        // Email Link Button
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if let url = URL(string: "mailto:hello@mydomain.com") {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Text("hello@mydomain.com")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(textPrimary)
                        }
                        .buttonStyle(.plain)
                        .padding(.bottom, 110)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }

        // Custom Layered Shopping Bag Mark matching 101 About.pdf
        private var shoppeBagLogo: some View {
            ZStack(alignment: .bottom) {
                // Bag Handle
                Circle()
                    .trim(from: 0.5, to: 1.0)
                    .stroke(
                        Color(red: 0.34, green: 0.49, blue: 0.85),
                        style: StrokeStyle(lineWidth: 8, lineCap: .butt)
                    )
                    .frame(width: 42, height: 42)
                    .offset(y: -58)

                // Back Light-Blue Tilted Trapezoid
                Path { path in
                    path.move(to: CGPoint(x: 16, y: 26))
                    path.addLine(to: CGPoint(x: 82, y: 34))
                    path.addLine(to: CGPoint(x: 78, y: 102))
                    path.addLine(to: CGPoint(x: 6, y: 100))
                    path.closeSubpath()
                }
                .fill(Color(red: 0.57, green: 0.80, blue: 0.99))

                // Front Royal-Blue Tilted Trapezoid
                Path { path in
                    path.move(to: CGPoint(x: 34, y: 32))
                    path.addLine(to: CGPoint(x: 92, y: 24))
                    path.addLine(to: CGPoint(x: 96, y: 102))
                    path.addLine(to: CGPoint(x: 20, y: 104))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.00, green: 0.30, blue: 1.00),
                            Color(red: 0.12, green: 0.40, blue: 1.00)
                        ],
                        startPoint: .bottomLeading,
                        endPoint: .topTrailing
                    )
                )
                .opacity(0.88)
            }
            .frame(width: 96, height: 108)
        }

    // MARK: - Actions
    private func saveNewCard() {
        let holder = draftHolder.trimmingCharacters(in: .whitespaces).isEmpty ? "AMANDA MORGAN" : draftHolder.uppercased()
        let digits = draftNumber.filter { $0.isNumber }
        let last4 = digits.count >= 4 ? String(digits.suffix(4)) : "4821"
        let valid = draftValid.trimmingCharacters(in: .whitespaces).isEmpty ? "08/27" : draftValid
        let cvv = draftCVV.trimmingCharacters(in: .whitespaces).isEmpty ? "123" : draftCVV

        cards.append(
            PaymentCardItem(
                cardHolder: holder,
                last4: last4,
                fullNumberMasked: "****  ****  ****  \(last4)",
                expiry: valid,
                cvv: cvv,
                brand: cards.count.isMultiple(of: 2) ? .mastercard : .visa
            )
        )
        withAnimation(.easeInOut(duration: 0.2)) {
            showAddCardSheet = false
        }
    }

    private func saveEditedCard() {
        if let id = editingCardId, let idx = cards.firstIndex(where: { $0.id == id }) {
            if !draftHolder.trimmingCharacters(in: .whitespaces).isEmpty {
                cards[idx].cardHolder = draftHolder.uppercased()
            }
            if !draftValid.trimmingCharacters(in: .whitespaces).isEmpty {
                cards[idx].expiry = draftValid
            }
            if !draftCVV.trimmingCharacters(in: .whitespaces).isEmpty {
                cards[idx].cvv = draftCVV
            }
        }
        withAnimation(.easeInOut(duration: 0.2)) {
            showEditCardSheet = false
        }
    }

    // MARK: - Reusable Components
    private func subPageHeader(title: String, subtitle: String, onBack: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 10) {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .frame(width: 28, height: 28)
                        .background(fieldBg)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                Text(title)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(textPrimary)
            }

            Text(subtitle)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(textPrimary)
                .padding(.top, 2)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 16)
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 18, weight: .bold))
            .foregroundColor(textPrimary)
            .padding(.bottom, 8)
    }

    private func settingsRow(title: String, trailingValue: String? = nil, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            VStack(spacing: 0) {
                HStack {
                    Text(title)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(textPrimary)

                    Spacer()

                    if let value = trailingValue {
                        Text(value)
                            .font(.system(size: 14))
                            .foregroundColor(textSecondary)
                            .padding(.trailing, 4)
                    }

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(textPrimary.opacity(0.7))
                }
                .padding(.vertical, 14)

                Rectangle()
                    .fill(dividerColor)
                    .frame(height: 0.8)
            }
        }
        .buttonStyle(.plain)
    }

    private func roundedInputField(placeholder: String, text: Binding<String>, isSecure: Bool = false) -> some View {
        Group {
            if isSecure {
                SecureField(placeholder, text: text)
            } else {
                TextField(placeholder, text: text)
            }
        }
        .font(.system(size: 14.5))
        .foregroundColor(textPrimary)
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(softBlue.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func labeledField(label: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundColor(textPrimary)

            TextField(placeholder, text: text)
                .font(.system(size: 14.5))
                .foregroundColor(textPrimary)
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background(softBlue.opacity(0.55))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    private func primaryBlueButton(title: String, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            action()
        } label: {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(brandBlue)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func dimmedBackdrop(onTap: @escaping () -> Void) -> some View {
        Color.white.opacity(0.65)
            .ignoresSafeArea()
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    onTap()
                }
            }
            .transition(.opacity)
    }

    private func navigate(to page: SettingsPage) {
        withAnimation(.easeInOut(duration: 0.22)) {
            currentPage = page
        }
    }

    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }

    // MARK: - Bottom Tab Bar
    private var bottomTabBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(dividerColor)
                .frame(height: 0.8)

            HStack {
                tabBarItem(icon: "house", tab: .home)
                Spacer()
                tabBarItem(icon: "heart", tab: .wishlist)
                Spacer()
                tabBarItem(icon: "list.bullet.rectangle.portrait", tab: .orders)
                Spacer()
                tabBarItem(icon: "bag", tab: .cart)
                Spacer()
                tabBarItem(icon: "person", tab: .profile)
            }
            .padding(.horizontal, 28)
            .padding(.top, 12)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity)
            .background(Color.white)
        }
        .background(Color.white.ignoresSafeArea(edges: .bottom))
    }

    private func tabBarItem(icon: String, tab: BottomTab) -> some View {
        let isSelected = selectedBottomTab == tab
        return Button {
            selectedBottomTab = tab
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? textPrimary : brandBlue)

                Capsule()
                    .fill(isSelected ? textPrimary : .clear)
                    .frame(width: 10, height: 3)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ShoppeSettingsView()
    }
}
