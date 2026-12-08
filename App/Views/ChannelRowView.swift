import SwiftUI

struct ChannelLogoView: View {
    @Environment(\.colorScheme) private var colorScheme

    let url: URL?
    let initial: String
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                .fill(DesignTokens.Colors.logoMat(colorScheme))

            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .padding(5)
                    default:
                        monogram
                    }
                }
            } else {
                monogram
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
        )
        .accessibilityHidden(true)
    }

    private var monogram: some View {
        Text(initial)
            .font(.system(size: size * 0.42, weight: .bold, design: .default))
            .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
    }
}

struct ChannelRowView: View {
    @Environment(\.colorScheme) private var colorScheme

    let index: Int
    let channel: Channel
    let isActive: Bool
    let isOffline: Bool
    let isFavorite: Bool
    let onSelect: () -> Void
    let onToggleFavorite: () -> Void

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.md) {
            // Left Broadcast Vermilion tally bar when active
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(isActive ? DesignTokens.Colors.tallyVermilion : Color.clear)
                .frame(width: 3, height: 34)
                .accessibilityHidden(true)

            Button(action: onSelect) {
                HStack(spacing: DesignTokens.Spacing.md) {
                    Text(String(format: "%03d", index + 1))
                        .font(DesignTokens.Typography.indexMono)
                        .monospacedDigit()
                        .foregroundColor(
                            isActive
                                ? DesignTokens.Colors.liveSignalText(colorScheme)
                                : DesignTokens.Colors.secondaryText(colorScheme)
                        )
                        .frame(width: 34, alignment: .leading)

                    ChannelLogoView(url: channel.logoURL, initial: channel.initialLetter, size: 44)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(channel.name)
                            .font(DesignTokens.Typography.rowTitle)
                            .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)

                        HStack(spacing: DesignTokens.Spacing.xs) {
                            if isActive {
                                Text("ON AIR")
                                    .font(DesignTokens.Typography.label)
                                    .foregroundColor(DesignTokens.Colors.onTertiary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(
                                        RoundedRectangle(cornerRadius: DesignTokens.Radius.xs, style: .continuous)
                                            .fill(DesignTokens.Colors.tallyVermilion)
                                    )
                            }

                            Text(channel.category.title)
                                .font(DesignTokens.Typography.label)
                                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))

                            if let badge = channel.resolutionBadgeText {
                                Text(badge)
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .background(
                                        RoundedRectangle(cornerRadius: DesignTokens.Radius.xs, style: .continuous)
                                            .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
                                    )
                            }

                            if isOffline {
                                Text("OFFLINE")
                                    .font(DesignTokens.Typography.label)
                                    .foregroundColor(DesignTokens.Colors.onDanger)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .background(
                                        RoundedRectangle(cornerRadius: DesignTokens.Radius.xs, style: .continuous)
                                            .fill(DesignTokens.Colors.dangerBackground)
                                    )
                            }
                        }
                    }

                    Spacer(minLength: 4)
                }
                .contentShape(Rectangle())
                .frame(minHeight: DesignTokens.minimumTapTarget)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Play \(channel.name), \(channel.category.title)\(isOffline ? ", marked offline" : "")")

            Button(action: onToggleFavorite) {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(
                        isFavorite
                            ? DesignTokens.Colors.liveSignalText(colorScheme)
                            : DesignTokens.Colors.secondaryText(colorScheme)
                    )
                    .frame(width: DesignTokens.minimumTapTarget, height: DesignTokens.minimumTapTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isFavorite ? "Remove \(channel.name) from favorites" : "Add \(channel.name) to favorites")
        }
        .padding(.vertical, DesignTokens.Spacing.sm)
        .padding(.horizontal, DesignTokens.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .fill(DesignTokens.Colors.surface(colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.md, style: .continuous)
                .stroke(
                    isActive ? DesignTokens.Colors.tallyVermilion : DesignTokens.Colors.hairline(colorScheme),
                    lineWidth: isActive ? 1.5 : 1
                )
        )
        .opacity(isOffline && !isActive ? 0.62 : 1.0)
    }
}
