import Foundation

struct Channel: Codable, Identifiable, Equatable, Hashable, Sendable {
    let id: String
    var name: String
    var tvgId: String
    var baseTvgId: String
    var feedId: String?
    var logoURL: URL?
    var groupTitle: String
    var category: ChannelCategory
    var countryCode: String?
    var streamURL: URL
    var fallbackStreamURL: URL?
    var httpReferrer: String?
    var httpUserAgent: String?
    var isMPEGDASH: Bool
    var xtreamPortalID: UUID?
    var xtreamStreamID: Int?

    init(
        name: String,
        tvgId: String,
        logoURL: URL?,
        groupTitle: String,
        category: ChannelCategory,
        countryCode: String?,
        streamURL: URL,
        fallbackStreamURL: URL? = nil,
        httpReferrer: String? = nil,
        httpUserAgent: String? = nil,
        xtreamPortalID: UUID? = nil,
        xtreamStreamID: Int? = nil
    ) {
        self.name = name
        self.tvgId = tvgId
        let parts = tvgId.split(separator: "@", maxSplits: 1, omittingEmptySubsequences: true)
        self.baseTvgId = parts.first.map(String.init) ?? tvgId
        self.feedId = parts.count > 1 ? String(parts[1]) : nil
        self.logoURL = logoURL
        self.groupTitle = groupTitle
        self.category = category
        self.countryCode = countryCode
        self.streamURL = streamURL
        self.fallbackStreamURL = fallbackStreamURL
        self.httpReferrer = httpReferrer
        self.httpUserAgent = httpUserAgent
        let lowerPath = streamURL.pathExtension.lowercased()
        let lowerFull = streamURL.absoluteString.lowercased()
        self.isMPEGDASH = (lowerPath == "mpd" || lowerFull.contains(".mpd?"))
        self.xtreamPortalID = xtreamPortalID
        self.xtreamStreamID = xtreamStreamID
        self.id = "\(streamURL.absoluteString)|\(name)"
    }

    var initialLetter: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if let first = trimmed.first(where: { $0.isLetter || $0.isNumber }) {
            return String(first).uppercased()
        }
        return "T"
    }

    var resolutionBadgeText: String? {
        if let feed = feedId, !feed.isEmpty, feed.uppercased() != "SD" {
            return feed.uppercased()
        }
        let pattern = #"\b(2160p|4K|1080p|720p|480p)\b"#
        if let range = name.range(of: pattern, options: [.regularExpression, .caseInsensitive]) {
            return String(name[range]).uppercased()
        }
        return nil
    }
}
