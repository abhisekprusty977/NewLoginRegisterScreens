//
//  ShoppeCustomerSupportView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI
import PhotosUI

// MARK: - Models
enum ChatFlowStage {
    case question1_issueCategory   // 68 Chat Starting Question 1.pdf
    case question2_orderIssue      // 69 Chat Starting Question 2.pdf
    case question3_selectOrder     // 70 Chat Starting Question 3.pdf
    case connectingAgent           // 71 Chat Connecting With an Agent.pdf
    case agentTyping               // 72 Chat Agent is Typing.pdf
    case liveChat                  // 73–80 Live Chat + Voucher + Rate Service
}

struct SupportOrderOption: Identifiable, Equatable {
    let id = UUID()
    let orderNumber: String
    let deliveryType: String
    let itemCount: Int
    let status: String
    let isDelivered: Bool
    let imageNames: [String]
    let fallbackColors: [Color]

    var itemCountLabel: String {
        itemCount == 1 ? "1 item" : "\(itemCount) items"
    }
}

enum SupportMessageContent {
    case text(String)
    case image(UIImage)
    case userSelectionPill(String)
    case orderCard(SupportOrderOption)
    case voucherCard(title: String, validUntil: String, subtitle: String)
}

struct SupportChatMessagesss: Identifiable {
    let id = UUID()
    let isFromUser: Bool
    let content: SupportMessageContent
}

