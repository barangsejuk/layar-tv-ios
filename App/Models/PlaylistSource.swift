import Foundation

struct XtreamPortal: Codable, Identifiable, Equatable, Hashable, Sendable {
    let id: UUID
    var name: String
    var baseURLString: String
    var username: String
    var password: String
    var addedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        baseURLString: String,
        username: String,
        password: String,
        addedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.baseURLString = baseURLString
        self.username = username
        self.password = password
        self.addedAt = addedAt
    }

    var redactedHostSubtitle: String {
        let host = URL(string: baseURLString)?.host ?? baseURLString
        return "Xtream: \(host)"
    }

    static func normalizeBaseURL(_ raw: String) -> String? {
        var candidate = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !candidate.isEmpty else { return nil }
        if !candidate.lowercased().hasPrefix("http://") && !candidate.lowercased().hasPrefix("https://") {
            candidate = "http://\(candidate)"
        }
        guard var components = URLComponents(string: candidate),
              let scheme = components.scheme?.lowercased(),
              (scheme == "http" || scheme == "https"),
              components.host != nil else {
            return nil
        }

        components.query = nil
        components.fragment = nil

        var path = components.path
        let suffixes = ["/get.php", "/player_api.php", "/xmltv.php", "/portal.php", "/index.php"]
        for suffix in suffixes {
            if path.lowercased().hasSuffix(suffix) {
                path = String(path.dropLast(suffix.count))
                break
            }
        }
        while path.hasSuffix("/") {
            path.removeLast()
        }
        components.path = path
        return components.string
    }

    static func parseFromM3UPlusURL(_ raw: String) -> (baseURL: String, username: String, password: String)? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let components = URLComponents(string: trimmed),
              let items = components.queryItems else {
            return nil
        }
        let user = items.first(where: { $0.name.lowercased() == "username" })?.value?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let pass = items.first(where: { $0.name.lowercased() == "password" })?.value?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let user, !user.isEmpty,
              let pass, !pass.isEmpty,
              let base = normalizeBaseURL(trimmed) else {
            return nil
        }
        return (baseURL: base, username: user, password: pass)
    }
}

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

    static let globalRegions: [CuratedPack] = [
        CuratedPack(
            slug: "reg_mena",
            title: "MENA (Middle East & North Africa)",
            subtitle: "Arabic & regional public broadcasters",
            systemImage: "globe.europe.africa.fill",
            urlString: "https://iptv-org.github.io/iptv/regions/mena.m3u"
        ),
        CuratedPack(
            slug: "reg_gcc",
            title: "GCC (Gulf States)",
            subtitle: "AE, SA, QA, KW, BH, OM live channels",
            systemImage: "globe.central.south.asia.fill",
            urlString: "https://iptv-org.github.io/iptv/regions/gcc.m3u"
        ),
        CuratedPack(
            slug: "reg_europe",
            title: "Europe (Pan-European)",
            subtitle: "UK, DE, FR, ES, IT, PL & EU feeds",
            systemImage: "globe.europe.africa",
            urlString: "https://iptv-org.github.io/iptv/regions/eur.m3u"
        ),
        CuratedPack(
            slug: "reg_noram",
            title: "North America",
            subtitle: "US, Canada & regional FAST channels",
            systemImage: "globe.americas.fill",
            urlString: "https://iptv-org.github.io/iptv/regions/noram.m3u"
        ),
        CuratedPack(
            slug: "reg_latam",
            title: "Latin America",
            subtitle: "Spanish & Portuguese live streams",
            systemImage: "globe.americas",
            urlString: "https://iptv-org.github.io/iptv/regions/latam.m3u"
        ),
        CuratedPack(
            slug: "reg_africa",
            title: "Africa",
            subtitle: "Pan-African free-to-air channels",
            systemImage: "globe.europe.africa",
            urlString: "https://iptv-org.github.io/iptv/regions/afr.m3u"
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
        ),
        CuratedPack(
            slug: "freetv_news_en",
            title: "Free-TV World News (EN)",
            subtitle: "Curated English international news feeds",
            systemImage: "newspaper",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_zz_news_en.m3u8"
        ),
        CuratedPack(
            slug: "freetv_docs_en",
            title: "Free-TV Documentaries (EN)",
            subtitle: "Curated science, history & nature channels",
            systemImage: "globe.americas",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_zz_documentaries_en.m3u8"
        ),
        CuratedPack(
            slug: "freetv_movies",
            title: "Free-TV Movies",
            subtitle: "Curated free-to-air movie channels",
            systemImage: "film",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_zz_movies.m3u8"
        ),
        CuratedPack(
            slug: "freetv_music_en",
            title: "Free-TV Music (EN)",
            subtitle: "Curated live music video channels",
            systemImage: "music.note.tv",
            urlString: "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_zz_music_en.m3u8"
        ),
        CuratedPack(
            slug: "pishow_in",
            title: "PiShow FAST (India)",
            subtitle: "Indian FAST live channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/in_pishow.m3u"
        ),
        CuratedPack(
            slug: "distro_in",
            title: "DistroTV (India)",
            subtitle: "South Asian & global FAST feeds",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/in_distro.m3u"
        ),
        CuratedPack(
            slug: "v2h_th",
            title: "V2H Live (Thailand)",
            subtitle: "Thai live broadcast streams",
            systemImage: "tv",
            urlString: "https://iptv-org.github.io/iptv/sources/th_v2hcdn.m3u"
        ),
        CuratedPack(
            slug: "skygo_mn",
            title: "SkyGo Live (Mongolia)",
            subtitle: "Mongolian live broadcast feeds",
            systemImage: "tv",
            urlString: "https://iptv-org.github.io/iptv/sources/mn_skygo.m3u"
        ),
        CuratedPack(
            slug: "bbc_uk",
            title: "BBC Live Feeds (UK)",
            subtitle: "UK public television & regional feeds",
            systemImage: "tv",
            urlString: "https://iptv-org.github.io/iptv/sources/uk_bbc.m3u"
        ),
        CuratedPack(
            slug: "pluto_uk",
            title: "Pluto TV (UK)",
            subtitle: "UK FAST movies, sports & entertainment",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/uk_pluto.m3u"
        ),
        CuratedPack(
            slug: "rakuten_uk",
            title: "Rakuten TV (UK)",
            subtitle: "UK ad-supported live TV channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/uk_rakuten.m3u"
        ),
        CuratedPack(
            slug: "rakuten_pl",
            title: "Rakuten TV (Poland)",
            subtitle: "Polish FAST movies & live TV",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/pl_rakuten.m3u"
        ),
        CuratedPack(
            slug: "pluto_ca",
            title: "Pluto TV (Canada)",
            subtitle: "Canadian FAST channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/ca_pluto.m3u"
        ),
        CuratedPack(
            slug: "stingray_ca",
            title: "Stingray Streams (Canada)",
            subtitle: "Music, nature & ambience TV feeds",
            systemImage: "music.note.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/ca_stingray.m3u"
        ),
        CuratedPack(
            slug: "tubi_us",
            title: "Tubi Live TV (US)",
            subtitle: "US news, sports & FAST streams",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/us_tubi.m3u"
        ),
        CuratedPack(
            slug: "xumo_us",
            title: "Xumo Play Live (US)",
            subtitle: "US FAST live TV directory",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/us_xumo.m3u"
        ),
        CuratedPack(
            slug: "vizio_us",
            title: "Vizio WatchFree+ (US)",
            subtitle: "US WatchFree+ live FAST feeds",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/us_vizio.m3u"
        ),
        CuratedPack(
            slug: "stirr_us",
            title: "Stirr Live TV (US)",
            subtitle: "US local & thematic FAST feeds",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/us_stirr.m3u"
        ),
        CuratedPack(
            slug: "pbs_us",
            title: "PBS Public TV (US)",
            subtitle: "Public broadcasting live streams",
            systemImage: "tv",
            urlString: "https://iptv-org.github.io/iptv/sources/us_pbs.m3u"
        ),
        CuratedPack(
            slug: "abcnews_us",
            title: "ABC News Live (US)",
            subtitle: "Live news & regional ABC streams",
            systemImage: "newspaper",
            urlString: "https://iptv-org.github.io/iptv/sources/us_abcnews.m3u"
        ),
        CuratedPack(
            slug: "cbsn_us",
            title: "CBS News Live (US)",
            subtitle: "Live CBS News & local newsrooms",
            systemImage: "newspaper",
            urlString: "https://iptv-org.github.io/iptv/sources/us_cbsn.m3u"
        ),
        CuratedPack(
            slug: "pluto_de",
            title: "Pluto TV (Germany)",
            subtitle: "German FAST live channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/de_pluto.m3u"
        ),
        CuratedPack(
            slug: "pluto_fr",
            title: "Pluto TV (France)",
            subtitle: "French FAST live channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/fr_pluto.m3u"
        ),
        CuratedPack(
            slug: "pluto_es",
            title: "Pluto TV (Spain)",
            subtitle: "Spanish FAST live channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/es_pluto.m3u"
        ),
        CuratedPack(
            slug: "pluto_it",
            title: "Pluto TV (Italy)",
            subtitle: "Italian FAST live channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/it_pluto.m3u"
        ),
        CuratedPack(
            slug: "pluto_br",
            title: "Pluto TV (Brazil)",
            subtitle: "Brazilian FAST live channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/br_pluto.m3u"
        ),
        CuratedPack(
            slug: "pluto_mx",
            title: "Pluto TV (Mexico)",
            subtitle: "Mexican FAST live channels",
            systemImage: "play.tv",
            urlString: "https://iptv-org.github.io/iptv/sources/mx_pluto.m3u"
        )
    ]
}

enum PlaylistSource: Codable, Equatable, Hashable, Sendable {
    case country(code: String)
    case curatedPack(CuratedPack)
    case worldCategory(slug: String, title: String)
    case custom(CustomPlaylist)
    case xtream(XtreamPortal)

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
        case .xtream(let portal):
            return "xtream_\(portal.id.uuidString)"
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
        case .xtream(let portal):
            return portal.name
        }
    }

    var countryCodeIfAny: String? {
        if case .country(let code) = self {
            return code
        }
        return nil
    }
}
