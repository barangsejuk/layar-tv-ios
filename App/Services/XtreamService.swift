import Foundation

struct XtreamShortEPG: Equatable, Sendable {
    let nowTitle: String
    let nextTitle: String?
}

enum XtreamError: LocalizedError {
    case invalidPortalURL
    case invalidCredentials
    case serverError(Int)
    case emptyLiveDirectory

    var errorDescription: String? {
        switch self {
        case .invalidPortalURL:
            return "Invalid Xtream server URL."
        case .invalidCredentials:
            return "Xtream login failed or this account is inactive."
        case .serverError(let code):
            return "Xtream portal returned HTTP \(code)."
        case .emptyLiveDirectory:
            return "This Xtream portal returned no live TV channels."
        }
    }
}

private enum FlexibleString: Decodable {
    case string(String)
    case int(Int)

    var value: String {
        switch self {
        case .string(let s): return s
        case .int(let i): return String(i)
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let s = try? container.decode(String.self) {
            self = .string(s)
        } else if let i = try? container.decode(Int.self) {
            self = .int(i)
        } else if let d = try? container.decode(Double.self) {
            self = .string(String(Int(d)))
        } else {
            self = .string("")
        }
    }
}

private enum FlexibleInt: Decodable {
    case int(Int)
    case string(String)

