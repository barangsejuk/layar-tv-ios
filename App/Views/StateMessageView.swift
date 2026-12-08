import SwiftUI

struct StateMessageView: View {
    @Environment(\.colorScheme) private var colorScheme

    let symbol: String
    let title: String
    let message: String
    let isLoading: Bool
    let actionTitle: String?
    let action: (() -> Void)?

    init(
        symbol: String,
        title: String,
        message: String,
        isLoading: Bool = false,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.symbol = symbol
        self.title = title
        self.message = message
        self.isLoading = isLoading
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            if isLoading {
                ProgressView()
                    .controlSize(.large)
                    .tint(DesignTokens.Colors.tallyVermilion)
            } else {
                Image(systemName: symbol)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                    .accessibilityHidden(true)
            }

            Text(title)
                .font(DesignTokens.Typography.headline)
                .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
                .multilineTextAlignment(.center)

            Text(message)
                .font(DesignTokens.Typography.body)
                .foregroundColor(DesignTokens.Colors.secondaryText(colorScheme))
                .multilineTextAlignment(.center)
                .frame(maxWidth: 320)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(BroadcastPrimaryButtonStyle())
                    .padding(.top, DesignTokens.Spacing.xs)
            }
        }
        .padding(DesignTokens.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
