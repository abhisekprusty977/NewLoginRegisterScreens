//
//  GPayHowPeopleFindYouView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Main Single-Page View
struct PayUpiHowPeopleFindYouView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Toggle States (all ON by default matching IMG_0389.PNG)
    @State private var allowPeopleToFindYou: Bool = true
    @State private var allowAddToGroups: Bool = true
    @State private var syncContacts: Bool = true
    
    // Interactive UI State
    @State private var showMenuSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // User Profile Data (Matched verbatim to IMG_0389.PNG)
    var userName: String = "Abhisek Prusty"
    var userPhone: String = "+91 7896456745"
    var avatarImageName: String = "profile_avatar"
    
    // Design System Colors
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.28, green: 0.30, blue: 0.33)
    private let primaryBlue = Color(red: 0.04, green: 0.34, blue: 0.82)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let avatarFallbackBg = Color(red: 0.88, green: 0.93, blue: 0.99)
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. Sticky Top Navigation Bar
                headerBar
                
                // 2. Scrollable Settings Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 30) {
                        // Section 1: Allow people to find you + Profile Preview
                        allowFindYouSection
                        
                        // Section 2: Allow people to add you to groups
                        settingsToggleRow(
                            icon: "person.badge.plus",
                            title: "Allow people to add you to\ngroups",
                            subtitle: "Allow your Google Pay contacts to add you to groups",
                            isOn: $allowAddToGroups
                        ) { newValue in
                            triggerAlert(
                                title: newValue ? "Group Invites Enabled" : "Group Invites Disabled",
                                message: newValue
                                ? "Your Google Pay contacts can add you to groups."
                                : "People can no longer add you to groups automatically."
                            )
                        }
                        
                        // Section 3: Sync your contacts
                        settingsToggleRow(
                            icon: "book",
                            title: "Sync your contacts",
                            subtitle: "Google Pay will use your contacts to help you find friends and avoid fraud",
                            isOn: $syncContacts
                        ) { newValue in
                            triggerAlert(
                                title: newValue ? "Contact Sync On" : "Contact Sync Off",
                                message: newValue
                                ? "Your contacts will be synced to help you find friends and stay safe."
                                : "Google Pay will stop syncing new contacts from your device."
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 22)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .confirmationDialog("Privacy Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Send feedback") {
                triggerAlert(title: "Feedback", message: "Share your thoughts about Google Pay privacy controls.")
            }
            Button("Get help") {
                triggerAlert(title: "Help & Support", message: "Learn more about how people can find and pay you on Google Pay.")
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
            Text("How people find you")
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
    
    // MARK: - 2. Allow People to Find You Section
    private var allowFindYouSection: some View {
        HStack(alignment: .top, spacing: 18) {
            Image(systemName: "person.2")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(linkBlue)
                .frame(width: 24, alignment: .center)
                .padding(.top, 4)
            
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center, spacing: 12) {
                    Text("Allow people to find you")
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)
                    
                    Spacer(minLength: 4)
                    
                    Toggle("", isOn: $allowPeopleToFindYou)
                        .labelsHidden()
                        .tint(primaryBlue)
                        .onChange(of: allowPeopleToFindYou) { _, newValue in
                            triggerAlert(
                                title: newValue ? "Discovery Enabled" : "Discovery Turned Off",
                                message: newValue
                                ? "People with your phone number can find you across Google services."
                                : "People won't be able to find you across Google services using your phone number."
                            )
                        }
                }
                
                Text("Let people with your phone number connect with you across Google services you use like Google photos. In Google Pay, they will see your name and picture.")
                    .font(.system(size: 14.5))
                    .foregroundColor(textSecondary)
                    .lineSpacing(2.5)
                    .padding(.top, 4)
                    .padding(.trailing, 36)
                
                Text("If you have set your phone number as your UPI number, people can still pay your phone number from any UPI app.")
                    .font(.system(size: 14.5))
                    .foregroundColor(textSecondary)
                    .lineSpacing(2.5)
                    .padding(.top, 20)
                    .padding(.trailing, 20)
                
                // User Profile Preview Row (Abhisek Prusty / +91 83399 34221)
                HStack(spacing: 14) {
                    profileAvatarView
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text(userName)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(textPrimary)
                        
                        Text(userPhone)
                            .font(.system(size: 14))
                            .foregroundColor(textSecondary)
                    }
                    
                    Spacer()
                }
                .padding(.top, 26)
                .opacity(allowPeopleToFindYou ? 1.0 : 0.45)
                .animation(.easeInOut(duration: 0.2), value: allowPeopleToFindYou)
            }
        }
    }
    
    // MARK: - Profile Avatar View
    @ViewBuilder
    private var profileAvatarView: some View {
        if UIImage(named: avatarImageName) != nil {
            Image(avatarImageName)
                .resizable()
                .scaledToFill()
                .frame(width: 42, height: 42)
                .clipShape(Circle())
        } else {
            ZStack {
                Circle()
                    .fill(avatarFallbackBg)
                    .frame(width: 42, height: 42)
                Text(String(userName.prefix(1)).uppercased())
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(primaryBlue)
            }
        }
    }
    
    // MARK: - 3. Reusable Settings Toggle Row
    private func settingsToggleRow(
        icon: String,
        title: String,
        subtitle: String,
        isOn: Binding<Bool>,
        onToggleChange: @escaping (Bool) -> Void
    ) -> some View {
        HStack(alignment: .top, spacing: 18) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(linkBlue)
                .frame(width: 24, alignment: .center)
                .padding(.top, 4)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top, spacing: 12) {
                    Text(title)
                        .font(.system(size: 16.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer(minLength: 4)
                    
                    Toggle("", isOn: isOn)
                        .labelsHidden()
                        .tint(primaryBlue)
                        .onChange(of: isOn.wrappedValue) { _, newValue in
                            onToggleChange(newValue)
                        }
                }
                
                Text(subtitle)
                    .font(.system(size: 14.5))
                    .foregroundColor(textSecondary)
                    .lineSpacing(2.5)
                    .padding(.trailing, 36)
            }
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
    PayUpiHowPeopleFindYouView()
}
