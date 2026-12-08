import Foundation

enum ChannelCategory: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case all
    case news
    case sports
    case entertainment
    case music
    case kids
    case movies
    case documentary
    case religious
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .news: return "News"
        case .sports: return "Sports"
        case .entertainment: return "Entertainment"
        case .music: return "Music"
        case .kids: return "Kids"
        case .movies: return "Movies"
        case .documentary: return "Documentary"
        case .religious: return "Religious"
        case .other: return "Other"
        }
    }

    var systemImage: String {
        switch self {
        case .all: return "tv"
        case .news: return "newspaper"
        case .sports: return "sportscourt"
        case .entertainment: return "sparkles.tv"
        case .music: return "music.note.tv"
        case .kids: return "figure.2.and.child.holdinghands"
        case .movies: return "film"
        case .documentary: return "globe.americas"
        case .religious: return "sun.max"
        case .other: return "rectangle.stack"
        }
    }

    private static let apiCategoryMap: [String: ChannelCategory] = [
        "animation": .kids,
        "auto": .other,
        "business": .news,
        "classic": .entertainment,
        "comedy": .entertainment,
        "cooking": .entertainment,
        "culture": .entertainment,
        "documentary": .documentary,
        "education": .documentary,
        "entertainment": .entertainment,
        "family": .entertainment,
        "general": .entertainment,
        "interactive": .other,
        "kids": .kids,
        "legislative": .news,
        "lifestyle": .entertainment,
        "movies": .movies,
        "music": .music,
        "news": .news,
        "outdoor": .entertainment,
        "public": .news,
        "relax": .entertainment,
        "religious": .religious,
        "science": .documentary,
        "series": .entertainment,
        "shop": .other,
        "sports": .sports,
        "travel": .documentary,
        "weather": .news,
        "xxx": .other
    ]

    static func fromAPICategories(_ rawCategories: [String]) -> ChannelCategory? {
        for raw in rawCategories {
            if let mapped = apiCategoryMap[raw.lowercased()] {
                return mapped
            }
        }
        return rawCategories.isEmpty ? nil : .other
    }

    private static let keywordRules: [(ChannelCategory, [String])] = [
        (.news, ["news", "akhbar", "noticias", "nouvelles", "nachrichten", "haber", "warta", "samachar", "khabar", "berita"]),
        (.sports, ["sport", "cricket", "football", "soccer", "tennis", "nba", "nfl", "espn", "star sports", "willow", "arena"]),
        (.entertainment, ["entertainment", "general", "comedy", "drama", "star plus", "colors", "zee", "sony", "tv1", "tv2", "tv3"]),
        (.music, ["music", "mtv", "vh1", "song", "sangeet", "gaana", "radio"]),
        (.kids, ["kids", "cartoon", "nick", "disney", "pogo", "hungama", "cbeebies", "baby", "junior", "ceria"]),
        (.movies, ["movie", "cinema", "film", "hbo", "starz", "showtime", "plex"]),
        (.documentary, ["documentary", "discovery", "national geographic", "nat geo", "history", "animal planet", "science"]),
        (.religious, ["religious", "god", "church", "bible", "quran", "prayer", "spiritual", "aastha", "peace", "hijrah", "islam"])
    ]

    static func guess(name: String, group: String) -> ChannelCategory {
        let combined = "\(name) \(group)".lowercased()
        for (category, keywords) in keywordRules {
            if keywords.contains(where: { combined.contains($0) }) {
                return category
            }
        }
        return .other
    }
}

struct WorldCategoryPlaylist: Identifiable, Hashable {
    let slug: String
    let title: String
    let systemImage: String

    var id: String { slug }

    var playlistURL: URL {
        URL(string: "https://iptv-org.github.io/iptv/categories/\(slug).m3u")!
    }

    static let curated: [WorldCategoryPlaylist] = [
        WorldCategoryPlaylist(slug: "news", title: "World News", systemImage: "newspaper"),
        WorldCategoryPlaylist(slug: "sports", title: "World Sports", systemImage: "sportscourt"),
        WorldCategoryPlaylist(slug: "movies", title: "Movies", systemImage: "film"),
        WorldCategoryPlaylist(slug: "music", title: "Music TV", systemImage: "music.note"),
        WorldCategoryPlaylist(slug: "documentary", title: "Documentary", systemImage: "globe.americas"),
        WorldCategoryPlaylist(slug: "science", title: "Science & Tech", systemImage: "atom"),
        WorldCategoryPlaylist(slug: "kids", title: "Kids", systemImage: "figure.2.and.child.holdinghands"),
        WorldCategoryPlaylist(slug: "animation", title: "Animation", systemImage: "sparkles.tv"),
        WorldCategoryPlaylist(slug: "entertainment", title: "Entertainment", systemImage: "tv"),
        WorldCategoryPlaylist(slug: "comedy", title: "Comedy", systemImage: "theatermasks"),
        WorldCategoryPlaylist(slug: "travel", title: "Travel", systemImage: "airplane"),
        WorldCategoryPlaylist(slug: "business", title: "Business", systemImage: "chart.line.uptrend.xyaxis"),
        WorldCategoryPlaylist(slug: "cooking", title: "Cooking", systemImage: "fork.knife"),
        WorldCategoryPlaylist(slug: "classic", title: "Classic TV", systemImage: "film.stack")
    ]
}
