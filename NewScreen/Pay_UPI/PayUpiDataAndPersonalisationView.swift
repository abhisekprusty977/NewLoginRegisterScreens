//
//  PayUpiDataAndPersonalisationView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Main Single-Page View
struct PayUpiDataAndPersonalisationView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Persistent Toggle State (ON by default matching IMG_0387.PNG)
    @AppStorage("gpay_personalisation_enabled") private var isPersonalisationEnabled: Bool = true
    
    // Interactive UI State
    @State private var showMenuSheet: Bool = false
    @State private var showLearnMoreSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Design System Colors (Matched strictly to IMG_0387.PNG)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.24, green: 0.26, blue: 0.29)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let dividerGray = Color.gray.opacity(0.22)
    
    // Attributed string for underlined "Google account" tappable link
    private var manageAccountAttributedText: AttributedString {
        var text = AttributedString("You can change your app settings here and manage payment info, transactions and activity in your Google account.")
        if let range = text.range(of: "Google account") {
            text[range].foregroundColor = linkBlue
            text[range].underlineStyle = .single
            text[range].link = URL(string: "https://myaccount.google.com/payments-and-subscriptions")
        }
        return text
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
                        // Top Privacy Paragraphs
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Your personal information is never shared publicly or sold to anyone.")
                                .font(.system(size: 15.5, weight: .regular))
                                .foregroundColor(textPrimary)
                                .lineSpacing(3)
                            
                            Text(manageAccountAttributedText)
                                .font(.system(size: 15.5, weight: .regular))
                                .foregroundColor(textPrimary)
                                .lineSpacing(3)
                                .tint(linkBlue)
                                .environment(\.openURL, OpenURLAction { _ in
                                    triggerAlert(
                                        title: "Google Account",
                                        message: "Opening your Google Account to manage payment info, transactions, and activity."
                                    )
                                    return .handled
                                })
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 22)
                        .padding(.bottom, 26)
                        
                        // Full-Width Divider
                        Divider()
                            .background(dividerGray)
                        
                        // Personalisation Toggle Row
                        HStack(alignment: .center, spacing: 14) {
                            Text("Personalisation within Google Pay")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundColor(textPrimary)
                            
                            Spacer(minLength: 8)
                            
                            Toggle("", isOn: $isPersonalisationEnabled)
                                .labelsHidden()
                                .tint(primaryBlue)
                                .onChange(of: isPersonalisationEnabled) { _, newValue in
                                    triggerAlert(
                                        title: newValue ? "Personalisation Turned On" : "Personalisation Turned Off",
                                        message: newValue
                                        ? "Google Pay will use your transactions and activity to personalise offers, insights, and recommendations."
                                        : "Google Pay will still work normally, but offers and recommendations may be less relevant."
                                    )
                                }
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 24)
                        
                        // Lightbulb Example Row
                        HStack(alignment: .top, spacing: 18) {
                            Image(systemName: "lightbulb")
                                .font(.system(size: 20, weight: .regular))
                                .foregroundColor(textSecondary)
                                .padding(.top, 2)
                            
                            Text("For example, get offers from stores where you shop, recommendations for ways to save, spend insights, and personalised credit offers.")
                                .font(.system(size: 15))
                                .foregroundColor(textSecondary)
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 24)
                        
                        // Three Detailed Explanatory Paragraphs
                        VStack(alignment: .leading, spacing: 20) {
                            Text("When you use Google Pay, info from things like your transactions, payment methods, and your engagement with the app is saved in your Google Account. If you turn on personalisation within Google Pay, this data and any other data you share with Google Pay (like transaction and bill data from SMS, and the location where you made a purchase) will also be used to personalise your Google Pay experience.")
                            
                            Text("Google Pay still works with this setting off. Things you do and keep will still be saved to provide the service, but they will not be used for personalisation. For example, you’ll be able to make contactless payments, but the offers you see might be less relevant.")
                            
                            Text("Turning this setting on or off will not change how your purchases are saved and used in other Google services (like apps you buy in Play or movies you rent in YouTube).")
                        }
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                        .lineSpacing(3)
                        .padding(.horizontal, 22)
                        .padding(.top, 30)
                        
                        // Bottom "Learn more about personalisation" Link Button
                        Button {
                            showLearnMoreSheet = true
                        } label: {
                            Text("Learn more about personalisation")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(linkBlue)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 22)
                        .padding(.top, 32)
                        .padding(.bottom, 40)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showLearnMoreSheet) {
            learnMoreSheet
                .presentationDetents([.height(310)])
                .presentationCornerRadius(24)
        }
        .confirmationDialog("Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Manage Google account") {
                triggerAlert(
                    title: "Google Account",
                    message: "Opening your Google Account payment info and activity settings."
                )
            }
            Button("Get help") {
                triggerAlert(
                    title: "Help & Support",
                    message: "Contact Google Pay support for questions about data and personalisation."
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
        ZStack {
            Text("Data and personalisation")
                .font(.system(size: 19, weight: .regular))
                .foregroundColor(textPrimary)
            
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .frame(width: 36, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Button {
                    showMenuSheet = true
                } label: {
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .frame(width: 36, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white)
    }
    
    // MARK: - Learn More Sheet
    private var learnMoreSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("About personalisation")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 24)
            
            Text("Personalisation helps Google Pay show relevant merchant offers, spending insights, and bill reminders based on how you use the app. You can turn this setting off at any time without affecting your ability to send money or make payments.")
                .font(.system(size: 14.5))
                .foregroundColor(textSecondary)
                .lineSpacing(3.5)
            
            Spacer()
            
            Button {
                showLearnMoreSheet = false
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
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiDataAndPersonalisationView()
}
