//
//  ShiftySupportChatView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 19/12/26.
//

import SwiftUI

// MARK: - Chat Message Model
struct SupportChatMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let isFromUser: Bool
    let timestamp: String?
}

// MARK: - Main View
struct ShiftySupportChatView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var messageText: String = ""
    @State private var isAgentTyping: Bool = true
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Initial conversation matched verbatim to Contact Us-2.pdf
    @State private var messages: [SupportChatMessage] = [
        SupportChatMessage(
            text: "Hey, I need help !",
            isFromUser: true,
            timestamp: "08:15 AM"
        ),
        SupportChatMessage(
            text: "Good morning ! How Can I Help?",
            isFromUser: false,
            timestamp: "08:20 AM"
        ),
        SupportChatMessage(
            text: "I ordered today, but I\nforget to add some\nfurniture, so How can I\nadd more?",
            isFromUser: true,
            timestamp: "08:22 AM"
        ),
        SupportChatMessage(
            text: "Ok, you just need to\nsearch for history and\nthere you can see your\norder details.",
            isFromUser: false,
            timestamp: nil
        ),
        SupportChatMessage(
            text: "You can edit anything\nthere super fast 🔥",
            isFromUser: false,
            timestamp: nil
        )
    ]

    // Color Palette matched to Contact Us-2.pdf & previous Shifty screens
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let incomingBubbleColor = Color(red: 0.96, green: 0.96, blue: 0.97)
    private let onlineGreen = Color(red: 0.27, green: 0.77, blue: 0.45)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    // Title & Subtitle
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Support Chat")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)

                        Text("Please wait our support team will reply you\nas soon as possible.")
                            .font(.system(size: 14.5))
                            .foregroundColor(.gray)
                            .lineSpacing(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 26)
                    .padding(.bottom, 18)

                    Divider()
                        .background(Color.gray.opacity(0.16))

                    // Support Agent Row (KR - Kane Reene)
                    agentInfoRow

                    Divider()
                        .background(Color.gray.opacity(0.16))

                    // Scrollable Chat Messages List
                    ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 14) {
                                ForEach(messages) { message in
                                    SupportChatBubbleRow(
                                        message: message,
                                        outgoingColor: accentOrange,
                                        incomingColor: incomingBubbleColor
                                    )
                                    .id(message.id)
                                }

                                // Animated Typing Indicator (...)
                                if isAgentTyping {
                                    HStack {
                                        TypingIndicatorBubble(backgroundColor: incomingBubbleColor)
                                        Spacer()
                                    }
                                    .id("typingIndicator")
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.top, 18)
                            .padding(.bottom, 20)
                        }
                        .onChange(of: messages.count) { _, _ in
                            scrollToBottom(proxy: proxy)
                        }
                        .onAppear {
                            scrollToBottom(proxy: proxy)
                        }
                    }

                    // Bottom Message Composer Bar
                    messageComposerBar
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert("Support Chat", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section
    private var headerSection: some View {
        HStack {
            // Left: Back Arrow
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer()

            // Center: Support Chat Title
            Text("Support Chat")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            // Right: Bell Icon with Orange Dot
            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)

                    Circle()
                        .fill(accentOrange)
                        .frame(width: 6.5, height: 6.5)
                        .offset(x: 3, y: -3)
                }
                .frame(width: 40, height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .background(darkBarColor)
    }

    // MARK: - 2. Support Agent Row
    private var agentInfoRow: some View {
        HStack(spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(accentOrange)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Text("KR")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    )

                // Green Online Status Dot
                Circle()
                    .fill(onlineGreen)
                    .frame(width: 14, height: 14)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                    .offset(x: 3, y: 3)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Kane Reene")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)

                Text("Active 1m ago")
                    .font(.system(size: 13))
                    .foregroundColor(.gray.opacity(0.8))
            }

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    // MARK: - 3. Bottom Message Composer Bar
    private var messageComposerBar: some View {
        HStack(spacing: 12) {
            // Gallery / Photo Button
            Button {
                triggerAlert("Attach image tapped")
            } label: {
                Image(systemName: "photo")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.primary)
            }
            .buttonStyle(.plain)

            // Microphone Button
            Button {
                triggerAlert("Voice message tapped")
            } label: {
                Image(systemName: "mic.fill")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundColor(.primary)
            }
            .buttonStyle(.plain)

            // Rounded Text Field ("Aa") + Emoji Icon
            HStack(spacing: 8) {
                TextField("Aa", text: $messageText)
                    .font(.system(size: 15.5))
                    .submitLabel(.send)
                    .onSubmit {
                        sendMessage()
                    }

                Button {
                    triggerAlert("Emoji picker tapped")
                } label: {
                    Image(systemName: "face.smiling.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.primary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(incomingBubbleColor)
            .clipShape(Capsule())

            // Send Button (Paperplane)
            Button {
                sendMessage()
            } label: {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundColor(
                        messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        ? Color.gray.opacity(0.45)
                        : accentOrange
                    )
            }
            .buttonStyle(.plain)
            .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 22)
        .background(Color.white)
    }

    // MARK: - Messaging Helpers
    private func sendMessage() {
        let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        let currentTime = formatter.string(from: Date())

        messages.append(
            SupportChatMessage(
                text: trimmed,
                isFromUser: true,
                timestamp: currentTime
            )
        )
        messageText = ""
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.25)) {
            if isAgentTyping {
                proxy.scrollTo("typingIndicator", anchor: .bottom)
            } else if let last = messages.last {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Chat Bubble Row
struct SupportChatBubbleRow: View {
    let message: SupportChatMessage
    let outgoingColor: Color
    let incomingColor: Color

    var body: some View {
        VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 6) {
            HStack {
                if message.isFromUser {
                    Spacer(minLength: 56)
                }

                Text(message.text)
                    .font(.system(size: 14.5))
                    .lineSpacing(4)
                    .foregroundColor(message.isFromUser ? .white : .primary.opacity(0.9))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(message.isFromUser ? outgoingColor : incomingColor)
                    .clipShape(
                        RoundedCorner(
                            radius: 22,
                            corners: message.isFromUser
                                ? [.topLeft, .topRight, .bottomLeft]
                                : [.topLeft, .topRight, .bottomRight]
                        )
                    )

                if !message.isFromUser {
                    Spacer(minLength: 56)
                }
            }

            if let timestamp = message.timestamp {
                Text(timestamp)
                    .font(.system(size: 12))
                    .foregroundColor(.gray.opacity(0.75))
                    .padding(.horizontal, 4)
            }
        }
    }
}

// MARK: - Animated Typing Indicator Bubble
struct TypingIndicatorBubble: View {
    let backgroundColor: Color
    @State private var animateDots: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(Color.primary.opacity(0.8))
                    .frame(width: 7, height: 7)
                    .scaleEffect(animateDots ? 1.0 : 0.6)
                    .opacity(animateDots ? 1.0 : 0.4)
                    .animation(
                        .easeInOut(duration: 0.6)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2),
                        value: animateDots
                    )
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(backgroundColor)
        .clipShape(
            RoundedCorner(
                radius: 22,
                corners: [.topLeft, .topRight, .bottomRight]
            )
        )
        .onAppear {
            animateDots = true
        }
    }
}

// MARK: - Preview
#Preview {
    ShiftySupportChatView()
}
