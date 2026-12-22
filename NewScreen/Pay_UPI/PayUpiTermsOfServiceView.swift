//
//  GPayTermsOfServiceView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Main Single-Page View
struct PayUpiTermsOfServiceView: View {
    @Environment(\.dismiss) private var dismiss

    // Interactive UI State
    @State private var showMenuSheet: Bool = false
    @State private var showShareSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Design System Colors (Matched strictly to IMG_0391.jpg)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.28, green: 0.30, blue: 0.33)
    private let linkBlue = Color(red: 0.10, green: 0.40, blue: 0.85)
    private let dividerGray = Color.gray.opacity(0.22)

    // Attributed string for "Applicable Terms." bold lead-in
    private var applicableTermsText: AttributedString {
        var boldPrefix = AttributedString("Applicable Terms. ")
        boldPrefix.font = .system(size: 16, weight: .semibold)
        boldPrefix.foregroundColor = textSecondary

        var body = AttributedString("Thank you for using Google Pay. For purposes of the Combined Google Pay Terms (defined below), \"Google Pay\" is a service that is provided to users resident in India by Google India Digital Services Private Limited with registered office at 5th floor, DLF Centre, Block 124, Narindra Place, Sansad Marg, New Delhi - 110001 (\"Google\"), and was previously named Tez. By accessing, downloading or using Google Pay, you agree to comply with and be bound by the following:")
        body.font = .system(size: 16, weight: .regular)
        body.foregroundColor = textSecondary

        return boldPrefix + body
    }

    // Numbered item 1 with underlined blue link
    private var item1Text: AttributedString {
        var text = AttributedString("the Google Terms of Service (the \"Universal Terms\");")
        text.font = .system(size: 16, weight: .regular)
        text.foregroundColor = textSecondary
        if let range = text.range(of: "the Google Terms of Service") {
            text[range].foregroundColor = linkBlue
            text[range].underlineStyle = .single
            text[range].link = URL(string: "https://policies.google.com/terms")
        }
        return text
    }

    // Numbered item 3 with underlined blue link
    private var item3Text: AttributedString {
        var text = AttributedString("the Google Privacy Policy (the \"Privacy Policy\");")
        text.font = .system(size: 16, weight: .regular)
        text.foregroundColor = textSecondary
        if let range = text.range(of: "the Google Privacy Policy") {
            text[range].foregroundColor = linkBlue
            text[range].underlineStyle = .single
            text[range].link = URL(string: "https://policies.google.com/privacy")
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

                // 2. Scrollable Terms Document
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Google Pay Brand Header Row
                        HStack(spacing: 12) {
                            googlePayMarkIcon(size: 32)
                            Text("Google Pay")
                                .font(.system(size: 21, weight: .medium))
                                .foregroundColor(textPrimary)
                            Spacer()
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 12)
                        .padding(.bottom, 16)

                        Divider()
                            .background(dividerGray)

                        // Legal Document Content
                        VStack(alignment: .leading, spacing: 0) {
                            // Top Underlined Addendum Link
                            Button {
                                triggerAlert(
                                    title: "India Non-Residents Addendum",
                                    message: "Opening Addendum To Google Pay Terms: Google Pay Terms Of Service For India Non-Residents."
                                )
                            } label: {
                                Text("Addendum To Google Pay Terms: Google Pay Terms Of Service For India Non-Residents")
                                    .font(.system(size: 17.5, weight: .regular))
                                    .foregroundColor(linkBlue)
                                    .underline()
                                    .multilineTextAlignment(.leading)
                                    .lineSpacing(4)
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 22)

                            // Main Document Title
                            Text("GOOGLE PAY TERMS OF SERVICE FOR INDIA RESIDENTS")
                                .font(.system(size: 20, weight: .regular))
                                .foregroundColor(textPrimary)
                                .lineSpacing(4)
                                .padding(.top, 22)

                            // Last Updated Date
                            Text("Last Updated: July 31, 2026")
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(textSecondary)
                                .padding(.top, 8)

                            // Section 1 Heading
                            Text("1. Introduction")
                                .font(.system(size: 18.5, weight: .regular))
                                .foregroundColor(textPrimary)
                                .padding(.top, 30)

                            // Applicable Terms Paragraph
                            Text(applicableTermsText)
                                .lineSpacing(4.5)
                                .padding(.top, 18)

                            // Numbered List
                            VStack(alignment: .leading, spacing: 10) {
                                // Item 1 (tappable blue link)
                                HStack(alignment: .top, spacing: 8) {
                                    Text("1.")
                                        .font(.system(size: 16))
                                        .foregroundColor(linkBlue)
                                        .frame(width: 20, alignment: .trailing)

                                    Text(item1Text)
                                        .lineSpacing(3.5)
                                        .tint(linkBlue)
                                        .environment(\.openURL, OpenURLAction { _ in
                                            triggerAlert(
                                                title: "Google Terms of Service",
                                                message: "Opening the Google Terms of Service (Universal Terms)."
                                            )
                                            return .handled
                                        })
                                }

                                // Item 2
                                HStack(alignment: .top, spacing: 8) {
                                    Text("2.")
                                        .font(.system(size: 16))
                                        .foregroundColor(textSecondary)
                                        .frame(width: 20, alignment: .trailing)

                                    Text("this Google Pay Terms of Service for India Residents (the \"Google Pay Terms\");")
                                        .font(.system(size: 16))
                                        .foregroundColor(textSecondary)
                                        .lineSpacing(3.5)
                                }

                                // Item 3 (tappable blue link)
                                HStack(alignment: .top, spacing: 8) {
                                    Text("3.")
                                        .font(.system(size: 16))
                                        .foregroundColor(linkBlue)
                                        .frame(width: 20, alignment: .trailing)

                                    Text(item3Text)
                                        .lineSpacing(3.5)
                                        .tint(linkBlue)
                                        .environment(\.openURL, OpenURLAction { _ in
                                            triggerAlert(
                                                title: "Google Privacy Policy",
                                                message: "Opening the Google Privacy Policy."
                                            )
                                            return .handled
                                        })
                                }
                            }
                            .padding(.leading, 18)
                            .padding(.top, 20)
                            .padding(.bottom, 44)
                        }
                        .padding(.horizontal, 22)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .navigationBarHidden(true)
        .confirmationDialog("Terms Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Share") {
                showShareSheet = true
            }
            Button("Copy link") {
                UIPasteboard.general.string = "https://payments.google.com/payments/apis-secure/u/0/get_legal_document?ldo=0&ldt=buyertos&ldr=IN"
                triggerAlert(title: "Link Copied", message: "The Google Pay Terms of Service URL has been copied to your clipboard.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Contact Google Pay support if you have questions about these terms.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showShareSheet) {
            ShareLink(item: "Google Pay Terms of Service for India Residents (Last Updated: July 31, 2026)") {
                VStack(spacing: 14) {
                    Image(systemName: "square.and.arrow.up.circle.fill")
                        .font(.system(size: 52))
                        .foregroundColor(linkBlue)
                    Text("Share Terms of Service")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(textPrimary)
                    Text("Tap above to share this legal document.")
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary)
                }
                .padding(24)
            }
            .presentationDetents([.height(220)])
            .presentationCornerRadius(24)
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
            Text("Terms of service")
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

    // MARK: - Google Pay 4-Color Mark Icon
    private func googlePayMarkIcon(size: CGFloat) -> some View {
        HStack(spacing: -size * 0.16) {
            Capsule()
                .fill(Color(red: 0.26, green: 0.52, blue: 0.96))
                .frame(width: size * 0.30, height: size * 0.62)
                .rotationEffect(.degrees(35))
            Capsule()
                .fill(Color(red: 0.20, green: 0.66, blue: 0.33))
                .frame(width: size * 0.30, height: size * 0.62)
                .rotationEffect(.degrees(-35))
            Capsule()
                .fill(Color(red: 0.98, green: 0.74, blue: 0.02))
                .frame(width: size * 0.30, height: size * 0.62)
                .rotationEffect(.degrees(35))
            Capsule()
                .fill(Color(red: 0.92, green: 0.26, blue: 0.21))
                .frame(width: size * 0.30, height: size * 0.62)
                .rotationEffect(.degrees(-35))
        }
        .frame(width: size, height: size)
    }

    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiTermsOfServiceView()
}
