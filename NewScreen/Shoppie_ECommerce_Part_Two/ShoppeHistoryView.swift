//
//  ShoppeHistoryView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Model
struct ShoppeHistoryItem: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let orderNumber: String
    let dateLabel: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeHistoryView: View {
    // Optional navigation callbacks
    var onVoucherTap: (() -> Void)? = nil
    var onNotificationsTap: (() -> Void)? = nil
    var onSettingsTap: (() -> Void)? = nil
    var onReviewTap: ((ShoppeHistoryItem) -> Void)? = nil
    
    // Interactive State
    @State private var hasUnreadNotification: Bool = true
    @State private var selectedBottomTab: BottomTab = .profile
    @State private var reviewedItemIds: Set<UUID> = []
    
    // Review Bottom Sheet State (66 Review.pdf)
    @State private var showReviewSheet: Bool = false
    @State private var selectedItemForReview: ShoppeHistoryItem? = nil
    @State private var selectedRating: Int = 0
    @State private var reviewComment: String = ""
    
    // Review Done Dialog State (67 Review Done.pdf)
    @State private var showReviewDoneDialog: Bool = false
    @State private var submittedRating: Int = 5
    
    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    
    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }
    
    // Exact Palette matched to 65 History.pdf, 66 Review.pdf & 67 Review Done.pdf
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let pillGray = Color(red: 0.96, green: 0.96, blue: 0.98)      // #F5F5FA
    private let starYellow = Color(red: 1.00, green: 0.72, blue: 0.00)    // #FFB800
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.35, green: 0.35, blue: 0.38)
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)
    
    // Sample History Items matched to 65 History.pdf
    private let historyItems: [ShoppeHistoryItem] = [
        ShoppeHistoryItem(
            imageName: "pop_2",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            orderNumber: "Order #92287157",
            dateLabel: "April,06",
            fallbackColor: Color(red: 0.98, green: 0.62, blue: 0.10)
        ),
        ShoppeHistoryItem(
            imageName: "pop_1",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            orderNumber: "Order #92287157",
            dateLabel: "April,06",
            fallbackColor: Color(red: 0.98, green: 0.72, blue: 0.76)
        ),
        ShoppeHistoryItem(
            imageName: "cart_item_2",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            orderNumber: "Order #92287157",
            dateLabel: "April,06",
            fallbackColor: Color(red: 0.95, green: 0.78, blue: 0.18)
        ),
        ShoppeHistoryItem(
            imageName: "jfy_2",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            orderNumber: "Order #92287157",
            dateLabel: "April,06",
            fallbackColor: Color(red: 0.92, green: 0.92, blue: 0.94)
        ),
        ShoppeHistoryItem(
            imageName: "jfy_5",
            title: "Lorem ipsum dolor sit amet\nconsectetur.",
            orderNumber: "Order #92287157",
            dateLabel: "April,06",
            fallbackColor: Color(red: 0.85, green: 0.86, blue: 0.88)
        )
    ]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // 1. Fixed Top Header (Avatar + "History" + 3 Action Icon Buttons)
                headerBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 16)
                
                // 2. Scrollable History List
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 18) {
                        ForEach(historyItems) { item in
                            historyRow(item)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 6)
                    .padding(.bottom, 108)
                }
            }
            .blur(radius: (showReviewSheet || showReviewDoneDialog) ? 4 : 0)
            
            // 3. Fixed Bottom Navigation Bar
            bottomTabBar
                .blur(radius: (showReviewSheet || showReviewDoneDialog) ? 4 : 0)
            
            // 4. Review Bottom Sheet Overlay (66 Review.pdf)
            if showReviewSheet, let item = selectedItemForReview {
                Color.white.opacity(0.65)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            showReviewSheet = false
                        }
                    }
                    .transition(.opacity)
                
                reviewBottomSheet(for: item)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            
            // 5. Review Done Centered Dialog Overlay (67 Review Done.pdf)
            if showReviewDoneDialog {
                Color.white.opacity(0.65)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showReviewDoneDialog = false
                        }
                    }
                    .transition(.opacity)
                
                reviewDoneDialog
                    .transition(.scale(scale: 0.92).combined(with: .opacity))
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
    
    // MARK: - 1. Top Header Bar
    private var headerBar: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 48, height: 48)
                    .shadow(color: Color.black.opacity(0.10), radius: 5, x: 0, y: 2)
                
                Group {
                    if UIImage(named: "jfy_1") != nil {
                        Image("jfy_1")
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color(red: 0.98, green: 0.72, blue: 0.76)
                            Image(systemName: "person.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                        }
                    }
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
            }
            
            Text("History")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(textPrimary)
            
            Spacer()
            
            HStack(spacing: 10) {
                headerIconButton(systemName: "ticket") {
                    if let onVoucherTap {
                        onVoucherTap()
                    } else {
                        triggerAlert(title: "Vouchers", message: "Opening your available vouchers.")
                    }
                }
                
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    hasUnreadNotification = false
                    if let onNotificationsTap {
                        onNotificationsTap()
                    } else {
                        triggerAlert(title: "Notifications", message: "All notifications marked as read.")
                    }
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Circle()
                            .fill(softBlue)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Image(systemName: "line.3.horizontal.decrease")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(brandBlue)
                            )
                        
                        if hasUnreadNotification {
                            Circle()
                                .fill(brandBlue)
                                .frame(width: 9, height: 9)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: 1.5)
                                )
                                .offset(x: 1, y: -1)
                        }
                    }
                }
                .buttonStyle(.plain)
                
                headerIconButton(systemName: "gearshape") {
                    if let onSettingsTap {
                        onSettingsTap()
                    } else {
                        triggerAlert(title: "Settings", message: "Opening history settings.")
                    }
                }
            }
        }
    }
    
    private func headerIconButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            Circle()
                .fill(softBlue)
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: systemName)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(brandBlue)
                )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 2. History Row
    private func historyRow(_ item: ShoppeHistoryItem) -> some View {
        let isReviewed = reviewedItemIds.contains(item.id)
        
        return HStack(alignment: .center, spacing: 14) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(item.fallbackColor)
                .frame(width: 108, height: 92)
                .overlay(alignment: .top) {
                    if UIImage(named: item.imageName) != nil {
                        Image(item.imageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 26, weight: .light))
                            .foregroundColor(.white.opacity(0.75))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .padding(4)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 2)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.system(size: 12.5))
                    .foregroundColor(textPrimary)
                    .lineLimit(2)
                
                Text(item.orderNumber)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer(minLength: 4)
                
                HStack(spacing: 10) {
                    Text(item.dateLabel)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 14)
                        .frame(height: 30)
                        .background(pillGray)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    
                    Spacer()
                    
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        if let onReviewTap {
                            onReviewTap(item)
                        } else {
                            selectedItemForReview = item
                            selectedRating = 0
                            reviewComment = ""
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                                showReviewSheet = true
                            }
                        }
                    } label: {
                        Text(isReviewed ? "Reviewed" : "Review")
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundColor(isReviewed ? brandBlue : .white)
                            .frame(width: 96, height: 30)
                            .background(isReviewed ? softBlue : brandBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(height: 92)
        }
    }
    
    // MARK: - 3. Review Bottom Sheet (66 Review.pdf)
    private func reviewBottomSheet(for item: ShoppeHistoryItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Review")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)
                
                Spacer()
                
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        showReviewSheet = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(textSecondary)
                        .frame(width: 28, height: 28)
                        .background(pillGray)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 16)
            
            // Product Summary Row (Circular Avatar + Title + Order #)
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 48, height: 48)
                        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                    
                    Group {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            ZStack {
                                item.fallbackColor
                                Image(systemName: "bag.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                    }
                    .frame(width: 42, height: 42)
                    .clipShape(Circle())
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title.replacingOccurrences(of: "\n", with: " "))
                        .font(.system(size: 12.5))
                        .foregroundColor(textPrimary)
                        .lineLimit(1)
                    
                    Text(item.orderNumber)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(textPrimary)
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            // Interactive 5-Star Rating Row
            HStack(spacing: 12) {
                ForEach(1...5, id: \.self) { star in
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        selectedRating = star
                    } label: {
                        Image(systemName: star <= selectedRating ? "star.fill" : "star")
                            .font(.system(size: 26, weight: .regular))
                            .foregroundColor(starYellow)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            // Comment Box
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(softBlue.opacity(0.55))
                
                if reviewComment.isEmpty {
                    Text("Your comment")
                        .font(.system(size: 14))
                        .foregroundColor(textSecondary.opacity(0.75))
                        .padding(.horizontal, 14)
                        .padding(.top, 12)
                }
                
                TextEditor(text: $reviewComment)
                    .font(.system(size: 14))
                    .foregroundColor(textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }
            .frame(height: 92)
            .padding(.horizontal, 20)
            .padding(.top, 18)
            
            // "Say it!" Submit Button
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                submittedRating = max(selectedRating, 5)
                reviewedItemIds.insert(item.id)
                withAnimation(.easeInOut(duration: 0.2)) {
                    showReviewSheet = false
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        showReviewDoneDialog = true
                    }
                }
            } label: {
                Text("Say it!")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(brandBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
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
    
    // MARK: - 4. Review Done Centered Dialog (67 Review Done.pdf)
    private var reviewDoneDialog: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                Text("Done!")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)
                    .padding(.top, 56)
                
                Text("Thank you for your review")
                    .font(.system(size: 13.5))
                    .foregroundColor(textSecondary)
                    .padding(.top, 6)
                
                HStack(spacing: 10) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= submittedRating ? "star.fill" : "star")
                            .font(.system(size: 22))
                            .foregroundColor(starYellow)
                    }
                }
                .padding(.top, 14)
                .padding(.bottom, 26)
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: Color.black.opacity(0.12), radius: 14, x: 0, y: 6)
            .padding(.top, 38)
            
            // Floating Royal-Blue Checkmark Badge
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 76, height: 76)
                    .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
                
                Circle()
                    .fill(brandBlue)
                    .frame(width: 54, height: 54)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    )
            }
        }
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
    
    // MARK: - 5. Bottom Tab Bar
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
    
    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ShoppeHistoryView()
    }
}
