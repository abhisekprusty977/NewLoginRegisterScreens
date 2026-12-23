//
//  FoodgoHomeView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 23/12/26.
//

import SwiftUI

struct FoodItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let rating: String
    let category: String
    let imageName: String
    var isFavorite: Bool = false
}

struct FoodgoHomeView: View {
    // Design System Colors (Foodgo signature palette)
    private let brandRed = Color(red: 0.94, green: 0.16, blue: 0.22)     // #EF2A39
    private let darkCharcoal = Color(red: 0.24, green: 0.18, blue: 0.18) // #3C2F2F
    private let textMuted = Color(red: 0.42, green: 0.42, blue: 0.42)
    private let chipInactiveBg = Color(red: 0.95, green: 0.96, blue: 0.96)
    private let starOrange = Color(red: 1.00, green: 0.59, blue: 0.20)
    
    // State
    @State private var searchText: String = ""
    @State private var selectedCategory: String = "All"
    @State private var selectedTab: Tab = .home
    @State private var showFilterSheet: Bool = false
    @State private var showAddAlert: Bool = false
    @State private var selectedFood: FoodItem? = nil
    
    @State private var foods: [FoodItem] = [
        FoodItem(
            title: "Cheeseburger",
            subtitle: "Wendy's Burger",
            rating: "4.9",
            category: "Classic",
            imageName: "four"
        ),
        FoodItem(
            title: "Hamburger",
            subtitle: "Veggie Burger",
            rating: "4.8",
            category: "Sliders",
            imageName: "three"
        ),
        FoodItem(
            title: "Hamburger",
            subtitle: "Chicken Burger",
            rating: "4.6",
            category: "Combos",
            imageName: "one"
        ),
        FoodItem(
            title: "Hamburger",
            subtitle: "Fried Chicken Burger",
            rating: "4.5",
            category: "Classic",
            imageName: "four"
        )
    ]
    
    private let categories = ["All", "Combos", "Sliders", "Classic"]
    
    private enum Tab {
        case home, profile, messages, favorites
    }
    
    private var filteredFoods: [FoodItem] {
        foods.filter { item in
            let matchesCategory = selectedCategory == "All" || item.category == selectedCategory
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
            || item.title.localizedCaseInsensitiveContains(query)
            || item.subtitle.localizedCaseInsensitiveContains(query)
            return matchesCategory && matchesSearch
        }
    }
    
    private let columns = [
        GridItem(.flexible(), spacing: 18),
        GridItem(.flexible(), spacing: 18)
    ]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.white
                .ignoresSafeArea()
            
            // Main Scrollable Content
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Header: "Foodgo" + Subtitle + Avatar
                    headerSection
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    
                    // 2. Search Bar + Red Filter Button
                    searchAndFilterSection
                        .padding(.horizontal, 20)
                        .padding(.top, 26)
                    
                    // 3. Horizontal Category Chips
                    categoryChipsSection
                        .padding(.top, 24)
                    
