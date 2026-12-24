//
//  ShoppeMyActivityView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Models
struct ActivityCategoryItem: Identifiable {
    let id = UUID()
    let name: String
    let amount: Double
    let color: Color

    var formattedAmount: String {
        String(format: "$%.2f", amount).replacingOccurrences(of: ".", with: ",")
    }
}

struct MonthlyActivityData: Identifiable {
    let id = UUID()
    let monthName: String
    let categories: [ActivityCategoryItem]
    let orderedCount: Int
    let receivedCount: Int
    let toReceiveCount: Int

    var totalAmount: Double {
        categories.reduce(0) { $0 + $1.amount }
    }

    var formattedTotal: String {
        String(format: "$%.2f", totalAmount).replacingOccurrences(of: ".", with: ",")
    }
}

// MARK: - Main View
struct ShoppeMyActivityView: View {
    // Optional navigation callbacks
    var onVoucherTap: (() -> Void)? = nil
    var onNotificationsTap: (() -> Void)? = nil
    var onSettingsTap: (() -> Void)? = nil
    var onOrderHistoryTap: (() -> Void)? = nil

    // Interactive State
    @State private var selectedMonthIndex: Int = 3 // April
    @State private var selectedCategoryId: UUID? = nil
    @State private var hasUnreadNotification: Bool = true
    @State private var selectedBottomTab: BottomTab = .profile

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 64 My Activity.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let softBlue = Color(red: 0.90, green: 0.93, blue: 1.00)      // #E5EDFF
    private let pillGray = Color(red: 0.96, green: 0.96, blue: 0.98)      // #F5F5FA
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Chart Category Colors matched to screenshot
        private let clothingBlue = Color(red: 0.00, green: 0.27, blue: 0.90)  // #0045E6
        private let lingerieGreen = Color(red: 0.56, green: 0.87, blue: 0.17) // #8FDE2B
        private let shoesOrange = Color(red: 1.00, green: 0.49, blue: 0.00)   // #FF7D00
        private let bagsPink = Color(red: 0.94, green: 0.34, blue: 0.47)      // #F05778

        // Sample Monthly Data (April matches screenshot colors & values exactly)
        private let monthlyRecords: [MonthlyActivityData] = [
            MonthlyActivityData(
                monthName: "January",
                categories: [
                    ActivityCategoryItem(name: "Clothing", amount: 120.00, color: Color(red: 0.00, green: 0.27, blue: 0.90)),
                    ActivityCategoryItem(name: "Lingerie", amount: 64.00, color: Color(red: 0.56, green: 0.87, blue: 0.17)),
                    ActivityCategoryItem(name: "Shoes", amount: 55.00, color: Color(red: 1.00, green: 0.49, blue: 0.00)),
                    ActivityCategoryItem(name: "Bags", amount: 30.00, color: Color(red: 0.94, green: 0.34, blue: 0.47))
                ],
                orderedCount: 8, receivedCount: 6, toReceiveCount: 2
            ),
            MonthlyActivityData(
                monthName: "February",
                categories: [
                    ActivityCategoryItem(name: "Clothing", amount: 145.00, color: Color(red: 0.00, green: 0.27, blue: 0.90)),
                    ActivityCategoryItem(name: "Lingerie", amount: 72.00, color: Color(red: 0.56, green: 0.87, blue: 0.17)),
                    ActivityCategoryItem(name: "Shoes", amount: 40.00, color: Color(red: 1.00, green: 0.49, blue: 0.00)),
                    ActivityCategoryItem(name: "Bags", amount: 28.00, color: Color(red: 0.94, green: 0.34, blue: 0.47))
                ],
                orderedCount: 10, receivedCount: 8, toReceiveCount: 2
            ),
            MonthlyActivityData(
                monthName: "March",
                categories: [
                    ActivityCategoryItem(name: "Clothing", amount: 162.00, color: Color(red: 0.00, green: 0.27, blue: 0.90)),
                    ActivityCategoryItem(name: "Lingerie", amount: 85.00, color: Color(red: 0.56, green: 0.87, blue: 0.17)),
                    ActivityCategoryItem(name: "Shoes", amount: 38.00, color: Color(red: 1.00, green: 0.49, blue: 0.00)),
                    ActivityCategoryItem(name: "Bags", amount: 35.00, color: Color(red: 0.94, green: 0.34, blue: 0.47))
                ],
                orderedCount: 11, receivedCount: 9, toReceiveCount: 2
            ),
            MonthlyActivityData(
                monthName: "April",
                categories: [
                    ActivityCategoryItem(name: "Clothing", amount: 183.00, color: Color(red: 0.00, green: 0.27, blue: 0.90)),
                    ActivityCategoryItem(name: "Lingerie", amount: 92.00, color: Color(red: 0.56, green: 0.87, blue: 0.17)),
                    ActivityCategoryItem(name: "Shoes", amount: 47.00, color: Color(red: 1.00, green: 0.49, blue: 0.00)),
                    ActivityCategoryItem(name: "Bags", amount: 43.00, color: Color(red: 0.94, green: 0.34, blue: 0.47))
                ],
                orderedCount: 12, receivedCount: 7, toReceiveCount: 5
            )
        ]

