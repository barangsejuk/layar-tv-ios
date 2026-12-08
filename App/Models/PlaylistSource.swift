import Foundation

struct CustomPlaylist: Codable, Identifiable, Equatable, Hashable, Sendable {
    let id: UUID
    var name: String
    var sourceURL: URL?
    var inlineM3U: String?
    var addedAt: Date

    init(id: UUID = UUID(), name: String, sourceURL: URL? = nil, inlineM3U: String? = nil, addedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.sourceURL = sourceURL
        self.inlineM3U = inlineM3U
        self.addedAt = addedAt
    }

    var sourceSubtitle: String {
        if let sourceURL {
            return sourceURL.host ?? sourceURL.absoluteString
        }
        return "Imported M3U text"
    }
}

struct CuratedPack: Codable, Identifiable, Equatable, Hashable, Sendable {
    let slug: String
    let title: String
    let subtitle: String
    let systemImage: String
    let urlString: String

    var id: String { slug }

    var playlistURL: URL {
        URL(string: urlString)!
    }

    static let apjFull = CuratedPack(
        slug: "apj_full",
        title: "APJ Region (All)",
        subtitle: "Asia-Pacific & Japan combined feed",
        systemImage: "globe.asia.australia.fill",
        urlString: "https://iptv-org.github.io/iptv/regions/apac.m3u"
    )

    static let apjAsean = CuratedPack(
        slug: "apj_asean",
        title: "ASEAN (Southeast Asia)",
        subtitle: "MY, SG, ID, TH, PH, VN, BN, KH, LA, MM",
        systemImage: "map.fill",
        urlString: "https://iptv-org.github.io/iptv/regions/asean.m3u"
    )

    static let apjRegions: [CuratedPack] = [
        apjFull,
        apjAsean,
        CuratedPack(
            slug: "apj_east",
            title: "East Asia & Japan",
            subtitle: "JP, KR, TW, HK, MO, CN, MN",
            systemImage: "sparkles.tv",
            urlString: "https://iptv-org.github.io/iptv/regions/eas.m3u"
        ),
        CuratedPack(
            slug: "apj_oceania",
            title: "Oceania",
            subtitle: "Australia, New Zealand & Pacific",
            systemImage: "water.waves",
            urlString: "https://iptv-org.github.io/iptv/regions/oce.m3u"
        ),
        CuratedPack(
            slug: "apj_south",
            title: "South Asia",
            subtitle: "IN, PK, BD, LK, NP, MV",
            systemImage: "antenna.radiowaves.left.and.right",
            urlString: "https://iptv-org.github.io/iptv/regions/sas.m3u"
        ),
        CuratedPack(
            slug: "apj_asia",
            title: "Pan-Asia Broadcast",
            subtitle: "Full Asian continental index",
            systemImage: "tv.and.mediabox",
            urlString: "https://iptv-org.github.io/iptv/regions/asia.m3u"
        )
    ]

    static let apjLanguages: [CuratedPack] = [
        CuratedPack(
            slug: "lang_msa",
            title: "Bahasa Melayu",
            subtitle: "Malay language broadcasts",
            systemImage: "character.bubble",
            urlString: "https://iptv-org.github.io/iptv/languages/msa.m3u"
        ),
        CuratedPack(
            slug: "lang_ind",
            title: "Bahasa Indonesia",
            subtitle: "Indonesian language broadcasts",
            systemImage: "character.bubble",
            urlString: "https://iptv-org.github.io/iptv/languages/ind.m3u"
        ),
        CuratedPack(
            slug: "lang_jpn",
            title: "Japanese",
            subtitle: "Nihongo broadcasts",
            systemImage: "character.bubble",
            urlString: "https://iptv-org.github.io/iptv/languages/jpn.m3u"
        ),
        CuratedPack(
            slug: "lang_kor",
            title: "Korean",
            subtitle: "Hangug-eo broadcasts",
            systemImage: "character.bubble",
            urlString: "https://iptv-org.github.io/iptv/languages/kor.m3u"
        ),
        CuratedPack(
            slug: "lang_zho",
            title: "Mandarin",
            subtitle: "Chinese Mandarin broadcasts",
            systemImage: "character.bubble",
            urlString: "https://iptv-org.github.io/iptv/languages/zho.m3u"
        ),
        CuratedPack(
            slug: "lang_yue",
            title: "Cantonese",
            subtitle: "HK & Guangdong Cantonese",
            systemImage: "character.bubble",
            urlString: "https://iptv-org.github.io/iptv/languages/yue.m3u"
        ),
        CuratedPack(
            slug: "lang_tam",
            title: "Tamil",
            subtitle: "MY, SG & IN Tamil broadcasts",
            systemImage: "character.bubble",
            urlString: "https://iptv-org.github.io/iptv/languages/tam.m3u"
        ),
        CuratedPack(
            slug: "lang_tha",
            title: "Thai",
            subtitle: "Thai language broadcasts",
            systemImage: "character.bubble",
            urlString: "https://iptv-org.github.io/iptv/languages/tha.m3u"
        ),
        CuratedPack(
            slug: "lang_vie",
            title: "Vietnamese",
            subtitle: "Tieng Viet broadcasts",
            systemImage: "character.bubble",
            urlString: "https://iptv-org.github.io/iptv/languages/vie.m3u"
        )
    ]

