import AVFoundation
import AVKit
import Combine
import Foundation
import MediaPlayer

enum StreamPlaybackState: Equatable {
    case idle
    case loading
    case playing
    case failed(String)
}

@MainActor
final class LivePlayerManager: ObservableObject {
    @Published private(set) var currentChannel: Channel?
    @Published private(set) var currentQueue: [Channel] = []
    @Published private(set) var playbackState: StreamPlaybackState = .idle
    @Published private(set) var measuredResolution: String?
    @Published private(set) var autoSkipRemaining: Int?
    @Published private(set) var isPaused: Bool = false
    @Published private(set) var currentEPG: XtreamShortEPG?

    let player = AVPlayer()

    private weak var channelStore: ChannelStore?
    private var playSessionID: Int = 0
    private var consecutiveAutoSkips: Int = 0
    private let maxConsecutiveAutoSkips: Int = 8
    private var activeSessionUsedFallback: Bool = false

    private var statusObservation: NSKeyValueObservation?
    private var timeControlObservation: NSKeyValueObservation?
    private var sizeObservation: NSKeyValueObservation?
    private var failedObserver: NSObjectProtocol?
    private var timeoutTask: Task<Void, Never>?
    private var autoSkipTask: Task<Void, Never>?
    private var epgTask: Task<Void, Never>?

    init() {
        configureAudioSession()
        configureRemoteCommands()
        player.allowsExternalPlayback = true
        player.automaticallyWaitsToMinimizeStalling = true
    }

    func attachStore(_ store: ChannelStore) {
        self.channelStore = store
    }

    func play(_ channel: Channel, in queue: [Channel]) {
        consecutiveAutoSkips = 0
        startPlayback(channel, queue: queue)
    }

    func retry() {
        guard let channel = currentChannel else { return }
        consecutiveAutoSkips = 0
        startPlayback(channel, queue: currentQueue)
    }

    func skipNow() {
        cancelTimers()
        playNextInternal(fromAutoSkip: false)
    }

    func playNext() {
        consecutiveAutoSkips = 0
        playNextInternal(fromAutoSkip: false)
    }

    func playPrevious() {
        consecutiveAutoSkips = 0
        guard !currentQueue.isEmpty else { return }
        guard let active = currentChannel,
              let currentIdx = currentQueue.firstIndex(where: { $0.id == active.id }) else {
            if let first = currentQueue.first {
                startPlayback(first, queue: currentQueue)
            }
            return
        }
        let prevIdx = currentIdx == 0 ? currentQueue.count - 1 : currentIdx - 1
        startPlayback(currentQueue[prevIdx], queue: currentQueue)
    }

    func togglePlayPause() {
        guard currentChannel != nil else { return }
        if player.timeControlStatus == .paused {
            player.play()
            isPaused = false
        } else {
            player.pause()
            isPaused = true
        }
    }

