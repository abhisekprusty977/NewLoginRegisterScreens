//
//  ShiftyChatView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI
import PhotosUI
import AVFoundation
internal import Combine


// MARK: - Chat Message Model
struct ShiftyChatMessage: Identifiable, Equatable {
    let id = UUID()
    var text: String? = nil
    var image: UIImage? = nil
    var audioURL: URL? = nil
    var audioDuration: TimeInterval = 0
    let timestamp: String
    let isFromCurrentUser: Bool

    static func == (lhs: ShiftyChatMessage, rhs: ShiftyChatMessage) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Real Audio Recorder & Player Manager (AVFoundation)
final class ShiftyAudioManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var isRecording: Bool = false
    @Published var recordingSeconds: Int = 0
    @Published var playingMessageID: UUID? = nil

    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?
    private var timer: AnyCancellable?
    private var currentRecordingURL: URL?

    func startRecording(onDenied: @escaping () -> Void) {
        let session = AVAudioSession.sharedInstance()

        let begin: () -> Void = { [weak self] in
            guard let self = self else { return }
            do {
                try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
                try session.setActive(true)

                let filename = "shifty_voice_\(UUID().uuidString).m4a"
                let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
                self.currentRecordingURL = url

                let settings: [String: Any] = [
                    AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                    AVSampleRateKey: 12000,
                    AVNumberOfChannelsKey: 1,
                    AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
                ]

                self.audioRecorder = try AVAudioRecorder(url: url, settings: settings)
                self.audioRecorder?.record()

                DispatchQueue.main.async {
                    self.isRecording = true
                    self.recordingSeconds = 0
                    self.timer = Timer.publish(every: 1, on: .main, in: .common)
                        .autoconnect()
                        .sink { [weak self] _ in
                            self?.recordingSeconds += 1
                        }
                }
            } catch {
                DispatchQueue.main.async { onDenied() }
            }
        }

        if #available(iOS 17.0, *) {
            AVAudioApplication.requestRecordPermission { granted in
                if granted { begin() } else { DispatchQueue.main.async { onDenied() } }
            }
        } else {
            session.requestRecordPermission { granted in
                if granted { begin() } else { DispatchQueue.main.async { onDenied() } }
            }
        }
    }

    func stopRecording() -> (url: URL, duration: TimeInterval)? {
        timer?.cancel()
        timer = nil

        let duration = TimeInterval(max(recordingSeconds, 1))
        audioRecorder?.stop()
        audioRecorder = nil
        isRecording = false

        guard let url = currentRecordingURL else { return nil }
        currentRecordingURL = nil
        return (url, duration)
    }

    func cancelRecording() {
        timer?.cancel()
        timer = nil
        audioRecorder?.stop()
        audioRecorder = nil
        isRecording = false
        recordingSeconds = 0
        if let url = currentRecordingURL {
            try? FileManager.default.removeItem(at: url)
        }
        currentRecordingURL = nil
    }

    func togglePlayback(for message: ShiftyChatMessage) {
        guard let url = message.audioURL else { return }

        if playingMessageID == message.id {
            audioPlayer?.stop()
            audioPlayer = nil
            playingMessageID = nil
            return
        }

        audioPlayer?.stop()
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.play()
            playingMessageID = message.id
        } catch {
            playingMessageID = nil
        }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async {
            self.playingMessageID = nil
        }
    }
}

// MARK: - Main View
struct ShiftyChatView: View {
    @Environment(\.dismiss) private var dismiss

    @StateObject private var audioManager = ShiftyAudioManager()
    
    @State private var showEmojiPicker: Bool = false

    private let quickEmojis: [String] = [
        "😀", "😃", "😄", "😁", "😆", "😅", "🤣", "😂",
        "😊", "😇", "🙂", "😉", "😍", "🥰", "😘", "😎",
        "👍", "👎", "👌", "✌️", "🙏", "👏", "💪", "❤️",
        "🧡", "🔥", "⭐", "🎉", "🚚", "📦", "📍", "⏰"
    ]