    var value: Int? {
        switch self {
        case .int(let i): return i
        case .string(let s): return Int(s.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let i = try? container.decode(Int.self) {
            self = .int(i)
        } else if let s = try? container.decode(String.self) {
            self = .string(s)
        } else {
            self = .string("")
        }
    }
}

private struct XtreamCategoryDTO: Decodable {
    let categoryId: FlexibleString
    let categoryName: String

    enum CodingKeys: String, CodingKey {
        case categoryId = "category_id"
        case categoryName = "category_name"
    }
}

private struct XtreamLiveStreamDTO: Decodable {
    let name: String?
    let streamId: FlexibleInt?
    let streamIcon: String?
    let epgChannelId: String?
    let categoryId: FlexibleString?

    enum CodingKeys: String, CodingKey {
        case name
        case streamId = "stream_id"
        case streamIcon = "stream_icon"
        case epgChannelId = "epg_channel_id"
        case categoryId = "category_id"
    }
}

private struct XtreamAuthEnvelopeDTO: Decodable {
    struct UserInfo: Decodable {
        let auth: FlexibleInt?
        let status: String?
    }

    let userInfo: UserInfo?

    enum CodingKeys: String, CodingKey {
        case userInfo = "user_info"
    }
}

private struct XtreamShortEPGResponseDTO: Decodable {
    struct Listing: Decodable {
        let title: String?
    }

    let epgListings: [Listing]?

    enum CodingKeys: String, CodingKey {
        case epgListings = "epg_listings"
    }
}

actor XtreamService {
    static let shared = XtreamService()

    private let pathSafeCharacters = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-._~"))

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        return URLSession(configuration: config)
    }()

    func fetchLiveChannels(for portal: XtreamPortal) async throws -> [Channel] {
        guard let streamsURL = playerAPIURL(portal: portal, action: "get_live_streams") else {
            throw XtreamError.invalidPortalURL
        }
        let categoriesURL = playerAPIURL(portal: portal, action: "get_live_categories")

        async let streamsDataTask = fetchData(from: streamsURL)
        async let categoriesDataTask: Data? = {
            guard let categoriesURL else { return nil }
            return try? await self.fetchData(from: categoriesURL)
        }()

        let streamsData = try await streamsDataTask
        let categoriesData = await categoriesDataTask

        var categoryMap: [String: String] = [:]
        if let categoriesData,
           let dtos = try? JSONDecoder().decode([XtreamCategoryDTO].self, from: categoriesData) {
            for dto in dtos {
                let id = dto.categoryId.value.trimmingCharacters(in: .whitespacesAndNewlines)
                let title = dto.categoryName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !id.isEmpty && !title.isEmpty {
                    categoryMap[id] = title
                }
            }
        }

        let decoder = JSONDecoder()
        guard let streamDTOs = try? decoder.decode([XtreamLiveStreamDTO].self, from: streamsData) else {
            if let envelope = try? decoder.decode(XtreamAuthEnvelopeDTO.self, from: streamsData),
               envelope.userInfo?.auth?.value == 0 {
                throw XtreamError.invalidCredentials
            }
            throw XtreamError.invalidCredentials
        }

        guard !streamDTOs.isEmpty else {
            throw XtreamError.emptyLiveDirectory
        }

        let encUser = encodePathComponent(portal.username)
        let encPass = encodePathComponent(portal.password)

        var channels: [Channel] = []
        channels.reserveCapacity(streamDTOs.count)

        for dto in streamDTOs {
            guard let streamID = dto.streamId?.value else { continue }
            let rawName = dto.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let channelName = rawName.isEmpty ? "Channel \(streamID)" : rawName

            guard let hlsURL = URL(string: "\(portal.baseURLString)/live/\(encUser)/\(encPass)/\(streamID).m3u8") else {
                continue
            }
            let tsFallbackURL = URL(string: "\(portal.baseURLString)/live/\(encUser)/\(encPass)/\(streamID).ts")

            let catKey = dto.categoryId?.value.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let groupTitle = categoryMap[catKey] ?? "Live TV"
            let logoURL: URL? = {
                guard let icon = dto.streamIcon?.trimmingCharacters(in: .whitespacesAndNewlines),
                      !icon.isEmpty else {
                    return nil
                }
                return URL(string: icon)
            }()

            let category = ChannelCategory.guess(name: channelName, group: groupTitle)
            channels.append(
                Channel(
                    name: channelName,
                    tvgId: dto.epgChannelId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                    logoURL: logoURL,
                    groupTitle: groupTitle,
                    category: category,
                    countryCode: nil,
                    streamURL: hlsURL,
                    fallbackStreamURL: tsFallbackURL,
                    xtreamPortalID: portal.id,
                    xtreamStreamID: streamID
                )
            )
        }

        guard !channels.isEmpty else {
            throw XtreamError.emptyLiveDirectory
        }
        return channels
    }

    func fetchShortEPG(for portal: XtreamPortal, streamID: Int) async -> XtreamShortEPG? {
        guard let url = playerAPIURL(
            portal: portal,
            action: "get_short_epg",
            extraItems: [
                URLQueryItem(name: "stream_id", value: String(streamID)),
                URLQueryItem(name: "limit", value: "2")
            ]
        ) else {
            return nil
        }

        guard let data = try? await fetchData(from: url),
              let decoded = try? JSONDecoder().decode(XtreamShortEPGResponseDTO.self, from: data),
              let listings = decoded.epgListings,
              !listings.isEmpty else {
            return nil
        }

        let titles = listings.compactMap { decodeEPGTitle($0.title) }
        guard let nowTitle = titles.first else {
            return nil
        }
        let nextTitle = titles.count > 1 ? titles[1] : nil
        return XtreamShortEPG(nowTitle: nowTitle, nextTitle: nextTitle)
    }

    private func playerAPIURL(
        portal: XtreamPortal,
        action: String,
        extraItems: [URLQueryItem] = []
    ) -> URL? {
        guard var components = URLComponents(string: "\(portal.baseURLString)/player_api.php") else {
            return nil
        }
        var items = [
            URLQueryItem(name: "username", value: portal.username),
            URLQueryItem(name: "password", value: portal.password),
            URLQueryItem(name: "action", value: action)
        ]
        items.append(contentsOf: extraItems)
        components.queryItems = items
        return components.url
    }

    private func fetchData(from url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.setValue("LayarTV/1.1 (iOS)", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        guard (200..<300).contains(http.statusCode) else {
            if http.statusCode == 401 || http.statusCode == 403 {
                throw XtreamError.invalidCredentials
            }
            throw XtreamError.serverError(http.statusCode)
        }
        return data
    }

    private func encodePathComponent(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: pathSafeCharacters) ?? value
    }

    private func decodeEPGTitle(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }
        if let decodedData = Data(base64Encoded: trimmed, options: .ignoreUnknownCharacters),
           let utf8 = String(data: decodedData, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !utf8.isEmpty,
           !utf8.contains("\u{FFFD}"),
           utf8.unicodeScalars.allSatisfy({ $0.value >= 0x20 || $0.value == 0x09 }) {
            return utf8
        }
        return trimmed
    }
}
