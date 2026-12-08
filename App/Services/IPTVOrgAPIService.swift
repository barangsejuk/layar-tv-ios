import Foundation

struct EnrichmentSnapshot: Codable {
    var fetchedAt: Date
    var countries: [CountryItem]
    var channelCategories: [String: String]
    var nsfwIds: Set<String>
    var dmcaIds: Set<String>
    var logosByKey: [String: String]
    var gaziboBrokenURLs: Set<String>

    static let empty = EnrichmentSnapshot(
        fetchedAt: .distantPast,
        countries: CountryCatalog.defaultAllCountries(),
        channelCategories: [:],
        nsfwIds: [],
        dmcaIds: [],
        logosByKey: [:],
        gaziboBrokenURLs: []
    )
}

private struct APICountryRecord: Decodable {
    let name: String
    let code: String
    let flag: String?
}

private struct APIBlocklistRecord: Decodable {
    let channel: String?
    let reason: String?
}

private struct APIChannelRecord: Decodable {
    let id: String
    let categories: [String]?
    let is_nsfw: Bool?
}

private struct APILogoRecord: Decodable {
    let channel: String?
    let feed: String?
    let url: String?
}

private struct GaziboBlocklistRecord: Decodable {
    let urls: [String]?
}

actor IPTVOrgAPIService {
    static let shared = IPTVOrgAPIService()

    private let cacheTTL: TimeInterval = 12 * 60 * 60
    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        config.timeoutIntervalForResource = 45
        return URLSession(configuration: config)
    }()

    private var cachedSnapshot: EnrichmentSnapshot?

    private var cacheFileURL: URL {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        return caches.appendingPathComponent("iptv_enrichment_v1.json")
    }

    func loadCachedIfFresh() -> EnrichmentSnapshot? {
        if let snapshot = cachedSnapshot,
           Date().timeIntervalSince(snapshot.fetchedAt) < cacheTTL {
            return snapshot
        }

        if let data = try? Data(contentsOf: cacheFileURL),
           let decoded = try? JSONDecoder().decode(EnrichmentSnapshot.self, from: data) {
            cachedSnapshot = decoded
            if Date().timeIntervalSince(decoded.fetchedAt) < cacheTTL {
                return decoded
            }
        }
        return nil
    }

    func loadCachedAnyAge() -> EnrichmentSnapshot? {
        if let cachedSnapshot { return cachedSnapshot }
        guard let data = try? Data(contentsOf: cacheFileURL),
              let decoded = try? JSONDecoder().decode(EnrichmentSnapshot.self, from: data) else {
            return nil
        }
        cachedSnapshot = decoded
        return decoded
    }

    func refreshSnapshot(force: Bool = false) async -> EnrichmentSnapshot? {
        if !force, let fresh = loadCachedIfFresh() {
            return fresh
        }

        async let countriesTask: [APICountryRecord]? = fetchJSON(
            from: "https://iptv-org.github.io/api/countries.json"
        )
        async let blocklistTask: [APIBlocklistRecord]? = fetchJSON(
            from: "https://iptv-org.github.io/api/blocklist.json"
        )
        async let channelsTask: [APIChannelRecord]? = fetchJSON(
            from: "https://iptv-org.github.io/api/channels.json"
        )
        async let logosTask: [APILogoRecord]? = fetchJSON(
            from: "https://iptv-org.github.io/api/logos.json"
        )
        async let gaziboBlocklistTask: GaziboBlocklistRecord? = fetchJSON(
            from: "https://raw.githubusercontent.com/wadekarg/Gazibo-TV/master/blocklist.json"
        )

        let countriesRaw = await countriesTask
        let blocklistRaw = await blocklistTask
        let channelsRaw = await channelsTask
        let logosRaw = await logosTask
        let gaziboRaw = await gaziboBlocklistTask

        let previous = loadCachedAnyAge() ?? .empty

        let countries: [CountryItem]
        if let countriesRaw, !countriesRaw.isEmpty {
            countries = countriesRaw
                .map { record in
                    let lower = record.code.lowercased()
                    return CountryItem(
                        code: lower,
                        name: record.name,
                        flag: record.flag ?? CountryCatalog.flag(for: lower)
                    )
                }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        } else {
            countries = previous.countries
        }

        var dmcaIds = previous.dmcaIds
        var nsfwIds = previous.nsfwIds
        if let blocklistRaw {
            dmcaIds = []
            for item in blocklistRaw {
                guard let channel = item.channel, !channel.isEmpty else { continue }
                let reason = (item.reason ?? "").lowercased()
                if reason == "nsfw" {
                    nsfwIds.insert(channel)
                } else {
                    dmcaIds.insert(channel)
                }
            }
        }

        var channelCategories = previous.channelCategories
        if let channelsRaw {
            channelCategories = [:]
            channelCategories.reserveCapacity(channelsRaw.count)
            for ch in channelsRaw {
                if ch.is_nsfw == true {
                    nsfwIds.insert(ch.id)
                }
                if let mapped = ChannelCategory.fromAPICategories(ch.categories ?? []) {
                    channelCategories[ch.id] = mapped.rawValue
                }
            }
        }

        var logosByKey = previous.logosByKey
        if let logosRaw {
            logosByKey = [:]
            logosByKey.reserveCapacity(logosRaw.count)
            for logo in logosRaw {
                guard let channel = logo.channel, !channel.isEmpty,
                      let urlString = logo.url, !urlString.isEmpty else { continue }
                if let feed = logo.feed, !feed.isEmpty {
                    let feedKey = "\(channel)@\(feed)"
                    if logosByKey[feedKey] == nil {
                        logosByKey[feedKey] = urlString
                    }
                }
                if logosByKey[channel] == nil {
                    logosByKey[channel] = urlString
                }
            }
        }

        var brokenURLs = previous.gaziboBrokenURLs
        if let gaziboURLs = gaziboRaw?.urls, !gaziboURLs.isEmpty {
            brokenURLs = Set(gaziboURLs)
        }

        let snapshot = EnrichmentSnapshot(
            fetchedAt: Date(),
            countries: countries,
            channelCategories: channelCategories,
            nsfwIds: nsfwIds,
            dmcaIds: dmcaIds,
            logosByKey: logosByKey,
            gaziboBrokenURLs: brokenURLs
        )

        cachedSnapshot = snapshot
        if let encoded = try? JSONEncoder().encode(snapshot) {
            try? encoded.write(to: cacheFileURL, options: .atomic)
        }
        return snapshot
    }

    private func fetchJSON<T: Decodable>(from urlString: String) async -> T? {
        guard let url = URL(string: urlString) else { return nil }
        do {
            let (data, response) = try await session.data(from: url)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                return nil
            }
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            return nil
        }
    }
}
