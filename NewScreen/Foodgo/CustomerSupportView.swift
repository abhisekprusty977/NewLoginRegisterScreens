//
//  CustomerSupportView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct SupportChatMessages: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let isFromUser: Bool
    var timestamp: String? = nil
}

struct CustomerSupportView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional asset name for the user avatar from UserProfileView / FoodgoHomeView
    var userAvatarAssetName: String = "mine"

    // Interactive State (initial thread matches Customer support.pdf verbatim)
    @State private var messages: [SupportChatMessages] = [
        SupportChatMessages(
            text: "Hi, how can I help you?",
            isFromUser: false
        ),
        SupportChatMessages(
            text: "Hello, I ordered two fried chicken burgers. can I know how much time it will get to arrive?",
            isFromUser: true
        ),
        SupportChatMessages(
            text: "Ok, please let me check!",
            isFromUser: false
        ),
        SupportChatMessages(
            text: "Sure...",
            isFromUser: true
        ),
        SupportChatMessages(
            text: "It'll get 25 minutes to arrive to your address",
            isFromUser: false,
            timestamp: "26 minutes ago"
        ),
        SupportChatMessages(
            text: "Ok, thanks you for your support",
            isFromUser: true
        )
    ]

    @State private var draftMessage: String = ""
    @State private var showOptionsAlert: Bool = false
    @FocusState private var isInputFocused: Bool

    // Design System Colors (Foodgo signature palette)
    private let brandRed = Color(red: 0.94, green: 0.16, blue: 0.22)     // #EF2A39
    private let darkCharcoal = Color(red: 0.24, green: 0.18, blue: 0.18) // #3C2F2F
    private let supportBubbleBg = Color(red: 0.95, green: 0.95, blue: 0.95)
    private let textMuted = Color(red: 0.56, green: 0.56, blue: 0.56)

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Top Navigation Bar (Back Arrow + Menu Icon)
                topNavBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 12)

                // 2. Scrollable Chat Thread
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 18) {
                            ForEach(messages) { message in
                                chatRow(for: message)
                                    .id(message.id)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        .padding(.bottom, 20)
                    }
                    .onChange(of: messages.count) { _, _ in
                        if let lastID = messages.last?.id {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo(lastID, anchor: .bottom)
                            }
                        }
                    }
                    .onTapGesture {
                        isInputFocused = false
                    }
                }

                // 3. Bottom Message Input Bar ("Type here..." + Red Send Button)
                inputBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 18)
                    .background(Color.white)
            }
        }
        .navigationBarHidden(true)
        .alert("Support Options", isPresented: $showOptionsAlert) {
            Button("Clear Chat", role: .destructive) {
                messages.removeAll()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Manage your conversation with Foodgo Support.")
        }
    }

    // MARK: - 1. Top Navigation Bar
    private var topNavBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(darkCharcoal)
                    .frame(width: 40, height: 40, alignment: .leading)
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                showOptionsAlert = true
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(darkCharcoal)
                    .frame(width: 40, height: 40, alignment: .trailing)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - 2. Chat Message Row
    private func chatRow(for message: SupportChatMessages) -> some View {
        VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 12) {
                if message.isFromUser {
                    Spacer(minLength: 48)

                    Text(message.text)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                        .lineSpacing(4)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(brandRed)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: brandRed.opacity(0.20), radius: 8, x: 0, y: 4)

                    userAvatar
                } else {
                    supportAvatar

                    Text(message.text)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(darkCharcoal)
                        .lineSpacing(4)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(supportBubbleBg)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Spacer(minLength: 48)
                }
            }

            if let timestamp = message.timestamp {
                Text(timestamp)
                    .font(.system(size: 12.5, weight: .regular))
                    .foregroundColor(textMuted)
                    .padding(.leading, 56)
            }
        }
    }

    // MARK: - Avatars
    private var supportAvatar: some View {
        Circle()
            .fill(darkCharcoal)
            .frame(width: 44, height: 44)
            .overlay(
                Image(systemName: "person.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            )
    }

    private var userAvatar: some View {
        Group {
            if UIImage(named: userAvatarAssetName) != nil {
                Image(userAvatarAssetName)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color(red: 0.94, green: 0.95, blue: 0.96)
                    Image(systemName: "person.fill")
                        .font(.system(size: 20))
                        .foregroundColor(darkCharcoal)
                }
            }
        }
        .frame(width: 44, height: 44)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(brandRed, lineWidth: 2)
        )
    }

    // MARK: - 3. Bottom Input Bar
    private var inputBar: some View {
        HStack(spacing: 12) {
            TextField("Type here...", text: $draftMessage)
                .font(.system(size: 15.5, weight: .medium))
                .foregroundColor(darkCharcoal)
                .focused($isInputFocused)
                .submitLabel(.send)
                .onSubmit {
                    sendMessage()
                }
                .padding(.leading, 22)

            Button {
                sendMessage()
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(brandRed)
                        .frame(width: 60, height: 56)
                        .shadow(color: brandRed.opacity(0.30), radius: 10, x: 0, y: 5)

                    Image(systemName: "paperplane")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .disabled(draftMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .frame(height: 60)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: 6)
    }

    // MARK: - Send Message Action
    private func sendMessage() {
        let trimmed = draftMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        messages.append(
            SupportChatMessages(
                text: trimmed,
                isFromUser: true,
                timestamp: "Just now"
            )
        )
        draftMessage = ""

        // Simulate a brief automated support reply
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            messages.append(
                SupportChatMessages(
                    text: "Thanks for reaching out! Our team is on it.",
                    isFromUser: false,
                    timestamp: "Just now"
                )
            )
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        CustomerSupportView()
    }
}
