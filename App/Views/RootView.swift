import SwiftUI

enum MainTab: Hashable {
    case guide
    case saved
    case playlists
    case settings
}

struct RootView: View {
    @EnvironmentObject private var channelStore: ChannelStore
    @EnvironmentObject private var playerManager: LivePlayerManager

    @State private var activeTab: MainTab = .guide

    var body: some View {
        TabView(selection: $activeTab) {
            LiveGuideView()
                .tabItem {
                    Label("Guide", systemImage: "tv")
                }
                .tag(MainTab.guide)

            SavedChannelsView()
                .tabItem {
                    Label("Saved", systemImage: "star")
                }
                .tag(MainTab.saved)

            PlaylistsView {
                activeTab = .guide
            }
            .tabItem {
                Label("Playlists", systemImage: "list.bullet.rectangle")
            }
            .tag(MainTab.playlists)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "slider.horizontal.3")
                }
                .tag(MainTab.settings)
        }
        .tint(DesignTokens.Colors.tallyVermilion)
        .overlay(keyboardShortcutBridge)
        .task {
            playerManager.attachStore(channelStore)
            await channelStore.start()
        }
    }

    /// Hidden hardware keyboard commands for iPad and external keyboards.
    private var keyboardShortcutBridge: some View {
        HStack(spacing: 0) {
            Button("Previous Channel") {
                playerManager.playPrevious()
            }
            .keyboardShortcut(.upArrow, modifiers: [.command])

            Button("Next Channel") {
                playerManager.playNext()
            }
            .keyboardShortcut(.downArrow, modifiers: [.command])

            Button("Play or Pause") {
                playerManager.togglePlayPause()
            }
            .keyboardShortcut("p", modifiers: [.command])
        }
        .frame(width: 0, height: 0)
        .opacity(0.001)
        .accessibilityHidden(true)
    }
}
