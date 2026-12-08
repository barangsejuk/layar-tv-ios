import Foundation

struct CountryItem: Codable, Identifiable, Hashable, Sendable {
    let code: String
    let name: String
    let flag: String

    var id: String { code }
}

enum CountryCatalog {
    static let fallbackNames: [String: String] = [
        "af": "Afghanistan", "al": "Albania", "dz": "Algeria", "ad": "Andorra", "ao": "Angola",
        "ar": "Argentina", "am": "Armenia", "au": "Australia", "at": "Austria", "az": "Azerbaijan",
        "bh": "Bahrain", "bd": "Bangladesh", "by": "Belarus", "be": "Belgium", "bz": "Belize",
        "bn": "Brunei", "bo": "Bolivia", "ba": "Bosnia", "br": "Brazil", "bg": "Bulgaria", "kh": "Cambodia",
        "cm": "Cameroon", "ca": "Canada", "cl": "Chile", "cn": "China", "co": "Colombia",
        "cr": "Costa Rica", "hr": "Croatia", "cu": "Cuba", "cy": "Cyprus", "cz": "Czechia",
        "dk": "Denmark", "do": "Dominican Rep.", "ec": "Ecuador", "eg": "Egypt", "sv": "El Salvador",
        "ee": "Estonia", "et": "Ethiopia", "fi": "Finland", "fr": "France", "ge": "Georgia",
        "de": "Germany", "gh": "Ghana", "gr": "Greece", "gt": "Guatemala", "hn": "Honduras",
        "hk": "Hong Kong", "hu": "Hungary", "is": "Iceland", "in": "India", "id": "Indonesia",
        "ir": "Iran", "iq": "Iraq", "ie": "Ireland", "il": "Israel", "it": "Italy",
        "jm": "Jamaica", "jp": "Japan", "jo": "Jordan", "kz": "Kazakhstan", "ke": "Kenya",
        "kw": "Kuwait", "kg": "Kyrgyzstan", "la": "Laos", "lv": "Latvia", "lb": "Lebanon",
        "ly": "Libya", "lt": "Lithuania", "lu": "Luxembourg", "mo": "Macao", "mk": "N. Macedonia",
        "my": "Malaysia", "mv": "Maldives", "mx": "Mexico", "md": "Moldova", "mn": "Mongolia",
        "me": "Montenegro", "ma": "Morocco", "mz": "Mozambique", "mm": "Myanmar", "np": "Nepal",
        "nl": "Netherlands", "nz": "New Zealand", "ni": "Nicaragua", "ng": "Nigeria", "no": "Norway",
        "om": "Oman", "pk": "Pakistan", "ps": "Palestine", "pa": "Panama", "py": "Paraguay",
        "pe": "Peru", "ph": "Philippines", "pl": "Poland", "pt": "Portugal", "qa": "Qatar",
        "ro": "Romania", "ru": "Russia", "rw": "Rwanda", "sa": "Saudi Arabia", "rs": "Serbia",
        "sg": "Singapore", "sk": "Slovakia", "si": "Slovenia", "so": "Somalia", "za": "South Africa",
        "kr": "South Korea", "es": "Spain", "lk": "Sri Lanka", "sd": "Sudan", "se": "Sweden",
        "ch": "Switzerland", "sy": "Syria", "tw": "Taiwan", "tj": "Tajikistan", "tz": "Tanzania",
        "th": "Thailand", "tn": "Tunisia", "tr": "Turkey", "tm": "Turkmenistan", "ug": "Uganda",
        "ua": "Ukraine", "ae": "UAE", "gb": "United Kingdom", "us": "United States",
        "uy": "Uruguay", "uz": "Uzbekistan", "ve": "Venezuela", "vn": "Vietnam", "ye": "Yemen",
        "zm": "Zambia", "zw": "Zimbabwe"
    ]

    static let pinnedCodes: [String] = [
        "my", "sg", "id", "th", "ph", "vn", "bn", "kh", "jp", "kr", "tw", "hk", "mo",
        "au", "nz", "in", "cn", "us", "gb", "ca", "de", "fr", "ae", "sa", "tr", "pl"
    ]

