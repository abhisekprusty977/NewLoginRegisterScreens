//
//  JioHotstarCloneView.swift
//  NewScreen
//
//  Created by Abhisek Prusty on 28/12/26.
//

import SwiftUI
internal import Combine

// MARK: - Appearance & Adaptive Theme
private enum HSAppearanceMode: String, CaseIterable {
    case system = "System"
    case dark = "Dark"
    case light = "Light"

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }
}

private struct HSTheme {
    let isDark: Bool

    var background: Color {
        isDark ? Color(red: 0.04, green: 0.04, blue: 0.06) : Color(red: 0.96, green: 0.97, blue: 0.99)
    }
    var cardSurface: Color {
        isDark ? Color(red: 0.10, green: 0.11, blue: 0.14) : Color.white
    }
    var pillSurface: Color {
        isDark ? Color(red: 0.15, green: 0.16, blue: 0.21) : Color(red: 0.91, green: 0.92, blue: 0.96)
    }
    var activeChipBg: Color {
        isDark ? Color(red: 0.18, green: 0.20, blue: 0.27) : Color(red: 0.10, green: 0.12, blue: 0.20)
    }
    var primaryText: Color {
        isDark ? .white : Color(red: 0.08, green: 0.09, blue: 0.14)
    }
    var secondaryText: Color {
        isDark ? .white.opacity(0.64) : Color(red: 0.36, green: 0.39, blue: 0.48)
    }
    var borderStroke: Color {
        isDark ? .white.opacity(0.12) : .black.opacity(0.09)
    }
    var activeBorderStroke: Color {
        isDark ? .white.opacity(0.65) : Color(red: 0.10, green: 0.12, blue: 0.20)
    }
    var cardShadow: Color {
        isDark ? .black.opacity(0.42) : .black.opacity(0.08)
    }
    var floatingGlassTint: Color {
        isDark ? Color.black.opacity(0.50) : Color.white.opacity(0.84)
    }
    var floatingIconText: Color {
        isDark ? .white : Color(red: 0.10, green: 0.12, blue: 0.20)
    }
    var subscribeBg: Color {
        isDark ? Color(red: 0.17, green: 0.12, blue: 0.08) : Color(red: 0.99, green: 0.95, blue: 0.87)
    }
    var subscribeText: Color {
        isDark ? Color(red: 0.89, green: 0.67, blue: 0.35) : Color(red: 0.68, green: 0.44, blue: 0.08)
    }
    var headerAura: [Color] {
        if isDark {
            return [
                Color(red: 0.08, green: 0.14, blue: 0.34).opacity(0.75),
                Color(red: 0.22, green: 0.08, blue: 0.24).opacity(0.55),
                background
            ]
        } else {
            return [
                Color(red: 0.82, green: 0.88, blue: 1.00).opacity(0.85),
                Color(red: 0.96, green: 0.86, blue: 0.94).opacity(0.55),
                background
            ]
        }
    }
    var aiWidgetBg: [Color] {
        if isDark {
            return [Color(red: 0.08, green: 0.10, blue: 0.18), Color(red: 0.06, green: 0.07, blue: 0.12)]
        } else {
            return [Color(red: 0.90, green: 0.93, blue: 0.99), Color(red: 0.95, green: 0.93, blue: 0.98)]
        }
    }
}

// MARK: - Custom Shapes
private struct HSStarburstShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) * 0.50
        let midRadius = outerRadius * 0.72
        let innerRadius = outerRadius * 0.14
        let points = 6

        var path = Path()
        for i in 0..<(points * 2) {
            let angle = (Double(i) * .pi / Double(points)) - (.pi / 2)
            let isOuter = i.isMultiple(of: 2)
            let radius: CGFloat = isOuter ? ((i == 0 || i == 6) ? outerRadius : midRadius) : innerRadius
            let pt = CGPoint(
                x: center.x + CGFloat(cos(angle)) * radius,
                y: center.y + CGFloat(sin(angle)) * radius
            )
            if i == 0 {
                path.move(to: pt)
            } else {
                path.addLine(to: pt)
            }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Enums & Models
private enum HSRootTab: String, CaseIterable {
    case home = "Home"
    case flips = "Flips"
    case search = "Search"
    case mySpace = "My Space"

    var iconName: String {
        switch self {
        case .home: return "sparkles"
        case .flips: return "bolt.square"
        case .search: return "magnifyingglass"
        case .mySpace: return "face.smiling.inverse"
        }
    }
}

private enum HSChannelFilter: String, CaseIterable {
    case jioHotstar = "VideoStar"
    case tadka = "APStreaming"
}

private enum HSFeedChip: String, CaseIterable {
    case all = "All"
    case tv = "TV"
    case movies = "Movies"
    case sports = "Sports"
}

private enum HSForYouTitleStyle: Hashable {
    case sportsHeadline
    case harryPotter
    case italicScript
    case premaluGold
    case doraemonCyan
    case stackedCyan
    case ramayanaEpic
}

private enum HSPosterBadgeStyle: Equatable {
    case freeForYou
    case newRelease
    case newlyAdded
    case newEpisode
    case watchInHindi
}

private struct HSForYouBadge: Hashable {
    let iconName: String
    let iconColor: Color
    let text: String
}

private struct HSForYouSocialProof: Hashable {
    let iconName: String
    let iconColor: Color
    let text: String
}

private struct HSForYouCard: Identifiable, Hashable {
    let id: UUID
    let imageName: String
    let topLeftBadge: HSForYouBadge?
    let topRightStudioText: String?
    let gradientTagText: String?
    let overlineText: String?
    let title: String
    let subtitleLine: String?
    let metadataLine: String
    let socialProof: HSForYouSocialProof?
    let ctaTitle: String
    let showsWatchlistButton: Bool
    let titleStyle: HSForYouTitleStyle
    let backdropColors: [Color]
    let channel: HSChannelFilter
    let category: HSFeedChip

    init(
        id: UUID = UUID(),
        imageName: String,
        topLeftBadge: HSForYouBadge? = nil,
        topRightStudioText: String? = nil,
        gradientTagText: String? = nil,
        overlineText: String? = nil,
        title: String,
        subtitleLine: String? = nil,
        metadataLine: String,
        socialProof: HSForYouSocialProof? = nil,
        ctaTitle: String,
        showsWatchlistButton: Bool,
        titleStyle: HSForYouTitleStyle,
        backdropColors: [Color],
        channel: HSChannelFilter = .jioHotstar,
        category: HSFeedChip = .all
    ) {
        self.id = id
        self.imageName = imageName
        self.topLeftBadge = topLeftBadge
        self.topRightStudioText = topRightStudioText
        self.gradientTagText = gradientTagText
        self.overlineText = overlineText
        self.title = title
        self.subtitleLine = subtitleLine
        self.metadataLine = metadataLine
        self.socialProof = socialProof
        self.ctaTitle = ctaTitle
        self.showsWatchlistButton = showsWatchlistButton
        self.titleStyle = titleStyle
        self.backdropColors = backdropColors
        self.channel = channel
        self.category = category
    }
}

private struct HSPosterItem: Identifiable, Equatable {
    let id: UUID
    let title: String
    let subtitle: String?
    let imageName: String
    let colors: [Color]
    let bottomBadge: (text: String, style: HSPosterBadgeStyle)?
    let showTop10Ribbon: Bool
    let topLeftTag: String?
    let languageTag: String?
    let genre: String

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String? = nil,
        imageName: String = "",
        colors: [Color],
        bottomBadge: (text: String, style: HSPosterBadgeStyle)? = nil,
        showTop10Ribbon: Bool = false,
        topLeftTag: String? = nil,
        languageTag: String? = nil,
        genre: String = "Drama"
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.imageName = imageName
        self.colors = colors
        self.bottomBadge = bottomBadge
        self.showTop10Ribbon = showTop10Ribbon
        self.topLeftTag = topLeftTag
        self.languageTag = languageTag
        self.genre = genre
    }

    static func == (lhs: HSPosterItem, rhs: HSPosterItem) -> Bool {
        lhs.id == rhs.id
    }
}

private struct HSLandscapeItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String?
    let topBadge: String?
    let durationOrMeta: String?
    let isLive: Bool
    let imageName: String
    let colors: [Color]
    let showsMenu: Bool
}

private struct HSContinueWatchingItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let timeLeft: String
    let progress: Double
    let imageName: String
    let colors: [Color]
    let languageLabel: String?
}

private struct HSLanguageTile: Identifiable {
    let id = UUID()
    let nativeTitle: String
    let englishSubtitle: String
    let colors: [Color]
}

private struct HSGenreTile: Identifiable {
    let id = UUID()
    let title: String
    let colors: [Color]
    let iconName: String
}

private struct HSChannelTile: Identifiable {
    let id = UUID()
    let name: String
    let subtitle: String?
    let iconName: String
    let accentColors: [Color]
    let bgColors: [Color]
}

private struct HSFlipClip: Identifiable, Equatable {
    let id = UUID()
    let showTitle: String
    let episodeMeta: String
    let ratingBadge: String
    let synopsis: String
    let colors: [Color]
    var likes: Int
}

private struct HSPlayerDestination: Identifiable {
    let id = UUID()
    let title: String
}

// MARK: - Main View
struct JioHotstarCloneView: View {
    @Environment(\.colorScheme) private var systemColorScheme
    @State private var appearanceMode: HSAppearanceMode = .system

    @State private var selectedTab: HSRootTab = .home
    @State private var selectedChannel: HSChannelFilter = .jioHotstar
    @State private var selectedFeedChip: HSFeedChip = .all
    @State private var showFloatingChips: Bool = true

    // For You Stacked Deck Carousel State (Auto-Move + Manual Left/Right Swipe)
    @State private var activeForYouID: UUID? = nil
    @State private var lastForYouInteraction: Date = Date()
    @State private var isUserDraggingForYou: Bool = false

    // Interactive Home Section States
    @State private var selectedTop10Language: String = "Hindi"
    @State private var selectedMovieGenre: String = "All"
    @State private var selectedShowGenre: String = "All"

    @State private var continueWatchingItems: [HSContinueWatchingItem] = [
        HSContinueWatchingItem(
            title: "Manjummel Boys",
            timeLeft: "1h 26m left",
            progress: 0.24,
            imageName: "b1",
            colors: [Color(red: 0.26, green: 0.28, blue: 0.22), Color(red: 0.12, green: 0.12, blue: 0.10)],
            languageLabel: nil
        ),
        HSContinueWatchingItem(
            title: "S17 E3",
            timeLeft: "11m left",
            progress: 0.48,
            imageName: "b2",
            colors: [Color(red: 0.12, green: 0.22, blue: 0.46), Color(red: 0.08, green: 0.10, blue: 0.22)],
            languageLabel: "Doraemon • हिन्दी"
        )
    ]

    // Interactive Watchlist (seeded with K&P from IMG_0452.jpg + synced with For You "+" & Menus)
    @State private var watchlistItems: [HSPosterItem] = [
        HSPosterItem(
            title: "K&P",
            subtitle: "KEY AND PEELE",
            imageName: "b6",
            colors: [Color(red: 0.66, green: 0.68, blue: 0.72), Color(red: 0.26, green: 0.28, blue: 0.32)]
        )
    ]

    // Search State
    @State private var searchQuery: String = ""
    @State private var selectedSearchTopic: String = "India"

    // Flips State
    @State private var flipIndex: Int = 0
    @State private var likedFlipIDs: Set<UUID> = []
    @State private var isFlipMuted: Bool = true
    @State private var isFlipPaused: Bool = false

    // Sheets / Modals
    @State private var showAskSheet: Bool = false
    @State private var askPrompt: String = ""
    @State private var askReply: String = "Try Harry Potter, Premalu, or Ramayana for top picks, or tap Cricket highlights for IND vs SL."
    @State private var showLoginSheet: Bool = false
    @State private var showSubscribeSheet: Bool = false
    @State private var showFeedbackSheet: Bool = false
    @State private var feedbackRating: Int = 0
    @State private var feedbackComment: String = ""
    @State private var feedbackSubmitted: Bool = false
    @State private var isLoggedIn: Bool = false
    @State private var activePlayer: HSPlayerDestination? = nil

    // 0.5s heartbeat timer for smooth 5.0s auto-advance that respects manual swipes
    private let autoAdvanceHeartbeat = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()
    private let autoAdvanceInterval: TimeInterval = 5.0

    // Fixed Brand Accents
    private let cardFooterBg = Color(red: 0.04, green: 0.05, blue: 0.07)
    private let hotPink = Color(red: 0.94, green: 0.08, blue: 0.50)
    private let royalBlue = Color(red: 0.12, green: 0.38, blue: 0.96)
    private let liveRed = Color(red: 0.93, green: 0.16, blue: 0.24)
    private let freeGold = Color(red: 0.94, green: 0.84, blue: 0.56)

    private var effectiveIsDark: Bool {
        switch appearanceMode {
        case .system: return systemColorScheme == .dark
        case .dark: return true
        case .light: return false
        }
    }

    private var theme: HSTheme {
        HSTheme(isDark: effectiveIsDark)
    }

