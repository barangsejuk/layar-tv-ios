import Foundation

struct NetworkPreset: Identifiable, Equatable, Hashable, Sendable {
    let id: String
    let title: String
    let aliases: [String]

    static let all = NetworkPreset(id: "all", title: "All Networks", aliases: [])

    static let presets: [NetworkPreset] = [
        all,
        NetworkPreset(id: "aljazeera", title: "Al Jazeera", aliases: ["al jazeera", "aljazeera"]),
        NetworkPreset(id: "bbc", title: "BBC", aliases: ["bbc news", "bbc world", "bbc "]),
        NetworkPreset(id: "cna", title: "CNA", aliases: ["cna", "channel newsasia", "channel news asia"]),
        NetworkPreset(id: "bloomberg", title: "Bloomberg", aliases: ["bloomberg"]),
        NetworkPreset(id: "cnn", title: "CNN", aliases: ["cnn"]),
        NetworkPreset(id: "cnbc", title: "CNBC", aliases: ["cnbc"]),
        NetworkPreset(id: "cgtn", title: "CGTN", aliases: ["cgtn"]),
        NetworkPreset(id: "nhk", title: "NHK World", aliases: ["nhk world", "nhk "]),
        NetworkPreset(id: "dw", title: "DW", aliases: ["dw ", "deutsche welle", "dw english"]),
        NetworkPreset(id: "france24", title: "France 24", aliases: ["france 24", "france24"]),
        NetworkPreset(id: "euronews", title: "Euronews", aliases: ["euronews"]),
        NetworkPreset(id: "trt", title: "TRT World", aliases: ["trt world", "trt "]),
        NetworkPreset(id: "skynews", title: "Sky News", aliases: ["sky news"]),
        NetworkPreset(
            id: "sports_nets",
            title: "Sports Networks",
            aliases: ["espn", "bein", "sky sports", "tnt sports", "star sports", "dazn", "supersport", "red bull", "fifa"]
        ),
        NetworkPreset(
            id: "docs_science",
            title: "Docs & Science",
            aliases: ["discovery", "nat geo", "national geographic", "history", "nasa"]
        ),
        NetworkPreset(
            id: "kids_toons",
            title: "Kids & Toons",
            aliases: ["cartoon network", "nickelodeon", "nick ", "disney", "pbs kids", "cbeebies"]
        )
    ]

    func matches(_ channel: Channel) -> Bool {
        guard !aliases.isEmpty else { return true }
        let haystack = "\(channel.name) \(channel.groupTitle)".lowercased()
        return aliases.contains { haystack.contains($0) }
    }
}