    // Driver info matched verbatim to Contact Us.pdf
    var driverName: String = "Gabriel Payne"
    var driverStatus: String = "Online"
    var driverPhoneDial: String = "+1999999999"

    // Pre-populated messages matched verbatim to Contact Us.pdf
    @State private var messages: [ShiftyChatMessage] = [
        ShiftyChatMessage(
            text: "Hey, You there? I need to\ngive you some info.",
            timestamp: "08:15 AM",
            isFromCurrentUser: false
        ),
        ShiftyChatMessage(
            text: "Hey, Please tell me details.",
            timestamp: "08:20 AM",
            isFromCurrentUser: true
        ),
        ShiftyChatMessage(
            text: "Please come 30min early\nif you can, as I need some\nthings to load, and I need\nyour help",
            timestamp: "08:22 AM",
            isFromCurrentUser: false
        )
    ]

    @State private var messageText: String = ""
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var isDriverTyping: Bool = false
    @FocusState private var isInputFocused: Bool

    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    // Shifty Design System Colors
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let onlineGreen = Color(red: 0.25, green: 0.72, blue: 0.36)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let incomingBubbleBg = Color(red: 0.95, green: 0.96, blue: 0.97)
    private let inputBg = Color(red: 0.94, green: 0.95, blue: 0.95)

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Rounded Top Navigation Bar
                headerSection

