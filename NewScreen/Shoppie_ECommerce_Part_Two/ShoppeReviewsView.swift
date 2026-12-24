//
//  ShoppeReviewsView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 24/12/26.
//

import SwiftUI

// MARK: - Model
struct ShoppeReviewItem: Identifiable {
    let id = UUID()
    let reviewerName: String
    let avatarImageName: String
    let rating: Int
    let bodyText: String
    let fallbackTint: Color
}

// MARK: - Main View
struct ShoppeReviewsView: View {
    @Environment(\.dismiss) private var dismiss

    // Optional callback if you want to react when a review is tapped
    var onReviewTap: ((ShoppeReviewItem) -> Void)? = nil

    // Exact Palette matched to 39 Reviews.pdf & Shoppe design system
    private let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)   // #202020
    private let textSecondary = Color(red: 0.25, green: 0.25, blue: 0.25)
    private let starGold = Color(red: 0.96, green: 0.69, blue: 0.14)      // #F5B024
    private let dividerColor = Color(red: 0.94, green: 0.94, blue: 0.96)

    // Sample Reviews matched to 39 Reviews.pdf
    private let reviews: [ShoppeReviewItem] = [
        ShoppeReviewItem(
            reviewerName: "Veronika",
            avatarImageName: "fashion",
            rating: 4,
            bodyText: "Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum",
            fallbackTint: Color(red: 0.98, green: 0.72, blue: 0.80)
        ),
        ShoppeReviewItem(
            reviewerName: "Veronika",
            avatarImageName: "fashion",
            rating: 4,
            bodyText: "Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum",
            fallbackTint: Color(red: 0.95, green: 0.76, blue: 0.82)
        ),
        ShoppeReviewItem(
            reviewerName: "Veronika",
            avatarImageName: "fashion",
            rating: 4,
            bodyText: "Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum",
            fallbackTint: Color(red: 0.97, green: 0.74, blue: 0.78)
        ),
        ShoppeReviewItem(
            reviewerName: "Veronika",
            avatarImageName: "fashion",
            rating: 4,
            bodyText: "Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum",
            fallbackTint: Color(red: 0.96, green: 0.72, blue: 0.80)
        ),
        ShoppeReviewItem(
            reviewerName: "Veronika",
            avatarImageName: "fashion",
            rating: 4,
            bodyText: "Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum",
            fallbackTint: Color(red: 0.98, green: 0.75, blue: 0.82)
        )
    ]

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // 1. Fixed Top Header ("Reviews")
                HStack {
                    Text("Reviews")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(textPrimary)

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 18)

                // 2. Scrollable Reviews List
                ScrollView(showsIndicators: false) {
                    LazyVStack(alignment: .leading, spacing: 22) {
                        ForEach(reviews) { review in
                            reviewRow(review)
                                .onTapGesture {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    onReviewTap?(review)
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 2)
                    .padding(.bottom, 34)
                }
            }
        }
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
    }

    // MARK: - Single Review Row
    private func reviewRow(_ review: ShoppeReviewItem) -> some View {
        HStack(alignment: .top, spacing: 14) {
            // Circular Avatar with White Ring & Soft Shadow
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 48, height: 48)
                    .shadow(color: Color.black.opacity(0.08), radius: 5, x: 0, y: 2)

                Group {
                    if UIImage(named: review.avatarImageName) != nil {
                        Image(review.avatarImageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            review.fallbackTint
                            Image(systemName: "person.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                        }
                    }
                }
                .frame(width: 42, height: 42)
                .clipShape(Circle())
            }

            // Name, Star Rating & Review Text
            VStack(alignment: .leading, spacing: 6) {
                Text(review.reviewerName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(textPrimary)

                // 5-Star Rating Row
                HStack(spacing: 3) {
                    ForEach(0..<5, id: \.self) { index in
                        Image(systemName: index < review.rating ? "star.fill" : "star")
                            .font(.system(size: 13))
                            .foregroundColor(starGold)
                    }
                }

                // Multi-line Review Body
                Text(review.bodyText)
                    .font(.system(size: 13.5, weight: .regular))
                    .foregroundColor(textSecondary)
                    .lineSpacing(3.5)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        ShoppeReviewsView()
    }
}
