import SwiftUI

private enum SavedSegment: String, CaseIterable, Identifiable {
    case favorites = "Favorites"
    case recents = "Recent"

    var id: String { rawValue }
}

struct SavedChannelsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var channelStore: ChannelStore
    @EnvironmentObject private var playerManager: LivePlayerManager

    @State private var selectedSegment: SavedSegment = .favorites

    private var displayedChannels: [Channel] {
        switch selectedSegment {
        case .favorites: return channelStore.favorites
        case .recents: return channelStore.recentlyWatched
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: DesignTokens.Spacing.md) {
                Picker("Saved View", selection: $selectedSegment) {
                    ForEach(SavedSegment.allCases) { segment in
                        Text(segment.rawValue).tag(segment)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, DesignTokens.Spacing.lg)
                .padding(.top, DesignTokens.Spacing.sm)

                if playerManager.currentChannel != nil {
                    LivePlayerDeckView(onTuneFirstChannel: nil)
                        .padding(.horizontal, DesignTokens.Spacing.lg)
                }

                if displayedChannels.isEmpty {
                    emptyView
                } else {
                    ScrollView {
                        LazyVStack(spacing: DesignTokens.Spacing.sm) {
                            ForEach(Array(displayedChannels.enumerated()), id: \.element.id) { idx, channel in
                                ChannelRowView(
                                    index: idx,
                                    channel: channel,
                                    isActive: playerManager.currentChannel?.id == channel.id,
                                    isOffline: channelStore.isChannelMarkedOffline(channel),
                                    isFavorite: channelStore.isFavorite(channel),
                                    onSelect: {
                                        playerManager.play(channel, in: displayedChannels)
                                    },
                                    onToggleFavorite: {
                                        channelStore.toggleFavorite(channel)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, DesignTokens.Spacing.lg)
                        .padding(.bottom, DesignTokens.Spacing.xl)
                    }
                }
            }
            .background(DesignTokens.Colors.canvas(colorScheme).ignoresSafeArea())
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if selectedSegment == .recents && !channelStore.recentlyWatched.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear") {
                            channelStore.clearRecentlyWatched()
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var emptyView: some View {
        switch selectedSegment {
        case .favorites:
            StateMessageView(
                symbol: "star",
                title: "No Favorite Channels",
                message: "Tap the star button on any channel in the Guide to pin it here for quick tuning."
            )
        case .recents:
            StateMessageView(
                symbol: "clock",
                title: "No Watch History Yet",
                message: "Channels you tune into will appear here for fast switching."
            )
        }
    }
}