                // 2. White Rounded Chat Sheet
                VStack(spacing: 0) {
                    // Driver Profile Bar
                    driverProfileBar

                    Divider()
                        .background(Color.gray.opacity(0.14))

                    // Scrollable Messages Thread
                    ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 14) {
                                ForEach(messages) { msg in
                                    chatBubbleRow(for: msg)
                                        .id(msg.id)
                                }

                                if isDriverTyping {
                                    typingIndicatorRow
                                        .id("typingIndicator")
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 20)
                        }
                        .onChange(of: messages.count) { _, _ in
                            scrollToBottom(proxy: proxy)
                        }
                        .onChange(of: isDriverTyping) { _, _ in
                            scrollToBottom(proxy: proxy)
                        }
                        .onTapGesture {
                            isInputFocused = false
                        }
                    }

                    Divider()
                        .background(Color.gray.opacity(0.12))

                    // Bottom Message Input Bar with Real Gallery & Microphone Functionality
                    inputBarSection
                    if showEmojiPicker {
                        emojiPickerTray
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .onChange(of: selectedPhotoItem) { _, newItem in
            guard let newItem = newItem else { return }
            loadAndSendPhoto(item: newItem)
        }
        .onChange(of: isInputFocused) { _, focused in
            if focused {
                showEmojiPicker = false
            }
        }
        .alert("Chat", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Dark Header Section
    private var headerSection: some View {
        HStack {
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

            Text("Chat")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            Button {
                triggerAlert("Notifications tapped")
            } label: {
                ZStack(alignment: .topTrailing) {
                    ZStack(alignment: .bottom) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)

                        Circle()
                            .fill(Color.gray.opacity(0.75))
                            .frame(width: 5, height: 5)
                            .offset(y: 1)
                    }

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

    // MARK: - 2. Driver Profile Bar
    private var driverProfileBar: some View {
        HStack(spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if UIImage(named: "driver_gabriel") != nil {
                        Image("driver_gabriel")
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color(red: 0.96, green: 0.85, blue: 0.65)
                            Image(systemName: "person.fill")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundColor(darkBarColor.opacity(0.85))
                        }
                    }
                }
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

                Circle()
                    .fill(onlineGreen)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    .offset(x: 2, y: 2)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(driverName)
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(darkBarColor)

                Text(driverStatus)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(onlineGreen)
            }

            Spacer()

            Button {
                dialDriver()
            } label: {
                Image(systemName: "phone.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(accentOrange)
                    .frame(width: 42, height: 42)
                    .background(accentOrange.opacity(0.10))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }

    // MARK: - 3. Chat Bubble Row (Text / Image / Voice Note)
    private func chatBubbleRow(for message: ShiftyChatMessage) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.isFromCurrentUser {
                Spacer(minLength: 48)
                VStack(alignment: .trailing, spacing: 5) {
                    bubbleContent(for: message)
                    Text(message.timestamp)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.gray.opacity(0.75))
                        .padding(.trailing, 4)
                }
            } else {
                VStack(alignment: .leading, spacing: 5) {
                    bubbleContent(for: message)
                    Text(message.timestamp)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.gray.opacity(0.75))
                        .padding(.leading, 4)
                }
                Spacer(minLength: 48)
            }
        }
    }

    @ViewBuilder
    private func bubbleContent(for message: ShiftyChatMessage) -> some View {
        if let image = message.image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: 210, maxHeight: 240)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        } else if message.audioURL != nil {
            let isPlaying = audioManager.playingMessageID == message.id
            Button {
                audioManager.togglePlayback(for: message)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(message.isFromCurrentUser ? .white : accentOrange)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Voice message")
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(message.isFromCurrentUser ? .white : darkBarColor)

                        Text(formatDuration(message.audioDuration))
                            .font(.system(size: 11.5))
                            .foregroundColor(message.isFromCurrentUser ? .white.opacity(0.85) : .gray)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(message.isFromCurrentUser ? accentOrange : incomingBubbleBg)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(.plain)
        } else if let text = message.text {
            Text(text)
                .font(.system(size: 14.5, weight: .regular))
                .foregroundColor(message.isFromCurrentUser ? .white : darkBarColor)
                .lineSpacing(3)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(message.isFromCurrentUser ? accentOrange : incomingBubbleBg)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    // MARK: - 4. Typing Indicator
    private var typingIndicatorRow: some View {
        HStack {
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle()
                        .fill(Color.gray.opacity(0.55))
                        .frame(width: 7, height: 7)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(incomingBubbleBg)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            Spacer()
        }
    }

    // MARK: - 5. Bottom Input Bar (Real Gallery & Microphone)
    private var inputBarSection: some View {
        let hasText = !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        return HStack(spacing: 14) {
            if audioManager.isRecording {
                // Active Recording Bar
                Button {
                    audioManager.cancelRecording()
                } label: {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 19))
                        .foregroundColor(.red)
                }
                .buttonStyle(.plain)

                HStack(spacing: 10) {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 10, height: 10)

                    Text("Recording \(formatDuration(TimeInterval(audioManager.recordingSeconds)))")
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(darkBarColor)

                    Spacer()
                }
                .padding(.horizontal, 16)
                .frame(height: 44)
                .background(Color.red.opacity(0.08))
                .clipShape(Capsule())

                Button {
                    finishAndSendVoiceMessage()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20))
                        .foregroundColor(accentOrange)
                        .rotationEffect(.degrees(22))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.plain)
            } else {
                // Left Icons: Real Gallery Picker & Real Microphone Recorder
                HStack(spacing: 14) {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Image(systemName: "photo")
                            .font(.system(size: 21, weight: .regular))
                            .foregroundColor(darkBarColor)
                    }
                    .buttonStyle(.plain)

                    Button {
                        audioManager.startRecording {
                            triggerAlert("Please allow Microphone access in Settings to send voice messages.")
                        }
                    } label: {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 21, weight: .regular))
                            .foregroundColor(darkBarColor)
                    }
                    .buttonStyle(.plain)
                }

                // Rounded Light-Gray "Aa" Input Capsule with Solid Dark Smiley Icon
                HStack(spacing: 8) {
                    TextField("Aa", text: $messageText, axis: .vertical)
                        .font(.system(size: 15))
                        .foregroundColor(darkBarColor)
                        .lineLimit(1...4)
                        .focused($isInputFocused)
                        .submitLabel(.send)
                        .onSubmit {
                            sendMessage()
                        }

                    Spacer(minLength: 0)

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            if showEmojiPicker {
                                showEmojiPicker = false
                                isInputFocused = true
                            } else {
                                isInputFocused = false
                                showEmojiPicker = true
                            }
                        }
                    } label: {
                        Image(systemName: showEmojiPicker ? "keyboard" : "face.smiling.inverse")
                            .font(.system(size: 21))
                            .foregroundColor(showEmojiPicker ? accentOrange : darkBarColor)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.leading, 18)
                .padding(.trailing, 8)
                .frame(minHeight: 44)
                .background(inputBg)
                .clipShape(Capsule())

                // Right Send Paper-Plane Icon
                Button {
                    sendMessage()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 21, weight: .regular))
                        .foregroundColor(hasText ? accentOrange : Color.gray.opacity(0.42))
                        .rotationEffect(.degrees(22))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.plain)
                .disabled(!hasText)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .padding(.bottom, 26)
        .background(Color.white)
    }
    
    // MARK: - 6. Inline Emoji Picker Tray
    private var emojiPickerTray: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 8)

        return VStack(spacing: 0) {
            Divider()
                .background(Color.gray.opacity(0.12))

            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(quickEmojis, id: \.self) { emoji in
                    Button {
                        messageText.append(emoji)
                    } label: {
                        Text(emoji)
                            .font(.system(size: 26))
                            .frame(maxWidth: .infinity, minHeight: 34)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
        .background(Color(red: 0.97, green: 0.97, blue: 0.98))
    }

    // MARK: - Actions & Helpers
    private func sendMessage() {
        let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        withAnimation(.easeOut(duration: 0.2)) {
            messages.append(
                ShiftyChatMessage(
                    text: trimmed,
                    timestamp: currentTimeString(),
                    isFromCurrentUser: true
                )
            )
        }
        messageText = ""
        simulateDriverReply()
    }

    private func loadAndSendPhoto(item: PhotosPickerItem) {
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let uiImage = UIImage(data: data) {
                await MainActor.run {
                    withAnimation(.easeOut(duration: 0.2)) {
                        messages.append(
                            ShiftyChatMessage(
                                image: uiImage,
                                timestamp: currentTimeString(),
                                isFromCurrentUser: true
                            )
                        )
                    }
                    selectedPhotoItem = nil
                }
            }
        }
    }

    private func finishAndSendVoiceMessage() {
        guard let result = audioManager.stopRecording() else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            messages.append(
                ShiftyChatMessage(
                    audioURL: result.url,
                    audioDuration: result.duration,
                    timestamp: currentTimeString(),
                    isFromCurrentUser: true
                )
            )
        }
    }

    private func simulateDriverReply() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation { isDriverTyping = true }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation {
                isDriverTyping = false
                messages.append(
                    ShiftyChatMessage(
                        text: "Got it, thanks! I'll keep you updated when I'm nearby.",
                        timestamp: currentTimeString(),
                        isFromCurrentUser: false
                    )
                )
            }
        }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.25)) {
            if isDriverTyping {
                proxy.scrollTo("typingIndicator", anchor: .bottom)
            } else if let lastId = messages.last?.id {
                proxy.scrollTo(lastId, anchor: .bottom)
            }
        }
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let total = Int(duration)
        let mins = total / 60
        let secs = total % 60
        return String(format: "%d:%02d", mins, secs)
    }

    private func currentTimeString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        return formatter.string(from: Date())
    }

    private func dialDriver() {
        guard let url = URL(string: "tel://\(driverPhoneDial)") else { return }
        #if os(iOS)
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            triggerAlert("Calling \(driverName) (\(driverPhoneDial))...")
        }
        #endif
    }

    private func triggerAlert(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyChatView()
}
