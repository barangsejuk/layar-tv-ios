import SwiftUI
import UniformTypeIdentifiers

struct PlaylistsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var channelStore: ChannelStore

    let onSelectPlaylistAndShowGuide: () -> Void

    @State private var isShowingAddSheet = false
    @State private var isShowingAddPortalSheet = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if channelStore.xtreamPortals.isEmpty {
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                            Text("No Xtream Codes portals yet")
                                .font(DesignTokens.Typography.body.weight(.semibold))
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Text("Tap Portal in the top-right bar to connect your own Xtream Codes server or paste an M3U Plus link with live Now/Next EPG.")
                                .font(DesignTokens.Typography.label)
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        }
                        .padding(.vertical, DesignTokens.Spacing.xs)
                        .listRowBackground(DesignTokens.Colors.surface(colorScheme))
                    } else {
                        ForEach(channelStore.xtreamPortals) { portal in
                            Button {
                                onSelectPlaylistAndShowGuide()
                                Task {
                                    await channelStore.selectXtreamPortal(portal)
                                }
                            } label: {
                                HStack(spacing: DesignTokens.Spacing.md) {
                                    Image(systemName: "server.rack")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(DesignTokens.Colors.tallyVermilion)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(portal.name)
                                            .font(DesignTokens.Typography.rowTitle)
                                            .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                                        Text(portal.redactedHostSubtitle)
                                            .font(DesignTokens.Typography.label)
                                            .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                                            .lineLimit(1)
                                    }

                                    Spacer()

                                    if channelStore.selectedSource == .xtream(portal) {
                                        Text("ACTIVE")
                                            .font(DesignTokens.Typography.label)
                                            .foregroundColor(DesignTokens.Colors.liveSignalText(colorScheme))
                                    }
                                }
                                .frame(minHeight: DesignTokens.minimumTapTarget)
                            }
                            .listRowBackground(DesignTokens.Colors.surface(colorScheme))
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    channelStore.deleteXtreamPortal(portal)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                } header: {
                    Text("Xtream Codes Portals")
                }

                Section {
                    if channelStore.customPlaylists.isEmpty {
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                            Text("No custom M3U playlists yet")
                                .font(DesignTokens.Typography.body.weight(.semibold))
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Text("Import a remote M3U/M3U8 link, paste playlist text, or choose a local .m3u/.m3u8/.txt file from Files.")
                                .font(DesignTokens.Typography.label)
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        }
                        .padding(.vertical, DesignTokens.Spacing.xs)
                        .listRowBackground(DesignTokens.Colors.surface(colorScheme))
                    } else {
                        ForEach(channelStore.customPlaylists) { playlist in
                            Button {
                                onSelectPlaylistAndShowGuide()
                                Task {
                                    await channelStore.selectCustomPlaylist(playlist)
                                }
                            } label: {
                                HStack(spacing: DesignTokens.Spacing.md) {
                                    Image(systemName: "play.square.stack")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(DesignTokens.Colors.tallyVermilion)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(playlist.name)
                                            .font(DesignTokens.Typography.rowTitle)
                                            .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                                        Text(playlist.sourceSubtitle)
                                            .font(DesignTokens.Typography.label)
                                            .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                                            .lineLimit(1)
                                    }

                                    Spacer()

                                    if channelStore.selectedSource == .custom(playlist) {
                                        Text("ACTIVE")
                                            .font(DesignTokens.Typography.label)
                                            .foregroundColor(DesignTokens.Colors.liveSignalText(colorScheme))
                                    }
                                }
                                .frame(minHeight: DesignTokens.minimumTapTarget)
                            }
                            .listRowBackground(DesignTokens.Colors.surface(colorScheme))
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    channelStore.deleteCustomPlaylist(playlist)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                } header: {
                    Text("Custom M3U Playlists")
                }

                Section {
                    ForEach(CuratedPack.apjRegions) { pack in
                        curatedPackRow(pack)
                    }
                } header: {
                    Text("APJ Region & Sub-Regions")
                } footer: {
                    Text("Asia-Pacific, ASEAN, East Asia, Oceania, and South Asia channel directories from iptv-org.")
                }

                Section {
                    ForEach(CuratedPack.globalRegions) { pack in
                        curatedPackRow(pack)
                    }
                } header: {
                    Text("Global Continental Regions")
                } footer: {
                    Text("MENA, GCC, Europe, North America, Latin America, and Africa public channel indexes.")
                }

                Section {
                    ForEach(CuratedPack.apjLanguages) { pack in
                        curatedPackRow(pack)
                    }
                } header: {
                    Text("APJ Languages")
                }

                Section {
                    ForEach(CuratedPack.providerPacks) { pack in
                        curatedPackRow(pack)
                    }
                } header: {
                    Text("APJ & Global Curated Providers")
                } footer: {
                    Text("Includes Free-TV/IPTV feeds, public broadcasters (BBC, PBS, ABC/CBS News, Doordarshan), and ad-supported Pluto TV, Samsung TV Plus, Rakuten TV, Tubi, Xumo, Vizio, Plex, and Roku live streams.")
                }

                Section {
                    ForEach(WorldCategoryPlaylist.curated) { category in
                        let isSelected = channelStore.selectedSource == .worldCategory(slug: category.slug, title: category.title)
                        Button {
                            onSelectPlaylistAndShowGuide()
                            Task {
                                await channelStore.selectWorldCategory(category)
                            }
                        } label: {
                            HStack(spacing: DesignTokens.Spacing.md) {
                                Image(systemName: category.systemImage)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(
                                        isSelected
                                            ? DesignTokens.Colors.tallyVermilion
                                            : DesignTokens.Colors.secondaryText(colorScheme)
                                    )
                                    .frame(width: 26)

                                Text(category.title)
                                    .font(DesignTokens.Typography.body.weight(.semibold))
                                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

                                Spacer()

                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(DesignTokens.Colors.tallyVermilion)
                                }
                            }
                            .frame(minHeight: DesignTokens.minimumTapTarget)
                        }
                        .listRowBackground(DesignTokens.Colors.surface(colorScheme))
                    }
                } header: {
                    Text("Global Category Feeds (iptv-org)")
                } footer: {
                    Text("Loads global channels across all countries grouped by category from iptv-org/iptv.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(DesignTokens.Colors.canvas(colorScheme))
            .navigationTitle("Playlists")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        isShowingAddPortalSheet = true
                    } label: {
                        Image(systemName: "server.rack")
                            .frame(minWidth: DesignTokens.minimumTapTarget, minHeight: DesignTokens.minimumTapTarget)
                    }
                    .accessibilityLabel("Add Xtream Codes portal")

                    Button {
                        isShowingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .frame(minWidth: DesignTokens.minimumTapTarget, minHeight: DesignTokens.minimumTapTarget)
                    }
                    .accessibilityLabel("Add custom M3U playlist")
                }
            }
            .sheet(isPresented: $isShowingAddSheet) {
                AddPlaylistSheet { playlist in
                    onSelectPlaylistAndShowGuide()
                    Task {
                        await channelStore.selectCustomPlaylist(playlist)
                    }
                }
            }
            .sheet(isPresented: $isShowingAddPortalSheet) {
                AddXtreamPortalSheet { portal in
                    onSelectPlaylistAndShowGuide()
                    Task {
                        await channelStore.selectXtreamPortal(portal)
                    }
                }
            }
        }
    }

    private func curatedPackRow(_ pack: CuratedPack) -> some View {
        let isSelected = channelStore.selectedSource == .curatedPack(pack)
        return Button {
            onSelectPlaylistAndShowGuide()
            Task {
                await channelStore.selectCuratedPack(pack)
            }
        } label: {
            HStack(spacing: DesignTokens.Spacing.md) {
                Image(systemName: pack.systemImage)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(
                        isSelected
                            ? DesignTokens.Colors.tallyVermilion
                            : DesignTokens.Colors.secondaryText(colorScheme)
                    )
                    .frame(width: 26)

                VStack(alignment: .leading, spacing: 2) {
                    Text(pack.title)
                        .font(DesignTokens.Typography.body.weight(.semibold))
                        .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                    Text(pack.subtitle)
                        .font(DesignTokens.Typography.label)
                        .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        .lineLimit(1)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(DesignTokens.Colors.tallyVermilion)
                }
            }
            .frame(minHeight: DesignTokens.minimumTapTarget)
        }
        .listRowBackground(DesignTokens.Colors.surface(colorScheme))
    }
}

