//
//  ShoppeSearchView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Model
struct ShoppeDiscoverProduct: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let price: String
    let fallbackColor: Color
}

// MARK: - Main View
struct ShoppeSearchView: View {
    // Optional navigation callbacks
    var onCameraSearchTap: (() -> Void)? = nil
    var onSearchSubmit: ((String) -> Void)? = nil
    var onProductTap: ((ShoppeDiscoverProduct) -> Void)? = nil

    // Interactive State
    @State private var searchText: String = ""
    @State private var searchHistory: [String] = [
        "Socks", "Red Dress", "Sunglasses", "Mustard Pants", "80-s Skirt"
    ]
    @State private var recommendations: [String] = [
        "Skirt", "Accessories", "Black T-Shirt", "Jeans", "White Shoes"
    ]
    @State private var selectedBottomTab: BottomTab = .home

    // Alert State
    @State private var showAlert: Bool = false
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @FocusState private var isSearchFocused: Bool

    enum BottomTab {
        case home, wishlist, orders, cart, profile
    }

    // Exact Palette matched to 28 Search.pdf & Shoppe design system
    private let brandBlue = Color(red: 0.00, green: 0.30, blue: 1.00)     // #004CFF
    private let searchBg = Color(red: 0.97, green: 0.97, blue: 0.97)      // #F7F7F7
    private let chipBg = Color(red: 0.96, green: 0.96, blue: 0.97)        // #F5F5F7
    private let trashRed = Color(red: 0.95, green: 0.56, blue: 0.60)      // #F28F99
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let dividerColor = Color(red: 0.92, green: 0.92, blue: 0.94)

    // Discover Products matched to 28 Search.pdf
    private let discoverProducts: [ShoppeDiscoverProduct] = [
        ShoppeDiscoverProduct(
            imageName: "jfy_1",
            title: "Lorem ipsum dolor sit\namet consectetur.",
            price: "$125,00",
            fallbackColor: Color(red: 0.72, green: 0.16, blue: 0.28)
        ),
        ShoppeDiscoverProduct(
            imageName: "jfy_2",
            title: "Lorem ipsum dolor sit\namet consectetur.",
            price: "$32,00",
            fallbackColor: Color(red: 0.90, green: 0.90, blue: 0.92)
        ),
        ShoppeDiscoverProduct(
            imageName: "jfy_3",
            title: "Lorem ipsum dolor sit\namet consectetur.",
            price: "$21,00",
            fallbackColor: Color(red: 0.96, green: 0.88, blue: 0.78)
        )
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
                .onTapGesture {
                    isSearchFocused = false
                }

            VStack(spacing: 0) {
                // 1. Top Search Header ("Search" + Pill Field + Camera Icon)
                topSearchBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 14)

                // 2. Main Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Search History Section
                        if !searchHistory.isEmpty {
                            HStack {
                                Text("Search history")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(textPrimary)

                                Spacer()

                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        searchHistory.removeAll()
                                    }
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(Color(red: 0.99, green: 0.94, blue: 0.95))
                                            .frame(width: 34, height: 34)

                                        Image(systemName: "trash")
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundColor(trashRed)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 10)

                            chipFlowLayout(items: searchHistory) { term in
                                applySearchTerm(term)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                        }

                        // Recommendations Section
                        Text("Recommendations")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, searchHistory.isEmpty ? 12 : 28)

                        chipFlowLayout(items: recommendations) { term in
                            applySearchTerm(term)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)

                        // Discover Section
                        Text("Discover")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.top, 30)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(discoverProducts) { item in
                                    discoverCard(item)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 14)
                            .padding(.bottom, 108)
                        }
                    }
                }
            }

            // 3. Fixed Bottom Navigation Bar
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

    // MARK: - 1. Top Search Bar ("Search" + Pill Field + Camera Icon)
    private var topSearchBar: some View {
        HStack(spacing: 14) {
            Text("Search")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(textPrimary)

            HStack(spacing: 8) {
                TextField("Search", text: $searchText)
                    .font(.system(size: 16))
                    .foregroundColor(textPrimary)
                    .focused($isSearchFocused)
                    .submitLabel(.search)
                    .onSubmit {
                        submitSearch()
                    }

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 15))
                            .foregroundColor(textPrimary.opacity(0.35))
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if let onCameraSearchTap {
                        onCameraSearchTap()
                    } else {
                        triggerAlert(title: "Visual Search", message: "Open camera to search by photo.")
                    }
                } label: {
                    Image(systemName: "camera")
                        .font(.system(size: 18))
                        .foregroundColor(brandBlue)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(searchBg)
            .clipShape(Capsule())
        }
    }

    // MARK: - Wrapping Chip Layout (For Search History & Recommendations)
    private func chipFlowLayout(items: [String], onTap: @escaping (String) -> Void) -> some View {
        FlowChipsLayout(horizontalSpacing: 8, verticalSpacing: 10) {
            ForEach(items, id: \.self) { term in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onTap(term)
                } label: {
                    Text(term)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(textPrimary)
                        .padding(.horizontal, 16)
                        .frame(height: 36)
                        .background(chipBg)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Discover Product Card (Locked Equal Square Height)
    private func discoverCard(_ item: ShoppeDiscoverProduct) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let onProductTap {
                onProductTap(item)
            } else {
                triggerAlert(title: item.price, message: item.title)
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(item.fallbackColor)
                    .frame(width: 136, height: 136)
                    .overlay(alignment: .top) {
                        if UIImage(named: item.imageName) != nil {
                            Image(item.imageName)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "bag.fill")
                                .font(.system(size: 32, weight: .light))
                                .foregroundColor(.white.opacity(0.65))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .padding(4)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)

                Text(item.title)
                    .font(.system(size: 11.5))
                    .foregroundColor(textPrimary)
                    .lineLimit(2)
                    .frame(width: 140, alignment: .leading)

                Text(item.price)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(textPrimary)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Search Actions
    private func applySearchTerm(_ term: String) {
        searchText = term
        isSearchFocused = false
        if !searchHistory.contains(term) {
            searchHistory.insert(term, at: 0)
        }
        if let onSearchSubmit {
            onSearchSubmit(term)
        } else {
            triggerAlert(title: "Search", message: "Showing results for \"\(term)\".")
        }
    }

    private func submitSearch() {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        applySearchTerm(trimmed)
    }

    // MARK: - 3. Bottom Tab Bar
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
            .background(Color.white)
        }
        .ignoresSafeArea(edges: .bottom)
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

// MARK: - Custom Wrapping Layout for Tag Chips (iOS 16+)
private struct FlowChipsLayout: Layout {
    var horizontalSpacing: CGFloat = 8
    var verticalSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += lineHeight + verticalSpacing
                lineHeight = 0
            }
            currentX += size.width + horizontalSpacing
            lineHeight = max(lineHeight, size.height)
        }

        return CGSize(width: maxWidth, height: currentY + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX, currentX > bounds.minX {
                currentX = bounds.minX
                currentY += lineHeight + verticalSpacing
                lineHeight = 0
            }
            subview.place(
                at: CGPoint(x: currentX, y: currentY),
                proposal: ProposedViewSize(size)
            )
            currentX += size.width + horizontalSpacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ShoppeSearchView()
    }
}
