import SwiftUI

struct SettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var channelStore: ChannelStore

    @State private var maintenanceNote: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Auto-skip broken streams", isOn: $channelStore.autoSkipEnabled)

                    if channelStore.autoSkipEnabled {
                        Picker("Skip delay", selection: $channelStore.autoSkipDelay) {
                            Text("3 seconds").tag(3)
                            Text("5 seconds").tag(5)
                            Text("10 seconds").tag(10)
                        }
                    }

                    Toggle("Hide offline channels", isOn: $channelStore.hideOfflineStreams)
                } header: {
                    Text("Playback")
                } footer: {
                    Text("Streams that time out or fail are marked offline for 24 hours and sorted below healthy channels.")
                }

                Section {
                    Toggle("Filter NSFW & DMCA channels", isOn: $channelStore.filterRestrictedStreams)
                } header: {
                    Text("Safety Filter")
                } footer: {
                    Text("Uses the public iptv-org blocklist to exclude restricted or adult channels.")
                }

                Section {
                    Picker("Theme", selection: $channelStore.appearancePreference) {
                        ForEach(AppearancePreference.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                } header: {
                    Text("Appearance")
                }

                Section {
                    Button("Reset Offline Channel Marks") {
                        channelStore.resetAllOfflineMarks()
                        maintenanceNote = "Cleared all local offline channel marks."
                    }

                    Button("Clear Cached Playlists") {
                        channelStore.clearPlaylistCache()
                        maintenanceNote = "Cleared cached country and category playlists."
                    }

                    Button("Refresh Directory & Logos") {
                        maintenanceNote = "Refreshing channel directory and logos..."
                        Task {
                            _ = await IPTVOrgAPIService.shared.refreshSnapshot(force: true)
                            await channelStore.refreshCurrentSource()
                            maintenanceNote = "Directory metadata and current playlist refreshed."
                        }
                    }

                    if let maintenanceNote {
                        Text(maintenanceNote)
                            .font(DesignTokens.Typography.label)
                            .foregroundColor(DesignTokens.Colors.liveSignalText(colorScheme))
                    }
                } header: {
                    Text("Storage & Directory")
                }

                Section {
                    Link(destination: URL(string: "https://github.com/barangsejuk/layar-tv-ios")!) {
                        HStack {
                            Text("LayarTV Source (MIT)")
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        }
                    }

                    Link(destination: URL(string: "https://github.com/iptv-org/iptv")!) {
                        HStack {
                            Text("Stream Index: iptv-org/iptv")
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        }
                    }

                    Link(destination: URL(string: "https://github.com/Free-TV/IPTV")!) {
                        HStack {
                            Text("Curated Feeds: Free-TV/IPTV")
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        }
                    }

                    Link(destination: URL(string: "https://github.com/wadekarg/Gazibo-TV")!) {
                        HStack {
                            Text("Inspired by Gazibo-TV")
                                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        }
                    }
                } header: {
                    Text("Open Source & Acknowledgements")
                } footer: {
                    Text("LayarTV is an open-source media player interface only. It hosts, stores, or operates no video streams.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(DesignTokens.Colors.canvas(colorScheme).ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