    // MARK: - Existing Home Section Data
    private let forYouCards: [HSForYouCard] = [
        HSForYouCard(
            imageName: "b1",
            gradientTagText: "39 SIXES! MOST IN A T20I",
            title: "IND, SL Combine to\nSet a New Record",
            subtitleLine: "Muthoot FinCorp India vs Sri Lanka 2026",
            metadataLine: "5m  •  Cricket",
            ctaTitle: "Watch Now",
            showsWatchlistButton: false,
            titleStyle: .sportsHeadline,
            backdropColors: [Color(red: 0.08, green: 0.34, blue: 0.84), Color(red: 0.06, green: 0.18, blue: 0.56), Color(red: 0.04, green: 0.06, blue: 0.14)],
            channel: .jioHotstar,
            category: .sports
        ),
        HSForYouCard(
            imageName: "b2",
            gradientTagText: "INNINGS HIGHLIGHTS",
            title: "259/6! India's Batting\nFireworks Lights up Pune",
            subtitleLine: "Muthoot FinCorp India vs Sri Lanka 2026",
            metadataLine: "7m  •  Cricket",
            ctaTitle: "Watch Now",
            showsWatchlistButton: false,
            titleStyle: .sportsHeadline,
            backdropColors: [Color(red: 0.10, green: 0.38, blue: 0.78), Color(red: 0.05, green: 0.14, blue: 0.38), Color(red: 0.04, green: 0.06, blue: 0.12)],
            channel: .jioHotstar,
            category: .sports
        ),
        HSForYouCard(
            imageName: "b3",
            topLeftBadge: HSForYouBadge(iconName: "flame.fill", iconColor: .orange, text: "#2 in Hindi Today"),
            topRightStudioText: "HBO",
            overlineText: "HBO ORIGINAL",
            title: "Harry Potter",
            subtitleLine: "AND THE PHILOSOPHER'S STONE",
            metadataLine: "2025  •  6 Languages  •  Fantasy",
            socialProof: HSForYouSocialProof(iconName: "figure.cricket", iconColor: Color(red: 0.56, green: 0.45, blue: 0.96), text: "Popular with Cricket viewers"),
            ctaTitle: "Subscribe to Watch",
            showsWatchlistButton: true,
            titleStyle: .harryPotter,
            backdropColors: [Color(red: 0.38, green: 0.26, blue: 0.16), Color(red: 0.10, green: 0.07, blue: 0.06)],
            channel: .jioHotstar,
            category: .movies
        ),
        HSForYouCard(
            imageName: "b4",
            topLeftBadge: HSForYouBadge(iconName: "star.fill", iconColor: .yellow, text: "IMDb 8.0"),
            title: "Bethlehem\nKudumba Unit",
            metadataLine: "2026  •  5 Languages  •  Romance",
            ctaTitle: "Watch Now",
            showsWatchlistButton: true,
            titleStyle: .italicScript,
            backdropColors: [Color(red: 0.40, green: 0.28, blue: 0.18), Color(red: 0.11, green: 0.09, blue: 0.07)],
            channel: .jioHotstar,
            category: .movies
        ),
        HSForYouCard(
            imageName: "b5",
            topLeftBadge: HSForYouBadge(iconName: "star.fill", iconColor: .yellow, text: "IMDb 7.8"),
            title: "Premalu",
            metadataLine: "2024  •  3 Languages  •  Romance",
            ctaTitle: "Watch Now",
            showsWatchlistButton: true,
            titleStyle: .premaluGold,
            backdropColors: [Color(red: 0.48, green: 0.34, blue: 0.24), Color(red: 0.12, green: 0.09, blue: 0.08)],
            channel: .jioHotstar,
            category: .movies
        ),
        HSForYouCard(
            imageName: "b6",
            topLeftBadge: HSForYouBadge(iconName: "star.fill", iconColor: .yellow, text: "IMDb 8.4"),
            title: "Doraemon",
            metadataLine: "2021  •  3 Languages  •  Comedy",
            ctaTitle: "Watch Now",
            showsWatchlistButton: true,
            titleStyle: .doraemonCyan,
            backdropColors: [Color(red: 0.11, green: 0.24, blue: 0.42), Color(red: 0.05, green: 0.08, blue: 0.16)],
            channel: .jioHotstar,
            category: .tv
        ),
        HSForYouCard(
            imageName: "b7",
            topLeftBadge: HSForYouBadge(iconName: "sparkles", iconColor: .white, text: "Newly Added"),
            title: "ONE NIGHT\nONLY",
            metadataLine: "2026  •  2 Languages  •  Romance  •  Drama",
            ctaTitle: "Subscribe to Watch",
            showsWatchlistButton: true,
            titleStyle: .stackedCyan,
            backdropColors: [Color(red: 0.15, green: 0.28, blue: 0.28), Color(red: 0.06, green: 0.09, blue: 0.10)],
            channel: .jioHotstar,
            category: .movies
        ),
        HSForYouCard(
            imageName: "b8",
            topLeftBadge: HSForYouBadge(iconName: "play.circle.fill", iconColor: .white, text: "Extended Version"),
            overlineText: "NAMIT MALHOTRA'S",
            title: "Ramayana",
            metadataLine: "2026  •  7 Languages  •  Mythology  •  Action",
            socialProof: HSForYouSocialProof(iconName: "flame.fill", iconColor: .orange, text: "Popular with Action viewers"),
            ctaTitle: "Rent Now",
            showsWatchlistButton: true,
            titleStyle: .ramayanaEpic,
            backdropColors: [Color(red: 0.46, green: 0.30, blue: 0.14), Color(red: 0.10, green: 0.07, blue: 0.05)],
            channel: .jioHotstar,
            category: .movies
        )
    ]