private enum PlaylistImportMode: String, CaseIterable, Identifiable {
    case url = "M3U URL"
    case rawText = "Paste M3U"
    case localFile = "Import File"

    var id: String { rawValue }
}

private struct AddPlaylistSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var channelStore: ChannelStore

    let onAdded: (CustomPlaylist) -> Void

    @State private var mode: PlaylistImportMode = .url
    @State private var playlistName: String = ""
    @State private var urlString: String = ""
    @State private var rawM3U: String = ""
    @State private var importedFileName: String?
    @State private var importedChannelCount: Int = 0
    @State private var isImportingFile: Bool = false
    @State private var validationError: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Source Type", selection: $mode) {
                        ForEach(PlaylistImportMode.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)

                    TextField("Playlist Name (e.g. Sports Mix)", text: $playlistName)
                        .textInputAutocapitalization(.words)
                } header: {
                    Text("Details")
                }

                if mode == .url {
                    Section {
                        TextField("https://example.com/playlist.m3u8", text: $urlString)
                            .keyboardType(.URL)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    } header: {
                        Text("Remote Playlist Link")
                    } footer: {
                        Text("Supports standard #EXTM3U and .m3u8 playlist URLs over HTTP or HTTPS.")
                    }
                } else if mode == .rawText {
                    Section {
                        TextEditor(text: $rawM3U)
                            .font(.system(size: 13, design: .monospaced))
                            .frame(minHeight: 160)
                    } header: {
                        Text("M3U Contents")
                    } footer: {
                        Text("Paste lines containing #EXTINF headers followed by stream URLs.")
                    }
                } else {
                    Section {
                        Button {
                            isImportingFile = true
                        } label: {
                            Label("Choose .m3u / .m3u8 / .txt File", systemImage: "folder")
                                .frame(maxWidth: .infinity, minHeight: DesignTokens.minimumTapTarget, alignment: .leading)
                        }

                        if let importedFileName {
                            Text("Loaded \(importedFileName) (\(importedChannelCount) channels)")
                                .font(DesignTokens.Typography.label)
                                .foregroundColor(DesignTokens.Colors.liveSignalText(colorScheme))
                        }
                    } header: {
                        Text("Device Playlist File")
                    } footer: {
                        Text("Imports local .m3u, .m3u8, or .txt playlists from Files on your device.")
                    }
                }

                if let validationError {
                    Section {
                        Text(validationError)
                            .font(DesignTokens.Typography.label)
                            .foregroundColor(DesignTokens.Colors.onDanger)
                    }
                    .listRowBackground(DesignTokens.Colors.dangerBackground)
                }

                Section {
                    Button("Save & Open Playlist") {
                        savePlaylist()
                    }
                    .buttonStyle(BroadcastPrimaryButtonStyle())
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
            .background(DesignTokens.Colors.canvas(colorScheme))
            .navigationTitle("Add Custom M3U")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .fileImporter(
                isPresented: $isImportingFile,
                allowedContentTypes: [.item],
                allowsMultipleSelection: false
            ) { result in
                handleImportedFile(result)
            }
        }
    }

    private func handleImportedFile(_ result: Result<[URL], Error>) {
        validationError = nil
        switch result {
        case .failure(let err):
            validationError = "Unable to open selected file: \(err.localizedDescription)"
        case .success(let urls):
            guard let fileURL = urls.first else { return }
            let accessed = fileURL.startAccessingSecurityScopedResource()
            defer {
                if accessed {
                    fileURL.stopAccessingSecurityScopedResource()
                }
            }
            guard let data = try? Data(contentsOf: fileURL),
                  let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) else {
                validationError = "Could not read playlist text from \(fileURL.lastPathComponent)."
                return
            }
            let parsed = M3UParser.parse(text: text, countryCode: nil)
            guard !parsed.isEmpty else {
                validationError = "No valid #EXTINF stream entries were found in \(fileURL.lastPathComponent)."
                return
            }
            rawM3U = text
            importedFileName = fileURL.lastPathComponent
            importedChannelCount = parsed.count
            if playlistName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                playlistName = fileURL.deletingPathExtension().lastPathComponent
            }
        }
    }

    private func savePlaylist() {
        validationError = nil
        let cleanName = playlistName.trimmingCharacters(in: .whitespacesAndNewlines)

        switch mode {
        case .url:
            let trimmedURL = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let url = URL(string: trimmedURL),
                  let scheme = url.scheme?.lowercased(),
                  (scheme == "http" || scheme == "https"),
                  url.host != nil else {
                validationError = "Enter a valid http:// or https:// playlist URL."
                return
            }
            let finalName = cleanName.isEmpty ? (url.host ?? "Custom M3U") : cleanName
            let created = channelStore.addCustomPlaylist(name: finalName, url: url)
            dismiss()
            onAdded(created)

        case .rawText, .localFile:
            let parsed = M3UParser.parse(text: rawM3U, countryCode: nil)
            guard !parsed.isEmpty else {
                validationError = mode == .localFile
                    ? "Choose a valid .m3u, .m3u8, or .txt playlist file first."
                    : "No valid #EXTINF stream entries were found in the pasted text."
                return
            }
            let fallbackTitle = importedFileName ?? "Pasted M3U (\(parsed.count))"
            let finalName = cleanName.isEmpty ? fallbackTitle : cleanName
            let created = channelStore.addInlineCustomPlaylist(name: finalName, rawM3U: rawM3U)
            dismiss()
            onAdded(created)
        }
    }
}