    private var currentMonth: MonthlyActivityData {
        monthlyRecords[selectedMonthIndex]
    }

    private var centerTitleText: String {
        if let selectedId = selectedCategoryId,
           let item = currentMonth.categories.first(where: { $0.id == selectedId }) {
            return item.name
        }
        return "Total"
    }

    private var centerAmountText: String {
        if let selectedId = selectedCategoryId,
           let item = currentMonth.categories.first(where: { $0.id == selectedId }) {
            return item.formattedAmount
        }
        return currentMonth.formattedTotal
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Fixed Top Header (Avatar + "My Activity" + 3 Action Icon Buttons)
                headerBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 16)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // 2. Month Selector (< April >)
                        monthSelectorBar
                            .padding(.horizontal, 20)
                            .padding(.top, 4)

                        // 3. Interactive Donut Ring Chart
                        donutChartSection
                            .padding(.top, 26)

                        // 4. Category Pills (Clothing, Lingerie, Shoes, Bags)
                        categoryPillsSection
                            .padding(.horizontal, 24)
                            .padding(.top, 26)

                        // 5. Three Circular Stat Counters (12 Ordered / 7 Recieved / 5 To Recieve)
                        statsRow
                            .padding(.horizontal, 24)
                            .padding(.top, 30)

                        // 6. Order History Button
                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            if let onOrderHistoryTap {
                                onOrderHistoryTap()
                            } else {
                                triggerAlert(
                                    title: "Order History",
                                    message: "Showing \(currentMonth.orderedCount) orders for \(currentMonth.monthName)."
                                )
                            }
                        } label: {
                            Text("Order History")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 46)
                                .background(brandBlue)
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
                        .padding(.top, 30)
                        .padding(.bottom, 112)
                    }
                }
            }

            // 7. Fixed Bottom Navigation Bar
            bottomTabBar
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
            // Circular Profile Avatar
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

            Text("My Activity")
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
                        triggerAlert(title: "Settings", message: "Opening activity settings.")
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

    // MARK: - 2. Month Selector Bar (< April >)
    private var monthSelectorBar: some View {
        HStack {
            // Left Chevron
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.easeInOut(duration: 0.22)) {
                    selectedCategoryId = nil
                    selectedMonthIndex = (selectedMonthIndex - 1 + monthlyRecords.count) % monthlyRecords.count
                }
            } label: {
                Circle()
                    .fill(softBlue)
                    .frame(width: 34, height: 34)
                    .overlay(
                        Image(systemName: "chevron.left")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(brandBlue)
                    )
            }
            .buttonStyle(.plain)

            Spacer()

            // Month Pill
            Text(currentMonth.monthName)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(brandBlue)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(pillGray)
                .clipShape(Capsule())
                .padding(.horizontal, 14)

            Spacer()

            // Right Chevron
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.easeInOut(duration: 0.22)) {
                    selectedCategoryId = nil
                    selectedMonthIndex = (selectedMonthIndex + 1) % monthlyRecords.count
                }
            } label: {
                Circle()
                    .fill(softBlue)
                    .frame(width: 34, height: 34)
                    .overlay(
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(brandBlue)
                    )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - 3. Interactive Donut Ring Chart
    private var donutChartSection: some View {
        let total = max(currentMonth.totalAmount, 0.01)
        let segments = computeChartSegments(categories: currentMonth.categories, total: total)

        return ZStack {
            // Outer white soft-shadow ring
            Circle()
                .fill(Color.white)
                .frame(width: 224, height: 224)
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)

            // Donut Segments
            ZStack {
                ForEach(segments) { segment in
                    let isSelected = selectedCategoryId == segment.item.id
                    let isDimmed = selectedCategoryId != nil && !isSelected

                    Circle()
                        .trim(from: segment.start, to: segment.end)
                        .stroke(
                            segment.item.color,
                            style: StrokeStyle(
                                lineWidth: isSelected ? 22 : 18,
                                lineCap: .butt
                            )
                        )
                        .rotationEffect(.degrees(-90))
                        .opacity(isDimmed ? 0.3 : 1.0)
                        .onTapGesture {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedCategoryId = isSelected ? nil : segment.item.id
                            }
                        }
                }
            }
            .frame(width: 184, height: 184)

            // Inner white center circle with soft shadow
            Circle()
                .fill(Color.white)
                .frame(width: 136, height: 136)
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)

            // Center Label ("Total" / "$365,00")
            VStack(spacing: 4) {
                Text(centerTitleText)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(textPrimary)

                Text(centerAmountText)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(textPrimary)
                    .monospacedDigit()
            }
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedCategoryId = nil
                }
            }
        }
        .frame(height: 230)
    }

    private struct ChartSegment: Identifiable {
        let id: UUID
        let item: ActivityCategoryItem
        let start: CGFloat
        let end: CGFloat
    }

    private func computeChartSegments(categories: [ActivityCategoryItem], total: Double) -> [ChartSegment] {
        var currentStart: CGFloat = 0.0
        var result: [ChartSegment] = []

        for item in categories {
            let fraction = CGFloat(item.amount / total)
            let end = currentStart + fraction
            result.append(ChartSegment(id: item.id, item: item, start: currentStart, end: end))
            currentStart = end
        }
        return result
    }

    // MARK: - 4. Category Pills (2-row layout matching 64 My Activity.pdf)
    private var categoryPillsSection: some View {
        let items = currentMonth.categories

        return VStack(spacing: 10) {
            if items.count >= 2 {
                HStack(spacing: 10) {
                    categoryPill(items[0])
                    categoryPill(items[1])
                }
            }

            if items.count >= 4 {
                HStack(spacing: 10) {
                    categoryPill(items[2])
                    categoryPill(items[3])
                }
            }
        }
    }

    private func categoryPill(_ item: ActivityCategoryItem) -> some View {
        let isSelected = selectedCategoryId == item.id

        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedCategoryId = isSelected ? nil : item.id
            }
        } label: {
            Text("\(item.name) \(item.formattedAmount)")
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .frame(height: 34)
                .background(item.color)
                .clipShape(Capsule())
                .scaleEffect(isSelected ? 1.05 : 1.0)
                .opacity(selectedCategoryId != nil && !isSelected ? 0.45 : 1.0)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 5. Circular Stat Counters (12 Ordered / 7 Recieved / 5 To Recieve)
    private var statsRow: some View {
        HStack {
            statCircle(count: currentMonth.orderedCount, label: "Ordered")
            Spacer()
            statCircle(count: currentMonth.receivedCount, label: "Recieved")
            Spacer()
            statCircle(count: currentMonth.toReceiveCount, label: "To Recieve")
        }
    }

    private func statCircle(count: Int, label: String) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 68, height: 68)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)

                Circle()
                    .fill(brandBlue)
                    .frame(width: 52, height: 52)

                Text("\(count)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .monospacedDigit()
            }

            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(textPrimary)
        }
    }

    // MARK: - 6. Bottom Tab Bar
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
        ShoppeMyActivityView()
    }
}