    private let folkloreRow: [HSPosterItem] = [
        HSPosterItem(title: "Devon Ke Dev...\nMahadev", imageName: "b3", colors: [Color(red: 0.44, green: 0.38, blue: 0.12), Color(red: 0.10, green: 0.09, blue: 0.06)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "The Adventures\nof Hatim", imageName: "b4", colors: [Color(red: 0.88, green: 0.56, blue: 0.14), Color(red: 0.24, green: 0.11, blue: 0.05)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "RadhaKrishn", imageName: "b5", colors: [Color(red: 0.08, green: 0.76, blue: 0.90), Color(red: 0.94, green: 0.74, blue: 0.12)], bottomBadge: ("FREE FOR YOU", .freeForYou))
    ]

    private let newShowsRow: [HSPosterItem] = [
        HSPosterItem(title: "Pyaar Ka\nPressure Cooker", imageName: "b6", colors: [Color(red: 0.62, green: 0.10, blue: 0.48), Color(red: 0.18, green: 0.05, blue: 0.20)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "Saraswatichandra", imageName: "b7", colors: [Color(red: 0.58, green: 0.24, blue: 0.14), Color(red: 0.16, green: 0.08, blue: 0.06)], bottomBadge: ("NEW RELEASE", .newRelease)),
        HSPosterItem(title: "Harry Potter", imageName: "b8", colors: [Color(red: 0.34, green: 0.24, blue: 0.16), Color(red: 0.10, green: 0.08, blue: 0.06)], showTop10Ribbon: true, topLeftTag: "HBO", languageTag: "हिन्दी")
    ]

    private let biggBossRow: [HSLandscapeItem] = [
        HSLandscapeItem(title: "BBHin Grand Finale: Ye Season Kiske Naam?", subtitle: nil, topBadge: "EPISODE 106", durationOrMeta: "2h 40m", isLive: false, imageName: "b9", colors: [Color(red: 0.24, green: 0.18, blue: 0.40), Color(red: 0.10, green: 0.08, blue: 0.16)], showsMenu: false),
        HSLandscapeItem(title: "BBTel Day 105: Grand Finale", subtitle: nil, topBadge: "GRAND FINALE", durationOrMeta: "2h 53m", isLive: false, imageName: "b10", colors: [Color(red: 0.68, green: 0.34, blue: 0.08), Color(red: 0.20, green: 0.08, blue: 0.05)], showsMenu: false)
    ]

    private let bollywoodRow: [HSPosterItem] = [
        HSPosterItem(title: "BHUJ", subtitle: "The Pride of India", imageName: "b11", colors: [Color(red: 0.42, green: 0.34, blue: 0.26), Color(red: 0.12, green: 0.12, blue: 0.14)]),
        HSPosterItem(title: "SINGHAM\nRETURNS", imageName: "b1", colors: [Color(red: 0.52, green: 0.32, blue: 0.18), Color(red: 0.14, green: 0.09, blue: 0.06)]),
        HSPosterItem(title: "JOLLY\nLLB 3", imageName: "b2", colors: [Color(red: 0.46, green: 0.36, blue: 0.24), Color(red: 0.16, green: 0.12, blue: 0.09)])
    ]

    private let sportsRow: [HSLandscapeItem] = [
        HSLandscapeItem(title: "India vs Sri Lanka: 3rd T20I, Highlights", subtitle: nil, topBadge: "HIGHLIGHTS IND vs SL", durationOrMeta: "16m", isLive: false, imageName: "b3", colors: [Color(red: 0.09, green: 0.26, blue: 0.66), Color(red: 0.06, green: 0.10, blue: 0.24)], showsMenu: false),
        HSLandscapeItem(title: "Tiigers of Kolkata vs Srinagar Ke Veer", subtitle: nil, topBadge: "ISPL", durationOrMeta: nil, isLive: true, imageName: "b4", colors: [Color(red: 0.64, green: 0.14, blue: 0.38), Color(red: 0.18, green: 0.10, blue: 0.38)], showsMenu: false)
    ]

    private let top10Languages = ["Hindi", "English", "Telugu", "Tamil", "Bengali", "Malayalam"]
    private let top10ByLanguage: [String: [HSPosterItem]] = [
        "Hindi": [
            HSPosterItem(title: "ROADIES\nREBIRTH", imageName: "b5", colors: [Color(red: 0.84, green: 0.46, blue: 0.12), Color(red: 0.18, green: 0.08, blue: 0.06)]),
            HSPosterItem(title: "Harry Potter", imageName: "b6", colors: [Color(red: 0.34, green: 0.24, blue: 0.16), Color(red: 0.10, green: 0.08, blue: 0.06)], topLeftTag: "HBO", languageTag: "हिन्दी"),
            HSPosterItem(title: "VISHA", imageName: "b7", colors: [Color(red: 0.46, green: 0.42, blue: 0.16), Color(red: 0.12, green: 0.11, blue: 0.08)], languageTag: "हिन्दी")
        ],
        "English": [
            HSPosterItem(title: "Harry Potter", imageName: "b8", colors: [Color(red: 0.22, green: 0.30, blue: 0.48), Color(red: 0.08, green: 0.10, blue: 0.16)], topLeftTag: "HBO"),
            HSPosterItem(title: "Modern Family", imageName: "b9", colors: [Color(red: 0.18, green: 0.42, blue: 0.64), Color(red: 0.08, green: 0.14, blue: 0.22)]),
            HSPosterItem(title: "La Brea", imageName: "b10", colors: [Color(red: 0.56, green: 0.46, blue: 0.16), Color(red: 0.14, green: 0.12, blue: 0.08)])
        ],
        "Telugu": [
            HSPosterItem(title: "BBTel Finale", imageName: "b11", colors: [Color(red: 0.68, green: 0.34, blue: 0.08), Color(red: 0.18, green: 0.08, blue: 0.05)]),
            HSPosterItem(title: "Saraswatichandra", imageName: "b1", colors: [Color(red: 0.56, green: 0.22, blue: 0.14), Color(red: 0.16, green: 0.08, blue: 0.06)]),
            HSPosterItem(title: "Ramayana", imageName: "b2", colors: [Color(red: 0.48, green: 0.30, blue: 0.12), Color(red: 0.12, green: 0.08, blue: 0.05)])
        ],
        "Tamil": [
            HSPosterItem(title: "Mookuthi Amman 2", imageName: "b3", colors: [Color(red: 0.62, green: 0.26, blue: 0.08), Color(red: 0.16, green: 0.08, blue: 0.05)]),
            HSPosterItem(title: "3 BHK", imageName: "b4", colors: [Color(red: 0.44, green: 0.42, blue: 0.38), Color(red: 0.14, green: 0.14, blue: 0.16)]),
            HSPosterItem(title: "Premalu", imageName: "b5", colors: [Color(red: 0.54, green: 0.34, blue: 0.24), Color(red: 0.14, green: 0.09, blue: 0.08)])
        ],
        "Bengali": [
            HSPosterItem(title: "Hunkkaar", imageName: "b6", colors: [Color(red: 0.36, green: 0.28, blue: 0.18), Color(red: 0.10, green: 0.08, blue: 0.06)]),
            HSPosterItem(title: "Asur 2", imageName: "b7", colors: [Color(red: 0.66, green: 0.38, blue: 0.12), Color(red: 0.14, green: 0.09, blue: 0.06)]),
            HSPosterItem(title: "Dil Bechara", imageName: "b8", colors: [Color(red: 0.58, green: 0.32, blue: 0.18), Color(red: 0.14, green: 0.08, blue: 0.06)])
        ],
        "Malayalam": [
            HSPosterItem(title: "Manjummel Boys", imageName: "b9", colors: [Color(red: 0.26, green: 0.30, blue: 0.22), Color(red: 0.10, green: 0.12, blue: 0.10)]),
            HSPosterItem(title: "Premalu", imageName: "b10", colors: [Color(red: 0.54, green: 0.34, blue: 0.24), Color(red: 0.14, green: 0.09, blue: 0.08)]),
            HSPosterItem(title: "Bethlehem", imageName: "b11", colors: [Color(red: 0.40, green: 0.28, blue: 0.18), Color(red: 0.11, green: 0.09, blue: 0.07)])
        ]
    ]

    private let peacockRow: [HSPosterItem] = [
        HSPosterItem(title: "Koffee with\nKaran", subtitle: "SEASON 9", imageName: "b1", colors: [Color(red: 0.66, green: 0.42, blue: 0.16), Color(red: 0.16, green: 0.10, blue: 0.06)], bottomBadge: ("NEW EPISODE WED", .newEpisode)),
        HSPosterItem(title: "OBSESSION", imageName: "b2", colors: [Color(red: 0.28, green: 0.26, blue: 0.22), Color(red: 0.09, green: 0.09, blue: 0.08)], languageTag: "हिन्दी"),
        HSPosterItem(title: "LA BREA", subtitle: "THE FINAL JOURNEY", imageName: "b3", colors: [Color(red: 0.54, green: 0.46, blue: 0.16), Color(red: 0.12, green: 0.11, blue: 0.06)])
    ]

    private let hogwartsRow: [HSPosterItem] = [
        HSPosterItem(title: "Harry Potter", subtitle: "Philosopher's Stone", imageName: "b4", colors: [Color(red: 0.36, green: 0.26, blue: 0.18), Color(red: 0.10, green: 0.08, blue: 0.06)], showTop10Ribbon: true, topLeftTag: "HBO", languageTag: "हिन्दी"),
        HSPosterItem(title: "Harry Potter", subtitle: "Official Series Podcast", imageName: "b5", colors: [Color(red: 0.30, green: 0.10, blue: 0.20), Color(red: 0.12, green: 0.05, blue: 0.09)], bottomBadge: ("NEW RELEASE", .newRelease), topLeftTag: "HBO"),
        HSPosterItem(title: "FINDING HARRY", subtitle: "Craft Behind the Magic", imageName: "b6", colors: [Color(red: 0.28, green: 0.24, blue: 0.28), Color(red: 0.10, green: 0.08, blue: 0.11)], topLeftTag: "HBO")
    ]

    private let comedyRow: [HSPosterItem] = [
        HSPosterItem(title: "RESORT", subtitle: "VideoStar specials", imageName: "b7", colors: [Color(red: 0.32, green: 0.40, blue: 0.38), Color(red: 0.10, green: 0.12, blue: 0.12)], languageTag: "हिन्दी"),
        HSPosterItem(title: "Pritam and\nPedro", subtitle: "VideoStar specials", imageName: "b8", colors: [Color(red: 0.24, green: 0.32, blue: 0.36), Color(red: 0.09, green: 0.11, blue: 0.14)]),
        HSPosterItem(title: "3 Idiots", imageName: "b9", colors: [Color(red: 0.76, green: 0.64, blue: 0.34), Color(red: 0.26, green: 0.20, blue: 0.10)], bottomBadge: ("NEWLY ADDED", .newlyAdded))
    ]

    private let colorsHindiRow: [HSPosterItem] = [
        HSPosterItem(title: "Veer Shivaji", imageName: "b10", colors: [Color(red: 0.56, green: 0.38, blue: 0.24), Color(red: 0.16, green: 0.11, blue: 0.08)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "Barrister\nBabu", imageName: "b11", colors: [Color(red: 0.64, green: 0.44, blue: 0.42), Color(red: 0.18, green: 0.12, blue: 0.12)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "Balika\nVadhu", imageName: "b1", colors: [Color(red: 0.14, green: 0.50, blue: 0.48), Color(red: 0.44, green: 0.16, blue: 0.18)], bottomBadge: ("FREE FOR YOU", .freeForYou))
    ]

    private let watchSuggestionsRow1 = ["Pyar Ka Pressure Cooker Dekho", "Intense journeys", "Cricket Highlights"]
    private let watchSuggestionsRow2 = ["New Harry Potter show", "New Movies 2026", "Top Crime Shows"]

    private let tadkaVerticalRow: [HSPosterItem] = [
        HSPosterItem(title: "WARDBOY TO\nASLI WARIS", imageName: "b2", colors: [Color(red: 0.46, green: 0.54, blue: 0.62), Color(red: 0.10, green: 0.12, blue: 0.16)]),
        HSPosterItem(title: "Inspector Arjun Ki\nSecond Life", imageName: "b3", colors: [Color(red: 0.84, green: 0.48, blue: 0.58), Color(red: 0.20, green: 0.12, blue: 0.18)]),
        HSPosterItem(title: "BILLIONAIRE'S\nSTING OPERATION", imageName: "b4", colors: [Color(red: 0.68, green: 0.48, blue: 0.18), Color(red: 0.18, green: 0.10, blue: 0.06)])
    ]

    private let latestEpisodesRow: [HSLandscapeItem] = [
        HSLandscapeItem(title: "One Last Dose of Madness", subtitle: "S2 E24 • 27 Dec", topBadge: "Dhamaal Pati Patni Aur Panga", durationOrMeta: "1h 27m", isLive: false, imageName: "b5", colors: [Color(red: 0.42, green: 0.12, blue: 0.48), Color(red: 0.14, green: 0.06, blue: 0.18)], showsMenu: true),
        HSLandscapeItem(title: "Farah Khan, Samay Raina...", subtitle: "S9 E11 • 23 Dec", topBadge: "Koffee with Karan", durationOrMeta: "59m", isLive: false, imageName: "b6", colors: [Color(red: 0.64, green: 0.40, blue: 0.14), Color(red: 0.18, green: 0.11, blue: 0.06)], showsMenu: true)
    ]

    private let starPlusRow: [HSPosterItem] = [
        HSPosterItem(title: "Dil Ko Tumse\nPyaar Hua", imageName: "b7", colors: [Color(red: 0.36, green: 0.48, blue: 0.72), Color(red: 0.12, green: 0.14, blue: 0.24)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "Siya Ke Ram", imageName: "b8", colors: [Color(red: 0.78, green: 0.54, blue: 0.14), Color(red: 0.22, green: 0.14, blue: 0.06)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "Tum Dena\nSaath Mera", subtitle: "Season 2", imageName: "b9", colors: [Color(red: 0.52, green: 0.32, blue: 0.22), Color(red: 0.14, green: 0.09, blue: 0.07)], bottomBadge: ("FREE FOR YOU", .freeForYou))
    ]

    private let startupRow: [HSLandscapeItem] = [
        HSLandscapeItem(title: "Shubh Labh Chapter 1: Kal Ke Krorepati - Promo", subtitle: nil, topBadge: "KAL KE KROREPATI", durationOrMeta: "1m", isLive: false, imageName: "b10", colors: [Color(red: 0.28, green: 0.14, blue: 0.46), Color(red: 0.12, green: 0.06, blue: 0.22)], showsMenu: false),
        HSLandscapeItem(title: "Pitches Ka Shubh Aarambh", subtitle: nil, topBadge: "EPISODE 1", durationOrMeta: "51m", isLive: false, imageName: "b11", colors: [Color(red: 0.46, green: 0.24, blue: 0.14), Color(red: 0.16, green: 0.08, blue: 0.10)], showsMenu: false)
    ]

    private let dubbedRow: [HSPosterItem] = [
        HSPosterItem(title: "3 बी.एच.के", subtitle: "3 BHK", imageName: "b1", colors: [Color(red: 0.56, green: 0.52, blue: 0.46), Color(red: 0.16, green: 0.15, blue: 0.14)]),
        HSPosterItem(title: "TRAIN TO BUSAN", imageName: "b2", colors: [Color(red: 0.34, green: 0.38, blue: 0.44), Color(red: 0.12, green: 0.13, blue: 0.16)], languageTag: "हिन्दी"),
        HSPosterItem(title: "GANDHI", imageName: "b3", colors: [Color(red: 0.52, green: 0.40, blue: 0.26), Color(red: 0.14, green: 0.11, blue: 0.08)])
    ]

    private let dekho24x7Row: [HSLandscapeItem] = [
        HSLandscapeItem(title: "Now: S14 E54 Savdhaan India", subtitle: "At 11:41PM: S14 E59 Savdhaan India", topBadge: "Crime 24x7", durationOrMeta: nil, isLive: true, imageName: "b4", colors: [Color(red: 0.24, green: 0.18, blue: 0.56), Color(red: 0.10, green: 0.08, blue: 0.24)], showsMenu: false),
        HSLandscapeItem(title: "Now: India vs Sri Lanka: 3rd ODI", subtitle: "At 11:05PM: India vs Sri Lanka: 3rd T20", topBadge: "Follow the Blues TV", durationOrMeta: nil, isLive: true, imageName: "b5", colors: [Color(red: 0.12, green: 0.36, blue: 0.72), Color(red: 0.08, green: 0.14, blue: 0.26)], showsMenu: false)
    ]

    private let crimeRow: [HSPosterItem] = [
        HSPosterItem(title: "ASUR 2", subtitle: "Rise of the Dark Side", imageName: "b6", colors: [Color(red: 0.68, green: 0.42, blue: 0.14), Color(red: 0.14, green: 0.10, blue: 0.07)]),
        HSPosterItem(title: "Mrs.\nDeshpande", subtitle: "VideoStar specials", imageName: "b7", colors: [Color(red: 0.36, green: 0.40, blue: 0.44), Color(red: 0.12, green: 0.12, blue: 0.14)]),
        HSPosterItem(title: "HUNKKAAR", subtitle: "The Roar", imageName: "b8", colors: [Color(red: 0.40, green: 0.28, blue: 0.18), Color(red: 0.12, green: 0.08, blue: 0.06)])
    ]

    private let popularMovieGenres = ["All", "Romance", "Drama", "Thriller", "Horror", "Comedy"]
    private let popularMoviesCatalog: [HSPosterItem] = [
        HSPosterItem(title: "PRADHAMA DRISHTYA\nKUTTAKKAR", imageName: "b9", colors: [Color(red: 0.38, green: 0.32, blue: 0.22), Color(red: 0.10, green: 0.09, blue: 0.08)], bottomBadge: ("WATCH IN HINDI", .watchInHindi), genre: "Thriller"),
        HSPosterItem(title: "NAAM\nSHABANA", imageName: "b10", colors: [Color(red: 0.76, green: 0.34, blue: 0.12), Color(red: 0.16, green: 0.09, blue: 0.06)], bottomBadge: ("NEWLY ADDED", .newlyAdded), genre: "Thriller"),
        HSPosterItem(title: "3 Idiots", imageName: "b11", colors: [Color(red: 0.76, green: 0.64, blue: 0.34), Color(red: 0.26, green: 0.20, blue: 0.10)], bottomBadge: ("NEWLY ADDED", .newlyAdded), genre: "Comedy"),
        HSPosterItem(title: "Premalu", imageName: "b1", colors: [Color(red: 0.56, green: 0.34, blue: 0.24), Color(red: 0.14, green: 0.09, blue: 0.08)], genre: "Romance"),
        HSPosterItem(title: "Monster Island", imageName: "b2", colors: [Color(red: 0.28, green: 0.36, blue: 0.30), Color(red: 0.09, green: 0.11, blue: 0.10)], genre: "Horror"),
        HSPosterItem(title: "Dil Bechara", imageName: "b3", colors: [Color(red: 0.58, green: 0.32, blue: 0.18), Color(red: 0.14, green: 0.08, blue: 0.06)], genre: "Drama")
    ]

    private let comingSoonRow: [HSPosterItem] = [
        HSPosterItem(title: "Star Parivaar\nAwards", imageName: "b4", colors: [Color(red: 0.66, green: 0.16, blue: 0.26), Color(red: 0.18, green: 0.06, blue: 0.12)]),
        HSPosterItem(title: "MAKING MAGIC", subtitle: "Behind Harry Potter", imageName: "b5", colors: [Color(red: 0.38, green: 0.30, blue: 0.22), Color(red: 0.12, green: 0.10, blue: 0.08)], topLeftTag: "HBO"),
        HSPosterItem(title: "Famous Karega\nKaun?", subtitle: "Chikoo & Bunty", imageName: "b6", colors: [Color(red: 0.16, green: 0.24, blue: 0.72), Color(red: 0.08, green: 0.10, blue: 0.32)])
    ]

    private let rebootsRow: [HSPosterItem] = [
        HSPosterItem(title: "VED", imageName: "b7", colors: [Color(red: 0.14, green: 0.30, blue: 0.44), Color(red: 0.06, green: 0.12, blue: 0.18)]),
        HSPosterItem(title: "Mera Balam\nThanedaar", imageName: "b8", colors: [Color(red: 0.54, green: 0.30, blue: 0.36), Color(red: 0.16, green: 0.09, blue: 0.12)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "Dil Bechara", imageName: "b9", colors: [Color(red: 0.58, green: 0.34, blue: 0.18), Color(red: 0.16, green: 0.09, blue: 0.06)])
    ]

    private let youFeltRow: [HSPosterItem] = [
        HSPosterItem(title: "MONSTER\nISLAND", imageName: "b10", colors: [Color(red: 0.28, green: 0.36, blue: 0.30), Color(red: 0.09, green: 0.11, blue: 0.10)]),
        HSPosterItem(title: "Suhagan\nChudail", imageName: "b11", colors: [Color(red: 0.74, green: 0.12, blue: 0.16), Color(red: 0.18, green: 0.06, blue: 0.07)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "DEMON\nSLAYER", imageName: "b1", colors: [Color(red: 0.16, green: 0.40, blue: 0.50), Color(red: 0.07, green: 0.14, blue: 0.20)], languageTag: "हिन्दी")
    ]

    private let becauseVivahRow: [HSPosterItem] = [
        HSPosterItem(title: "Ek Vivaah...\nAisa Bhi", imageName: "b2", colors: [Color(red: 0.56, green: 0.24, blue: 0.36), Color(red: 0.16, green: 0.08, blue: 0.12)]),
        HSPosterItem(title: "Hum Aapke\nHain Koun..!", imageName: "b3", colors: [Color(red: 0.42, green: 0.30, blue: 0.22), Color(red: 0.12, green: 0.09, blue: 0.08)]),
        HSPosterItem(title: "Hum Saath-\nSaath Hain", imageName: "b4", colors: [Color(red: 0.22, green: 0.44, blue: 0.28), Color(red: 0.08, green: 0.16, blue: 0.11)])
    ]

    private let studios = ["VideoStar Specials", "Disney+", "HBO max"]
    private let languageTiles: [HSLanguageTile] = [
        HSLanguageTile(nativeTitle: "हिन्दी", englishSubtitle: "Hindi", colors: [Color(red: 0.20, green: 0.22, blue: 0.42), Color(red: 0.12, green: 0.12, blue: 0.24)]),
        HSLanguageTile(nativeTitle: "English", englishSubtitle: "English", colors: [Color(red: 0.42, green: 0.24, blue: 0.20), Color(red: 0.20, green: 0.12, blue: 0.10)]),
        HSLanguageTile(nativeTitle: "தமிழ்", englishSubtitle: "Tamil", colors: [Color(red: 0.40, green: 0.26, blue: 0.20), Color(red: 0.18, green: 0.12, blue: 0.10)]),
        HSLanguageTile(nativeTitle: "తెలుగు", englishSubtitle: "Telugu", colors: [Color(red: 0.18, green: 0.32, blue: 0.44), Color(red: 0.09, green: 0.14, blue: 0.22)]),
        HSLanguageTile(nativeTitle: "മലയാളം", englishSubtitle: "Malayalam", colors: [Color(red: 0.24, green: 0.36, blue: 0.26), Color(red: 0.10, green: 0.16, blue: 0.12)])
    ]
    private let genreTiles: [HSGenreTile] = [
        HSGenreTile(title: "Romance", colors: [Color(red: 0.62, green: 0.38, blue: 0.38), Color(red: 0.30, green: 0.18, blue: 0.20)], iconName: "heart.fill"),
        HSGenreTile(title: "Drama", colors: [Color(red: 0.30, green: 0.46, blue: 0.44), Color(red: 0.14, green: 0.22, blue: 0.22)], iconName: "theatermasks.fill"),
        HSGenreTile(title: "Family", colors: [Color(red: 0.44, green: 0.40, blue: 0.26), Color(red: 0.22, green: 0.20, blue: 0.13)], iconName: "figure.2.and.child.holdinghands"),
        HSGenreTile(title: "Thriller", colors: [Color(red: 0.28, green: 0.26, blue: 0.42), Color(red: 0.12, green: 0.11, blue: 0.20)], iconName: "bolt.fill"),
        HSGenreTile(title: "Comedy", colors: [Color(red: 0.56, green: 0.42, blue: 0.18), Color(red: 0.24, green: 0.18, blue: 0.08)], iconName: "face.smiling.fill")
    ]

    // MARK: - NEW Sections Under Popular Genres (IMG_0450 – IMG_0454)
    // 31. Popular Channels (IMG_0450)
    private let popularChannels: [HSChannelTile] = [
        HSChannelTile(
            name: "StarPlus",
            subtitle: "रिश्ता वही, बात नई",
            iconName: "star.fill",
            accentColors: [Color(red: 0.96, green: 0.16, blue: 0.22), Color(red: 0.98, green: 0.66, blue: 0.22)],
            bgColors: [Color(red: 0.24, green: 0.11, blue: 0.20), Color(red: 0.14, green: 0.09, blue: 0.14)]
        ),
        HSChannelTile(
            name: "colors",
            subtitle: nil,
            iconName: "drop.fill",
            accentColors: [Color(red: 0.96, green: 0.18, blue: 0.48), Color(red: 0.99, green: 0.68, blue: 0.14)],
            bgColors: [Color(red: 0.18, green: 0.14, blue: 0.28), Color(red: 0.12, green: 0.10, blue: 0.18)]
        ),
        HSChannelTile(
            name: "விஜய்",
            subtitle: "Vijay TV",
            iconName: "star.fill",
            accentColors: [Color(red: 0.99, green: 0.54, blue: 0.10), Color(red: 1.00, green: 0.80, blue: 0.22)],
            bgColors: [Color(red: 0.28, green: 0.15, blue: 0.10), Color(red: 0.16, green: 0.10, blue: 0.08)]
        ),
        HSChannelTile(
            name: "Star Bharat",
            subtitle: "भुला दे डर",
            iconName: "star.fill",
            accentColors: [Color(red: 0.16, green: 0.56, blue: 0.96), Color(red: 0.42, green: 0.80, blue: 1.00)],
            bgColors: [Color(red: 0.10, green: 0.16, blue: 0.28), Color(red: 0.07, green: 0.10, blue: 0.18)]
        )
    ]

    // 32. Real Tales, Real Terror (IMG_0450)
    private let realTalesRow: [HSPosterItem] = [
        HSPosterItem(title: "Chakravartin\nAshoka Samrat", imageName: "b5", colors: [Color(red: 0.72, green: 0.46, blue: 0.22), Color(red: 0.22, green: 0.12, blue: 0.08)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "RAID", imageName: "b6", colors: [Color(red: 0.62, green: 0.50, blue: 0.34), Color(red: 0.18, green: 0.14, blue: 0.10)]),
        HSPosterItem(title: "VEERAPPAN", subtitle: "NO VILLAIN LIKE HIM EVER EXISTED", imageName: "b7", colors: [Color(red: 0.44, green: 0.38, blue: 0.16), Color(red: 0.14, green: 0.12, blue: 0.06)])
    ]

    // 33. Popular Shows with Genre Pills (IMG_0450)
    private let popularShowGenres = ["All", "Romance", "Drama", "Thriller", "Horror", "Comedy"]
    private let popularShowsCatalog: [HSPosterItem] = [
        HSPosterItem(title: "ये रिश्ता\nक्या कहलाता है", imageName: "b8", colors: [Color(red: 0.62, green: 0.36, blue: 0.24), Color(red: 0.18, green: 0.10, blue: 0.08)], bottomBadge: ("FREE FOR YOU", .freeForYou), genre: "Romance"),
        HSPosterItem(title: "अनुपमा", imageName: "b9", colors: [Color(red: 0.34, green: 0.64, blue: 0.72), Color(red: 0.14, green: 0.24, blue: 0.28)], bottomBadge: ("FREE FOR YOU", .freeForYou), genre: "Drama"),
        HSPosterItem(title: "Dil Ki\nBewafaiyaan", imageName: "b10", colors: [Color(red: 0.68, green: 0.16, blue: 0.38), Color(red: 0.18, green: 0.06, blue: 0.12)], bottomBadge: ("FREE FOR YOU", .freeForYou), genre: "Romance"),
        HSPosterItem(title: "Asur 2", subtitle: "Crime Thriller", imageName: "b6", colors: [Color(red: 0.68, green: 0.42, blue: 0.14), Color(red: 0.14, green: 0.10, blue: 0.07)], genre: "Thriller"),
        HSPosterItem(title: "Suhagan\nChudail", imageName: "b11", colors: [Color(red: 0.74, green: 0.12, blue: 0.16), Color(red: 0.18, green: 0.06, blue: 0.07)], bottomBadge: ("FREE FOR YOU", .freeForYou), genre: "Horror"),
        HSPosterItem(title: "Modern Family", imageName: "b2", colors: [Color(red: 0.22, green: 0.44, blue: 0.68), Color(red: 0.08, green: 0.14, blue: 0.22)], genre: "Comedy")
    ]

    // 34. Win or Lose? It's Personal (IMG_0451)
    private let winOrLoseRow: [HSPosterItem] = [
        HSPosterItem(title: "HAIKYU!!", imageName: "b11", colors: [Color(red: 0.76, green: 0.44, blue: 0.22), Color(red: 0.16, green: 0.14, blue: 0.18)], languageTag: "हिन्दी"),
        HSPosterItem(title: "THE 50", imageName: "b1", colors: [Color(red: 0.42, green: 0.34, blue: 0.22), Color(red: 0.12, green: 0.10, blue: 0.08)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "MY HERO\nACADEMIA", imageName: "b2", colors: [Color(red: 0.28, green: 0.24, blue: 0.36), Color(red: 0.10, green: 0.09, blue: 0.14)], languageTag: "हिन्दी")
    ]

    // 35. Best Of The Kapoors (IMG_0451)
    private let kapoorsRow: [HSPosterItem] = [
        HSPosterItem(title: "JAB WE MET", subtitle: "जब वी मेट", imageName: "b3", colors: [Color(red: 0.40, green: 0.44, blue: 0.52), Color(red: 0.14, green: 0.15, blue: 0.18)]),
        HSPosterItem(title: "Rang De\nBasanti", imageName: "b4", colors: [Color(red: 0.62, green: 0.48, blue: 0.34), Color(red: 0.20, green: 0.14, blue: 0.10)]),
        HSPosterItem(title: "HIGHWAY", imageName: "b5", colors: [Color(red: 0.72, green: 0.64, blue: 0.34), Color(red: 0.24, green: 0.22, blue: 0.10)])
    ]

    // 36. Zero Logic. Full Comedy. (IMG_0451)
    private let zeroLogicRow: [HSPosterItem] = [
        HSPosterItem(title: "Kis Kisko Pyaar\nKaroon 2", imageName: "b6", colors: [Color(red: 0.18, green: 0.54, blue: 0.52), Color(red: 0.10, green: 0.20, blue: 0.26)]),
        HSPosterItem(title: "VALATTY", subtitle: "TALE OF TAILS", imageName: "b7", colors: [Color(red: 0.14, green: 0.28, blue: 0.46), Color(red: 0.06, green: 0.10, blue: 0.18)], languageTag: "हिन्दी"),
        HSPosterItem(title: "PHIR\nHERA PHERI", imageName: "b8", colors: [Color(red: 0.46, green: 0.48, blue: 0.42), Color(red: 0.16, green: 0.18, blue: 0.16)])
    ]

    // 37. Mythology Epics (IMG_0452)
    private let mythologyEpicsRow: [HSPosterItem] = [
        HSPosterItem(title: "शनि", subtitle: "कर्मफल दाता", imageName: "b9", colors: [Color(red: 0.80, green: 0.48, blue: 0.14), Color(red: 0.22, green: 0.12, blue: 0.06)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "THE LEGEND OF\nHANUMAN", subtitle: "SEASON 7", imageName: "b10", colors: [Color(red: 0.20, green: 0.24, blue: 0.54), Color(red: 0.08, green: 0.08, blue: 0.20)]),
        HSPosterItem(title: "ब्रह्मास्त्र", subtitle: "BRAHMĀSTRA", imageName: "b11", colors: [Color(red: 0.54, green: 0.20, blue: 0.24), Color(red: 0.16, green: 0.06, blue: 0.09)])
    ]

    // 39. New on VideoStar (IMG_0452)
    private let newOnPlatformRow: [HSPosterItem] = [
        HSPosterItem(title: "SHAKTIMAAN", imageName: "b1", colors: [Color(red: 0.58, green: 0.42, blue: 0.18), Color(red: 0.12, green: 0.14, blue: 0.26)]),
        HSPosterItem(title: "YAMLA PAGLA\nDEEWANA 2", imageName: "b2", colors: [Color(red: 0.72, green: 0.28, blue: 0.10), Color(red: 0.18, green: 0.06, blue: 0.06)]),
        HSPosterItem(title: "TRIMUKHA", imageName: "b3", colors: [Color(red: 0.14, green: 0.30, blue: 0.30), Color(red: 0.05, green: 0.10, blue: 0.11)])
    ]

    // 40. Specials (Large 2-across Cards from IMG_0453)
    private let specialsLargeRow: [HSPosterItem] = [
        HSPosterItem(title: "VISHAKHA", subtitle: "VideoStar specials", imageName: "b4", colors: [Color(red: 0.32, green: 0.44, blue: 0.32), Color(red: 0.10, green: 0.12, blue: 0.10)], languageTag: "हिन्दी"),
        HSPosterItem(title: "POLICE\nPOLICE", subtitle: "SEASON 2", imageName: "b5", colors: [Color(red: 0.82, green: 0.24, blue: 0.10), Color(red: 0.22, green: 0.06, blue: 0.04)], languageTag: "हिन्दी"),
        HSPosterItem(title: "SPECIAL OPS", subtitle: "VideoStar specials", imageName: "b6", colors: [Color(red: 0.22, green: 0.28, blue: 0.40), Color(red: 0.08, green: 0.10, blue: 0.14)], languageTag: "हिन्दी")
    ]

    // 41. Free For You (IMG_0453)
    private let freeForYouRow: [HSPosterItem] = [
        HSPosterItem(title: "Dhamaal\nPati Patni Panga", imageName: "b7", colors: [Color(red: 0.46, green: 0.12, blue: 0.52), Color(red: 0.14, green: 0.05, blue: 0.18)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "BIGG BOSS", imageName: "b8", colors: [Color(red: 0.58, green: 0.38, blue: 0.18), Color(red: 0.14, green: 0.09, blue: 0.06)], bottomBadge: ("FREE FOR YOU", .freeForYou)),
        HSPosterItem(title: "ये रिश्ता\nक्या कहलाता है", imageName: "b9", colors: [Color(red: 0.62, green: 0.38, blue: 0.24), Color(red: 0.18, green: 0.10, blue: 0.08)], bottomBadge: ("FREE FOR YOU", .freeForYou))
    ]

    // 42. Popular in Kids (IMG_0454)
    private let popularKidsRow: [HSPosterItem] = [
        HSPosterItem(title: "Munki &\nTRUNK", imageName: "b10", colors: [Color(red: 0.14, green: 0.56, blue: 0.88), Color(red: 0.20, green: 0.46, blue: 0.20)]),
        HSPosterItem(title: "Ainbo", imageName: "b11", colors: [Color(red: 0.16, green: 0.36, blue: 0.54), Color(red: 0.48, green: 0.22, blue: 0.12)]),
        HSPosterItem(title: "DORA\nthe explorer", imageName: "b1", colors: [Color(red: 0.22, green: 0.64, blue: 0.26), Color(red: 0.12, green: 0.32, blue: 0.18)], languageTag: "हिन्दी")
    ]

    // 43. HBO Max Is Here (IMG_0454)
    private let hboMaxRow: [HSPosterItem] = [
        HSPosterItem(title: "Harry Potter", subtitle: "Philosopher's Stone", imageName: "b2", colors: [Color(red: 0.36, green: 0.26, blue: 0.18), Color(red: 0.10, green: 0.08, blue: 0.06)], showTop10Ribbon: true, topLeftTag: "HBO", languageTag: "हिन्दी"),
        HSPosterItem(title: "Harry Potter", subtitle: "Official Series Podcast", imageName: "b3", colors: [Color(red: 0.30, green: 0.10, blue: 0.20), Color(red: 0.12, green: 0.05, blue: 0.09)], bottomBadge: ("NEW RELEASE", .newRelease), topLeftTag: "HBO"),
        HSPosterItem(title: "LANTERNS", subtitle: "HBO ORIGINAL", imageName: "b4", colors: [Color(red: 0.34, green: 0.42, blue: 0.32), Color(red: 0.10, green: 0.14, blue: 0.12)], topLeftTag: "HBO", languageTag: "हिन्दी")
    ]

    // 44. Live News (IMG_0454)
    private let liveNewsRow: [HSLandscapeItem] = [
        HSLandscapeItem(title: "News18 India", subtitle: nil, topBadge: "NEWS18 इंडिया", durationOrMeta: nil, isLive: true, imageName: "b5", colors: [Color(red: 0.72, green: 0.08, blue: 0.10), Color(red: 0.24, green: 0.04, blue: 0.06)], showsMenu: false),
        HSLandscapeItem(title: "News18 MP Chhattisgarh", subtitle: nil, topBadge: "NEWS18 MP/CG", durationOrMeta: nil, isLive: true, imageName: "b6", colors: [Color(red: 0.78, green: 0.10, blue: 0.12), Color(red: 0.26, green: 0.04, blue: 0.06)], showsMenu: false),
        HSLandscapeItem(title: "CNBC TV18", subtitle: nil, topBadge: "MARKET LIVE", durationOrMeta: nil, isLive: true, imageName: "b7", colors: [Color(red: 0.08, green: 0.24, blue: 0.56), Color(red: 0.04, green: 0.10, blue: 0.24)], showsMenu: false)
    ]

    // Search & Flips
    private let searchTopics = ["India", "Hot & New", "Movies", "Shows", "Sports"]
    private let searchCatalog: [HSPosterItem] = [
        HSPosterItem(title: "Ramayana", subtitle: "Extended Version", imageName: "b8", colors: [Color(red: 0.42, green: 0.22, blue: 0.12), Color(red: 0.12, green: 0.08, blue: 0.06)], genre: "India"),
        HSPosterItem(title: "Premalu", subtitle: "Romance", imageName: "b5", colors: [Color(red: 0.75, green: 0.32, blue: 0.48), Color(red: 0.18, green: 0.09, blue: 0.14)], genre: "Hot & New"),
        HSPosterItem(title: "Harry Potter", subtitle: "Fantasy", imageName: "b3", colors: [Color(red: 0.62, green: 0.46, blue: 0.16), Color(red: 0.14, green: 0.11, blue: 0.07)], genre: "Movies"),
        HSPosterItem(title: "Asur 2", subtitle: "Crime Thriller", imageName: "b6", colors: [Color(red: 0.66, green: 0.38, blue: 0.14), Color(red: 0.14, green: 0.09, blue: 0.06)], genre: "Shows"),
        HSPosterItem(title: "3 Idiots", subtitle: "Comedy", imageName: "b9", colors: [Color(red: 0.74, green: 0.60, blue: 0.30), Color(red: 0.22, green: 0.18, blue: 0.10)], genre: "Movies"),
        HSPosterItem(title: "IND vs SL 3rd T20I", subtitle: "Cricket Highlights", imageName: "b1", colors: [Color(red: 0.08, green: 0.26, blue: 0.64), Color(red: 0.05, green: 0.08, blue: 0.16)], genre: "Sports"),
        HSPosterItem(title: "Anupama", subtitle: "StarPlus", imageName: "b9", colors: [Color(red: 0.34, green: 0.64, blue: 0.72), Color(red: 0.14, green: 0.24, blue: 0.28)], genre: "Shows"),
        HSPosterItem(title: "Shaktimaan", subtitle: "Classic Hero", imageName: "b1", colors: [Color(red: 0.58, green: 0.42, blue: 0.18), Color(red: 0.12, green: 0.14, blue: 0.26)], genre: "Shows")
    ]

    @State private var flips: [HSFlipClip] = [
        HSFlipClip(
            showTitle: "Laughter Chefs Unlimited Entertainment",
            episodeMeta: "S3 E46",
            ratingBadge: "Rated U/A 13+ • Crude Humour, Mild Language",
            synopsis: "A contestant's 'lost steam' hook is challenged with a humorous suggestion. Will they rise to the occasion?",
            colors: [Color(red: 0.22, green: 0.28, blue: 0.24), Color(red: 0.06, green: 0.06, blue: 0.08)],
            likes: 18400
        ),
        HSFlipClip(
            showTitle: "Bigg Boss Finale Moments",
            episodeMeta: "S18 Finale",
            ratingBadge: "Rated U/A 16+ • Drama",
            synopsis: "Late-night confrontation in the house turns into the most talked-about twist of the season.",
            colors: [Color(red: 0.35, green: 0.12, blue: 0.52), Color(red: 0.07, green: 0.06, blue: 0.12)],
            likes: 42900
        )
    ]

    // MARK: - Computed Helpers
    private var visibleForYouCards: [HSForYouCard] {
        guard selectedFeedChip != .all else { return forYouCards }
        let filtered = forYouCards.filter { $0.category == selectedFeedChip }
        return filtered.isEmpty ? forYouCards : filtered
    }

    private var filteredPopularMovies: [HSPosterItem] {
        guard selectedMovieGenre != "All" else { return popularMoviesCatalog }
        let list = popularMoviesCatalog.filter { $0.genre == selectedMovieGenre }
        return list.isEmpty ? popularMoviesCatalog : list
    }

    private var filteredPopularShows: [HSPosterItem] {
        guard selectedShowGenre != "All" else { return popularShowsCatalog }
        let list = popularShowsCatalog.filter { $0.genre == selectedShowGenre }
        return list.isEmpty ? popularShowsCatalog : list
    }

    private var shouldPauseAutoAdvance: Bool {
        selectedTab != .home
            || isUserDraggingForYou
            || activePlayer != nil
            || showAskSheet
            || showLoginSheet
            || showSubscribeSheet
            || showFeedbackSheet
    }

    private func isInWatchlist(title: String) -> Bool {
        let clean = title.replacingOccurrences(of: "\n", with: " ")
        return watchlistItems.contains { $0.title.replacingOccurrences(of: "\n", with: " ") == clean }
    }

    private func toggleWatchlist(title: String, subtitle: String? = nil, imageName: String = "b1", colors: [Color]) {
        let clean = title.replacingOccurrences(of: "\n", with: " ")
        withAnimation(.snappy) {
            if let idx = watchlistItems.firstIndex(where: { $0.title.replacingOccurrences(of: "\n", with: " ") == clean }) {
                watchlistItems.remove(at: idx)
            } else {
                watchlistItems.insert(
                    HSPosterItem(title: clean, subtitle: subtitle, imageName: imageName, colors: colors),
                    at: 0
                )
            }
        }
    }

    // MARK: - Body
    var body: some View {
        ZStack(alignment: .bottom) {
            theme.background.ignoresSafeArea()

            // Adaptive Top Ambient Aura
            if selectedTab == .home {
                VStack(spacing: 0) {
                    LinearGradient(
                        colors: theme.headerAura,
                        startPoint: .topLeading,
                        endPoint: .bottom
                    )
                    .frame(height: 280)
                    Spacer()
                }
                .ignoresSafeArea()
            }

            Group {
                switch selectedTab {
                case .home:
                    homeTabView
                case .flips:
                    flipsTabView
                case .search:
                    searchTabView
                case .mySpace:
                    mySpaceTabView
                }
            }

            // Floating Frosted Glass "TV | Movies | Sports ^" + "Ask" Bar
            if selectedTab == .home {
                if showFloatingChips {
                    floatingHomeBar
                        .padding(.horizontal, 18)
                        .padding(.bottom, 76)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    HStack {
                        Spacer()
                        Button {
                            withAnimation(.snappy) { showFloatingChips = true }
                        } label: {
                            Image(systemName: "chevron.up")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(theme.floatingIconText)
                                .frame(width: 40, height: 40)
                                .background(.ultraThinMaterial)
                                .background(theme.floatingGlassTint)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(theme.borderStroke, lineWidth: 0.9))
                                .shadow(color: theme.cardShadow, radius: 8, y: 4)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 76)
                }
            }

            // Floating Frosted Glass Bottom Navigation Capsule
            bottomTabBar
                .padding(.horizontal, 18)
                .padding(.bottom, 6)
        }
        .preferredColorScheme(appearanceMode.colorScheme)
        .onAppear {
            if activeForYouID == nil {
                activeForYouID = visibleForYouCards.first?.id
            }
            lastForYouInteraction = Date()
        }
        .onChange(of: selectedFeedChip) { _, _ in
            activeForYouID = visibleForYouCards.first?.id
            lastForYouInteraction = Date()
        }
        .onChange(of: activeForYouID) { _, _ in
            lastForYouInteraction = Date()
        }
        .onReceive(autoAdvanceHeartbeat) { now in
            guard !shouldPauseAutoAdvance else { return }
            let cards = visibleForYouCards
            guard cards.count > 1 else { return }
            guard now.timeIntervalSince(lastForYouInteraction) >= autoAdvanceInterval else { return }

            let currentIdx = cards.firstIndex(where: { $0.id == activeForYouID }) ?? 0
            let nextIdx = (currentIdx + 1) % cards.count
            lastForYouInteraction = now
            withAnimation(.easeInOut(duration: 0.45)) {
                activeForYouID = cards[nextIdx].id
            }
        }
        .sheet(isPresented: $showAskSheet) {
            askAssistantSheet.presentationDetents([.medium])
        }
        .sheet(isPresented: $showLoginSheet) {
            loginSheet.presentationDetents([.medium])
        }
        .sheet(isPresented: $showSubscribeSheet) {
            subscribeSheet.presentationDetents([.medium])
        }
        .sheet(isPresented: $showFeedbackSheet) {
            feedbackSheet.presentationDetents([.medium])
        }
        .sheet(item: $activePlayer) { destination in
            playerPreviewSheet(title: destination.title).presentationDetents([.medium])
        }
    }

    // MARK: - Home Tab
    private var homeTabView: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 26) {
                // Top Brand Pills
                HStack(spacing: 12) {
                    jioHotstarBrandPill
                    tadkaBrandPill
                }
                .padding(.horizontal, 14)
                .padding(.top, 10)

                // FOR YOU Stacked Deck Carousel
                forYouSection

                // 1–30. Existing Home Sections
                posterRailSection(title: "Inspired from Folklores & Myths", items: folkloreRow)
                posterRailSection(title: "New Shows for You", items: newShowsRow)
                landscapeRailSection(title: "Enter the Bigg Boss House", items: biggBossRow)
                posterRailSection(title: "Must-Watch in Bollywood", items: bollywoodRow)
                landscapeRailSection(title: "Non-Stop Sports", items: sportsRow)
                if !continueWatchingItems.isEmpty {
                    continueWatchingSection
                }
                tvShowsFreePromoBanner
                top10Section
                posterRailSection(title: "Peacock's Finest", items: peacockRow)
                hogwartsSpotlightSection
                ramayanaPromoSection
                posterRailSection(title: "Comedy Carnival", items: comedyRow)
                posterRailSection(title: "Colors Hindi Shows", items: colorsHindiRow)
                notSureWhatToWatchSection
                tadkaVerticalSection
                landscapeRailSection(title: "Latest TV Episodes", items: latestEpisodesRow)
                posterRailSection(title: "StarPlus Shows", items: starPlusRow)
                startupGameShowSection
                posterRailSection(title: "Dubbed & Loved", items: dubbedRow)
                landscapeRailSection(title: "Dekho 24×7", items: dekho24x7Row)
                posterRailSection(title: "Bingeworthy Crime Shows", items: crimeRow)
                feedbackBannerSection
                studiosSection
                popularMoviesSection
                posterRailSection(title: "Coming Soon", items: comingSoonRow)
                posterRailSection(title: "Reboots & Remakes", items: rebootsRow)
                posterRailSection(title: "You Felt That Too, Right?", items: youFeltRow)
                becauseYouWatchedSection
                languagesRailSection
                genresRailSection

                // 31. Popular Channels (IMG_0450)
                popularChannelsSection

                // 32. Real Tales, Real Terror (IMG_0450)
                posterRailSection(title: "Real Tales, Real Terror", items: realTalesRow)

                // 33. Popular Shows with Genre Pills (IMG_0450)
                popularShowsSection

                // 34. Win or Lose? It's Personal (IMG_0451)
                posterRailSection(title: "Win or Lose? It's Personal", items: winOrLoseRow)

                // 35. Best Of The Kapoors (IMG_0451)
                posterRailSection(title: "Best Of The Kapoors", items: kapoorsRow)

                // 36. Zero Logic. Full Comedy. (IMG_0451)
                posterRailSection(title: "Zero Logic. Full Comedy.", items: zeroLogicRow)

                // 37. Mythology Epics (IMG_0452)
                posterRailSection(title: "Mythology Epics", items: mythologyEpicsRow)

                // 38. Watchlist (IMG_0452)
                watchlistSection

                // 39. New on VideoStar (IMG_0452)
                posterRailSection(title: "New on \(HSChannelFilter.jioHotstar.rawValue)", items: newOnPlatformRow)

                // 40. Specials (Large 2-across Featured Cards — IMG_0453)
                specialsLargeSection

                // 41. Free For You (IMG_0453)
                posterRailSection(title: "Free For You", items: freeForYouRow)

                // 42. Popular in Kids (IMG_0454)
                posterRailSection(title: "Popular in Kids", items: popularKidsRow)

                // 43. HBO Max Is Here (IMG_0454)
                posterRailSection(title: "HBO Max Is Here", items: hboMaxRow)

                // 44. Live News (IMG_0454)
                landscapeRailSection(title: "Live News", items: liveNewsRow)
            }
            .padding(.bottom, 154)
        }
    }

    // MARK: - Top Brand Pills
    private var jioHotstarBrandPill: some View {
        let isSelected = selectedChannel == .jioHotstar
        return Button {
            withAnimation(.snappy) { selectedChannel = .jioHotstar }
        } label: {
            HStack(spacing: 8) {
                HSStarburstShape()
                    .fill(Color.white)
                    .frame(width: 24, height: 24)
                    .shadow(color: .white.opacity(0.5), radius: 3)

                Text(HSChannelFilter.jioHotstar.rawValue)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.05, green: 0.14, blue: 0.34).opacity(isSelected ? 0.96 : 0.72),
                        Color(red: 0.28, green: 0.07, blue: 0.26).opacity(isSelected ? 0.96 : 0.72)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: isSelected
                                ? [Color(red: 0.18, green: 0.56, blue: 1.0), Color(red: 0.85, green: 0.12, blue: 0.56)]
                                : [theme.borderStroke, theme.borderStroke],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: isSelected ? 1.6 : 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: theme.cardShadow, radius: 6, y: 3)
        }
        .buttonStyle(.plain)
    }

    private var tadkaBrandPill: some View {
        let isSelected = selectedChannel == .tadka
        return Button {
            withAnimation(.snappy) { selectedChannel = .tadka }
        } label: {
            HStack(spacing: 6) {
                HSStarburstShape()
                    .fill(Color.white)
                    .frame(width: 20, height: 20)

                Text(HSChannelFilter.tadka.rawValue)
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .tracking(0.2)
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.98, green: 0.02, blue: 0.44),
                        Color(red: 0.99, green: 0.14, blue: 0.16),
                        Color(red: 1.00, green: 0.72, blue: 0.02)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .opacity(isSelected ? 1.0 : 0.92)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(isSelected ? 0.55 : 0.0), lineWidth: 1.4)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: theme.cardShadow, radius: 6, y: 3)
        }
        .buttonStyle(.plain)
    }

    // MARK: - For You Stacked Deck Section (With Theme Toggle Button)
    private var forYouSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Text("For You")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(theme.primaryText)

                Spacer()

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    showSubscribeSheet = true
                } label: {
                    Text("Subscribe")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(theme.subscribeText)
                        .padding(.horizontal, 11)
                        .frame(height: 26)
                        .background(theme.subscribeBg)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(theme.subscribeText.opacity(0.40), lineWidth: 0.9)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)

                // Live Dark / Light Mode Toggle
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.25)) {
                        appearanceMode = effectiveIsDark ? .light : .dark
                    }
                } label: {
                    Image(systemName: effectiveIsDark ? "sun.max.fill" : "moon.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(effectiveIsDark ? .yellow : royalBlue)
                        .frame(width: 28, height: 28)
                        .background(theme.pillSurface)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Toggle Dark or Light Mode")

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    activePlayer = HSPlayerDestination(title: "Cast to TV")
                } label: {
                    Image(systemName: "tv.badge.wifi")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(theme.primaryText.opacity(0.92))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)

            GeometryReader { geo in
                let leadingPad: CGFloat = 16
                let cardSpacing: CGFloat = 8
                let cardWidth = max(276, geo.size.width - 52)
                let cardHeight: CGFloat = 446
                let stride = cardWidth + cardSpacing
                let trailingPad = max(leadingPad, geo.size.width - cardWidth - leadingPad)
                let cards = visibleForYouCards
                let totalCount = cards.count

                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: cardSpacing) {
                        ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                            forYouCardView(card)
                                .frame(width: cardWidth, height: cardHeight)
                                .visualEffect { content, proxy in
                                    let minX = proxy.frame(in: .scrollView(axis: .horizontal)).minX
                                    let progress = (minX - leadingPad) / stride

                                    if progress > 0 {
                                        let clamped = min(progress, 2.6)
                                        let scale = max(0.84, 1.0 - clamped * 0.062)
                                        let peekStep: CGFloat = 14
                                        let xOffset = progress * (peekStep - stride) + (cardWidth * (1.0 - scale)) * 0.5
                                        let dimAmount = -min(0.28, clamped * 0.12)
                                        let opacity: Double = progress > 2.0 ? max(0, 1.0 - Double(progress - 2.0) * 1.6) : 1.0

                                        return content
                                            .scaleEffect(scale, anchor: .center)
                                            .offset(x: xOffset)
                                            .brightness(dimAmount)
                                            .opacity(opacity)
                                    } else {
                                        let scale = max(0.95, 1.0 + progress * 0.04)
                                        let dimAmount = -min(0.22, abs(progress) * 0.18)

                                        return content
                                            .scaleEffect(scale, anchor: .trailing)
                                            .offset(x: 0)
                                            .brightness(dimAmount)
                                            .opacity(1.0)
                                    }
                                }
                                .zIndex(Double(totalCount - index))
                                .id(card.id)
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.leading, leadingPad, for: .scrollContent)
                .contentMargins(.trailing, trailingPad, for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $activeForYouID)
                .trackScrollDragging($isUserDraggingForYou, lastInteraction: $lastForYouInteraction)
            }
            .frame(height: 452)
        }
    }

    private func forYouCardView(_ card: HSForYouCard) -> some View {
        let isSaved = isInWatchlist(title: card.title)

        return ZStack(alignment: .bottomLeading) {
            GeometryReader { proxy in
                Group {
                    if UIImage(named: card.imageName) != nil {
                        Image(card.imageName).resizable().scaledToFill()
                    } else {
                        ZStack {
                            LinearGradient(colors: card.backdropColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                            if card.titleStyle == .sportsHeadline {
                                ZStack {
                                    Capsule()
                                        .fill(LinearGradient(colors: [Color.cyan.opacity(0.65), Color.blue.opacity(0.1)], startPoint: .topTrailing, endPoint: .bottomLeading))
                                        .frame(width: proxy.size.width * 1.25, height: 10)
                                        .rotationEffect(.degrees(-32))
                                        .offset(x: -20, y: -90)
                                    Capsule()
                                        .fill(LinearGradient(colors: [Color.orange.opacity(0.85), Color.yellow.opacity(0.2)], startPoint: .topTrailing, endPoint: .bottomLeading))
                                        .frame(width: proxy.size.width * 1.2, height: 7)
                                        .rotationEffect(.degrees(-32))
                                        .offset(x: 20, y: -40)
                                }
                            } else {
                                RadialGradient(colors: [Color.white.opacity(0.18), Color.clear], center: .init(x: 0.55, y: 0.28), startRadius: 10, endRadius: proxy.size.width * 0.72)
                            }
                        }
                    }
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
            }

            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.0),
                    .init(color: .black.opacity(0.05), location: 0.42),
                    .init(color: cardFooterBg.opacity(0.82), location: 0.68),
                    .init(color: cardFooterBg.opacity(0.98), location: 0.82),
                    .init(color: cardFooterBg, location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center) {
                    if let badge = card.topLeftBadge {
                        HStack(spacing: 6) {
                            Image(systemName: badge.iconName)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(badge.iconColor)
                            Text(badge.text)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 10)
                        .frame(height: 28)
                        .background(Color.black.opacity(0.58))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    Spacer()
                    if let studio = card.topRightStudioText {
                        Text(studio)
                            .font(.system(size: 13, weight: .black))
                            .foregroundColor(.white.opacity(0.85))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color.black.opacity(0.35))
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                }
                .padding(.top, 14)

                Spacer()

                if let tag = card.gradientTagText {
                    Text(tag)
                        .font(.system(size: 12, weight: .heavy))
                        .tracking(0.3)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3.5)
                        .background(
                            LinearGradient(
                                colors: [Color(red: 0.14, green: 0.48, blue: 0.98), Color(red: 0.48, green: 0.28, blue: 0.86), Color(red: 0.88, green: 0.18, blue: 0.48)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                        .padding(.bottom, 6)
                }

                forYouTitleView(for: card)

                if let subtitle = card.subtitleLine, card.titleStyle == .sportsHeadline {
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.86))
                        .lineLimit(1)
                        .padding(.top, 5)
                }

                Text(card.metadataLine)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.62))
                    .lineLimit(1)
                    .padding(.top, 4)

                if let proof = card.socialProof {
                    HStack(spacing: 6) {
                        Image(systemName: proof.iconName)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(proof.iconColor)
                        Text(proof.text)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.92))
                    }
                    .padding(.top, 6)
                }

                HStack(spacing: 10) {
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        if card.ctaTitle == "Subscribe to Watch" {
                            showSubscribeSheet = true
                        } else {
                            activePlayer = HSPlayerDestination(title: card.title.replacingOccurrences(of: "\n", with: " "))
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill").font(.system(size: 12.5, weight: .bold))
                            Text(card.ctaTitle).font(.system(size: 15, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(Color.white.opacity(0.14))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.white.opacity(0.16), lineWidth: 0.9))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    if card.showsWatchlistButton {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            toggleWatchlist(
                                title: card.title,
                                subtitle: card.subtitleLine,
                                imageName: card.imageName,
                                colors: card.backdropColors
                            )
                        } label: {
                            Image(systemName: isSaved ? "checkmark" : "plus")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 46, height: 46)
                                .background(Color.white.opacity(0.14))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.white.opacity(0.16), lineWidth: 0.9))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 16)
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 0.9))
        .shadow(color: theme.cardShadow, radius: 14, x: -4, y: 6)
    }

    @ViewBuilder
    private func forYouTitleView(for card: HSForYouCard) -> some View {
        switch card.titleStyle {
        case .sportsHeadline:
            Text(card.title).font(.system(size: 19, weight: .bold)).foregroundColor(.white).lineSpacing(1.5).lineLimit(2)
        case .harryPotter:
            VStack(alignment: .leading, spacing: 2) {
                if let overline = card.overlineText {
                    Text(overline).font(.system(size: 10, weight: .bold)).tracking(1.2).foregroundColor(Color(red: 0.90, green: 0.78, blue: 0.56))
                }
                Text(card.title).font(.system(size: 32, weight: .bold, design: .serif)).foregroundColor(Color(red: 0.94, green: 0.84, blue: 0.62))
                if let sub = card.subtitleLine {
                    Text(sub).font(.system(size: 10, weight: .semibold, design: .serif)).tracking(0.8).foregroundColor(Color(red: 0.94, green: 0.84, blue: 0.62).opacity(0.9))
                }
            }
        case .italicScript:
            Text(card.title).font(.system(size: 28, weight: .medium, design: .serif)).italic().foregroundColor(.white).lineSpacing(1)
        case .premaluGold:
            Text(card.title).font(.system(size: 34, weight: .heavy, design: .rounded)).italic().foregroundColor(Color(red: 0.98, green: 0.78, blue: 0.18))
        case .doraemonCyan:
            Text(card.title).font(.system(size: 30, weight: .black, design: .rounded)).foregroundColor(Color(red: 0.14, green: 0.66, blue: 0.98))
        case .stackedCyan:
            Text(card.title).font(.system(size: 28, weight: .black)).foregroundColor(Color(red: 0.08, green: 0.86, blue: 0.92)).lineSpacing(-2)
        case .ramayanaEpic:
            VStack(alignment: .leading, spacing: 2) {
                if let overline = card.overlineText {
                    Text(overline).font(.system(size: 9.5, weight: .bold)).tracking(1.6).foregroundColor(Color(red: 0.92, green: 0.76, blue: 0.44))
                }
                Text(card.title).font(.system(size: 32, weight: .bold, design: .serif)).foregroundColor(Color(red: 0.94, green: 0.76, blue: 0.42))
            }
        }
    }

    // MARK: - Reusable Portrait Poster Rail (3-across with right peek)
    private func posterRailSection(title: String, items: [HSPosterItem]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items) { item in
                        posterCardView(item, width: 118, height: 164)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func posterCardView(
        _ item: HSPosterItem,
        width: CGFloat,
        height: CGFloat,
        showPlayCircle: Bool = false,
        titleFontSize: CGFloat = 13.5
    ) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            activePlayer = HSPlayerDestination(title: item.title.replacingOccurrences(of: "\n", with: " "))
        } label: {
            ZStack {
                if !item.imageName.isEmpty, UIImage(named: item.imageName) != nil {
                    Image(item.imageName).resizable().scaledToFill()
                } else {
                    LinearGradient(colors: item.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    RadialGradient(colors: [Color.white.opacity(0.16), .clear], center: .init(x: 0.5, y: 0.25), startRadius: 6, endRadius: width * 0.8)
                }

                LinearGradient(
                    colors: [.clear, .black.opacity(0.25), .black.opacity(0.84)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack {
                    HStack(alignment: .top) {
                        if let tag = item.topLeftTag {
                            Text(tag)
                                .font(.system(size: 8.5, weight: .black))
                                .foregroundColor(.white.opacity(0.9))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Color.black.opacity(0.45))
                                .clipShape(RoundedRectangle(cornerRadius: 3))
                                .padding(6)
                        }
                        Spacer()
                        if item.showTop10Ribbon {
                            VStack(spacing: -2) {
                                Text("TOP").font(.system(size: 8, weight: .black))
                                Text("10").font(.system(size: 13, weight: .black))
                            }
                            .foregroundColor(.white)
                            .frame(width: 26, height: 30)
                            .background(LinearGradient(colors: [Color(red: 0.45, green: 0.22, blue: 0.92), hotPink], startPoint: .top, endPoint: .bottom))
                            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 0, bottomLeadingRadius: 6, bottomTrailingRadius: 0, topTrailingRadius: 8))
                        }
                    }

                    Spacer()

                    VStack(spacing: 4) {
                        if let subtitle = item.subtitle {
                            Text(subtitle)
                                .font(.system(size: titleFontSize > 16 ? 10.5 : 8.5, weight: .semibold))
                                .foregroundColor(subtitle.lowercased().contains("special") ? Color.cyan : .white.opacity(0.82))
                                .lineLimit(1)
                        }

                        Text(item.title)
                            .font(.system(size: titleFontSize, weight: .heavy))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .shadow(color: .black.opacity(0.6), radius: 2, y: 1)

                        if let lang = item.languageTag {
                            Text(lang)
                                .font(.system(size: titleFontSize > 16 ? 13 : 11, weight: .semibold))
                                .foregroundColor(.white.opacity(0.92))
                        }

                        if let badge = item.bottomBadge {
                            posterBadgePill(text: badge.text, style: badge.style)
                                .padding(.top, 2)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, showPlayCircle ? 36 : 10)
                }

                if showPlayCircle {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Circle()
                                .fill(Color.black.opacity(0.45))
                                .frame(width: 28, height: 28)
                                .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 0.8))
                                .overlay(
                                    Image(systemName: "play.fill")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white)
                                        .offset(x: 1)
                                )
                                .padding(8)
                        }
                    }
                }
            }
            .frame(width: width, height: height)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .shadow(color: theme.cardShadow.opacity(effectiveIsDark ? 0.0 : 0.7), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                toggleWatchlist(title: item.title, subtitle: item.subtitle, imageName: item.imageName, colors: item.colors)
            } label: {
                Label(
                    isInWatchlist(title: item.title) ? "Remove from Watchlist" : "Add to Watchlist",
                    systemImage: isInWatchlist(title: item.title) ? "minus.circle" : "plus.circle"
                )
            }
        }
    }

    private func posterBadgePill(text: String, style: HSPosterBadgeStyle) -> some View {
        let isPink = (style == .newRelease || style == .newlyAdded || style == .newEpisode)
        return Text(text)
            .font(.system(size: 8.5, weight: .heavy))
            .tracking(0.2)
            .foregroundColor(isPink ? .white : freeGold)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(isPink ? hotPink : Color.black.opacity(0.76))
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }

    // MARK: - Reusable Landscape 16:9 Rail
    private func landscapeRailSection(title: String, items: [HSLandscapeItem]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(items) { item in
                        landscapeCardView(item)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func landscapeCardView(_ item: HSLandscapeItem, forceLightText: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                activePlayer = HSPlayerDestination(title: item.title)
            } label: {
                ZStack {
                    if !item.imageName.isEmpty, UIImage(named: item.imageName) != nil {
                        Image(item.imageName).resizable().scaledToFill()
                    } else {
                        LinearGradient(colors: item.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    }

                    LinearGradient(colors: [.black.opacity(0.15), .clear, .black.opacity(0.78)], startPoint: .top, endPoint: .bottom)

                    VStack(alignment: .leading) {
                        if let topBadge = item.topBadge {
                            Text(topBadge)
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundColor(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Color.black.opacity(0.55))
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                                .padding(8)
                        }

                        Spacer()

                        HStack(alignment: .center) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                                .shadow(color: .black, radius: 2)

                            Spacer()

                            if item.isLive {
                                HStack(spacing: 5) {
                                    Circle().fill(liveRed).frame(width: 7, height: 7)
                                    Text("LIVE")
                                        .font(.system(size: 11, weight: .heavy))
                                        .foregroundColor(.white)
                                }
                            } else if let dur = item.durationOrMeta {
                                Text(dur)
                                    .font(.system(size: 11.5, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.92))
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.bottom, 8)
                    }
                }
                .frame(width: 196, height: 112)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .shadow(color: theme.cardShadow.opacity(effectiveIsDark ? 0 : 0.7), radius: 4, y: 2)
            }
            .buttonStyle(.plain)

            HStack(alignment: .top, spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(forceLightText ? .white.opacity(0.94) : theme.primaryText)
                        .lineLimit(item.subtitle == nil ? 2 : 1)

                    if let sub = item.subtitle {
                        Text(sub)
                            .font(.system(size: 11.5))
                            .foregroundColor(forceLightText ? .white.opacity(0.65) : theme.secondaryText)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 0)

                if item.showsMenu {
                    Menu {
                        Button("Play Episode") { activePlayer = HSPlayerDestination(title: item.title) }
                        Button(isInWatchlist(title: item.title) ? "Remove from Watchlist" : "Add to Watchlist") {
                            toggleWatchlist(title: item.title, subtitle: item.subtitle, imageName: item.imageName, colors: item.colors)
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .rotationEffect(.degrees(90))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(forceLightText ? .white.opacity(0.75) : theme.secondaryText)
                            .frame(width: 22, height: 22)
                    }
                }
            }
            .frame(width: 196, alignment: .leading)
        }
    }

    // MARK: - 6. Continue Watching
    private var continueWatchingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Continue Watching for Abhisek")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(continueWatchingItems) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                activePlayer = HSPlayerDestination(title: item.languageLabel ?? item.title)
                            } label: {
                                ZStack(alignment: .bottomLeading) {
                                    if !item.imageName.isEmpty, UIImage(named: item.imageName) != nil {
                                        Image(item.imageName).resizable().scaledToFill()
                                    } else {
                                        LinearGradient(colors: item.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                                        Text(item.languageLabel ?? item.title)
                                            .font(.system(size: 14, weight: .heavy))
                                            .foregroundColor(.white.opacity(0.92))
                                            .padding(.horizontal, 10)
                                    }

                                    LinearGradient(colors: [.clear, .black.opacity(0.72)], startPoint: .center, endPoint: .bottom)

                                    VStack(alignment: .leading, spacing: 8) {
                                        Image(systemName: "play.fill")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(.leading, 10)

                                        GeometryReader { barGeo in
                                            ZStack(alignment: .leading) {
                                                Rectangle().fill(Color.white.opacity(0.28))
                                                Rectangle().fill(royalBlue).frame(width: barGeo.size.width * item.progress)
                                            }
                                        }
                                        .frame(height: 3)
                                    }
                                }
                                .frame(width: 196, height: 112)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)

                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(.system(size: 13.5, weight: .semibold))
                                        .foregroundColor(theme.primaryText)
                                        .lineLimit(1)

                                    Text(item.timeLeft)
                                        .font(.system(size: 11.5))
                                        .foregroundColor(theme.secondaryText)
                                }

                                Spacer()

                                Menu {
                                    Button("Resume Watching") {
                                        activePlayer = HSPlayerDestination(title: item.title)
                                    }
                                    Button("Remove from Row", role: .destructive) {
                                        withAnimation(.snappy) {
                                            continueWatchingItems.removeAll { $0.id == item.id }
                                        }
                                    }
                                } label: {
                                    Image(systemName: "ellipsis")
                                        .rotationEffect(.degrees(90))
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(theme.secondaryText)
                                        .frame(width: 24, height: 24)
                                }
                            }
                            .frame(width: 196)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - 7. TV SHOWS now FREE FOR YOU Banner
    private var tvShowsFreePromoBanner: some View {
        Button {
            withAnimation(.snappy) { selectedFeedChip = .tv }
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .center, spacing: 4) {
                    Text("TV SHOWS").font(.system(size: 15, weight: .black)).foregroundColor(.white)
                    Text("now").font(.system(size: 11, weight: .semibold)).foregroundColor(.white.opacity(0.9))
                    Text("FREE FOR YOU")
                        .font(.system(size: 9.5, weight: .heavy))
                        .foregroundColor(freeGold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.45))
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(freeGold.opacity(0.75), lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                }
                .frame(maxWidth: .infinity)

                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(red: 0.08, green: 0.07, blue: 0.16))
                    .frame(width: 72, height: 90)
                    .overlay(
                        VStack(spacing: 4) {
                            Text("Free For You").font(.system(size: 8.5, weight: .bold)).foregroundColor(.white)
                            HStack(spacing: 3) {
                                RoundedRectangle(cornerRadius: 2).fill(Color.orange.opacity(0.8)).frame(width: 18, height: 24)
                                RoundedRectangle(cornerRadius: 2).fill(Color.pink.opacity(0.8)).frame(width: 18, height: 24)
                                RoundedRectangle(cornerRadius: 2).fill(Color.cyan.opacity(0.8)).frame(width: 18, height: 24)
                            }
                        }
                    )
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.4), lineWidth: 1.5))
                    .offset(y: 6)

                VStack(alignment: .center, spacing: 3) {
                    Text("HAR DIN").font(.system(size: 10, weight: .bold)).foregroundColor(.white.opacity(0.9))
                    Text("TYOHAAR").font(.system(size: 14, weight: .black)).foregroundColor(.white)
                    HStack(spacing: 3) {
                        HSStarburstShape().fill(.white).frame(width: 11, height: 11)
                        Text(HSChannelFilter.jioHotstar.rawValue).font(.system(size: 10.5, weight: .semibold)).foregroundColor(.white)
                    }
                    .padding(.top, 2)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 12)
            .frame(height: 104)
            .background(
                LinearGradient(
                    colors: [Color(red: 0.10, green: 0.10, blue: 0.36), Color(red: 0.24, green: 0.12, blue: 0.48), Color(red: 0.18, green: 0.08, blue: 0.34)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 8. Top 10 in India Today
    private var top10Section: some View {
        let items = top10ByLanguage[selectedTop10Language] ?? top10ByLanguage["Hindi"] ?? []
        return VStack(alignment: .leading, spacing: 14) {
            Text("Top 10 in India Today")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            filterChipRail(options: top10Languages, selected: $selectedTop10Language)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 14) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        ZStack(alignment: .bottomLeading) {
                            posterCardView(item, width: 126, height: 174)
                                .padding(.leading, 18)

                            Text("\(index + 1)")
                                .font(.system(size: 62, weight: .black))
                                .foregroundColor(effectiveIsDark ? .white.opacity(0.92) : Color(red: 0.10, green: 0.12, blue: 0.20))
                                .shadow(color: effectiveIsDark ? .black.opacity(0.9) : .white.opacity(0.9), radius: 4, x: 1, y: 1)
                                .offset(x: 0, y: 12)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            }
        }
    }

    // Reusable Filter Chip Row (Top 10, Popular Movies, Popular Shows)
    private func filterChipRail(options: [String], selected: Binding<String>) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(options, id: \.self) { option in
                    let active = selected.wrappedValue == option
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.snappy) { selected.wrappedValue = option }
                    } label: {
                        Text(option)
                            .font(.system(size: 13.5, weight: active ? .bold : .medium))
                            .foregroundColor(active ? .white : theme.secondaryText)
                            .padding(.horizontal, 16)
                            .frame(height: 36)
                            .background(active ? theme.activeChipBg : theme.cardSurface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .stroke(active ? theme.activeBorderStroke : theme.borderStroke, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - 10. Welcome to Hogwarts! Spotlight
    private var hogwartsSpotlightSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            ZStack(alignment: .bottomLeading) {
                LinearGradient(
                    colors: [Color(red: 0.16, green: 0.12, blue: 0.08), Color(red: 0.08, green: 0.07, blue: 0.07)],
                    startPoint: .topTrailing,
                    endPoint: .bottomLeading
                )

                VStack {
                    HStack {
                        Spacer()
                        VStack(alignment: .trailing, spacing: 1) {
                            Text("PRESENTED BY").font(.system(size: 7.5, weight: .semibold)).foregroundColor(.white.opacity(0.65))
                            Text("KOHLER").font(.system(size: 11, weight: .black)).foregroundColor(.white)
                        }
                        .padding(14)
                    }
                    Spacer()
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome to Hogwarts!").font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                    Text("Enter the world of wonder").font(.system(size: 14)).foregroundColor(.white.opacity(0.76))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 10)
            }
            .frame(height: 156)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(hogwartsRow) { item in
                        posterCardView(item, width: 120, height: 170)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 16)
        }
        .background(Color(red: 0.08, green: 0.07, blue: 0.07))
    }

    // MARK: - 11. Watch Ramayana Extended Version Promo Card
    private var ramayanaPromoSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    VStack(spacing: 6) {
                        Text("NAMIT MALHOTRA'S").font(.system(size: 7.5, weight: .bold)).tracking(1.1).foregroundColor(freeGold.opacity(0.8))
                        Text("Ramayana").font(.system(size: 20, weight: .bold, design: .serif)).foregroundColor(freeGold)
                        Text("NOW STREAMING").font(.system(size: 8.5, weight: .heavy)).foregroundColor(freeGold).padding(.top, 6)
                    }
                    .frame(width: 118, height: 118)
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                    ForEach(
                        [
                            ("Battle of Lanka", [Color(red: 0.48, green: 0.32, blue: 0.14), Color(red: 0.14, green: 0.09, blue: 0.05)]),
                            ("Forest Exile", [Color(red: 0.24, green: 0.40, blue: 0.18), Color(red: 0.10, green: 0.14, blue: 0.08)]),
                            ("Golden Throne", [Color(red: 0.54, green: 0.36, blue: 0.12), Color(red: 0.16, green: 0.10, blue: 0.05)])
                        ],
                        id: \.0
                    ) { sceneTitle, colors in
                        ZStack(alignment: .bottomLeading) {
                            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                            Text(sceneTitle).font(.system(size: 10, weight: .semibold)).foregroundColor(.white.opacity(0.85)).padding(8)
                        }
                        .frame(width: 118, height: 118)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.horizontal, 14)
            }

            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(LinearGradient(colors: [royalBlue, hotPink], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 40, height: 40)
                    .overlay(
                        VStack(spacing: 1) {
                            HSStarburstShape().fill(.white).frame(width: 14, height: 14)
                            Text("VS").font(.system(size: 8, weight: .black)).foregroundColor(.white)
                        }
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Watch Ramayana").font(.system(size: 14.5, weight: .bold)).foregroundColor(theme.primaryText)
                    Text("The Extended Version").font(.system(size: 12)).foregroundColor(theme.secondaryText)
                }

                Spacer()

                Button {
                    activePlayer = HSPlayerDestination(title: "Ramayana: The Extended Version")
                } label: {
                    Text("Watch Now")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(theme.primaryText)
                        .padding(.horizontal, 16)
                        .frame(height: 36)
                        .background(theme.pillSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
        }
        .padding(.vertical, 14)
        .background(theme.cardSurface)
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(theme.borderStroke, lineWidth: effectiveIsDark ? 0 : 1))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: theme.cardShadow.opacity(effectiveIsDark ? 0 : 0.7), radius: 6, y: 2)
        .padding(.horizontal, 12)
    }

    // MARK: - 14. Not sure what to watch?
    private var notSureWhatToWatchSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "mic.badge.plus").font(.system(size: 18, weight: .semibold)).foregroundColor(theme.primaryText)
                Text("Not sure what to watch?").font(.system(size: 19, weight: .bold)).foregroundColor(theme.primaryText)
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        ForEach(watchSuggestionsRow1, id: \.self) { prompt in
                            suggestionChipButton(prompt)
                        }
                    }
                    HStack(spacing: 10) {
                        ForEach(watchSuggestionsRow2, id: \.self) { prompt in
                            suggestionChipButton(prompt)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }

            Button {
                askPrompt = ""
                showAskSheet = true
            } label: {
                HStack(spacing: 6) {
                    Text("Ask more on ChatGPT").font(.system(size: 14, weight: .medium))
                    Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(theme.secondaryText)
                .padding(.horizontal, 16)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 16)
        .background(LinearGradient(colors: theme.aiWidgetBg, startPoint: .topLeading, endPoint: .bottomTrailing))
    }

    private func suggestionChipButton(_ prompt: String) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            askPrompt = prompt
            askReply = "Here are the top matches for \"\(prompt)\": Harry Potter, Pyaar Ka Pressure Cooker, Asur 2, and 3 Idiots."
            showAskSheet = true
        } label: {
            Text(prompt)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 14)
                .frame(height: 38)
                .background(effectiveIsDark ? Color.white.opacity(0.11) : Color.white)
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(theme.borderStroke, lineWidth: 0.9))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 15. Best of APStreaming 🔥
    private var tadkaVerticalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Best of \(HSChannelFilter.tadka.rawValue) 🔥")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(tadkaVerticalRow) { item in
                        posterCardView(item, width: 122, height: 212, showPlayCircle: true)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - 18. Startup Game Show
    private var startupGameShowSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            ZStack(alignment: .bottomLeading) {
                RadialGradient(
                    colors: [Color(red: 0.44, green: 0.16, blue: 0.68), Color(red: 0.16, green: 0.08, blue: 0.30)],
                    center: .init(x: 0.78, y: 0.38),
                    startRadius: 10,
                    endRadius: 220
                )

                VStack {
                    HStack {
                        Spacer()
                        VStack(alignment: .trailing, spacing: 1) {
                            Text("KAL KE").font(.system(size: 9, weight: .bold)).foregroundColor(.white)
                            Text("KROREPATI").font(.system(size: 13, weight: .black)).foregroundColor(.yellow)
                            Text("Shubh Labh").font(.system(size: 9, weight: .semibold)).foregroundColor(hotPink)
                        }
                        .padding(14)
                    }
                    Spacer()
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Startup Game Show").font(.system(size: 21, weight: .bold)).foregroundColor(.white)
                    Text("Multiple rounds. Investors pitch to\nfounders in the finale").font(.system(size: 13)).foregroundColor(.white.opacity(0.78))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 10)
            }
            .frame(height: 156)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(startupRow) { item in
                        landscapeCardView(item, forceLightText: true)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 16)
        }
        .background(Color(red: 0.15, green: 0.08, blue: 0.28))
    }

    // MARK: - 22. Feedback Banner
    private var feedbackBannerSection: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            feedbackSubmitted = false
            showFeedbackSheet = true
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(LinearGradient(colors: [royalBlue, hotPink], startPoint: .top, endPoint: .bottom), lineWidth: 2)
                        .frame(width: 42, height: 60)

                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                        Image(systemName: "star.fill")
                        Image(systemName: "star.fill")
                    }
                    .font(.system(size: 8))
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 5)
                    .background(LinearGradient(colors: [royalBlue, hotPink], startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .offset(x: 12, y: 4)
                }
                .frame(width: 60)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Tell us about your \(HSChannelFilter.jioHotstar.rawValue) app experience")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(theme.primaryText)
                        .multilineTextAlignment(.leading)

                    HStack(spacing: 4) {
                        Text("Share Feedback").font(.system(size: 14, weight: .semibold))
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(royalBlue)
                }

                Spacer()
            }
            .padding(16)
            .background(theme.cardSurface)
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(theme.borderStroke, lineWidth: effectiveIsDark ? 0 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: theme.cardShadow.opacity(effectiveIsDark ? 0 : 0.6), radius: 5, y: 2)
            .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 23. Studios
    private var studiosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Studios")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            HStack(spacing: 10) {
                ForEach(studios, id: \.self) { studio in
                    Button {
                        activePlayer = HSPlayerDestination(title: studio)
                    } label: {
                        Text(studio)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(studio.contains("Specials") ? (effectiveIsDark ? Color.cyan : royalBlue) : theme.primaryText)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                            .padding(.horizontal, 6)
                            .frame(maxWidth: .infinity)
                            .frame(height: 68)
                            .background(theme.cardSurface)
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(theme.borderStroke, lineWidth: effectiveIsDark ? 0 : 1))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - 24. Popular Movies
    private var popularMoviesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Popular Movies")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            filterChipRail(options: popularMovieGenres, selected: $selectedMovieGenre)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(filteredPopularMovies) { item in
                        posterCardView(item, width: 118, height: 164)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - 28. Because You Watched Vivah
    private var becauseYouWatchedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.52, green: 0.28, blue: 0.30), Color(red: 0.16, green: 0.09, blue: 0.10)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 34, height: 42)
                    .overlay(Text("VIVAH").font(.system(size: 7.5, weight: .black)).foregroundColor(.white))

                VStack(alignment: .leading, spacing: 1) {
                    Text("Because You Watched").font(.system(size: 12, weight: .medium)).foregroundColor(theme.secondaryText)
                    Text("Vivah").font(.system(size: 19, weight: .bold)).foregroundColor(theme.primaryText)
                }
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(becauseVivahRow) { item in
                        posterCardView(item, width: 118, height: 164)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - 29. Popular Languages
    private var languagesRailSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Popular Languages")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(languageTiles) { lang in
                        Button {
                            searchQuery = lang.englishSubtitle
                            selectedTab = .search
                        } label: {
                            ZStack(alignment: .leading) {
                                LinearGradient(colors: lang.colors, startPoint: .leading, endPoint: .trailing)

                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(lang.nativeTitle).font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                                        Text(lang.englishSubtitle).font(.system(size: 11.5)).foregroundColor(.white.opacity(0.70))
                                    }
                                    Spacer()
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 38))
                                        .foregroundColor(.white.opacity(0.16))
                                        .offset(y: 12)
                                }
                                .padding(.horizontal, 12)
                            }
                            .frame(width: 124, height: 74)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - 30. Popular Genres
    private var genresRailSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Popular Genres")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(genreTiles) { genre in
                        Button {
                            searchQuery = genre.title
                            selectedTab = .search
                        } label: {
                            ZStack(alignment: .bottomLeading) {
                                LinearGradient(colors: genre.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

                                HStack {
                                    Spacer()
                                    Image(systemName: genre.iconName)
                                        .font(.system(size: 32))
                                        .foregroundColor(.white.opacity(0.18))
                                        .padding(10)
                                }

                                Text(genre.title)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(10)
                            }
                            .frame(width: 124, height: 74)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - 31. NEW: Popular Channels (IMG_0450)
    private var popularChannelsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Popular Channels")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(popularChannels) { channel in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            activePlayer = HSPlayerDestination(title: "\(channel.name) Live Channel")
                        } label: {
                            ZStack {
                                LinearGradient(colors: channel.bgColors, startPoint: .topLeading, endPoint: .bottomTrailing)

                                VStack(spacing: 4) {
                                    Image(systemName: channel.iconName)
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundStyle(LinearGradient(colors: channel.accentColors, startPoint: .topLeading, endPoint: .bottomTrailing))

                                    Text(channel.name)
                                        .font(.system(size: 15, weight: .heavy))
                                        .foregroundColor(.white)
                                        .lineLimit(1)

                                    if let sub = channel.subtitle {
                                        Text(sub)
                                            .font(.system(size: 8.5, weight: .medium))
                                            .foregroundColor(.white.opacity(0.70))
                                            .lineLimit(1)
                                    }
                                }
                                .padding(.horizontal, 8)
                            }
                            .frame(width: 126, height: 82)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 0.8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - 33. NEW: Popular Shows with Genre Pills (IMG_0450)
    private var popularShowsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Popular Shows")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            filterChipRail(options: popularShowGenres, selected: $selectedShowGenre)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(filteredPopularShows) { item in
                        posterCardView(item, width: 118, height: 164)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - 38. NEW: Watchlist Section (IMG_0452)
    private var watchlistSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Watchlist")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(theme.primaryText)
                Spacer()
                if !watchlistItems.isEmpty {
                    Text("\(watchlistItems.count) saved")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(theme.secondaryText)
                }
            }
            .padding(.horizontal, 16)

            if watchlistItems.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "plus.square.on.square")
                        .font(.system(size: 18))
                        .foregroundColor(theme.secondaryText)
                    Text("Tap + on any For You card or hold a poster to save titles here.")
                        .font(.system(size: 13))
                        .foregroundColor(theme.secondaryText)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.cardSurface)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(theme.borderStroke, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.horizontal, 16)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(watchlistItems) { item in
                            ZStack(alignment: .topTrailing) {
                                posterCardView(item, width: 120, height: 168)

                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    withAnimation(.snappy) {
                                        watchlistItems.removeAll { $0.id == item.id }
                                    }
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(width: 22, height: 22)
                                        .background(Color.black.opacity(0.62))
                                        .clipShape(Circle())
                                }
                                .buttonStyle(.plain)
                                .padding(6)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }

    // MARK: - 40. NEW: Specials Large Featured 2-Across Cards (IMG_0453)
    private var specialsLargeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(HSChannelFilter.jioHotstar.rawValue) Specials")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(theme.primaryText)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(specialsLargeRow) { item in
                        posterCardView(item, width: 184, height: 256, titleFontSize: 21)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Floating Home Filter & Ask Pills
    private var floatingHomeBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 4) {
                ForEach([HSFeedChip.tv, .movies, .sports], id: \.self) { chip in
                    let active = selectedFeedChip == chip
                    Button {
                        withAnimation(.snappy) {
                            selectedFeedChip = active ? .all : chip
                        }
                    } label: {
                        Text(chip.rawValue)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(active ? (effectiveIsDark ? .black : .white) : theme.floatingIconText)
                            .padding(.horizontal, 11)
                            .frame(height: 34)
                            .background(active ? (effectiveIsDark ? Color.white : Color(red: 0.10, green: 0.12, blue: 0.20)) : Color.clear)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    withAnimation(.snappy) { showFloatingChips = false }
                } label: {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(theme.floatingIconText.opacity(0.85))
                        .frame(width: 28, height: 34)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 6)
            .frame(height: 46)
            .background(.ultraThinMaterial)
            .background(
                LinearGradient(
                    colors: effectiveIsDark
                        ? [Color(red: 0.14, green: 0.18, blue: 0.30).opacity(0.85), Color(red: 0.24, green: 0.14, blue: 0.32).opacity(0.85)]
                        : [Color.white.opacity(0.88), Color(red: 0.93, green: 0.95, blue: 1.0).opacity(0.88)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .overlay(Capsule().stroke(theme.borderStroke, lineWidth: 0.9))
            .clipShape(Capsule())
            .shadow(color: theme.cardShadow, radius: 10, y: 4)

            Spacer()

            Button {
                showAskSheet = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "mic.badge.plus").font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                    Text("Ask").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                }
                .padding(.horizontal, 16)
                .frame(height: 46)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.08, green: 0.26, blue: 0.52).opacity(0.95), Color(red: 0.34, green: 0.10, blue: 0.44).opacity(0.95)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(Capsule().stroke(LinearGradient(colors: [Color.cyan.opacity(0.5), hotPink.opacity(0.55)], startPoint: .leading, endPoint: .trailing), lineWidth: 1))
                .clipShape(Capsule())
                .shadow(color: theme.cardShadow, radius: 10, y: 4)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Flips Tab
    private var flipsTabView: some View {
        let clip = flips[flipIndex]
        let isLiked = likedFlipIDs.contains(clip.id)

        return ZStack(alignment: .bottomTrailing) {
            LinearGradient(colors: clip.colors, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                .onTapGesture { isFlipPaused.toggle() }

            VStack(alignment: .leading, spacing: 10) {
                Text(clip.ratingBadge)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.black.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .padding(.top, 12)

                Spacer()

                Text(clip.showTitle).font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                Text(clip.synopsis).font(.system(size: 13)).foregroundColor(.white.opacity(0.85)).lineLimit(3).padding(.trailing, 54)

                Button {
                    activePlayer = HSPlayerDestination(title: "\(clip.showTitle) • \(clip.episodeMeta)")
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                        Text("Watch Now").font(.system(size: 14, weight: .bold))
                        Text(clip.episodeMeta).font(.system(size: 12.5)).opacity(0.75)
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 18)
                    .frame(height: 44)
                    .background(Color.white)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 4)

                Capsule()
                    .fill(Color.white.opacity(0.25))
                    .frame(height: 3)
                    .overlay(alignment: .leading) {
                        Capsule().fill(hotPink).frame(width: 140, height: 3)
                    }
                    .padding(.top, 6)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 92)
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 18) {
                Button {
                    if isLiked { likedFlipIDs.remove(clip.id) } else { likedFlipIDs.insert(clip.id) }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: isLiked ? "heart.fill" : "heart").font(.system(size: 24)).foregroundColor(isLiked ? hotPink : .white)
                        Text("\(clip.likes + (isLiked ? 1 : 0))").font(.system(size: 11.5, weight: .semibold)).foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)

                Button { isFlipMuted.toggle() } label: {
                    VStack(spacing: 4) {
                        Image(systemName: isFlipMuted ? "speaker.slash.fill" : "speaker.wave.2.fill").font(.system(size: 22)).foregroundColor(.white)
                        Text(isFlipMuted ? "Mute" : "Sound").font(.system(size: 11.5)).foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)

                Button {
                    withAnimation(.snappy) {
                        flipIndex = (flipIndex + 1) % flips.count
                        isFlipPaused = false
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "forward.end.fill").font(.system(size: 20)).foregroundColor(.white)
                        Text("Next").font(.system(size: 11.5)).foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.trailing, 16)
            .padding(.bottom, 164)

            if isFlipPaused {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.white.opacity(0.85))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .allowsHitTesting(false)
            }
        }
    }

    // MARK: - Search Tab
    private var searchTabView: some View {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = searchCatalog.filter { card in
            let matchesQuery = trimmed.isEmpty
                || card.title.localizedCaseInsensitiveContains(trimmed)
                || (card.subtitle ?? "").localizedCaseInsensitiveContains(trimmed)
                || card.genre.localizedCaseInsensitiveContains(trimmed)
            let matchesTopic = selectedSearchTopic == "India" || card.genre == selectedSearchTopic
            return trimmed.isEmpty ? matchesTopic : matchesQuery
        }

        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundColor(theme.secondaryText)
                    TextField("Movies, shows and more", text: $searchQuery)
                        .foregroundColor(theme.primaryText)
                    if !searchQuery.isEmpty {
                        Button { searchQuery = "" } label: {
                            Image(systemName: "xmark.circle.fill").foregroundColor(theme.secondaryText)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Image(systemName: "mic.fill").foregroundColor(theme.primaryText.opacity(0.8))
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(theme.cardSurface)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(theme.borderStroke, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 16)
                .padding(.top, 10)

                Text("Popular Searches in")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(theme.primaryText)
                    .padding(.horizontal, 16)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(searchTopics, id: \.self) { topic in
                            let active = selectedSearchTopic == topic
                            Button {
                                withAnimation(.snappy) {
                                    selectedSearchTopic = topic
                                    searchQuery = ""
                                }
                            } label: {
                                Text(topic)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(active ? (effectiveIsDark ? .black : .white) : theme.primaryText)
                                    .padding(.horizontal, 14)
                                    .frame(height: 34)
                                    .background(active ? (effectiveIsDark ? Color.white : Color(red: 0.10, green: 0.12, blue: 0.20)) : theme.cardSurface)
                                    .overlay(Capsule().stroke(theme.borderStroke, lineWidth: active ? 0 : 1))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }

                if matches.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "film.stack").font(.system(size: 30)).foregroundColor(theme.secondaryText)
                        Text("No results found for \"\(searchQuery)\"").font(.system(size: 14, weight: .medium)).foregroundColor(theme.secondaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 48)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(matches) { card in
                            posterCardView(card, width: 168, height: 210)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 110)
        }
    }

    // MARK: - My Space Tab (Includes Theme Picker)
    private var mySpaceTabView: some View {
        VStack(spacing: 18) {
            HStack {
                HSStarburstShape().fill(theme.primaryText).frame(width: 24, height: 24)
                Spacer()
                Button { showLoginSheet = true } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "gearshape")
                        Text("Help & Settings").font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(theme.primaryText)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)

            // Appearance Picker (System / Dark / Light)
            Picker("Appearance", selection: $appearanceMode) {
                ForEach(HSAppearanceMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)

            Spacer()

            RoundedRectangle(cornerRadius: 20)
                .fill(theme.cardSurface)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(theme.borderStroke, lineWidth: 1))
                .frame(width: 240, height: 132)
                .overlay(
                    VStack(spacing: 8) {
                        Image(systemName: isLoggedIn ? "person.crop.circle.badge.checkmark" : "tv.and.hifispeaker.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(LinearGradient(colors: [royalBlue, hotPink], startPoint: .leading, endPoint: .trailing))
                        Text("Watchlist: \(watchlistItems.count) titles")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(theme.secondaryText)
                    }
                )

            Text(isLoggedIn ? "Welcome Back, Abhisek!" : "Login to \(HSChannelFilter.jioHotstar.rawValue)")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(theme.primaryText)

            Text(isLoggedIn ? "Your watchlist, continue watching, and personalised picks are synced." : "Start watching from where you left off, personalise for kids and more")
                .font(.system(size: 14))
                .foregroundColor(theme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)

            Button {
                if isLoggedIn { isLoggedIn = false } else { showLoginSheet = true }
            } label: {
                Text(isLoggedIn ? "Log Out" : "Log In")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 240, height: 50)
                    .background(LinearGradient(colors: [royalBlue, hotPink], startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)

            Text("Having trouble logging in? Get Help").font(.system(size: 13)).foregroundColor(theme.secondaryText)
            Spacer()
        }
        .padding(.bottom, 92)
    }

    // MARK: - Floating Frosted Glass Bottom Tab Bar
    private var bottomTabBar: some View {
        HStack(spacing: 4) {
            ForEach(HSRootTab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.snappy(duration: 0.2)) { selectedTab = tab }
                } label: {
                    VStack(spacing: 4) {
                        if tab == .home {
                            HSStarburstShape()
                                .fill(isSelected ? theme.floatingIconText : theme.floatingIconText.opacity(0.55))
                                .frame(width: 20, height: 20)
                        } else if tab == .mySpace {
                            Circle()
                                .fill(LinearGradient(colors: [Color(red: 0.22, green: 0.42, blue: 1.0), Color(red: 0.14, green: 0.26, blue: 0.85)], startPoint: .top, endPoint: .bottom))
                                .frame(width: 20, height: 20)
                                .overlay(Image(systemName: "face.smiling").font(.system(size: 11, weight: .bold)).foregroundColor(.white))
                        } else {
                            Image(systemName: tab.iconName)
                                .font(.system(size: 18, weight: isSelected ? .bold : .regular))
                                .foregroundColor(isSelected ? theme.floatingIconText : theme.floatingIconText.opacity(0.62))
                        }

                        Text(tab.rawValue)
                            .font(.system(size: 10.5, weight: isSelected ? .semibold : .medium))
                            .foregroundColor(isSelected ? theme.floatingIconText : theme.floatingIconText.opacity(0.62))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        Group {
                            if isSelected {
                                Capsule()
                                    .fill(effectiveIsDark ? Color.white.opacity(0.14) : Color.black.opacity(0.08))
                                    .overlay(Capsule().stroke(theme.borderStroke, lineWidth: 0.7))
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 6)
        .frame(height: 60)
        .background(.ultraThinMaterial)
        .background(theme.floatingGlassTint)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(theme.borderStroke, lineWidth: 0.9))
        .shadow(color: theme.cardShadow, radius: 14, y: 6)
    }

    // MARK: - Sheets (Adaptive Light & Dark)
    private var askAssistantSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text(askReply)
                    .font(.system(size: 15))
                    .foregroundColor(theme.primaryText)

                HStack {
                    TextField("Ask for shows, sports, or genres...", text: $askPrompt)
                        .foregroundColor(theme.primaryText)
                    Button("Send") {
                        let trimmed = askPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            askReply = "Recommendations for \"\(trimmed)\": Harry Potter, Asur 2, 3 Idiots, and IND vs SL Highlights."
                            askPrompt = ""
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(royalBlue)
                }
                .padding(12)
                .background(theme.pillSurface)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Spacer()
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.background)
            .navigationTitle("Ask")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(appearanceMode.colorScheme)
    }

    private var feedbackSheet: some View {
        NavigationStack {
            VStack(spacing: 18) {
                if feedbackSubmitted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.green)
                    Text("Thank you for your feedback!")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(theme.primaryText)
                    Button("Done") { showFeedbackSheet = false }
                        .buttonStyle(.borderedProminent)
                        .tint(royalBlue)
                } else {
                    Text("Rate your \(HSChannelFilter.jioHotstar.rawValue) experience")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(theme.primaryText)

                    HStack(spacing: 12) {
                        ForEach(1...5, id: \.self) { star in
                            Button { feedbackRating = star } label: {
                                Image(systemName: star <= feedbackRating ? "star.fill" : "star")
                                    .font(.system(size: 28))
                                    .foregroundColor(.yellow)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    TextField("Tell us what you loved or what we can improve...", text: $feedbackComment)
                        .foregroundColor(theme.primaryText)
                        .padding(12)
                        .background(theme.pillSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    Button("Submit Feedback") {
                        withAnimation(.snappy) { feedbackSubmitted = true }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(royalBlue)
                    .disabled(feedbackRating == 0)
                }
                Spacer()
            }
            .padding(22)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.background)
            .navigationTitle("Share Feedback")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(appearanceMode.colorScheme)
    }

    private var loginSheet: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("Enter your mobile number to continue").font(.system(size: 16, weight: .semibold)).foregroundColor(theme.primaryText)
                Text("Demo sign-in flow for My Space.").font(.system(size: 13)).foregroundColor(theme.secondaryText)
                Button("Continue with Demo Account") {
                    isLoggedIn = true
                    showLoginSheet = false
                }
                .buttonStyle(.borderedProminent)
                .tint(hotPink)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.background)
        }
        .preferredColorScheme(appearanceMode.colorScheme)
    }

    private var subscribeSheet: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("Upgrade to \(HSChannelFilter.jioHotstar.rawValue) Premium").font(.system(size: 18, weight: .bold)).foregroundColor(theme.primaryText)
                Text("Ad-free movies, HBO Originals, 4K live sports, and more.")
                    .font(.system(size: 13.5))
                    .foregroundColor(theme.secondaryText)
                    .multilineTextAlignment(.center)
                Button("Continue") { showSubscribeSheet = false }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(red: 0.89, green: 0.67, blue: 0.35))
                    .foregroundColor(.black)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.background)
        }
        .preferredColorScheme(appearanceMode.colorScheme)
    }

    private func playerPreviewSheet(title: String) -> some View {
        VStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 16)
                .fill(LinearGradient(colors: [royalBlue, hotPink], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(height: 190)
                .overlay(
                    VStack(spacing: 8) {
                        Image(systemName: "play.circle.fill").font(.system(size: 52)).foregroundColor(.white)
                        Text(title).font(.system(size: 17, weight: .bold)).foregroundColor(.white).multilineTextAlignment(.center).padding(.horizontal, 16)
                    }
                )
            Button("Close Player") { activePlayer = nil }
                .buttonStyle(.bordered)
                .tint(theme.primaryText)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.background)
        .preferredColorScheme(appearanceMode.colorScheme)
    }
}

// MARK: - Scroll Drag State Helper (Pauses Auto-Move While User Swipes)
private extension View {
    @ViewBuilder
    func trackScrollDragging(_ isDragging: Binding<Bool>, lastInteraction: Binding<Date>) -> some View {
        if #available(iOS 18.0, *) {
            self.onScrollPhaseChange { _, newPhase in
                let active = (newPhase == .interacting || newPhase == .decelerating)
                isDragging.wrappedValue = active
                if active {
                    lastInteraction.wrappedValue = Date()
                }
            }
        } else {
            self
        }
    }
}

// MARK: - Previews (Dark & Light)
#Preview("Dark Mode") {
    JioHotstarCloneView()
        .preferredColorScheme(.dark)
}

#Preview("Light Mode") {
    JioHotstarCloneView()
        .preferredColorScheme(.light)
}
