import AVKit
import SwiftUI

struct AVPlayerControllerView: UIViewControllerRepresentable {
    let player: AVPlayer

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.showsPlaybackControls = true
        controller.allowsPictureInPicturePlayback = true
        controller.canStartPictureInPictureAutomaticallyFromInline = true
        controller.videoGravity = .resizeAspect
        controller.updatesNowPlayingInfoCenter = false
        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        if uiViewController.player !== player {
            uiViewController.player = player
        }
    }
}

struct LivePlayerDeckView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var channelStore: ChannelStore
    @EnvironmentObject private var playerManager: LivePlayerManager

    let onTuneFirstChannel: (() -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Rectangle()
                    .fill(DesignTokens.Colors.videoBlack)

                if let activeChannel = playerManager.currentChannel {
                    AVPlayerControllerView(player: playerManager.player)

                    if case .loading = playerManager.playbackState {
                        loadingOverlay(for: activeChannel)
                    } else if case .failed(let message) = playerManager.playbackState {
                        failureOverlay(message: message)
                    }
                } else {
                    idleStage
                }
            }
            .aspectRatio(16 / 9, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.lg, style: .continuous)
                    .stroke(
                        playerManager.currentChannel != nil
                            ? DesignTokens.Colors.tallyVermilion.opacity(0.65)
                            : DesignTokens.Colors.hairline(colorScheme),
                        lineWidth: 1
                    )
            )

            if let activeChannel = playerManager.currentChannel {
                controlBar(for: activeChannel)
                    .padding(.top, DesignTokens.Spacing.sm)
            }
        }
    }

    private var idleStage: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            Image(systemName: "tv")
                .font(.system(size: 30, weight: .semibold))
                .foregroundColor(DesignTokens.Colors.mutedDark)
                .accessibilityHidden(true)

            Text("Monitor Standby")
                .font(DesignTokens.Typography.headline)
                .foregroundColor(DesignTokens.Colors.onDark)

            Text("Select any channel from the guide to start live playback.")
                .font(DesignTokens.Typography.body)
                .foregroundColor(DesignTokens.Colors.mutedDark)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DesignTokens.Spacing.lg)

            if let onTuneFirstChannel, !channelStore.visibleChannels.isEmpty {
                Button("Play First Channel", action: onTuneFirstChannel)
                    .buttonStyle(BroadcastPrimaryButtonStyle())
            }
        }
        .padding(DesignTokens.Spacing.md)
    }

    private func loadingOverlay(for channel: Channel) -> some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            ProgressView()
                .controlSize(.large)
                .tint(DesignTokens.Colors.onDark)

            Text("Connecting to \(channel.name)")
                .font(DesignTokens.Typography.body.weight(.semibold))
                .foregroundColor(DesignTokens.Colors.onDark)
                .lineLimit(1)
        }
        .padding(DesignTokens.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignTokens.Colors.videoBlack.opacity(0.65))
        .allowsHitTesting(false)
    }

    private func failureOverlay(message: String) -> some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(DesignTokens.Colors.onDanger)
                .accessibilityHidden(true)

            Text("Stream Unavailable")
                .font(DesignTokens.Typography.rowTitle)
                .foregroundColor(DesignTokens.Colors.onDark)

            Text(message)
                .font(DesignTokens.Typography.label)
                .foregroundColor(DesignTokens.Colors.mutedDark)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .padding(.horizontal, DesignTokens.Spacing.md)

            if let remaining = playerManager.autoSkipRemaining, remaining > 0 {
                Text("Skipping to next channel in \(remaining)s")
                    .font(DesignTokens.Typography.countdownMono)
                    .monospacedDigit()
                    .foregroundColor(DesignTokens.Colors.signalLiveDark)
            }

            HStack(spacing: DesignTokens.Spacing.sm) {
                Button("Retry") {
                    playerManager.retry()
                }
                .buttonStyle(BroadcastPrimaryButtonStyle())

                if playerManager.currentQueue.count > 1 {
                    Button("Skip Now") {
                        playerManager.skipNow()
                    }
                    .buttonStyle(BroadcastSecondaryButtonStyle())
                }
            }
            .padding(.top, DesignTokens.Spacing.xs)
        }
        .padding(DesignTokens.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignTokens.Colors.studioCarbon.opacity(0.92))
    }

    private func controlBar(for channel: Channel) -> some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            ChannelLogoView(url: channel.logoURL, initial: channel.initialLetter, size: 38)

            VStack(alignment: .leading, spacing: 2) {
                Text(channel.name)
                    .font(DesignTokens.Typography.rowTitle)
                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                    .lineLimit(1)

                HStack(spacing: DesignTokens.Spacing.xs) {
                    statusTag

                    if let resolution = playerManager.measuredResolution {
                        Text(resolution)
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                    }

                    Text(channel.category.title)
                        .font(DesignTokens.Typography.label)
                        .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                }

                if let epg = playerManager.currentEPG {
                    let epgText = epg.nextTitle.map { "NOW: \(epg.nowTitle)  |  NEXT: \($0)" } ?? "NOW: \(epg.nowTitle)"
                    Text(epgText)
                        .font(DesignTokens.Typography.label)
                        .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            HStack(spacing: 2) {
                Button {
                    playerManager.playPrevious()
                } label: {
                    Image(systemName: "backward.end.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                        .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Previous channel")

                Button {
                    playerManager.playNext()
                } label: {
                    Image(systemName: "forward.end.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                        .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Next channel")

                Button {
                    channelStore.toggleFavorite(channel)
                } label: {
                    let fav = channelStore.isFavorite(channel)
                    Image(systemName: fav ? "star.fill" : "star")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(
                            fav
                                ? DesignTokens.Colors.liveSignalText(colorScheme)
                                : DesignTokens.Colors.secondaryText(colorScheme)
                        )
                        .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(channelStore.isFavorite(channel) ? "Unfavorite current channel" : "Favorite current channel")

                Button {
                    playerManager.stop()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Stop player")
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
        .padding(.vertical, DesignTokens.Spacing.xs)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .fill(DesignTokens.Colors.surface(colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var statusTag: some View {
        switch playerManager.playbackState {
        case .playing:
            Text("LIVE")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(DesignTokens.Colors.onTertiary)
                .padding(.horizontal, 5)
                .padding(.vertical, 1)
                .background(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.xs, style: .continuous)
                        .fill(DesignTokens.Colors.tallyVermilion)
                )
        case .loading:
            Text("TUNING")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
        case .failed:
            Text("OFFLINE")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(DesignTokens.Colors.onDanger)
                .padding(.horizontal, 5)
                .padding(.vertical, 1)
                .background(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.xs, style: .continuous)
                        .fill(DesignTokens.Colors.dangerBackground)
                )
        case .idle:
            EmptyView()
        }
    }
}
