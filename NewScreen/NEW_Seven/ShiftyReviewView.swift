//
//  ShiftyReviewView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 20/12/26.
//

import SwiftUI

// MARK: - Emoji Rating Model
struct ShiftyReviewMood: Identifiable, Equatable {
    let id: Int
    let emoji: String
    let label: String
}

// MARK: - Main View
struct ShiftyReviewView: View {
    @Environment(\.dismiss) private var dismiss

    // Callbacks for navigation / API submission
    var onSkip: (() -> Void)?
    var onSubmit: ((Int, String, String) -> Void)?

    // 5 Emoji Ratings matched verbatim to Review.pdf screenshot
    private let moods: [ShiftyReviewMood] = [
        ShiftyReviewMood(id: 1, emoji: "😢", label: "Terrible"),
        ShiftyReviewMood(id: 2, emoji: "🙁", label: "Bad"),
        ShiftyReviewMood(id: 3, emoji: "😐", label: "Okay"),
        ShiftyReviewMood(id: 4, emoji: "😁", label: "Good"),
        ShiftyReviewMood(id: 5, emoji: "😍", label: "Excellent")
    ]

    // State (pre-selected on 😍 matching screenshot)
    @State private var selectedMoodId: Int = 5
    @State private var reviewText: String = ""
    @FocusState private var isReviewFocused: Bool

    @State private var showAlert: Bool = false
    @State private var alertTitle: String = "Review"
    @State private var alertMessage: String = ""

    // Shifty Design System Colors
    private let accentOrange = Color(red: 1.00, green: 0.44, blue: 0.14)
    private let darkBarColor = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let capsuleBg = Color(red: 0.96, green: 0.96, blue: 0.97)
    private let editorBg = Color(red: 0.97, green: 0.97, blue: 0.98)
    private let borderGray = Color.gray.opacity(0.18)

    private var selectedMood: ShiftyReviewMood {
        moods.first(where: { $0.id == selectedMoodId }) ?? moods.last!
    }

    var body: some View {
        ZStack {
            darkBarColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Dark Rounded Top Navigation Bar
                headerSection

                // 2. White Rounded Content Sheet
                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            // Title & Description Copy (Verbatim from Review.pdf)
                            VStack(spacing: 12) {
                                Text("How was your Experience?")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(darkBarColor)
                                    .multilineTextAlignment(.center)

                                Text("Your order is Successfully Done, Do you mind\ngiving a small feedback about your experience?")
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(.gray.opacity(0.85))
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(4)
                            }
                            .padding(.horizontal, 26)
                            .padding(.top, 38)

                            // Interactive Emoji Rating Capsule (Matching Screenshot Verbatim)
                            emojiRatingCapsule
                                .padding(.horizontal, 20)
                                .padding(.top, 36)

                            // Selected Mood Label (Subtle feedback)
                            Text(selectedMood.label)
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(accentOrange)
                                .padding(.top, 14)

                            // WRITE A REVIEW Section
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("WRITE A REVIEW")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.gray.opacity(0.75))
                                        .tracking(0.8)

                                    Spacer()

                                    if !reviewText.isEmpty {
                                        Text("\(reviewText.count)/300")
                                            .font(.system(size: 11.5, weight: .medium))
                                            .foregroundColor(.gray.opacity(0.6))
                                    }
                                }

                                // Multi-line TextEditor with "Type here..." placeholder
                                ZStack(alignment: .topLeading) {
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(editorBg)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .stroke(isReviewFocused ? accentOrange.opacity(0.6) : borderGray, lineWidth: 1.2)
                                        )

                                    if reviewText.isEmpty {
                                        Text("Type here...")
                                            .font(.system(size: 15))
                                            .foregroundColor(.gray.opacity(0.55))
                                            .padding(.horizontal, 18)
                                            .padding(.vertical, 16)
                                    }

                                    TextEditor(text: $reviewText)
                                        .font(.system(size: 15))
                                        .foregroundColor(darkBarColor)
                                        .scrollContentBackground(.hidden)
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 10)
                                        .focused($isReviewFocused)
                                        .onChange(of: reviewText) { _, newValue in
                                            if newValue.count > 300 {
                                                reviewText = String(newValue.prefix(300))
                                            }
                                        }
                                }
                                .frame(height: 150)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 32)
                            .padding(.bottom, 24)
                        }
                    }
                    .onTapGesture {
                        isReviewFocused = false
                    }

                    // Bottom Action Buttons: Side-by-Side Skip & Submit (Matching Screenshot Verbatim)
                    HStack(spacing: 14) {
                        Button {
                            handleSkip()
                        } label: {
                            Text("Skip")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.gray.opacity(0.9))
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .stroke(Color.gray.opacity(0.28), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)

                        Button {
                            handleSubmit()
                        } label: {
                            Text("Submit")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(accentOrange)
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .shadow(color: accentOrange.opacity(0.24), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 26)
                    .background(Color.white)
                }
                .background(Color.white)
                .clipShape(RoundedCorner(radius: 30, corners: [.topLeft, .topRight]))
            }
        }
        .navigationBarHidden(true)
        .alert(alertTitle, isPresented: $showAlert) {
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

            Text("Review")
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            Button {
                triggerAlert(title: "Notifications", message: "No new notifications.")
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

    // MARK: - 2. Interactive Emoji Rating Capsule
    private var emojiRatingCapsule: some View {
        HStack(spacing: 0) {
            ForEach(moods) { mood in
                let isSelected = selectedMoodId == mood.id

                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) {
                        selectedMoodId = mood.id
                    }
                } label: {
                    Text(mood.emoji)
                        .font(.system(size: isSelected ? 52 : 34))
                        .opacity(isSelected ? 1.0 : 0.88)
                        .shadow(
                            color: isSelected ? Color.black.opacity(0.16) : Color.clear,
                            radius: isSelected ? 10 : 0,
                            x: 0,
                            y: isSelected ? 6 : 0
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 68)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 76)
        .background(capsuleBg)
        .clipShape(Capsule())
    }

    // MARK: - Action Handlers
    private func handleSubmit() {
        isReviewFocused = false
        let trimmed = reviewText.trimmingCharacters(in: .whitespacesAndNewlines)

        if let onSubmit = onSubmit {
            onSubmit(selectedMoodId, selectedMood.label, trimmed)
        } else {
            let note = trimmed.isEmpty ? "No written comment." : "\"\(trimmed)\""
            triggerAlert(
                title: "Thank You!",
                message: "Your rating: \(selectedMood.emoji) \(selectedMood.label) (\(selectedMoodId)/5)\nFeedback: \(note)"
            )
        }
    }

    private func handleSkip() {
        isReviewFocused = false
        if let onSkip = onSkip {
            onSkip()
        } else {
            dismiss()
        }
    }

    private func triggerAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Preview
#Preview {
    ShiftyReviewView()
}
