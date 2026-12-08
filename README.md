# LayarTV for iOS (`v1.1.0`)

Open-source native SwiftUI + `AVKit` live IPTV player for iPhone and iPad (`iOS 16.0+`, `arm64`, Bundle ID `io.barangsejuk.layartv`, MIT License), inspired by [Gazibo-TV](https://github.com/wadekarg/Gazibo-TV) and powered by [iptv-org/iptv](https://github.com/iptv-org/iptv), [iptv-org/api](https://github.com/iptv-org/api), and [Free-TV/IPTV](https://github.com/Free-TV/IPTV).

> **Latest Release:** [**LayarTV Releases Page**](https://github.com/barangsejuk/layar-tv-ios/releases/latest)
>
> **Direct IPA Download (`v1.1.0`):** [**`LayarTV-1.1.0-ios.ipa`**](https://github.com/barangsejuk/layar-tv-ios/releases/download/v1.1.0/LayarTV-1.1.0-ios.ipa)
>
> *No $99/year TestFlight account needed: LayarTV uses zero restricted Apple Developer entitlements (`App/LayarTV.entitlements` is empty), so **all sideloading methods work, including Free Apple IDs and LiveContainer**.*

---

## Architecture & Playback Pipeline

```mermaid
flowchart LR
    Sources["iptv-org + Free-TV + FAST + Custom M3U + Xtream"] --> Parser["M3UParser + XtreamService (player_api + short EPG)"]
    API["IPTVOrgAPIService (channels, logos, blocklist)"] --> Store["ChannelStore (NSFW/DMCA + Network Presets + 24h Quarantine)"]
    Parser --> Store
    Store --> Guide["LiveGuideView (iPhone Stack / iPad Split Monitor)"]
    Guide --> Player["LivePlayerManager (AVKit + .ts Fallback + PiP + AirPlay + 5s Auto-Skip)"]
```

---

## Features

- **APJ Regional Hub, Global Regions & Multi-Source Country Merging**:
  - **6 APJ Regional Directories**: `APJ Region (All)`, `ASEAN (Southeast Asia)`, `East Asia & Japan`, `Oceania`, `South Asia`, and `Pan-Asia Broadcast`.
  - **6 Global Continental Regions**: `MENA (Middle East & North Africa)`, `GCC (Gulf States)`, `Europe (Pan-European)`, `North America`, `Latin America`, and `Africa`.
  - **9 APJ Language Playlists**: Bahasa Melayu, Bahasa Indonesia, Japanese, Korean, Mandarin, Cantonese, Tamil, Thai, and Vietnamese.
  - **135+ Countries**: Automatically merges and enriches `iptv-org` country feeds with secondary `Free-TV/IPTV` and FAST channels across APJ, Europe, Americas, and MENA (auto-detects device locale or defaults to Malaysia `my`).
  - **43 Curated, Public Broadcaster & FAST Provider Packs**: `Free-TV/IPTV` (Global, Japan, South Korea, Taiwan, Hong Kong, Indonesia, World News EN, Documentaries EN, Movies, Music EN), `BBC Live Feeds (UK)`, `PBS Public TV (US)`, `ABC News Live (US)`, `CBS News Live (US)`, `Doordarshan` India, `PiShow FAST` & `DistroTV` India, `V2H Live` Thailand, `SkyGo Live` Mongolia, `Dens.TV` Indonesia, `CGTN` International, `Samsung TV Plus` (AU, NZ, US, UK), `Pluto TV` (US, UK, CA, DE, FR, ES, IT, BR, MX), `Rakuten TV` (UK, PL), `Stingray Streams` (CA), `Tubi Live TV`, `Xumo Play Live`, `Vizio WatchFree+`, `Stirr Live TV`, `Plex Live TV`, and `Roku Channel Live`.
  - **14 Global Category Feeds & Network Spotlight Rail**: `World News`, `World Sports`, `Movies`, `Music TV`, `Documentary`, `Science & Tech`, `Kids`, `Animation`, `Entertainment`, `Comedy`, `Travel`, `Business`, `Cooking`, and `Classic TV`, plus one-tap **Network Presets** (`Al Jazeera`, `BBC`, `CNA`, `Bloomberg`, `CNN`, `CNBC`, `CGTN`, `NHK World`, `DW`, `France 24`, `Euronews`, `TRT World`, `Sky News`, `Sports Networks`, `Docs & Science`, `Kids & Toons`).
- **Xtream Codes Portal Client & Live Short EPG (`v1.1.0`)**:
  - Connect your own Xtream Codes server via **Host + Username + Password** or paste a full `get.php?username=...&password=...` M3U Plus link for automatic credential extraction.
  - Loads live categories and channels (`action=get_live_categories` / `get_live_streams`), plays `.m3u8` with automatic `.ts` stream fallback on failure, fetches Base64-decoded live `NOW | NEXT` EPG titles (`action=get_short_epg`), and stores credentials locally with iOS Data Protection.
- **Native `AVKit` Live Monitor & System Media Integration**:
  - Plays HTTP and HTTPS `.m3u8` / HLS streams (`NSAllowsArbitraryLoads: true`) while forwarding `#EXTINF` and `#EXTVLCOPT` `http-referrer` (`Referer`) and `http-user-agent` (`User-Agent`) headers to `AVURLAsset`.
  - Supports Picture-in-Picture (PiP), AirPlay (`allowsExternalPlayback`), background audio (`UIBackgroundModes: audio`), Lock Screen / Control Center Now Playing and next/previous channel zapping (`MPRemoteCommandCenter`), plus iPad hardware keyboard shortcuts (`Cmd + Up` previous channel, `Cmd + Down` next channel, `Cmd + P` play/pause).
  - Displays measured video resolution (`1080p`, `720p`) only after `AVPlayerItem.presentationSize` resolves.
- **Broken-Stream Resilience & Safety Filtering**:
  - 14-second connection watchdog and immediate `.mpd` (MPEG-DASH) detection so dead or unsupported streams never hang playback.
  - Failed streams are quarantined offline locally for 24 hours (sorted below healthy feeds or optionally hidden) and trigger a configurable auto-skip countdown (`3s`, `5s`, `10s`, or off; capped at 8 consecutive auto-skips to prevent runaway loops).
  - Optional NSFW & DMCA blocklist filtering powered by `iptv-org/api/blocklist.json` and Gazibo-TV's `blocklist.json`.
- **Custom M3U (URL, Paste & Device File Import), Saved Favorites & Broadcast Monitor Design (`DESIGN.md`)**:
  - Import remote `http://` or `https://` M3U/M3U8 links, paste raw `#EXTM3U` / `#EXTINF` text, or pick local `.m3u`, `.m3u8`, and `.txt` files directly from iOS Files in the **Playlists** tab.
  - Star favorite channels across any country, playlist, or portal in **Saved**, plus jump back into recent watch history.
  - Built against [DESIGN.md](DESIGN.md) and W3C DTCG [tokens.json](tokens.json) (`@google/design.md` lint-clean) with **Studio Carbon** (`#111315`) dark mode, **Daylight Paper** (`#F5F4F0`) light mode, **Broadcast Vermilion** (`#C93B1E`) live tally accents, tabular `SF Mono` 3-digit channel indices, and `44x44pt` minimum touch targets.

---

## Installation Guide (How to Install the `.ipa` on iPhone or iPad)

`LayarTV-1.1.0-ios.ipa` is compiled unsigned for `arm64` (`iOS 16.0+`) with an empty entitlements file, so any iOS signer or sideloading tool can install it without paid capabilities.

| Install Method | Supported iOS | Apple Account Needed | Expiry / Refresh |
| :--- | :--- | :--- | :--- |
| **TrollStore** | iOS 16.0 - 16.6.1, 16.7 RC, 17.0 | None | Permanent (no expiry) |
| **Signing Certificates (`.p12` + `.mobileprovision`)** | iOS 16.0 - 18+ | 3rd-party or Paid Dev Cert | Valid for certificate duration (typically 1 year) |
| **iLoader (`iloader.app`)** | iOS 16.0 - 18+ | Free Apple ID or Paid Dev | 7 days (Free ID) / 1 year (Paid Dev) |
| **SideStore / AltStore / Sideloadly** | iOS 16.0 - 18+ | Free Apple ID or Paid Dev | 7 days (wireless auto-refresh in SideStore/AltStore) |
| **LiveContainer** | iOS 16.0 - 18+ | Runs inside LiveContainer | Shared container (saves Free ID 3-app slot) |

### 1. TrollStore (Permanent on Supported iOS Versions)

1. Download [`LayarTV-1.1.0-ios.ipa`](https://github.com/barangsejuk/layar-tv-ios/releases/latest) on your iPhone or iPad.
2. Open the **Files** app (or Safari downloads), tap **Share** on the `.ipa`, and select **TrollStore** (or open **TrollStore > `+` > Install IPA File**).
3. Tap **Install**. LayarTV appears on your Home Screen permanently with no 7-day re-sign required.

### 2. Signing Certificates (Feather, ESign, GBox, Scarlet)

Use this method on **iOS 16 / 17 / 18+** with a UDID `.p12` certificate and `.mobileprovision` profile.

1. **Enable Developer Mode (iOS 16+)**: Go to **Settings > Privacy & Security > Developer Mode**, toggle it **ON**, restart your device, and confirm.
2. Open your on-device signer (**Feather**, **ESign**, **GBox**, or **Scarlet**) and confirm your `.p12` certificate and `.mobileprovision` profile are imported.
3. Download [`LayarTV-1.1.0-ios.ipa`](https://github.com/barangsejuk/layar-tv-ios/releases/latest) and import it into your signer's library.
4. Sign and install the app. Bundle ID changes applied automatically by Feather or ESign work out of the box.
5. Launch **LayarTV** and pick a country, APJ region, custom M3U playlist, or Xtream portal.

### 3. iLoader (Desktop USB Sideloading on Windows / macOS / Linux)

[**iLoader**](https://iloader.app/) ([`nab138/iloader`](https://github.com/nab138/iloader)) signs and installs `.ipa` packages over USB from Windows, macOS, or Linux using either a **Free Apple ID** or a Paid Apple Developer account.

1. **Install USB drivers (Windows only)**: Install Apple's desktop **iTunes** (non-Microsoft Store version) so Windows has Apple's `usbmuxd` device drivers (`macOS` includes them out of the box; on `Linux`, install `usbmuxd`).
2. Download and open **iLoader** from [iloader.app](https://iloader.app/), then download [`LayarTV-1.1.0-ios.ipa`](https://github.com/barangsejuk/layar-tv-ios/releases/latest) to your computer.
3. Connect your iPhone or iPad via USB, unlock the screen, and tap **Trust** on the *Trust This Computer?* prompt.
4. Sign in to **iLoader** with your Apple Account and select your connected device.
5. Import `LayarTV-1.1.0-ios.ipa` in iLoader and start the installation so iLoader signs and pushes the app to your device.
6. On your iPhone or iPad:
   - Go to **Settings > General > VPN & Device Management**, select your Apple ID / Developer App profile, and tap **Trust**.
   - On **iOS 16+**, ensure **Settings > Privacy & Security > Developer Mode** is enabled.
7. Launch **LayarTV**.

### 4. SideStore, AltStore, Sideloadly & LiveContainer (Free Apple ID)

- **SideStore / AltStore**: Download [`LayarTV-1.1.0-ios.ipa`](https://github.com/barangsejuk/layar-tv-ios/releases/latest) in Safari on your iPhone/iPad, open **SideStore** or **AltStore**, go to **My Apps > `+`**, and select the `.ipa`. SideStore and AltStore refresh the 7-day free signature automatically over Wi-Fi.
- **Sideloadly (Windows / macOS)**: Open **Sideloadly**, connect your iPhone/iPad via USB (or Wi-Fi), drop `LayarTV-1.1.0-ios.ipa` into the IPA box, enter your Apple ID, and click **Start**, then trust the profile in **Settings > General > VPN & Device Management**.
- **LiveContainer**: Import `LayarTV-1.1.0-ios.ipa` directly inside **LiveContainer** to launch LayarTV without consuming one of Apple's 3-app free sideload slots.

---

## Usage Guide & Custom M3U Format

### 4-Tab Interface

1. **Guide**: Pinned 16:9 Live Monitor Deck (portrait top deck on iPhone; side-by-side 48% monitor / 52% guide on iPad and landscape), quick regional/country rail, `All Countries` picker, category chips, **Network Spotlight** filter rail, search field, live `NOW | NEXT` EPG subtitle on Xtream channels, and indexed channel list.
2. **Saved**: Your starred favorite channels and recent watch history across every country, playlist, and portal.
3. **Playlists**: Tap the server icon to connect an **Xtream Codes Portal**, tap **`+` (`Add M3U`)** to import a URL, pasted M3U text, or local `.m3u` / `.m3u8` / `.txt` file from iOS Files, or switch between APJ Regions, Global Continental Regions, APJ Languages, 43 Curated/FAST Providers, and 14 Global Category feeds.
4. **Settings**: Configure **Auto-skip broken streams** and skip delay (`3s`, `5s`, `10s`), **Hide offline channels**, **Filter NSFW & DMCA channels**, **Theme** (`System`, `Studio Carbon Dark`, `Daylight Paper Light`), and storage maintenance (**Reset Offline Channel Marks**, **Clear Cached Playlists**, **Refresh Directory & Logos**).

### Custom `#EXTM3U` Format Example

LayarTV parses standard `#EXTINF` attributes (`tvg-id`, `tvg-logo`, `group-title`, `http-referrer`, `http-user-agent`) as well as `#EXTVLCOPT:` header overrides:

```m3u
#EXTM3U
#EXTINF:-1 tvg-id="SampleNews.my" tvg-logo="https://example.com/logo.png" group-title="News" http-referrer="https://example.com" http-user-agent="Mozilla/5.0",Sample News HD
https://example.com/live/stream.m3u8

#EXTINF:-1 tvg-id="SportsFeed.sg" group-title="Sports",Sports Feed
#EXTVLCOPT:http-referrer=https://player.example.org
#EXTVLCOPT:http-user-agent=LayarTV-Custom/1.1
https://player.example.org/hls/live.m3u8
```

### Troubleshooting

- **Geo-blocked public channels**: Many national free-to-air broadcasters restrict streams to domestic IP addresses. Switch to another channel, try a global FAST feed (`Samsung TV Plus`, `Pluto TV`, `Tubi`, `Xumo`, `Plex`), or connect from the channel's region.
- **MPEG-DASH (`.mpd`) notice**: Apple's native `AVPlayer` supports HLS (`.m3u8`) and progressive HTTP streams, not `.mpd` DASH manifests. LayarTV detects `.mpd` links immediately and skips to the next working feed without stalling.
- **Too many channels marked offline after Wi-Fi drops**: Open **Settings > Reset Offline Channel Marks** to restore every locally quarantined stream immediately.

---

## Project Layout & Building From Source (Windows, Linux, or macOS)

```text
layar-tv-ios/
|-- .github/workflows/build-ipa.yml  # GitHub Actions macOS-15 cloud IPA build
|-- App/
|   |-- Assets.xcassets/AppIcon.appiconset/
|   |-- Models/                      # Channel, ChannelCategory, CountryCatalog, NetworkPreset, PlaylistSource
|   |-- Services/                    # M3UParser, IPTVOrgAPIService, XtreamService, ChannelStore, LivePlayerManager
|   |-- Theme/DesignTokens.swift     # SwiftUI tokens synced with DESIGN.md
|   |-- Views/                       # RootView, LiveGuideView, LivePlayerDeckView, PlaylistsView, SavedChannelsView, SettingsView
|   |-- Info.plist
|   `-- LayarTV.entitlements
|-- scripts/
|   |-- generate_icon.py             # Generates opaque 1024x1024 AppIcon.png from DESIGN.md palette
|   `-- package-ipa.sh               # XcodeGen + xcodebuild Release arm64 + ldid packaging script
|-- DESIGN.md                        # @google/design.md specification
|-- tokens.json                      # W3C DTCG design tokens
|-- project.yml                      # XcodeGen project definition
`-- LICENSE                          # MIT License
```

### Cloud Build From Windows or Linux (No Local Mac Needed)

1. Fork this repository (or push changes to `main`).
2. Open **Actions > Build LayarTV iOS IPA > Run workflow** on GitHub.
3. GitHub Actions compiles `LayarTV` in `Release` `arm64` on `macos-15`, seals entitlements with `ldid`, and uploads the downloadable artifact **`LayarTV-1.1.0-ios-ipa`**. (Markdown-only edits skip CI automatically via `paths-ignore: ['**.md']`.)

### Local Build on macOS

```bash
# Requires Xcode 16+, Homebrew XcodeGen, and ldid
brew install xcodegen ldid
bash scripts/package-ipa.sh
# Outputs unsigned arm64 package at dist/LayarTV-1.1.0-ios.ipa
```

---

## Credits & Acknowledgements

- **[iptv-org/iptv](https://github.com/iptv-org/iptv)** and **[iptv-org/api](https://github.com/iptv-org/api)**: Community-maintained index of public live streams, countries, regions, languages, channel logos, and blocklists.
- **[Free-TV/IPTV](https://github.com/Free-TV/IPTV)**: Curated free-to-air playlists by country and category.
- **[wadekarg/Gazibo-TV](https://github.com/wadekarg/Gazibo-TV)**: Inspiration for the country-tabbed live TV guide, `iptv-org` enrichment, broken-stream blocklist, and auto-skip playback flow.

## Legal Notice & Disclaimer

LayarTV is a client-side open-source media player interface only. It does not host, store, transcode, operate, or distribute any video streams. All publicly indexed links come from community-maintained open-source playlists (`iptv-org/iptv` and `Free-TV/IPTV`), user-imported M3U sources, or user-provided Xtream Codes accounts. Users are responsible for verifying stream compliance with local laws in their jurisdiction. Copyright holders can request removal of specific indexed channels directly through [iptv-org/database](https://github.com/iptv-org/database/issues).

## License

MIT License. See [LICENSE](LICENSE).