    static let providerPacks: [CuratedPack] = [
        CuratedPack(
            slug: "freetv_global",
            title: "Free-TV Curated Global",
            subtitle: "Curated FTA streams (Free-TV/IPTV)",
            systemImage: "checkmark.seal",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlist.m3u8"
        ),
        CuratedPack(
            slug: "freetv_jp",
            title: "Free-TV Japan",
            subtitle: "Curated Japanese FTA channels",
            systemImage: "tv",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_japan.m3u8"
        ),
        CuratedPack(
            slug: "freetv_kr",
            title: "Free-TV South Korea",
            subtitle: "Curated Korean FTA channels",
            systemImage: "tv",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_korea.m3u8"
        ),
        CuratedPack(
            slug: "freetv_tw",
            title: "Free-TV Taiwan",
            subtitle: "Curated Taiwan FTA channels",
            systemImage: "tv",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_taiwan.m3u8"
        ),
        CuratedPack(
            slug: "freetv_hk",
            title: "Free-TV Hong Kong",
            subtitle: "Curated Hong Kong FTA channels",
            systemImage: "tv",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_hong_kong.m3u8"
        ),
        CuratedPack(
            slug: "freetv_id",
            title: "Free-TV Indonesia",
            subtitle: "Curated Indonesian FTA channels",
            systemImage: "tv",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_indonesia.m3u8"
        ),
        CuratedPack(
            slug: "samsung_au",
            title: "Samsung TV Plus Australia",
            subtitle: "APJ FAST channels (AU)",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/au_samsung.m3u"
        ),
        CuratedPack(
            slug: "samsung_nz",
            title: "Samsung TV Plus New Zealand",
            subtitle: "APJ FAST channels (NZ)",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/nz_samsung.m3u"
        ),
        CuratedPack(
            slug: "denstv_id",
            title: "Dens.TV Indonesia",
            subtitle: "Indonesian live TV streams",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/id_denstv.m3u"
        ),
        CuratedPack(
            slug: "cgtn_cn",
            title: "CGTN International",
            subtitle: "English & Asian international feeds",
            systemImage: "globe",
            urlString: "https://iptv-org.github.io/iptv/sources/cn_cgtn.m3u"
        ),
        CuratedPack(
            slug: "dd_in",
            title: "Doordarshan India",
            subtitle: "Public Indian national channels",
            systemImage: "tv",
            urlString: "https://iptv-org.github.io/iptv/sources/in_doordarshan.m3u"
        ),
        CuratedPack(
            slug: "samsung_us",
            title: "Samsung TV Plus (US)",
            subtitle: "Free ad-supported live channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/us_samsung.m3u"
        ),
        CuratedPack(
            slug: "samsung_uk",
            title: "Samsung TV Plus (UK)",
            subtitle: "UK FAST live channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/uk_samsung.m3u"
        ),
        CuratedPack(
            slug: "pluto_us",
            title: "Pluto TV (US)",
            subtitle: "Live movies, news, and sports",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/us_pluto.m3u"
        ),
        CuratedPack(
            slug: "plex_us",
            title: "Plex Live TV",
            subtitle: "Open FAST entertainment feeds",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/us_plex.m3u"
        ),
        CuratedPack(
            slug: "roku_us",
            title: "Roku Channel Live",
            subtitle: "Live news and entertainment",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/us_roku.m3u"
        )
    ]
}

enum PlaylistSource: Codable, Equatable, Hashable, Sendable {
    case country(code: String)
    case curatedPack(CuratedPack)
    case worldCategory(slug: String, title: String)
    case custom(CustomPlaylist)

    var cacheKey: String {
        switch self {
        case .country(let code):
            return "country_\(code.lowercased())"
        case .curatedPack(let pack):
            return "pack_\(pack.slug)"
        case .worldCategory(let slug, _):
            return "cat_\(slug.lowercased())"
        case .custom(let playlist):
            return "custom_\(playlist.id.uuidString)"
        }
    }

    var displayTitle: String {
        switch self {
        case .country(let code):
            return CountryCatalog.name(for: code)
        case .curatedPack(let pack):
            return pack.title
        case .worldCategory(_, let title):
            return title
        case .custom(let playlist):
            return playlist.name
        }
    }

    var countryCodeIfAny: String? {
        if case .country(let code) = self {
            return code
        }
        return nil
    }
}