                    // 4. 2-Column Food Grid
                    LazyVGrid(columns: columns, spacing: 22) {
                        ForEach(filteredFoods) { item in
                            foodCard(for: item)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 120) // Space for floating bottom tab bar
                }
            }
            
            // 5. Custom Curved Red Bottom Tab Bar with Floating "+" Button
            bottomTabBar
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationBarHidden(true)
        .alert("New Item", isPresented: $showAddAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Tap the floating '+' button to customize a burger or create a new order.")
        }
        .sheet(isPresented: $showFilterSheet) {
            filterSheetView
                .presentationDetents([.height(240)])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedFood) { item in
            VStack(spacing: 16) {
                foodImage(for: item)
                    .frame(height: 150)
                
                Text(item.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(darkCharcoal)
                
                Text(item.subtitle)
                    .font(.system(size: 16))
                    .foregroundColor(textMuted)
                
                HStack(spacing: 6) {
                    Image(systemName: "star.fill")
                        .foregroundColor(starOrange)
                    Text(item.rating)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(darkCharcoal)
                }
                
                Button("Close") {
                    selectedFood = nil
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(brandRed)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.horizontal, 24)
                .padding(.top, 8)
            }
            .padding()
            .presentationDetents([.medium])
        }
    }
    
    // MARK: - 1. Header
    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Foodgo")
                    .font(.system(size: 40, weight: .bold, design: .serif))
                    .italic()
                    .foregroundColor(darkCharcoal)
                
                Text("Order your favourite food!")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(textMuted)
            }
            
            Spacer()
            
            // Profile Avatar
            Group {
                if UIImage(named: "foodgo_avatar") != nil {
                    Image("foodgo_avatar")
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Color(red: 0.94, green: 0.95, blue: 0.96)
                        Image(systemName: "person.fill")
                            .font(.system(size: 26))
                            .foregroundColor(darkCharcoal)
                    }
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
        }
    }
    
    // MARK: - 2. Search & Filter Row
    private var searchAndFilterSection: some View {
        HStack(spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundColor(darkCharcoal)
                
                TextField("Search", text: $searchText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(darkCharcoal)
                    .autocorrectionDisabled(true)
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .frame(height: 56)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 6)
            
            // Red Filter Button
            Button {
                showFilterSheet = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 56, height: 56)
                    .background(brandRed)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: brandRed.opacity(0.32), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 3. Category Chips
    private var categoryChipsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.self) { category in
                    let isSelected = selectedCategory == category
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                            selectedCategory = category
                        }
                    } label: {
                        Text(category)
                            .font(.system(size: 15.5, weight: .medium))
                            .foregroundColor(isSelected ? .white : Color(red: 0.42, green: 0.42, blue: 0.42))
                            .padding(.horizontal, 24)
                            .frame(height: 46)
                            .background(isSelected ? brandRed : chipInactiveBg)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .shadow(
                                color: isSelected ? brandRed.opacity(0.28) : .clear,
                                radius: 8,
                                x: 0,
                                y: 4
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
        }
    }
    
    // MARK: - 4. Food Card
    private func foodCard(for item: FoodItem) -> some View {
        Button {
            selectedFood = item
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                // Burger Image
                foodImage(for: item)
                    .frame(maxWidth: .infinity)
                    .frame(height: 112)
                    .padding(.top, 10)
                    .padding(.horizontal, 8)
                
                // Title & Subtitle
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title)
                        .font(.system(size: 15.5, weight: .bold))
                        .foregroundColor(darkCharcoal)
                        .lineLimit(1)
                    
                    Text(item.subtitle)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(textMuted)
                        .lineLimit(1)
                }
                .padding(.top, 8)
                .padding(.horizontal, 12)
                
                // Rating & Favorite Heart Row
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 13))
                            .foregroundColor(starOrange)
                        
                        Text(item.rating)
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundColor(darkCharcoal)
                    }
                    
                    Spacer()
                    
                    Button {
                        toggleFavorite(for: item)
                    } label: {
                        Image(systemName: item.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(item.isFavorite ? brandRed : darkCharcoal)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 12)
                .padding(.horizontal, 12)
                .padding(.bottom, 14)
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 5)
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func foodImage(for item: FoodItem) -> some View {
        if UIImage(named: item.imageName) != nil {
            Image(item.imageName)
                .resizable()
                .scaledToFit()
        } else {
            ZStack {
                Circle()
                    .fill(Color(red: 0.99, green: 0.94, blue: 0.90))
                    .frame(width: 88, height: 88)
                Image(systemName: "takeoutbag.and.cup.and.straw.fill")
                    .font(.system(size: 36))
                    .foregroundColor(brandRed.opacity(0.85))
            }
        }
    }
    
    private func toggleFavorite(for item: FoodItem) {
        if let index = foods.firstIndex(where: { $0.id == item.id }) {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) {
                foods[index].isFavorite.toggle()
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }
    
    // MARK: - 5. Curved Red Bottom Tab Bar with Floating "+" Button (Matched to Screenshot 2026-12-23 at 3.48.40 AM.png)
    private var bottomTabBar: some View {
        ZStack(alignment: .top) {
            // Red curved bar background with smooth deep cradle
            CurvedTabBarShape()
                .fill(brandRed)
                .frame(height: 82)
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: -3)
            
            // Tab Icons Row
            HStack {
                tabButton(icon: "house.fill", tab: .home)
                Spacer()
                tabButton(icon: "person", tab: .profile)
                Spacer()
                Spacer().frame(width: 82) // Gap for the wider curved cradle
                Spacer()
                tabButton(icon: "ellipsis.message", tab: .messages)
                Spacer()
                tabButton(icon: "heart.fill", tab: .favorites)
            }
            .padding(.horizontal, 28)
            .padding(.top, 20)
            
            // Floating Center "+" Button seated cleanly inside the cradle
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                showAddAlert = true
            } label: {
                ZStack {
                    Circle()
                        .fill(brandRed)
                        .frame(width: 72, height: 72)
                        .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 5)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .offset(y: -46) // Floats higher above the white notch gap
        }
    }
    
    private func tabButton(icon: String, tab: Tab) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 21, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(.white.opacity(isSelected ? 1.0 : 0.80))
                
                Circle()
                    .fill(Color.white)
                    .frame(width: 5, height: 5)
                    .opacity(isSelected ? 1.0 : 0.0)
            }
            .frame(width: 34, height: 34)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Filter Sheet
    private var filterSheetView: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Filter by Category")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(darkCharcoal)
            
            HStack(spacing: 10) {
                ForEach(categories, id: \.self) { category in
                    Button {
                        selectedCategory = category
                        showFilterSheet = false
                    } label: {
                        Text(category)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(selectedCategory == category ? .white : darkCharcoal)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(selectedCategory == category ? brandRed : chipInactiveBg)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Spacer()
        }
        .padding(24)
    }
}

// MARK: - Custom Deep Curved Cradle Shape
private struct CurvedTabBarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = rect.midX
        let halfNotchWidth: CGFloat = 58
        let notchDepth: CGFloat = 44
        
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: center - halfNotchWidth, y: 0))
        
        // Left sweeping shoulder curving smoothly down into the circular bottom cradle
        path.addCurve(
            to: CGPoint(x: center, y: notchDepth),
            control1: CGPoint(x: center - 30, y: 0),
            control2: CGPoint(x: center - 32, y: notchDepth)
        )
        
        // Right sweeping shoulder curving smoothly back up to the top edge
        path.addCurve(
            to: CGPoint(x: center + halfNotchWidth, y: 0),
            control1: CGPoint(x: center + 32, y: notchDepth),
            control2: CGPoint(x: center + 30, y: 0)
        )
        
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Preview
#Preview {
    FoodgoHomeView()
}