    /// Verified secondary open-source playlists merged per country (Free-TV/IPTV & iptv-org/sources).
    static func extraSourceURLs(for countryCode: String) -> [URL] {
        let map: [String: [String]] = [
            "th": ["https://iptv-org.github.io/iptv/sources/th_v2hcdn.m3u"],
            "jp": ["https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_japan.m3u8"],
            "kr": ["https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_korea.m3u8"],
            "tw": ["https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_taiwan.m3u8"],
            "hk": ["https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_hong_kong.m3u8"],
            "mo": ["https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_macau.m3u8"],
            "id": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_indonesia.m3u8",
                "https://iptv-org.github.io/iptv/sources/id_denstv.m3u"
            ],
            "au": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_australia.m3u8",
                "https://iptv-org.github.io/iptv/sources/au_samsung.m3u"
            ],
            "nz": ["https://iptv-org.github.io/iptv/sources/nz_samsung.m3u"],
            "in": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_india.m3u8",
                "https://iptv-org.github.io/iptv/sources/in_doordarshan.m3u",
                "https://iptv-org.github.io/iptv/sources/in_pishow.m3u",
                "https://iptv-org.github.io/iptv/sources/in_distro.m3u"
            ],
            "cn": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_china.m3u8",
                "https://iptv-org.github.io/iptv/sources/cn_cgtn.m3u",
                "https://iptv-org.github.io/iptv/sources/cn_cctv.m3u"
            ],
            "mn": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_mongolia.m3u8",
                "https://iptv-org.github.io/iptv/sources/mn_skygo.m3u"
            ],
            "us": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_usa.m3u8",
                "https://iptv-org.github.io/iptv/sources/us_pluto.m3u",
                "https://iptv-org.github.io/iptv/sources/us_samsung.m3u",
                "https://iptv-org.github.io/iptv/sources/us_plex.m3u",
                "https://iptv-org.github.io/iptv/sources/us_roku.m3u",
                "https://iptv-org.github.io/iptv/sources/us_tubi.m3u",
                "https://iptv-org.github.io/iptv/sources/us_xumo.m3u",
                "https://iptv-org.github.io/iptv/sources/us_pbs.m3u",
                "https://iptv-org.github.io/iptv/sources/us_abcnews.m3u",
                "https://iptv-org.github.io/iptv/sources/us_cbsn.m3u"
            ],
            "gb": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_uk.m3u8",
                "https://iptv-org.github.io/iptv/sources/uk_bbc.m3u",
                "https://iptv-org.github.io/iptv/sources/uk_pluto.m3u",
                "https://iptv-org.github.io/iptv/sources/uk_samsung.m3u",
                "https://iptv-org.github.io/iptv/sources/uk_rakuten.m3u"
            ],
            "ca": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_canada.m3u8",
                "https://iptv-org.github.io/iptv/sources/ca_pluto.m3u",
                "https://iptv-org.github.io/iptv/sources/ca_stingray.m3u"
            ],
            "pl": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_poland.m3u8",
                "https://iptv-org.github.io/iptv/sources/pl_rakuten.m3u"
            ],
            "de": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_germany.m3u8",
                "https://iptv-org.github.io/iptv/sources/de_pluto.m3u"
            ],
            "fr": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_france.m3u8",
                "https://iptv-org.github.io/iptv/sources/fr_pluto.m3u"
            ],
            "es": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_spain.m3u8",
                "https://iptv-org.github.io/iptv/sources/es_pluto.m3u"
            ],
            "it": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_italy.m3u8",
                "https://iptv-org.github.io/iptv/sources/it_pluto.m3u"
            ],
            "tr": ["https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_turkey.m3u8"],
            "sa": ["https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_saudi_arabia.m3u8"],
            "ae": ["https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_united_arab_emirates.m3u8"],
            "br": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_brazil.m3u8",
                "https://iptv-org.github.io/iptv/sources/br_pluto.m3u"
            ],
            "mx": [
                "https://raw.githubusercontent.com/Free-TV/IPTV/master/playlists/playlist_mexico.m3u8",
                "https://iptv-org.github.io/iptv/sources/mx_pluto.m3u"
            ]
        ]
        let urls = map[countryCode.lowercased()] ?? []
        return urls.compactMap { URL(string: $0) }
    }

    /// iptv-org playlists use `uk.m3u` instead of `gb.m3u`.
    private static let playlistCodeOverrides: [String: String] = [
        "gb": "uk"
    ]

    static func playlistCode(for countryCode: String) -> String {
        let lower = countryCode.lowercased()
        return playlistCodeOverrides[lower] ?? lower
    }

    static func playlistURL(for countryCode: String) -> URL {
        let code = playlistCode(for: countryCode)
        return URL(string: "https://iptv-org.github.io/iptv/countries/\(code).m3u")!
    }

    static func flag(for code: String) -> String {
        let upper = code.uppercased()
        guard upper.count == 2 else { return "TV" }
        var scalars: [UnicodeScalar] = []
        for scalar in upper.unicodeScalars {
            guard scalar.value >= 65, scalar.value <= 90,
                  let indicator = UnicodeScalar(0x1F1E6 + (scalar.value - 65)) else {
                return "TV"
            }
            scalars.append(indicator)
        }
        return String(String.UnicodeScalarView(scalars))
    }

    static func name(for code: String, apiCountries: [CountryItem] = []) -> String {
        let lower = code.lowercased()
        if let match = apiCountries.first(where: { $0.code.lowercased() == lower }) {
            return match.name
        }
        return fallbackNames[lower] ?? upperOrCode(lower)
    }

    static func defaultAllCountries() -> [CountryItem] {
        fallbackNames
            .map { CountryItem(code: $0.key, name: $0.value, flag: flag(for: $0.key)) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    static func detectInitialCountryCode() -> String {
        if let region = Locale.current.region?.identifier.lowercased() {
            let normalized = region == "uk" ? "gb" : region
            if fallbackNames[normalized] != nil {
                return normalized
            }
        }
        return "my"
    }

    private static func upperOrCode(_ code: String) -> String {
        code.uppercased()
    }
}