    func stop() {
        playSessionID += 1
        cancelTimers()
        teardownObservers()
        player.replaceCurrentItem(with: nil)
        currentChannel = nil
        measuredResolution = nil
        currentEPG = nil
        playbackState = .idle
        isPaused = false
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    // MARK: - Core Playback Engine

    private func startPlayback(_ channel: Channel, queue: [Channel]) {
        playSessionID += 1
        let session = playSessionID

        cancelTimers()
        teardownObservers()

        currentChannel = channel
        currentQueue = queue.isEmpty ? [channel] : queue
        measuredResolution = nil
        currentEPG = nil
        activeSessionUsedFallback = false
        isPaused = false
        channelStore?.recordWatched(channel)
        updateNowPlaying(for: channel)

        if channel.isMPEGDASH {
            handleStreamFailure(
                message: "MPEG-DASH (.mpd) streams are not supported by native iOS video.",
                markBroken: true,
                session: session
            )
            return
        }

        if let portalID = channel.xtreamPortalID,
           let streamID = channel.xtreamStreamID,
           let portal = channelStore?.portal(for: portalID) {
            epgTask = Task { [weak self] in
                let epg = await XtreamService.shared.fetchShortEPG(for: portal, streamID: streamID)
                guard !Task.isCancelled, let self, self.playSessionID == session else { return }
                self.currentEPG = epg
            }
        }

        loadAsset(url: channel.streamURL, channel: channel, session: session)
    }

    private func loadAsset(url: URL, channel: Channel, session: Int) {
        teardownObservers()
        timeoutTask?.cancel()
        playbackState = .loading

        var headers: [String: String] = [
            "User-Agent": channel.httpUserAgent ?? "LayarTV/1.1 (iOS; AVFoundation)"
        ]
        if let referrer = channel.httpReferrer {
            headers["Referer"] = referrer
        }

        let asset = AVURLAsset(
            url: url,
            options: ["AVURLAssetHTTPHeaderFieldsKey": headers]
        )
        let item = AVPlayerItem(asset: asset)
        item.preferredForwardBufferDuration = 6

        observePlayerItem(item, channel: channel, session: session)
        player.replaceCurrentItem(with: item)
        player.play()

        startConnectionTimeout(session: session)
    }

    private func observePlayerItem(_ item: AVPlayerItem, channel: Channel, session: Int) {
        statusObservation = item.observe(\.status, options: [.new]) { [weak self] observedItem, _ in
            Task { @MainActor [weak self] in
                guard let self, self.playSessionID == session else { return }
                switch observedItem.status {
                case .readyToPlay:
                    self.timeoutTask?.cancel()
                    self.autoSkipTask?.cancel()
                    self.autoSkipRemaining = nil
                    self.consecutiveAutoSkips = 0
                    self.playbackState = .playing
                    self.channelStore?.clearStreamBroken(channel.streamURL)
                case .failed:
                    let reason = observedItem.error?.localizedDescription ?? "Stream could not connect."
                    self.handleStreamFailure(message: reason, markBroken: true, session: session)
                case .unknown:
                    break
                @unknown default:
                    break
                }
            }
        }

        timeControlObservation = player.observe(\.timeControlStatus, options: [.new]) { [weak self] observedPlayer, _ in
            Task { @MainActor [weak self] in
                guard let self, self.playSessionID == session else { return }
                if observedPlayer.timeControlStatus == .playing {
                    self.timeoutTask?.cancel()
                    self.autoSkipTask?.cancel()
                    self.autoSkipRemaining = nil
                    self.consecutiveAutoSkips = 0
                    self.playbackState = .playing
                    self.isPaused = false
                } else if observedPlayer.timeControlStatus == .paused {
                    self.isPaused = true
                }
            }
        }

        sizeObservation = item.observe(\.presentationSize, options: [.new]) { [weak self] observedItem, _ in
            Task { @MainActor [weak self] in
                guard let self, self.playSessionID == session else { return }
                let h = Int(observedItem.presentationSize.height.rounded())
                if h > 0 {
                    self.measuredResolution = "\(h)p"
                }
            }
        }

        failedObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemFailedToPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor [weak self] in
                guard let self, self.playSessionID == session else { return }
                let err = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? NSError
                self.handleStreamFailure(
                    message: err?.localizedDescription ?? "Stream interrupted.",
                    markBroken: true,
                    session: session
                )
            }
        }
    }

    private func startConnectionTimeout(session: Int) {
        timeoutTask?.cancel()
        timeoutTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 14_000_000_000)
            guard !Task.isCancelled, let self, self.playSessionID == session else { return }
            if case .loading = self.playbackState {
                self.handleStreamFailure(
                    message: "Stream timed out while connecting.",
                    markBroken: true,
                    session: session
                )
            }
        }
    }

    private func handleStreamFailure(message: String, markBroken: Bool, session: Int) {
        guard playSessionID == session else { return }
        timeoutTask?.cancel()

        if !activeSessionUsedFallback,
           let channel = currentChannel,
           let fallback = channel.fallbackStreamURL,
           fallback != channel.streamURL {
            activeSessionUsedFallback = true
            loadAsset(url: fallback, channel: channel, session: session)
            return
        }

        if markBroken, let channel = currentChannel {
            channelStore?.markStreamBroken(channel.streamURL)
        }

        playbackState = .failed(message)
        startAutoSkipIfEnabled(session: session)
    }

    private func startAutoSkipIfEnabled(session: Int) {
        autoSkipTask?.cancel()
        autoSkipRemaining = nil

        guard let store = channelStore,
              store.autoSkipEnabled,
              currentQueue.count > 1,
              consecutiveAutoSkips < maxConsecutiveAutoSkips else {
            return
        }

        let delay = max(1, store.autoSkipDelay)
        autoSkipRemaining = delay

        autoSkipTask = Task { [weak self] in
            var remaining = delay
            while remaining > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard !Task.isCancelled, let self, self.playSessionID == session else { return }
                remaining -= 1
                self.autoSkipRemaining = remaining
            }
            guard !Task.isCancelled, let self, self.playSessionID == session else { return }
            self.autoSkipRemaining = nil
            self.playNextInternal(fromAutoSkip: true)
        }
    }

    private func playNextInternal(fromAutoSkip: Bool) {
        guard !currentQueue.isEmpty else { return }
        if fromAutoSkip {
            consecutiveAutoSkips += 1
        }
        guard let active = currentChannel,
              let currentIdx = currentQueue.firstIndex(where: { $0.id == active.id }) else {
            if let first = currentQueue.first {
                startPlayback(first, queue: currentQueue)
            }
            return
        }
        let nextIdx = (currentIdx + 1) % currentQueue.count
        startPlayback(currentQueue[nextIdx], queue: currentQueue)
    }

    private func cancelTimers() {
        timeoutTask?.cancel()
        timeoutTask = nil
        autoSkipTask?.cancel()
        autoSkipTask = nil
        autoSkipRemaining = nil
        epgTask?.cancel()
        epgTask = nil
    }

    private func teardownObservers() {
        statusObservation?.invalidate()
        statusObservation = nil
        timeControlObservation?.invalidate()
        timeControlObservation = nil
        sizeObservation?.invalidate()
        sizeObservation = nil
        if let failedObserver {
            NotificationCenter.default.removeObserver(failedObserver)
            self.failedObserver = nil
        }
    }

    // MARK: - System Media & Background Audio

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .moviePlayback)
        try? session.setActive(true)
    }

    private func updateNowPlaying(for channel: Channel) {
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: channel.name,
            MPMediaItemPropertyArtist: channel.category.title,
            MPNowPlayingInfoPropertyIsLiveStream: true
        ]
        if let country = channel.countryCode {
            info[MPMediaItemPropertyAlbumTitle] = CountryCatalog.name(for: country)
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    private func configureRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.player.play()
                self?.isPaused = false
            }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.player.pause()
                self?.isPaused = true
            }
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.playNext()
            }
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.playPrevious()
            }
            return .success
        }
    }
}