// MARK: - Main View
struct ShoppeCustomerSupportView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional callback when user collects the voucher
    var onVoucherCollected: (() -> Void)? = nil

    // Flow State
    @State private var stage: ChatFlowStage = .question1_issueCategory
    @State private var selectedCategory: String = "Order Issues"
    @State private var selectedSubIssue: String = "I didn't recieve my parcel"
    @State private var selectedOrder: SupportOrderOption? = nil

    // Live Chat State
    @State private var messages: [SupportChatMessagesss] = []
    @State private var draftMessage: String = ""
    @State private var isAgentTypingHeader: Bool = false
    @State private var isVoucherCollected: Bool = false
    @State private var conversationStep: Int = 0

    // Photo Attachment State
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var previewImage: UIImage? = nil

    // Go To Bottom Button State (78 Chat Go To The Bottom.pdf)
    @State private var showScrollToBottomButton: Bool = false

    // Rate Our Service Bottom Sheet State (80 Rate Our Service.pdf)
    @State private var showRateServiceSheet: Bool = false
    @State private var serviceRating: Int = 0
    @State private var serviceComment: String = ""

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    // Exact Palette matched to PDFs & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let pillGray = Color(red: 0.96, green: 0.96, blue: 0.98)      // #F5F5FA
    private let blushPink = Color(red: 0.99, green: 0.94, blue: 0.94)     // #FDF0F0
    private let starYellow = Color(red: 1.00, green: 0.72, blue: 0.00)    // #FFB800
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.35, green: 0.35, blue: 0.38)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Question 1 Options (68 Chat Starting Question 1.pdf)
    private let issueCategories: [String] = [
        "Order Issues",
        "Item Quality",
        "Payment Issues",
        "Technical Assistance",
        "Other"
    ]

    // Question 2 Options (69 Chat Starting Question 2.pdf)
    private let orderSubIssues: [String] = [
        "I didn't recieve my parcel",
        "I want to cancel my order",
        "I want to return my order",
        "Package was damaged",
        "Other"
    ]

    // Question 3 Orders (70 Chat Starting Question 3.pdf)
    private let supportOrders: [SupportOrderOption] = [
        SupportOrderOption(
            orderNumber: "Order #92287157",
            deliveryType: "Standard Delivery",
            itemCount: 3,
            status: "Shipped",
            isDelivered: false,
            imageNames: ["jfy_4", "jfy_5", "jfy_1", "jfy_2"],
            fallbackColors: [
                Color(red: 0.72, green: 0.80, blue: 0.95),
                Color(red: 0.35, green: 0.78, blue: 0.92),
                Color(red: 0.94, green: 0.76, blue: 0.86),
                Color(red: 0.96, green: 0.62, blue: 0.12)
            ]
        ),
        SupportOrderOption(
            orderNumber: "Order #92287157",
            deliveryType: "Standard Delivery",
            itemCount: 2,
            status: "Delivered",
            isDelivered: true,
            imageNames: ["jfy_4", "jfy_5", "jfy_1", "jfy_2"],
            fallbackColors: [
                Color(red: 0.72, green: 0.80, blue: 0.95),
                Color(red: 0.35, green: 0.78, blue: 0.92),
                Color(red: 0.94, green: 0.76, blue: 0.86),
                Color(red: 0.96, green: 0.62, blue: 0.12)
            ]
        )
    ]

    private var isChatBotHeader: Bool {
        stage == .question1_issueCategory || stage == .question2_orderIssue || stage == .question3_selectOrder
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Fixed Top Header (Chat Bot / Maggy Lee + Typing...)
                headerBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 14)

                // 2. Scrollable Chat Body
                ScrollViewReader { proxy in
                    ZStack(alignment: .bottomTrailing) {
                        ScrollView(showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 14) {
                                // Initial Welcome Bubble (shown on every stage)
                                botBubble(
                                    "Hello, Amanda! Welcome to Customer Care Service. We will be happy to help you. Please, provide us more details about your issue before we can start."
                                )
                                .padding(.top, 6)

                                if isChatBotHeader {
                                    startingQuestionSection
                                } else {
                                    ForEach(messages) { message in
                                        messageRow(message)
                                            .id(message.id)
                                    }

                                    if stage == .connectingAgent {
                                        connectingAgentIndicator
                                            .id("connecting")
                                    } else if stage == .agentTyping {
                                        agentTypingPill
                                            .id("typing")
                                    }
                                }

                                // Invisible anchor at the very bottom for scroll-to-bottom button
                                Color.clear
                                    .frame(height: 1)
                                    .id("chat_bottom_anchor")
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, isChatBotHeader ? 24 : 28)
                        }
                        .onChange(of: messages.count) { _, newCount in
                            if newCount >= 5 {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    showScrollToBottomButton = true
                                }
                            }
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo("chat_bottom_anchor", anchor: .bottom)
                            }
                        }

                        // 3. Floating "Go To The Bottom" Button (78 Chat Go To The Bottom.pdf)
                        if !isChatBotHeader && showScrollToBottomButton {
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.easeOut(duration: 0.28)) {
                                    proxy.scrollTo("chat_bottom_anchor", anchor: .bottom)
                                }
                            } label: {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 40, height: 40)
                                    .shadow(color: Color.black.opacity(0.10), radius: 6, x: 0, y: 2)
                                    .overlay(
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(brandBlue)
                                    )
                            }
                            .buttonStyle(.plain)
                            .padding(.trailing, 18)
                            .padding(.bottom, 14)
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                }

                // 4. Bottom Bar: Wizard "Next" (68–70) OR Message Composer (71–79)
                if isChatBotHeader {
                    wizardBottomBar
                } else {
                    messageComposerBar
                }
            }
            .blur(radius: (showRateServiceSheet || previewImage != nil) ? 4 : 0)

            // 5. Rate Our Service Bottom Sheet Overlay (80 Rate Our Service.pdf)
            if showRateServiceSheet {
                Color.white.opacity(0.65)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            showRateServiceSheet = false
                        }
                    }
                    .transition(.opacity)

                rateServiceBottomSheet
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // 6. Full-Screen Attached Photo Preview Overlay
            if let image = previewImage {
                ZStack(alignment: .topTrailing) {
                    Color.black.opacity(0.92)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                previewImage = nil
                            }
                        }

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .padding(16)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            previewImage = nil
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                    .padding(.top, 56)
                    .padding(.trailing, 20)
                }
                .transition(.opacity)
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .onAppear {
            if selectedOrder == nil {
                selectedOrder = supportOrders.first
            }
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    await MainActor.run {
                        handleAttachedPhoto(uiImage)
                    }
                } else {
                    await MainActor.run {
                        selectedPhotoItem = nil
                        triggerAlert(title: "Attachment Error", message: "Could not load the selected photo. Please try another image.")
                    }
                }
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - 1. Top Header Bar
    private var headerBar: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 48, height: 48)
                    .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)

                if isChatBotHeader {
                    Circle()
                        .fill(softBlue)
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "ellipsis.bubble.fill")
                                .font(.system(size: 18))
                                .foregroundColor(brandBlue)
                        )
                } else {
                    Group {
                        if UIImage(named: "agent_maggy") != nil {
                            Image("agent_maggy")
                                .resizable()
                                .scaledToFill()
                        } else {
                            ZStack {
                                Color(red: 0.96, green: 0.80, blue: 0.82)
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(isChatBotHeader ? "Chat Bot" : "Maggy Lee")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(brandBlue)

                Text("Customer Care Service")
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundColor(textPrimary)
            }

            Spacer()

            if isAgentTypingHeader || stage == .agentTyping {
                Text("Typing...")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(brandBlue)
            }
        }
    }

    // MARK: - 2A. Starting Question Sheet Content (68 / 69 / 70)
    @ViewBuilder
    private var startingQuestionSection: some View {
        switch stage {
        case .question1_issueCategory:
            Text("What's your issue?")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 10)

            VStack(spacing: 10) {
                ForEach(issueCategories, id: \.self) { option in
                    selectableOptionRow(
                        title: option,
                        isSelected: selectedCategory == option
                    ) {
                        selectedCategory = option
                    }
                }
            }

        case .question2_orderIssue:
            Text(selectedCategory)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 10)

            VStack(spacing: 10) {
                ForEach(orderSubIssues, id: \.self) { option in
                    selectableOptionRow(
                        title: option,
                        isSelected: selectedSubIssue == option
                    ) {
                        selectedSubIssue = option
                    }
                }
            }

        case .question3_selectOrder:
            Text("Select one of your orders")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.top, 10)

            VStack(spacing: 14) {
                ForEach(supportOrders) { order in
                    selectableOrderCard(order)
                }
            }

        default:
            EmptyView()
        }
    }

    private func selectableOptionRow(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isSelected ? brandBlue : Color.clear)
                        .frame(width: 22, height: 22)
                        .overlay(
                            Circle()
                                .stroke(isSelected ? brandBlue : brandBlue.opacity(0.45), lineWidth: 1.5)
                        )

                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }

                Text(title)
                    .font(.system(size: 14.5, weight: .medium))
                    .foregroundColor(isSelected ? brandBlue : textPrimary)

                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(isSelected ? softBlue : pillGray)
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(isSelected ? brandBlue : Color.clear, lineWidth: 1.2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func selectableOrderCard(_ order: SupportOrderOption) -> some View {
        let isSelected = selectedOrder?.id == order.id

        return HStack(spacing: 12) {
            orderCollageThumbnail(order, size: 78)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(order.orderNumber)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(textPrimary)

                    Spacer()

                    Text(order.itemCountLabel)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 8)
                        .frame(height: 22)
                        .background(pillGray)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }

                Text(order.deliveryType)
                    .font(.system(size: 12.5))
                    .foregroundColor(textSecondary)

                Spacer(minLength: 4)

                HStack {
                    HStack(spacing: 5) {
                        Text(order.status)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(textPrimary)

                        if order.isDelivered {
                            ZStack {
                                Circle()
                                    .fill(brandBlue)
                                    .frame(width: 18, height: 18)

                                Image(systemName: "checkmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }

                    Spacer()

                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        selectedOrder = order
                    } label: {
                        Text(isSelected ? "Selected" : "Select")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(isSelected ? .white : brandBlue)
                            .frame(width: 84, height: 30)
                            .background(isSelected ? brandBlue : Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(brandBlue, lineWidth: 1.2)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(height: 78)
        }
        .padding(10)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isSelected ? brandBlue : dividerColor, lineWidth: isSelected ? 1.5 : 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - 2B. Wizard Bottom Bar ("Next" + "X")
    private var wizardBottomBar: some View {
        HStack(spacing: 12) {
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                advanceWizardStage()
            } label: {
                Text("Next")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)

            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                if stage == .question1_issueCategory {
                    dismiss()
                } else {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        stage = stage == .question3_selectOrder ? .question2_orderIssue : .question1_issueCategory
                    }
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(textPrimary)
                    .frame(width: 44, height: 44)
                    .background(pillGray)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 30)
        .background(Color.white.ignoresSafeArea(edges: .bottom))
    }

    // MARK: - 2C. Live Chat Message Rows (71–79)
    @ViewBuilder
    private func messageRow(_ message: SupportChatMessagesss) -> some View {
        switch message.content {
        case .text(let text):
            if message.isFromUser {
                HStack {
                    Spacer(minLength: 48)
                    Text(text)
                        .font(.system(size: 14))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(pillGray)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            } else {
                botBubble(text)
            }

        case .image(let uiImage):
            HStack {
                if message.isFromUser {
                    Spacer(minLength: 60)
                }

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        previewImage = uiImage
                    }
                } label: {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 210, height: 180)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(message.isFromUser ? brandBlue.opacity(0.35) : dividerColor, lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.06), radius: 5, x: 0, y: 2)
                }
                .buttonStyle(.plain)

                if !message.isFromUser {
                    Spacer(minLength: 60)
                }
            }

        case .userSelectionPill(let title):
            HStack(spacing: 8) {
                Spacer(minLength: 40)

                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .stroke(Color.white, lineWidth: 1.5)
                            .frame(width: 20, height: 20)

                        Image(systemName: "checkmark")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Text(title)
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 14)
                .frame(height: 36)
                .background(brandBlue)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                if title == selectedCategory {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 34, height: 34)
                        .shadow(color: Color.black.opacity(0.08), radius: 3, x: 0, y: 1)
                        .overlay(
                            Group {
                                if UIImage(named: "jfy_1") != nil {
                                    Image("jfy_1")
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    Color(red: 0.98, green: 0.72, blue: 0.76)
                                }
                            }
                            .frame(width: 28, height: 28)
                            .clipShape(Circle())
                        )
                }
            }

        case .orderCard(let order):
            HStack(spacing: 12) {
                orderCollageThumbnail(order, size: 70)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(order.orderNumber)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(textPrimary)

                        Spacer()

                        Text(order.itemCountLabel)
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 8)
                            .frame(height: 22)
                            .background(pillGray)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    }

                    Text(order.deliveryType)
                        .font(.system(size: 12.5))
                        .foregroundColor(textSecondary)

                    Text(order.status)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(textPrimary)
                }
            }
            .padding(10)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(brandBlue, lineWidth: 1.2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

        case .voucherCard(let title, let validUntil, let subtitle):
            VStack(spacing: 0) {
                HStack {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(brandBlue)

                    Spacer()

                    Text(validUntil)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 10)
                        .frame(height: 22)
                        .background(blushPink)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 10)

                HStack(spacing: 0) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 14, height: 14)
                        .offset(x: -7)

                    Rectangle()
                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .foregroundColor(brandBlue.opacity(0.45))
                        .frame(height: 1)

                    Circle()
                        .fill(Color.white)
                        .frame(width: 14, height: 14)
                        .offset(x: 7)
                }

                VStack(spacing: 10) {
                    Text(subtitle)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(textPrimary)

                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        isVoucherCollected = true
                        onVoucherCollected?()
                        triggerAlert(title: "Voucher Collected", message: "15% off voucher has been saved to your account.")
                    } label: {
                        Text(isVoucherCollected ? "Collected" : "Collect")
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundColor(isVoucherCollected ? .white : brandBlue)
                            .frame(width: 118, height: 32)
                            .background(isVoucherCollected ? brandBlue : Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(brandBlue, lineWidth: 1.2)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 12)
            }
            .frame(maxWidth: 280)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(brandBlue, lineWidth: 1.2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    private func botBubble(_ text: String) -> some View {
        HStack {
            Text(text)
                .font(.system(size: 13.5))
                .foregroundColor(.white)
                .lineSpacing(3)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(brandBlue)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            Spacer(minLength: 42)
        }
    }

    private var connectingAgentIndicator: some View {
        HStack(spacing: 8) {
            ProgressView()
                .tint(brandBlue)
                .scaleEffect(0.85)

            Text("Connecting you with an agent")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(textSecondary)
        }
        .padding(.vertical, 8)
    }

    private var agentTypingPill: some View {
        Text("Typing...")
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(brandBlue)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(softBlue)
            .clipShape(Capsule())
    }

    // MARK: - 3. Message Composer Bar (71–79) with PhotosPicker
    private var messageComposerBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(dividerColor)
                .frame(height: 0.8)

            HStack(spacing: 12) {
                TextField("Message", text: $draftMessage)
                    .font(.system(size: 15))
                    .foregroundColor(textPrimary)
                    .submitLabel(.send)
                    .onSubmit { sendUserMessage() }

                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Image(systemName: "photo")
                        .font(.system(size: 20))
                        .foregroundColor(brandBlue)
                }
                .buttonStyle(.plain)

                Button {
                    sendUserMessage()
                } label: {
                    Image(systemName: draftMessage.trimmingCharacters(in: .whitespaces).isEmpty ? "text.bubble" : "paperplane.fill")
                        .font(.system(size: 19))
                        .foregroundColor(brandBlue)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 30)
            .background(softBlue.opacity(0.65))
        }
        .background(softBlue.opacity(0.65).ignoresSafeArea(edges: .bottom))
    }

    // MARK: - 4. Rate Our Service Bottom Sheet (80 Rate Our Service.pdf)
    private var rateServiceBottomSheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Rate Our Service")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(textPrimary)
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 16)

            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 48, height: 48)
                        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)

                    Group {
                        if UIImage(named: "agent_maggy") != nil {
                            Image("agent_maggy")
                                .resizable()
                                .scaledToFill()
                        } else {
                            ZStack {
                                Color(red: 0.96, green: 0.80, blue: 0.82)
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .frame(width: 42, height: 42)
                    .clipShape(Circle())
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Maggy Lee")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(brandBlue)

                    Text("Customer Care Service")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(textPrimary)
                }

                Spacer()
            }
            .padding(.horizontal, 20)

            HStack(spacing: 12) {
                ForEach(1...5, id: \.self) { star in
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        serviceRating = star
                    } label: {
                        Image(systemName: star <= serviceRating ? "star.fill" : "star")
                            .font(.system(size: 28, weight: .regular))
                            .foregroundColor(starYellow)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(softBlue.opacity(0.55))

                if serviceComment.isEmpty {
                    Text("Your comment")
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary.opacity(0.75))
                        .padding(.horizontal, 14)
                        .padding(.top, 12)
                }

                TextEditor(text: $serviceComment)
                    .font(.system(size: 14))
                    .foregroundColor(textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }
            .frame(height: 92)
            .padding(.horizontal, 20)
            .padding(.top, 18)

            HStack(spacing: 12) {
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.22)) {
                        showRateServiceSheet = false
                    }
                    triggerAlert(
                        title: "Thank You!",
                        message: "Your \(max(serviceRating, 5))-star rating for Maggy Lee has been submitted."
                    )
                } label: {
                    Text("Next")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(brandBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.22)) {
                        showRateServiceSheet = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(textPrimary)
                        .frame(width: 44, height: 44)
                        .background(pillGray)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 34)
        }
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

    // MARK: - Collage Thumbnail Helper
    private func orderCollageThumbnail(_ order: SupportOrderOption, size: CGFloat) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                miniTile(order.imageNames[safe: 0] ?? "", fallback: order.fallbackColors[safe: 0] ?? softBlue)
                miniTile(order.imageNames[safe: 1] ?? "", fallback: order.fallbackColors[safe: 1] ?? softBlue)
            }
            HStack(spacing: 2) {
                miniTile(order.imageNames[safe: 2] ?? "", fallback: order.fallbackColors[safe: 2] ?? softBlue)
                miniTile(order.imageNames[safe: 3] ?? "", fallback: order.fallbackColors[safe: 3] ?? softBlue)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .padding(3)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
    }

    private func miniTile(_ imageName: String, fallback: Color) -> some View {
        Rectangle()
            .fill(fallback)
            .overlay(alignment: .top) {
                if !imageName.isEmpty, UIImage(named: imageName) != nil {
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
    }

    // MARK: - Handle Attached Photo
    private func handleAttachedPhoto(_ uiImage: UIImage) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        selectedPhotoItem = nil

        withAnimation(.easeOut(duration: 0.22)) {
            messages.append(
                SupportChatMessagesss(isFromUser: true, content: .image(uiImage))
            )
        }

        // Optional quick agent acknowledgment when in live chat
        if stage == .liveChat {
            isAgentTypingHeader = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                isAgentTypingHeader = false
                withAnimation(.easeOut(duration: 0.25)) {
                    messages.append(
                        SupportChatMessagesss(
                            isFromUser: false,
                            content: .text("Thanks for sharing the photo! I've attached it to your support ticket.")
                        )
                    )
                }
            }
        }
    }

    // MARK: - Flow Progression Logic (68 -> 69 -> 70 -> 71 -> 72 -> 73..80)
    private func advanceWizardStage() {
        withAnimation(.easeInOut(duration: 0.22)) {
            switch stage {
            case .question1_issueCategory:
                stage = .question2_orderIssue

            case .question2_orderIssue:
                stage = .question3_selectOrder

            case .question3_selectOrder:
                let order = selectedOrder ?? supportOrders[0]
                messages = [
                    SupportChatMessagesss(isFromUser: true, content: .userSelectionPill(selectedCategory)),
                    SupportChatMessagesss(isFromUser: true, content: .userSelectionPill(selectedSubIssue)),
                    SupportChatMessagesss(isFromUser: true, content: .orderCard(order))
                ]
                stage = .connectingAgent

                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        stage = .agentTyping
                    }
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        stage = .liveChat
                        messages.append(
                            SupportChatMessagesss(
                                isFromUser: false,
                                content: .text("Hello, Amanda! I'm Maggy, your personal assistant from Customer Care Service. Let me go through your order and check its current status. Wait a moment please.")
                            )
                        )
                        conversationStep = 1
                    }
                }

            default:
                break
            }
        }
    }

    private func sendUserMessage() {
        let trimmed = draftMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        let messageText: String

        if !trimmed.isEmpty {
            messageText = trimmed
        } else {
            switch conversationStep {
            case 1: messageText = "Hello, Maggy! Sure!"
            case 2: messageText = "Wow! Thanks a lot, Maggy!"
            default: messageText = "Nope, all good"
            }
        }

        draftMessage = ""
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        withAnimation(.easeOut(duration: 0.2)) {
            messages.append(SupportChatMessagesss(isFromUser: true, content: .text(messageText)))
        }

        if conversationStep == 1 {
            conversationStep = 2
            isAgentTypingHeader = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                isAgentTypingHeader = false
                withAnimation(.easeOut(duration: 0.25)) {
                    messages.append(
                        SupportChatMessagesss(
                            isFromUser: false,
                            content: .text("Thank you for waiting Amanda! I just checked your order status and seems like there was a problem on our end. We are really sorry about that. You will receive your parcel within 2 days.")
                        )
                    )
                    messages.append(
                        SupportChatMessagesss(
                            isFromUser: false,
                            content: .text("We would like to give you a small gift. 15% off for your next purchase.")
                        )
                    )
                    messages.append(
                        SupportChatMessagesss(
                            isFromUser: false,
                            content: .voucherCard(
                                title: "Voucher",
                                validUntil: "Valid Until 6.20.20",
                                subtitle: "15% off your next purchase"
                            )
                        )
                    )
                }
            }
        } else if conversationStep == 2 {
            conversationStep = 3
            isAgentTypingHeader = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                isAgentTypingHeader = false
                withAnimation(.easeOut(duration: 0.25)) {
                    messages.append(
                        SupportChatMessagesss(
                            isFromUser: false,
                            content: .text("Is there anything else I can help you with?")
                        )
                    )
                }
            }
        } else if conversationStep == 3 {
            conversationStep = 4
            isAgentTypingHeader = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                isAgentTypingHeader = false
                withAnimation(.easeOut(duration: 0.25)) {
                    messages.append(
                        SupportChatMessagesss(
                            isFromUser: false,
                            content: .text("Great! Have a nice day! Was happy to help you.")
                        )
                    )
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                        showRateServiceSheet = true
                    }
                }
            }
        }
    }

    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Safe Collection Subscript
private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ShoppeCustomerSupportView()
    }
}
