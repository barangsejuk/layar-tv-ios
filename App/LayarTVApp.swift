import SwiftUI

@main
struct LayarTVApp: App {
    @StateObject private var channelStore = ChannelStore()
    @StateObject private var playerManager = LivePlayerManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(channelStore)
                .environmentObject(playerManager)
                .preferredColorScheme(channelStore.appearancePreference.colorScheme)
        }
    }
}
