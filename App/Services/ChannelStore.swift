import Foundation
import SwiftUI

enum GuideLoadState: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
}

enum AppearancePreference: String, CaseIterable, Identifiable, Codable {
    case system
    case dark
    case light

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .dark: return "Studio Carbon"
        case .light: return "Daylight Paper"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }
}

private struct CachedPlaylistPayload: Codable {
    let cachedAt: Date
    let channels: [Channel]
}

@MainActor
final class ChannelStore: ObservableObject {
    @Published var selectedSource: PlaylistSource
    @Published var selectedCategory: ChannelCategory = .all
    @Published var selectedNetworkPreset: NetworkPreset = .all
    @Published var searchQuery: String = ""

    @Published private(set) var rawChannels: [Channel] = []
    @Published private(set) var visibleChannels: [Channel] = []
    @Published private(set) var loadState: GuideLoadState = .idle
    @Published private(set) var lastUpdated: Date?

    @Published var availableCountries: [CountryItem] = CountryCatalog.defaultAllCountries()
    @Published private(set) var favorites: [Channel] = []
    @Published private(set) var recentlyWatched: [Channel] = []
    @Published private(set) var customPlaylists: [CustomPlaylist] = []
    @Published private(set) var xtreamPortals: [XtreamPortal] = []
    @Published private(set) var localBrokenTimestamps: [String: Date] = [:]

    // User preferences
    @Published var filterRestrictedStreams: Bool {
        didSet {
            UserDefaults.standard.set(filterRestrictedStreams, forKey: Keys.filterRestricted)
            recomputeVisibleChannels()
        }
    }

    @Published var hideOfflineStreams: Bool {
        didSet {
            UserDefaults.standard.set(hideOfflineStreams, forKey: Keys.hideOffline)
            recomputeVisibleChannels()
        }
    }

    @Published var autoSkipEnabled: Bool {
        didSet {
            UserDefaults.standard.set(autoSkipEnabled, forKey: Keys.autoSkipEnabled)
        }
    }

    @Published var autoSkipDelay: Int {
        didSet {
            UserDefaults.standard.set(autoSkipDelay, forKey: Keys.autoSkipDelay)
        }
    }

    @Published var appearancePreference: AppearancePreference {
        didSet {
            UserDefaults.standard.set(appearancePreference.rawValue, forKey: Keys.appearance)
        }
    }

    private enum Keys {
        static let lastCountry = "layartv.lastCountry"
        static let filterRestricted = "layartv.filterRestricted"
        static let hideOffline = "layartv.hideOffline"
        static let autoSkipEnabled = "layartv.autoSkipEnabled"
        static let autoSkipDelay = "layartv.autoSkipDelay"
        static let appearance = "layartv.appearance"
        static let brokenMap = "layartv.brokenMap"
    }

