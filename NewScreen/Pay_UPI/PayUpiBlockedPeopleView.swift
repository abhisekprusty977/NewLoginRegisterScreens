//
//  PayUpiBlockedPeopleView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 21/12/26.
//

import SwiftUI

// MARK: - Blocked Person Model
struct PayUpiBlockedPerson: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let upiOrPhone: String
}

// MARK: - Main Single-Page View
struct PayUpiBlockedPeopleView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Blocked People List (empty by default matching IMG_0388.PNG)
    @State var blockedPeople: [PayUpiBlockedPerson] = []
    
    // Interactive UI State
    @State private var showMenuSheet: Bool = false
    @State private var personToUnblock: PayUpiBlockedPerson? = nil
    @State private var showUnblockDialog: Bool = false
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    // Design System Colors (Matched strictly to IMG_0388.PNG)
    private let textPrimary = Color(red: 0.12, green: 0.13, blue: 0.14)
    private let textSecondary = Color(red: 0.28, green: 0.30, blue: 0.33)
    private let linkBlue = Color(red: 0.08, green: 0.42, blue: 0.90)
    private let avatarBg = Color(red: 0.92, green: 0.95, blue: 0.99)
    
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
                        // Top Instruction Paragraph (Matched verbatim to IMG_0388.PNG)
                        Text("To block a person, go to settings in your chat with them and tap on Block. They’ll no longer be able to contact you on Google Pay or other Google services.")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(textPrimary)
                            .lineSpacing(3)
                            .padding(.horizontal, 22)
                            .padding(.top, 20)
                        
                        // Empty State vs. Populated Blocked List
                        if blockedPeople.isEmpty {
                            Text("You have not blocked anyone")
                                .font(.system(size: 16.5, weight: .medium))
                                .foregroundColor(textPrimary)
                                .padding(.horizontal, 22)
                                .padding(.top, 34)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(blockedPeople) { person in
                                    blockedPersonRow(person)
                                }
                            }
                            .padding(.top, 24)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .confirmationDialog(
            "Unblock \(personToUnblock?.name ?? "this person")?",
            isPresented: $showUnblockDialog,
            titleVisibility: .visible
        ) {
            Button("Unblock") {
                if let person = personToUnblock {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        blockedPeople.removeAll { $0.id == person.id }
                    }
                    triggerAlert(
                        title: "Unblocked",
                        message: "\(person.name) has been unblocked and can now contact you on Google Pay."
                    )
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("They will be able to message and send payments to you on Google Pay again.")
        }
        .confirmationDialog("Options", isPresented: $showMenuSheet, titleVisibility: .visible) {
            Button("Send feedback") {
                triggerAlert(
                    title: "Send Feedback",
                    message: "Share feedback about blocking and privacy controls on Google Pay."
                )
            }
            Button("Get help") {
                triggerAlert(
                    title: "Help & Support",
                    message: "Visit the Google Pay Help Centre to learn more about blocking people."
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
            Text("Blocked people")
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
    
    // MARK: - 2. Blocked Person Row (when list is non-empty)
    private func blockedPersonRow(_ person: PayUpiBlockedPerson) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(avatarBg)
                    .frame(width: 42, height: 42)
                Text(String(person.name.prefix(1)).uppercased())
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(linkBlue)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(person.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(textPrimary)
                Text(person.upiOrPhone)
                    .font(.system(size: 13.5))
                    .foregroundColor(textSecondary)
            }
            
            Spacer()
            
            Button {
                personToUnblock = person
                showUnblockDialog = true
            } label: {
                Text("Unblock")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(linkBlue)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 14)
    }
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    PayUpiBlockedPeopleView()
}
