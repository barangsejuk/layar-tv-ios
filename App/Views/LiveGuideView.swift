import SwiftUI

struct LiveGuideView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @EnvironmentObject private var channelStore: ChannelStore
    @EnvironmentObject private var playerManager: LivePlayerManager

    @State private var isShowingCountryPicker = false
    @FocusState private var isSearchFocused: Bool

    private var pinnedCountries: [CountryItem] {
        var codes = CountryCatalog.pinnedCodes
        if let activeCode = channelStore.selectedSource.countryCodeIfAny,
           !codes.contains(activeCode) {
            codes.insert(activeCode, at: 0)
        }
        return codes.map { code in
            CountryItem(
                code: code,
                name: CountryCatalog.name(for: code, apiCountries: channelStore.availableCountries),
                flag: CountryCatalog.flag(for: code)
            )
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if horizontalSizeClass == .regular {
                    regularSplitLayout
                } else {
                    compactPortraitLayout
                }
            }
            .background(DesignTokens.Colors.canvas(colorScheme).ignoresSafeArea())
            .navigationBarHidden(true)
            .sheet(isPresented: $isShowingCountryPicker) {
                CountryPickerSheet()
            }
        }
    }

    private var compactPortraitLayout: some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            guideHeader
                .padding(.horizontal, DesignTokens.Spacing.lg)
                .padding(.top, DesignTokens.Spacing.sm)

            if playerManager.currentChannel != nil {
                LivePlayerDeckView(onTuneFirstChannel: playFirstVisible)
                    .padding(.horizontal, DesignTokens.Spacing.lg)
            }

            countryRail
            categoryRail
            networkPresetRail
            searchBar
                .padding(.horizontal, DesignTokens.Spacing.lg)

            channelListContainer
        }
    }

    private var regularSplitLayout: some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            guideHeader
                .padding(.horizontal, DesignTokens.Spacing.lg)
                .padding(.top, DesignTokens.Spacing.sm)

            HStack(alignment: .top, spacing: DesignTokens.Spacing.lg) {
                VStack(spacing: DesignTokens.Spacing.md) {
                    LivePlayerDeckView(onTuneFirstChannel: playFirstVisible)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: DesignTokens.Spacing.sm) {
                    countryRail
                    categoryRail
                    networkPresetRail
                    searchBar
                    channelListContainer
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)
        }
    }

    private var guideHeader: some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(DesignTokens.Colors.tallyVermilion)
                    .frame(width: 4, height: 22)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 1) {
                    Text("LayarTV")
                        .font(DesignTokens.Typography.headline)
                        .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))

                    Text(sourceSummaryText)
                        .font(DesignTokens.Typography.label)
                        .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        .lineLimit(1)
                }
            }

            Spacer()

            if !channelStore.visibleChannels.isEmpty {
                Text("\(channelStore.visibleChannels.count) channels")
                    .font(DesignTokens.Typography.indexMono)
                    .monospacedDigit()
                    .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
            }

            Button {
                Task {
                    await channelStore.refreshCurrentSource()
                }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                    .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                    .background(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                            .fill(DesignTokens.Colors.surface(colorScheme))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                            .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Refresh channel playlist")
        }
    }

    private var sourceSummaryText: String {
        switch channelStore.selectedSource {
        case .country(let code):
            let flag = CountryCatalog.flag(for: code)
            let name = CountryCatalog.name(for: code, apiCountries: channelStore.availableCountries)
            return "\(flag) \(name)"
        case .curatedPack(let pack):
            return pack.title
        case .worldCategory(_, let title):
            return "Category: \(title)"
        case .custom(let playlist):
            return "Custom: \(playlist.name)"
        case .xtream(let portal):
            return "Xtream: \(portal.name)"
        }
    }

    private var countryRail: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                Button {
                    isShowingCountryPicker = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "globe")
                            .font(.system(size: 13, weight: .semibold))
                        Text("All Countries")
                            .font(DesignTokens.Typography.label)
                    }
                    .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                    .padding(.horizontal, DesignTokens.Spacing.md)
                    .frame(minHeight: DesignTokens.minimumTapTarget)
                    .background(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                            .fill(DesignTokens.Colors.surface(colorScheme))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                            .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Browse all countries")

                regionalQuickPill(pack: .apjFull, label: "APJ Region")
                regionalQuickPill(pack: .apjAsean, label: "ASEAN")

                ForEach(pinnedCountries) { country in
                    let isSelected = channelStore.selectedSource == .country(code: country.code)
                    Button {
                        Task {
                            await channelStore.selectCountry(country.code)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text(country.flag)
                                .font(.system(size: 14))
                            Text(country.name)
                                .font(DesignTokens.Typography.label)
                        }
                        .foregroundColor(
                            isSelected
                                ? DesignTokens.Colors.onTertiary
                                : DesignTokens.Colors.primaryText(colorScheme)
                        )
                        .padding(.horizontal, DesignTokens.Spacing.md)
                        .frame(minHeight: DesignTokens.minimumTapTarget)
                        .background(
                            RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                                .fill(
                                    isSelected
                                        ? DesignTokens.Colors.tallyVermilion
                                        : DesignTokens.Colors.surface(colorScheme)
                                )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                                .stroke(
                                    isSelected
                                        ? DesignTokens.Colors.tallyVermilion
                                        : DesignTokens.Colors.hairline(colorScheme),
                                    lineWidth: 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(country.name) channels")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal, horizontalSizeClass == .regular ? 0 : DesignTokens.Spacing.lg)
        }
    }

    private var categoryRail: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(ChannelCategory.allCases) { category in
                    let isSelected = channelStore.selectedCategory == category
                    Button {
                        channelStore.selectedCategory = category
                        channelStore.recomputeVisibleChannels()
                    } label: {
                        Text(category.title)
                            .font(DesignTokens.Typography.label)
                            .foregroundColor(
                                isSelected
                                    ? DesignTokens.Colors.onTertiary
                                    : DesignTokens.Colors.secondaryText(colorScheme)
                            )
                            .padding(.horizontal, DesignTokens.Spacing.md)
                            .frame(minHeight: 36)
                            .background(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                                    .fill(
                                        isSelected
                                            ? DesignTokens.Colors.tallyVermilion
                                            : DesignTokens.Colors.surface(colorScheme)
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                                    .stroke(
                                        isSelected
                                            ? DesignTokens.Colors.tallyVermilion
                                            : DesignTokens.Colors.hairline(colorScheme),
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                    .frame(minHeight: DesignTokens.minimumTapTarget)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal, horizontalSizeClass == .regular ? 0 : DesignTokens.Spacing.lg)
        }
    }

    private var networkPresetRail: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(NetworkPreset.presets) { preset in
                    let isSelected = channelStore.selectedNetworkPreset == preset
                    Button {
                        channelStore.selectedNetworkPreset = preset
                        channelStore.recomputeVisibleChannels()
                    } label: {
                        Text(preset.title)
                            .font(DesignTokens.Typography.label)
                            .foregroundColor(
                                isSelected
                                    ? DesignTokens.Colors.onTertiary
                                    : DesignTokens.Colors.secondaryText(colorScheme)
                            )
                            .padding(.horizontal, DesignTokens.Spacing.md)
                            .frame(minHeight: 34)
                            .background(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                                    .fill(
                                        isSelected
                                            ? DesignTokens.Colors.tallyVermilion
                                            : DesignTokens.Colors.surface(colorScheme)
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                                    .stroke(
                                        isSelected
                                            ? DesignTokens.Colors.tallyVermilion
                                            : DesignTokens.Colors.hairline(colorScheme),
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                    .frame(minHeight: DesignTokens.minimumTapTarget)
                    .accessibilityLabel("Filter by \(preset.title)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal, horizontalSizeClass == .regular ? 0 : DesignTokens.Spacing.lg)
        }
    }

    private var searchBar: some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                .accessibilityHidden(true)

            TextField("Search channels or groups", text: $channelStore.searchQuery)
                .font(DesignTokens.Typography.body)
                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .focused($isSearchFocused)
                .onChange(of: channelStore.searchQuery) { _ in
                    channelStore.recomputeVisibleChannels()
                }

            if !channelStore.searchQuery.isEmpty {
                Button {
                    channelStore.searchQuery = ""
                    channelStore.recomputeVisibleChannels()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                        .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear channel search")
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
        .frame(minHeight: DesignTokens.minimumTapTarget)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                .fill(DesignTokens.Colors.surface(colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                .stroke(
                    isSearchFocused
                        ? DesignTokens.Colors.tallyVermilion
                        : DesignTokens.Colors.hairline(colorScheme),
                    lineWidth: 1
                )
        )
    }

    @ViewBuilder
    private var channelListContainer: some View {
        switch channelStore.loadState {
        case .idle, .loading:
            StateMessageView(
                symbol: "antenna.radiowaves.left.and.right",
                title: "Loading Channel Guide",
                message: "Fetching live M3U directory for \(channelStore.selectedSource.displayTitle).",
                isLoading: true
            )

        case .failed(let errorMessage):
            StateMessageView(
                symbol: "wifi.exclamationmark",
                title: "Could Not Load Channels",
                message: errorMessage,
                actionTitle: "Retry"
            ) {
                Task {
                    await channelStore.refreshCurrentSource()
                }
            }

        case .loaded:
            if channelStore.visibleChannels.isEmpty {
                if channelStore.selectedCategory != .all || channelStore.selectedNetworkPreset != .all || !channelStore.searchQuery.isEmpty || channelStore.hideOfflineStreams {
                    StateMessageView(
                        symbol: "line.3.horizontal.decrease.circle",
                        title: "No Matching Channels",
                        message: "No channels match your active category, network preset, search query, or offline filter.",
                        actionTitle: "Reset Filters"
                    ) {
                        channelStore.selectedCategory = .all
                        channelStore.selectedNetworkPreset = .all
                        channelStore.searchQuery = ""
                        channelStore.hideOfflineStreams = false
                        channelStore.recomputeVisibleChannels()
                    }
                } else {
                    StateMessageView(
                        symbol: "tv.slash",
                        title: "No Channels Found",
                        message: "This playlist returned no playable streams right now.",
                        actionTitle: "Refresh"
                    ) {
                        Task {
                            await channelStore.refreshCurrentSource()
                        }
                    }
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: DesignTokens.Spacing.sm) {
                        ForEach(Array(channelStore.visibleChannels.enumerated()), id: \.element.id) { idx, channel in
                            ChannelRowView(
                                index: idx,
                                channel: channel,
                                isActive: playerManager.currentChannel?.id == channel.id,
                                isOffline: channelStore.isChannelMarkedOffline(channel),
                                isFavorite: channelStore.isFavorite(channel),
                                onSelect: {
                                    playerManager.play(channel, in: channelStore.visibleChannels)
                                },
                                onToggleFavorite: {
                                    channelStore.toggleFavorite(channel)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, horizontalSizeClass == .regular ? 0 : DesignTokens.Spacing.lg)
                    .padding(.bottom, DesignTokens.Spacing.xl)
                }
                .refreshable {
                    await channelStore.refreshCurrentSource()
                }
            }
        }
    }

    private func regionalQuickPill(pack: CuratedPack, label: String) -> some View {
        let isSelected = channelStore.selectedSource == .curatedPack(pack)
        return Button {
            Task {
                await channelStore.selectCuratedPack(pack)
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: pack.systemImage)
                    .font(.system(size: 13, weight: .semibold))
                Text(label)
                    .font(DesignTokens.Typography.label)
            }
            .foregroundColor(
                isSelected
                    ? DesignTokens.Colors.onTertiary
                    : DesignTokens.Colors.primaryText(colorScheme)
            )
            .padding(.horizontal, DesignTokens.Spacing.md)
            .frame(minHeight: DesignTokens.minimumTapTarget)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(
                        isSelected
                            ? DesignTokens.Colors.tallyVermilion
                            : DesignTokens.Colors.surface(colorScheme)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .stroke(
                        isSelected
                            ? DesignTokens.Colors.tallyVermilion
                            : DesignTokens.Colors.hairline(colorScheme),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(label) live channels")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func playFirstVisible() {
        guard let first = channelStore.visibleChannels.first else { return }
        playerManager.play(first, in: channelStore.visibleChannels)
    }
}