    private let playlistCacheTTL: TimeInterval = 60 * 60
    private let brokenTTL: TimeInterval = 24 * 60 * 60
    private var enrichment: EnrichmentSnapshot = .empty
    private var hourlyTimerTask: Task<Void, Never>?
    private var loadTask: Task<Void, Never>?

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        return URLSession(configuration: config)
    }()

    init() {
        let initialCountry = UserDefaults.standard.string(forKey: Keys.lastCountry)
            ?? CountryCatalog.detectInitialCountryCode()
        self.selectedSource = .country(code: initialCountry)

        let defaults = UserDefaults.standard
        if defaults.object(forKey: Keys.filterRestricted) == nil {
            self.filterRestrictedStreams = true
        } else {
            self.filterRestrictedStreams = defaults.bool(forKey: Keys.filterRestricted)
        }

        self.hideOfflineStreams = defaults.bool(forKey: Keys.hideOffline)

        if defaults.object(forKey: Keys.autoSkipEnabled) == nil {
            self.autoSkipEnabled = true
        } else {
            self.autoSkipEnabled = defaults.bool(forKey: Keys.autoSkipEnabled)
        }

        let storedDelay = defaults.integer(forKey: Keys.autoSkipDelay)
        self.autoSkipDelay = [3, 5, 10].contains(storedDelay) ? storedDelay : 5

        if let rawAppearance = defaults.string(forKey: Keys.appearance),
           let parsedAppearance = AppearancePreference(rawValue: rawAppearance) {
            self.appearancePreference = parsedAppearance
        } else {
            self.appearancePreference = .dark
        }

        self.favorites = loadSavedJSON([Channel].self, filename: "favorites.json") ?? []
        self.recentlyWatched = loadSavedJSON([Channel].self, filename: "recents.json") ?? []
        self.customPlaylists = loadSavedJSON([CustomPlaylist].self, filename: "custom_playlists.json") ?? []
        self.xtreamPortals = loadSavedJSON([XtreamPortal].self, filename: "xtream_portals.json") ?? []
        self.localBrokenTimestamps = loadPrunedBrokenMap()
    }

    func start() async {
        if let cachedSnapshot = await IPTVOrgAPIService.shared.loadCachedAnyAge() {
            applyEnrichmentSnapshot(cachedSnapshot)
        }

        await selectSource(selectedSource, forceRefresh: false)

        Task {
            if let fresh = await IPTVOrgAPIService.shared.refreshSnapshot(force: false) {
                self.applyEnrichmentSnapshot(fresh)
            }
        }

        startHourlyRefreshLoop()
    }

    func selectCountry(_ code: String) async {
        let normalized = code.lowercased()
        UserDefaults.standard.set(normalized, forKey: Keys.lastCountry)
        await selectSource(.country(code: normalized), forceRefresh: false)
    }

    func selectWorldCategory(_ category: WorldCategoryPlaylist) async {
        await selectSource(.worldCategory(slug: category.slug, title: category.title), forceRefresh: false)
    }

    func selectCuratedPack(_ pack: CuratedPack) async {
        await selectSource(.curatedPack(pack), forceRefresh: false)
    }

    func selectCustomPlaylist(_ playlist: CustomPlaylist) async {
        await selectSource(.custom(playlist), forceRefresh: false)
    }

    func selectXtreamPortal(_ portal: XtreamPortal) async {
        await selectSource(.xtream(portal), forceRefresh: false)
    }

    func selectSource(_ source: PlaylistSource, forceRefresh: Bool = false) async {
        loadTask?.cancel()
        selectedSource = source
        selectedCategory = .all
        selectedNetworkPreset = .all
        searchQuery = ""

        loadTask = Task {
            await performLoad(source: source, forceRefresh: forceRefresh, silent: false)
        }
        await loadTask?.value
    }

    func refreshCurrentSource() async {
        await performLoad(source: selectedSource, forceRefresh: true, silent: false)
    }

    private func performLoad(source: PlaylistSource, forceRefresh: Bool, silent: Bool) async {
        if !silent {
            loadState = .loading
        }

        // Inline custom playlists never require network calls.
        if case .custom(let playlist) = source, let inline = playlist.inlineM3U {
            let parsed = M3UParser.parse(text: inline, countryCode: nil)
            self.rawChannels = parsed
            self.lastUpdated = Date()
            self.recomputeVisibleChannels()
            self.loadState = .loaded
            return
        }

        if !forceRefresh, let cached = loadCachedPlaylist(for: source, allowStale: false) {
            self.rawChannels = cached.channels
            self.lastUpdated = cached.cachedAt
            self.recomputeVisibleChannels()
            self.loadState = .loaded
            return
        }

        do {
            let fetched = try await fetchPlaylistChannels(for: source)
            guard !Task.isCancelled else { return }
            self.rawChannels = fetched
            self.lastUpdated = Date()
            saveCachedPlaylist(fetched, for: source)
            self.recomputeVisibleChannels()
            self.loadState = .loaded
        } catch {
            guard !Task.isCancelled else { return }
            if let stale = loadCachedPlaylist(for: source, allowStale: true) {
                self.rawChannels = stale.channels
                self.lastUpdated = stale.cachedAt
                self.recomputeVisibleChannels()
                self.loadState = .loaded
            } else if !silent {
                self.rawChannels = []
                self.visibleChannels = []
                if case .xtream = source,
                   let localized = (error as? LocalizedError)?.errorDescription {
                    self.loadState = .failed(localized)
                } else {
                    self.loadState = .failed("Unable to load channels for \(source.displayTitle). Check your internet connection and retry.")
                }
            }
        }
    }

    private func fetchPlaylistChannels(for source: PlaylistSource) async throws -> [Channel] {
        switch source {
        case .country(let code):
            let primaryURL = CountryCatalog.playlistURL(for: code)
            let extraURLs = CountryCatalog.extraSourceURLs(for: code)
            let normalizedCode = code.lowercased()

            async let primaryChannelsTask = fetchSingleM3U(from: primaryURL, countryCode: normalizedCode)
            async let extraChannelsTask: [[Channel]] = withTaskGroup(of: [Channel].self) { group in
                for extraURL in extraURLs {
                    group.addTask {
                        (try? await self.fetchSingleM3U(from: extraURL, countryCode: normalizedCode)) ?? []
                    }
                }
                var collected: [[Channel]] = []
                for await batch in group {
                    collected.append(batch)
                }
                return collected
            }

            let primary = try await primaryChannelsTask
            let extras = await extraChannelsTask
            return mergeAndDeduplicate(primary: primary, extras: extras)

        case .curatedPack(let pack):
            return try await fetchSingleM3U(from: pack.playlistURL, countryCode: nil)

        case .worldCategory(let slug, _):
            let url = URL(string: "https://iptv-org.github.io/iptv/categories/\(slug).m3u")!
            return try await fetchSingleM3U(from: url, countryCode: nil)

        case .custom(let playlist):
            guard let sourceURL = playlist.sourceURL else {
                return []
            }
            return try await fetchSingleM3U(from: sourceURL, countryCode: nil)

        case .xtream(let portal):
            return try await XtreamService.shared.fetchLiveChannels(for: portal)
        }
    }

    private func fetchSingleM3U(from url: URL, countryCode: String?) async throws -> [Channel] {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) else {
            throw URLError(.cannotDecodeContentData)
        }
        return M3UParser.parse(text: text, countryCode: countryCode)
    }

    private func mergeAndDeduplicate(primary: [Channel], extras: [[Channel]]) -> [Channel] {
        var seenURLs = Set<String>()
        var seenIDs = Set<String>()
        var merged: [Channel] = []
        merged.reserveCapacity(primary.count)

        for channel in primary {
            let urlKey = channel.streamURL.absoluteString
            if seenURLs.insert(urlKey).inserted && seenIDs.insert(channel.id).inserted {
                merged.append(channel)
            }
        }

        for batch in extras {
            for channel in batch {
                let urlKey = channel.streamURL.absoluteString
                if seenURLs.insert(urlKey).inserted && seenIDs.insert(channel.id).inserted {
                    merged.append(channel)
                }
            }
        }

        return merged
    }

    func recomputeVisibleChannels() {
        let snapshot = enrichment
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        var processed: [Channel] = []
        processed.reserveCapacity(rawChannels.count)

        for var channel in rawChannels {
            let baseId = channel.baseTvgId
            let fullId = channel.tvgId

            if filterRestrictedStreams && !baseId.isEmpty {
                if snapshot.dmcaIds.contains(baseId) || snapshot.dmcaIds.contains(fullId) {
                    continue
                }
                if snapshot.nsfwIds.contains(baseId) || snapshot.nsfwIds.contains(fullId) {
                    continue
                }
            }

            if !baseId.isEmpty {
                if let rawCat = snapshot.channelCategories[baseId] ?? snapshot.channelCategories[fullId],
                   let mappedCat = ChannelCategory(rawValue: rawCat) {
                    channel.category = mappedCat
                }
                if channel.logoURL == nil {
                    if let urlStr = snapshot.logosByKey[fullId] ?? snapshot.logosByKey[baseId],
                       let enrichedLogo = URL(string: urlStr) {
                        channel.logoURL = enrichedLogo
                    }
                }
            }

            if selectedCategory != .all && channel.category != selectedCategory {
                continue
            }

            if !selectedNetworkPreset.matches(channel) {
                continue
            }

            if !query.isEmpty {
                let nameMatch = channel.name.lowercased().contains(query)
                let groupMatch = channel.groupTitle.lowercased().contains(query)
                if !nameMatch && !groupMatch {
                    continue
                }
            }

            if hideOfflineStreams && isChannelMarkedOffline(channel) {
                continue
            }

            processed.append(channel)
        }

        processed.sort { lhs, rhs in
            let lBroken = isChannelMarkedOffline(lhs) ? 1 : 0
            let rBroken = isChannelMarkedOffline(rhs) ? 1 : 0
            return lBroken < rBroken
        }

        visibleChannels = processed
    }

    // MARK: - Enrichment

    private func applyEnrichmentSnapshot(_ snapshot: EnrichmentSnapshot) {
        self.enrichment = snapshot
        if !snapshot.countries.isEmpty {
            self.availableCountries = snapshot.countries
        }
        recomputeVisibleChannels()
    }

    // MARK: - Broken Stream Tracking

    func markStreamBroken(_ url: URL) {
        localBrokenTimestamps[url.absoluteString] = Date()
        persistBrokenMap()
        recomputeVisibleChannels()
    }

    func clearStreamBroken(_ url: URL) {
        if localBrokenTimestamps.removeValue(forKey: url.absoluteString) != nil {
            persistBrokenMap()
            recomputeVisibleChannels()
        }
    }

    func resetAllOfflineMarks() {
        localBrokenTimestamps.removeAll()
        persistBrokenMap()
        recomputeVisibleChannels()
    }

    func isChannelMarkedOffline(_ channel: Channel) -> Bool {
        let key = channel.streamURL.absoluteString
        if enrichment.gaziboBrokenURLs.contains(key) {
            return true
        }
        if let ts = localBrokenTimestamps[key] {
            return Date().timeIntervalSince(ts) < brokenTTL
        }
        return false
    }

    // MARK: - Favorites & Recents

    func isFavorite(_ channel: Channel) -> Bool {
        favorites.contains(where: { $0.id == channel.id })
    }

    func toggleFavorite(_ channel: Channel) {
        if let idx = favorites.firstIndex(where: { $0.id == channel.id }) {
            favorites.remove(at: idx)
        } else {
            favorites.insert(channel, at: 0)
        }
        saveJSON(favorites, filename: "favorites.json")
    }

    func recordWatched(_ channel: Channel) {
        recentlyWatched.removeAll(where: { $0.id == channel.id })
        recentlyWatched.insert(channel, at: 0)
        if recentlyWatched.count > 30 {
            recentlyWatched = Array(recentlyWatched.prefix(30))
        }
        saveJSON(recentlyWatched, filename: "recents.json")
    }

    func clearRecentlyWatched() {
        recentlyWatched.removeAll()
        saveJSON(recentlyWatched, filename: "recents.json")
    }

    // MARK: - Custom Playlists

    @discardableResult
    func addCustomPlaylist(name: String, url: URL) -> CustomPlaylist {
        let playlist = CustomPlaylist(name: name, sourceURL: url, inlineM3U: nil)
        customPlaylists.insert(playlist, at: 0)
        saveJSON(customPlaylists, filename: "custom_playlists.json")
        return playlist
    }

    @discardableResult
    func addInlineCustomPlaylist(name: String, rawM3U: String) -> CustomPlaylist {
        let playlist = CustomPlaylist(name: name, sourceURL: nil, inlineM3U: rawM3U)
        customPlaylists.insert(playlist, at: 0)
        saveJSON(customPlaylists, filename: "custom_playlists.json")
        return playlist
    }

    func deleteCustomPlaylist(_ playlist: CustomPlaylist) {
        customPlaylists.removeAll(where: { $0.id == playlist.id })
        saveJSON(customPlaylists, filename: "custom_playlists.json")
        if case .custom(let current) = selectedSource, current.id == playlist.id {
            Task {
                await selectCountry(CountryCatalog.detectInitialCountryCode())
            }
        }
    }

    // MARK: - Xtream Codes Portals

    @discardableResult
    func addXtreamPortal(_ portal: XtreamPortal) -> XtreamPortal {
        if let existingIndex = xtreamPortals.firstIndex(where: {
            $0.baseURLString.lowercased() == portal.baseURLString.lowercased() &&
            $0.username == portal.username
        }) {
            var updated = xtreamPortals[existingIndex]
            updated.name = portal.name
            updated.password = portal.password
            xtreamPortals[existingIndex] = updated
            saveJSON(xtreamPortals, filename: "xtream_portals.json", protected: true)
            return updated
        }
        xtreamPortals.insert(portal, at: 0)
        saveJSON(xtreamPortals, filename: "xtream_portals.json", protected: true)
        return portal
    }

    func deleteXtreamPortal(_ portal: XtreamPortal) {
        xtreamPortals.removeAll(where: { $0.id == portal.id })
        saveJSON(xtreamPortals, filename: "xtream_portals.json", protected: true)
        if case .xtream(let current) = selectedSource, current.id == portal.id {
            Task {
                await selectCountry(CountryCatalog.detectInitialCountryCode())
            }
        }
    }

    func portal(for id: UUID?) -> XtreamPortal? {
        guard let id else { return nil }
        return xtreamPortals.first(where: { $0.id == id })
    }

    // MARK: - Cache & Timer

    func clearPlaylistCache() {
        let dir = playlistCacheDirectory
        if let files = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) {
            for file in files {
                try? FileManager.default.removeItem(at: file)
            }
        }
    }

    private func startHourlyRefreshLoop() {
        hourlyTimerTask?.cancel()
        hourlyTimerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_600_000_000_000)
                guard !Task.isCancelled, let self else { break }
                await self.performLoad(source: self.selectedSource, forceRefresh: true, silent: true)
            }
        }
    }

    // MARK: - Disk Persistence Helpers

    private var appSupportDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent("LayarTV", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private var playlistCacheDirectory: URL {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        let dir = caches.appendingPathComponent("playlists", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private func loadCachedPlaylist(for source: PlaylistSource, allowStale: Bool) -> CachedPlaylistPayload? {
        let file = playlistCacheDirectory.appendingPathComponent("\(source.cacheKey).json")
        guard let data = try? Data(contentsOf: file),
              let payload = try? JSONDecoder().decode(CachedPlaylistPayload.self, from: data) else {
            return nil
        }
        if !allowStale && Date().timeIntervalSince(payload.cachedAt) > playlistCacheTTL {
            return nil
        }
        return payload
    }

    private func saveCachedPlaylist(_ channels: [Channel], for source: PlaylistSource) {
        let file = playlistCacheDirectory.appendingPathComponent("\(source.cacheKey).json")
        let payload = CachedPlaylistPayload(cachedAt: Date(), channels: channels)
        if let data = try? JSONEncoder().encode(payload) {
            try? data.write(to: file, options: .atomic)
        }
    }

    private func loadSavedJSON<T: Decodable>(_ type: T.Type, filename: String) -> T? {
        let file = appSupportDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: file) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private func saveJSON<T: Encodable>(_ value: T, filename: String, protected: Bool = false) {
        let file = appSupportDirectory.appendingPathComponent(filename)
        if let data = try? JSONEncoder().encode(value) {
            let options: Data.WritingOptions = protected
                ? [.atomic, .completeFileProtectionUntilFirstUserAuthentication]
                : .atomic
            try? data.write(to: file, options: options)
        }
    }

    private func loadPrunedBrokenMap() -> [String: Date] {
        guard let raw = UserDefaults.standard.dictionary(forKey: Keys.brokenMap) as? [String: TimeInterval] else {
            return [:]
        }
        let now = Date()
        var valid: [String: Date] = [:]
        for (url, ts) in raw {
            let date = Date(timeIntervalSince1970: ts)
            if now.timeIntervalSince(date) < brokenTTL {
                valid[url] = date
            }
        }
        return valid
    }

    private func persistBrokenMap() {
        let serialized = localBrokenTimestamps.mapValues { $0.timeIntervalSince1970 }
        UserDefaults.standard.set(serialized, forKey: Keys.brokenMap)
    }
}