private struct AddXtreamPortalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var channelStore: ChannelStore

    let onAdded: (XtreamPortal) -> Void

    @State private var portalName: String = ""
    @State private var m3uPlusInput: String = ""
    @State private var serverURL: String = ""
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var validationError: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Paste get.php?username=...&password=... URL", text: $m3uPlusInput)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .onChange(of: m3uPlusInput) { newValue in
                            if let parsed = XtreamPortal.parseFromM3UPlusURL(newValue) {
                                serverURL = parsed.baseURL
                                username = parsed.username
                                password = parsed.password
                                validationError = nil
                            }
                        }
                } header: {
                    Text("Quick Auto-Fill (Optional)")
                } footer: {
                    Text("Paste an Xtream M3U Plus link to extract server URL and login automatically.")
                }

                Section {
                    TextField("Portal Name (optional)", text: $portalName)
                        .textInputAutocapitalization(.words)

                    TextField("Server URL (http://host:port)", text: $serverURL)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    TextField("Username", text: $username)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    SecureField("Password", text: $password)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("Xtream Codes Credentials")
                } footer: {
                    Text("LayarTV keeps no built-in private portals. Credentials are stored locally on your device with iOS Data Protection and enable live Now/Next EPG.")
                }

                if let validationError {
                    Section {
                        Text(validationError)
                            .font(DesignTokens.Typography.label)
                            .foregroundColor(DesignTokens.Colors.onDanger)
                    }
                    .listRowBackground(DesignTokens.Colors.dangerBackground)
                }

                Section {
                    Button("Connect & Load Live Channels") {
                        savePortal()
                    }
                    .buttonStyle(BroadcastPrimaryButtonStyle())
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
            .background(DesignTokens.Colors.canvas(colorScheme))
            .navigationTitle("Add Xtream Portal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func savePortal() {
        validationError = nil

        if let extracted = XtreamPortal.parseFromM3UPlusURL(m3uPlusInput),
           serverURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            serverURL = extracted.baseURL
            if username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                username = extracted.username
            }
            if password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                password = extracted.password
            }
        }

        guard let normalizedBase = XtreamPortal.normalizeBaseURL(serverURL) else {
            validationError = "Enter a valid http:// or https:// Xtream server URL."
            return
        }

        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPass = password.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanUser.isEmpty, !cleanPass.isEmpty else {
            validationError = "Enter both your Xtream username and password."
            return
        }

        let cleanName = portalName.trimmingCharacters(in: .whitespacesAndNewlines)
        let hostTitle = URL(string: normalizedBase)?.host ?? "Xtream Portal"
        let created = channelStore.addXtreamPortal(
            XtreamPortal(
                name: cleanName.isEmpty ? hostTitle : cleanName,
                baseURLString: normalizedBase,
                username: cleanUser,
                password: cleanPass
            )
        )
        dismiss()
        onAdded(created)
    }
}
