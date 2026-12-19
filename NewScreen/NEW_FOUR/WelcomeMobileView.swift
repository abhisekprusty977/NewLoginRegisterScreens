//
//  WelcomeMobileView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Country Model
struct CountryOption: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let code: String
    let flag: String
}

// MARK: - Main View
struct WelcomeMobileView: View {
    @State private var selectedCountry: CountryOption = CountryOption(
        name: "United States",
        code: "+1",
        flag: "🇺🇸"
    )
    @State private var phoneNumber: String = ""
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    private let countries: [CountryOption] = [
        CountryOption(name: "United States", code: "+1", flag: "🇺🇸"),
        CountryOption(name: "India", code: "+91", flag: "🇮🇳"),
        CountryOption(name: "United Kingdom", code: "+44", flag: "🇬🇧"),
        CountryOption(name: "Australia", code: "+61", flag: "🇦🇺"),
        CountryOption(name: "United Arab Emirates", code: "+971", flag: "🇦🇪")
    ]

    private let borderGray = Color.gray.opacity(0.28)
    private let keypadBackground = Color(red: 0.94, green: 0.95, blue: 0.97)
    private let continueBlue = Color(red: 0.08, green: 0.45, blue: 0.95)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Header & Input Content
                VStack(alignment: .leading, spacing: 0) {
                    // Welcome Title & Subtitle
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Welcome")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.primary)

                        Text("Enter your phone\nnumber to get started.")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(.gray)
                            .lineSpacing(4)
                    }
                    .padding(.top, 36)

                    // Stacked Rounded Country + Phone Number Card
                    VStack(spacing: 0) {
                        // Top Row: Flag + Country Name (+Code) + Chevron
                        Menu {
                            ForEach(countries) { country in
                                Button {
                                    selectedCountry = country
                                } label: {
                                    Text("\(country.flag)  \(country.name) (\(country.code))")
                                }
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Text(selectedCountry.flag)
                                    .font(.system(size: 24))

                                Text("\(selectedCountry.name) (\(selectedCountry.code))")
                                    .font(.system(size: 16.5, weight: .medium))
                                    .foregroundColor(.primary)

                                Spacer()

                                Image(systemName: "chevron.down")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                            .padding(.horizontal, 18)
                            .frame(height: 58)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        // Middle Divider
                        Divider()
                            .background(borderGray)

                        // Bottom Row: Phone Number Display / Input
                        HStack {
                            Text(phoneNumber.isEmpty ? "Phone number" : phoneNumber)
                                .font(.system(size: 17, weight: .regular))
                                .foregroundColor(phoneNumber.isEmpty ? .gray : .primary)

                            Spacer()
                        }
                        .padding(.horizontal, 18)
                        .frame(height: 58)
                        .contentShape(Rectangle())
                    }
                    .background(Color.white)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(borderGray, lineWidth: 1.2)
                    )
                    .padding(.top, 28)

                    Spacer()

                    // Privacy and Agreements Link
                    Button {
                        triggerAlert("Opening Privacy and agreements")
                    } label: {
                        Text("Privacy and agreements")
                            .font(.system(size: 14.5, weight: .medium))
                            .foregroundColor(continueBlue)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .padding(.bottom, 16)

                    // Full-Width Continue Button
                    Button {
                        handleContinue()
                    } label: {
                        Text("Continue")
                            .font(.system(size: 16.5, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(phoneNumber.isEmpty ? continueBlue.opacity(0.45) : continueBlue)
                            .cornerRadius(14)
                    }
                    .padding(.bottom, 16)
                }
                .padding(.horizontal, 24)

                // 2. Custom Numeric Keypad
                CustomPhoneKeypad(
                    onDigitTap: { digit in
                        if phoneNumber.count < 15 {
                            phoneNumber.append(digit)
                        }
                    },
                    onDeleteTap: {
                        if !phoneNumber.isEmpty {
                            phoneNumber.removeLast()
                        }
                    }
                )
                .padding(.horizontal, 8)
                .padding(.top, 10)
                .padding(.bottom, 16)
                .background(keypadBackground)
            }
        }
        .alert("Notice", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Helpers
    private func handleContinue() {
        if phoneNumber.trimmingCharacters(in: .whitespaces).isEmpty {
            triggerAlert("Please enter your phone number.")
        } else {
            triggerAlert("Continuing with \(selectedCountry.code) \(phoneNumber)")
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Custom Phone Keypad
struct CustomPhoneKeypad: View {
    let onDigitTap: (String) -> Void
    let onDeleteTap: () -> Void

    private let rows: [[(digit: String, letters: String)]] = [
        [("1", ""), ("2", "ABC"), ("3", "DEF")],
        [("4", "GHI"), ("5", "JKL"), ("6", "MNO")],
        [("7", "PQRS"), ("8", "TUV"), ("9", "WXYZ")]
    ]

    var body: some View {
        VStack(spacing: 8) {
            // Rows 1 - 9
            ForEach(0..<rows.count, id: \.self) { rowIndex in
                HStack(spacing: 8) {
                    ForEach(rows[rowIndex], id: \.digit) { key in
                        Button {
                            onDigitTap(key.digit)
                        } label: {
                            VStack(spacing: 1) {
                                Text(key.digit)
                                    .font(.system(size: 24, weight: .regular))
                                    .foregroundColor(.primary)

                                Text(key.letters)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.primary.opacity(0.65))
                                    .frame(height: 12)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white)
                            .cornerRadius(8)
                            .shadow(color: .black.opacity(0.12), radius: 0.5, x: 0, y: 1)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Bottom Row: Empty | 0 | Backspace
            HStack(spacing: 8) {
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)

                Button {
                    onDigitTap("0")
                } label: {
                    Text("0")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white)
                        .cornerRadius(8)
                        .shadow(color: .black.opacity(0.12), radius: 0.5, x: 0, y: 1)
                }
                .buttonStyle(.plain)

                Button {
                    onDeleteTap()
                } label: {
                    Image(systemName: "delete.left")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    WelcomeMobileView()
}
