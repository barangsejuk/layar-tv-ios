import SwiftUI

struct PlaylistsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var channelStore: ChannelStore

    let onSelectPlaylistAndShowGuide: () -> Void

    @State private var isShowingAddSheet = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if channelStore.customPlaylists.isEmpty {
                        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                            Text("No custom M3U playlists yet")
                                .font(DesignTokens.Typography.body.weight(.semibold))
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Text("Import any M3U or M3U8 link or paste playlist text using the Add button above.")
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
                    Text("Includes curated Free-TV/IPTV feeds and ad-supported Samsung TV Plus, Pluto TV, Plex, and Roku live streams.")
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
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isShowingAddSheet = true
                    } label: {
                        Label("Add M3U", systemImage: "plus")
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
                } else {
                    Section {
                        TextEditor(text: $rawM3U)
                            .font(.system(size: 13, design: .monospaced))
                            .frame(minHeight: 160)
                    } header: {
                        Text("M3U Contents")
                    } footer: {
                        Text("Paste lines containing #EXTINF headers followed by stream URLs.")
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

        case .rawText:
            let parsed = M3UParser.parse(text: rawM3U, countryCode: nil)
            guard !parsed.isEmpty else {
                validationError = "No valid #EXTINF stream entries were found in the pasted text."
                return
            }
            let finalName = cleanName.isEmpty ? "Pasted M3U (\(parsed.count))" : cleanName
            let created = channelStore.addInlineCustomPlaylist(name: finalName, rawM3U: rawM3U)
            dismiss()
            onAdded(created)
        }
    }
}
