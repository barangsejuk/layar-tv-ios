import SwiftUI

/// Broadcast Monitor design system tokens synchronized with DESIGN.md.
enum DesignTokens {
    enum Colors {
        // Core fixed tokens from DESIGN.md
        static let studioCarbon = Color(hex: 0x111315)
        static let surfaceDark = Color(hex: 0x1A1E23)
        static let onDark = Color(hex: 0xF4F3EF)
        static let mutedDark = Color(hex: 0xA0A8B4)

        static let daylightPaper = Color(hex: 0xF5F4F0)
        static let surfaceLight = Color(hex: 0xFFFFFF)
        static let onLight = Color(hex: 0x141619)
        static let mutedLight = Color(hex: 0x4E5562)

        static let tallyVermilion = Color(hex: 0xC93B1E)
        static let tallyVermilionPressed = Color(hex: 0xA32E16)
        static let onTertiary = Color(hex: 0xFFFFFF)

        static let signalLiveDark = Color(hex: 0xFF7A59)
        static let dangerBackground = Color(hex: 0x3A1614)
        static let onDanger = Color(hex: 0xFFDAD4)

        // Structural hairlines & logo mats derived from the core palette
        static let hairlineDark = Color(hex: 0x2B3038)
        static let hairlineLight = Color(hex: 0xDCDAD3)
        static let logoMatDark = Color(hex: 0x22272E)
        static let logoMatLight = Color(hex: 0xECEAE3)
        static let videoBlack = Color(hex: 0x000000)

        static func canvas(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? studioCarbon : daylightPaper
        }

        static func surface(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? surfaceDark : surfaceLight
        }

        static func elevatedSurface(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? logoMatDark : logoMatLight
        }

        static func primaryText(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? onDark : onLight
        }

        static func secondaryText(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? mutedDark : mutedLight
        }

        static func hairline(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? hairlineDark : hairlineLight
        }

        static func liveSignalText(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? signalLiveDark : tallyVermilionPressed
        }

        static func logoMat(_ scheme: ColorScheme) -> Color {
            scheme == .dark ? logoMatDark : logoMatLight
        }
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 10
        static let lg: CGFloat = 14
    }

    enum Typography {
        static let displayLarge = Font.system(size: 26, weight: .bold, design: .default)
        static let headline = Font.system(size: 20, weight: .semibold, design: .default)
        static let rowTitle = Font.system(size: 16, weight: .semibold, design: .default)
        static let body = Font.system(size: 15, weight: .regular, design: .default)
        static let label = Font.system(size: 12, weight: .semibold, design: .default)
        static let indexMono = Font.system(size: 13, weight: .semibold, design: .monospaced)
        static let countdownMono = Font.system(size: 14, weight: .semibold, design: .monospaced)
    }

    static let minimumTapTarget: CGFloat = 44
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

/// Primary vermilion CTA style matching `button-primary` in DESIGN.md.
struct BroadcastPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignTokens.Typography.body.weight(.semibold))
            .foregroundColor(DesignTokens.Colors.onTertiary)
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .frame(minHeight: DesignTokens.minimumTapTarget)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(
                        configuration.isPressed
                            ? DesignTokens.Colors.tallyVermilionPressed
                            : DesignTokens.Colors.tallyVermilion
                    )
            )
    }
}

/// Secondary bordered surface button style for non-primary actions.
struct BroadcastSecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignTokens.Typography.body.weight(.semibold))
            .foregroundColor(DesignTokens.Colors.primaryText(colorScheme))
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .frame(minHeight: DesignTokens.minimumTapTarget)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .fill(DesignTokens.Colors.surface(colorScheme))
                    .opacity(configuration.isPressed ? 0.75 : 1.0)
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm, style: .continuous)
                    .stroke(DesignTokens.Colors.hairline(colorScheme), lineWidth: 1)
            )
    }
}
