# LayarTV

Open-source native SwiftUI and AVKit IPTV player for iPhone and iPad, inspired by [Gazibo-TV](https://github.com/wadekarg/Gazibo-TV) and powered by [iptv-org/iptv](https://github.com/iptv-org/iptv), [iptv-org/api](https://github.com/iptv-org/api), and [Free-TV/IPTV](https://github.com/Free-TV/IPTV).

## Features

- **APJ Regional Hub & 130+ Countries**: One-tap access to **APJ Region**, **ASEAN**, **East Asia & Japan**, **Oceania**, **South Asia**, and **Pan-Asia** playlists, plus country channels automatically enriched and merged across `iptv-org` and `Free-TV/IPTV` + FAST providers (`Samsung TV Plus AU/NZ/US/UK`, `Dens.TV`, `Doordarshan`, `CGTN`, `Pluto TV`, `Plex`, `Roku`).
- **APJ Languages & Global Categories**: Browse channels by regional languages (Bahasa Melayu, Bahasa Indonesia, Japanese, Korean, Mandarin, Cantonese, Tamil, Thai, Vietnamese) or global categories (World News, Sports, Movies, Music, Documentary, Kids, Science).
- **Native AVKit Playback with Header Support**: Plays `.m3u8` / HTTP live streams with `http-referrer` (`Referer`) and `User-Agent` headers, Picture-in-Picture, AirPlay, background audio, and Lock Screen / Control Center channel zapping.
- **Broken-Stream Auto-Skip**: Timeouts (14s), playback failures, and unsupported `.mpd` streams are marked offline locally for 24 hours and trigger a configurable 5-second countdown (`3s`, `5s`, or `10s`, or disabled) to advance to the next healthy channel.
- **Content & Health Filtering**: Uses `iptv-org/api/blocklist.json`, `channels.json`, `logos.json`, and Gazibo-TV's `blocklist.json` to filter NSFW/DMCA channels, enrich logos/categories, and deprioritize dead streams.
- **Favorites, Watch History & Custom M3U**: Save channels locally across playlists, jump back into recently watched feeds, or import custom remote M3U URLs and pasted `#EXTM3U` text.
- **Verified Design System (`DESIGN.md`)**: Built against [DESIGN.md](DESIGN.md) (`@google/design.md` lint-clean) with both **Studio Carbon** dark mode and **Daylight Paper** light mode.

## Installing the `.ipa` on iPhone or iPad

Download `LayarTV-1.0.0-ios.ipa` from the [Releases](../../releases) page. Because LayarTV requires no paid Apple entitlements (such as VPN Network Extensions), all three install methods below work, including free Apple IDs.

1. **TrollStore (Permanent, no expiry on supported iOS versions)**:
   - Open `LayarTV-1.0.0-ios.ipa` in **TrollStore** and tap **Install**.
2. **Signing Certificate (Feather, ESign, GBox, Scarlet)**:
   - Import your `.p12` certificate and `.mobileprovision` profile in your signer, import `LayarTV-1.0.0-ios.ipa`, sign, and install.
3. **Free Apple ID Sideloading (SideStore, AltStore, Sideloadly, or iLoader)**:
   - Open `LayarTV-1.0.0-ios.ipa` in **SideStore**, **AltStore**, **Sideloadly**, or **iLoader**, sign in with your Apple ID, and install over USB or Wi-Fi. Trust your Apple ID profile in **Settings > General > VPN & Device Management** if prompted.

## Building from Windows or macOS

LayarTV uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) and GitHub Actions (`macos-15`) to compile unsigned `arm64` `.ipa` archives without needing a local Mac:

```bash
# On macOS with Xcode 16, xcodegen, and ldid installed:
bash scripts/package-ipa.sh
```

Or push to your fork on GitHub and run the **Build LayarTV iOS IPA** workflow under **Actions**.

## Acknowledgements

- **[iptv-org/iptv](https://github.com/iptv-org/iptv)** and **[iptv-org/api](https://github.com/iptv-org/api)**: Public community-maintained index of free live streams, countries, regions, logos, and blocklists.
- **[Free-TV/IPTV](https://github.com/Free-TV/IPTV)**: Curated free-to-air playlists by country.
- **[wadekarg/Gazibo-TV](https://github.com/wadekarg/Gazibo-TV)**: Inspiration for the country-tabbed guide, `iptv-org` enrichment, broken-stream blocklist, and 5-second auto-skip player flow.

## Legal Notice & Disclaimer

LayarTV is a client-side open-source media player interface only. It does not host, store, transcode, operate, or distribute any video streams. All publicly indexed links come from community-maintained open-source playlists (`iptv-org/iptv` and `Free-TV/IPTV`) or user-imported M3U sources. Users are responsible for verifying stream compliance with local laws in their jurisdiction. Copyright holders can request removal of specific indexed channels directly through [iptv-org/database](https://github.com/iptv-org/database/issues).

## License

MIT License. See [LICENSE](LICENSE).
