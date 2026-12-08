---
version: alpha
name: LayarTV Broadcast Monitor
description: Broadcast control-monitor design system for an open-source native iOS IPTV player, pairing Studio Carbon and Daylight Paper surfaces with Broadcast Vermilion live tally signals.
colors:
  primary: "#111315"
  surface-dark: "#1A1E23"
  on-dark: "#F4F3EF"
  muted-dark: "#A0A8B4"
  neutral: "#F5F4F0"
  surface-light: "#FFFFFF"
  on-light: "#141619"
  muted-light: "#4E5562"
  tertiary: "#C93B1E"
  tertiary-pressed: "#A32E16"
  on-tertiary: "#FFFFFF"
  signal-live-dark: "#FF7A59"
  danger-bg: "#3A1614"
  on-danger: "#FFDAD4"
typography:
  h1:
    fontFamily: SF Pro Display
    fontSize: 1.75rem
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.02em"
  h2:
    fontFamily: SF Pro Display
    fontSize: 1.25rem
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "-0.01em"
  title-row:
    fontFamily: SF Pro Text
    fontSize: 1rem
    fontWeight: 600
    lineHeight: 1.3
  body-md:
    fontFamily: SF Pro Text
    fontSize: 0.9375rem
    fontWeight: 400
    lineHeight: 1.45
  label-sm:
    fontFamily: SF Pro Text
    fontSize: 0.75rem
    fontWeight: 600
    lineHeight: 1.2
  index-mono:
    fontFamily: SF Mono
    fontSize: 0.8125rem
    fontWeight: 600
    lineHeight: 1.2
rounded:
  xs: 4px
  sm: 8px
  md: 10px
  lg: 14px
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  xxl: 32px
components:
  button-primary:
    backgroundColor: "{colors.tertiary}"
    textColor: "{colors.on-tertiary}"
    rounded: "{rounded.sm}"
    padding: 12px
  button-primary-active:
    backgroundColor: "{colors.tertiary-pressed}"
    textColor: "{colors.on-tertiary}"
    rounded: "{rounded.sm}"
    padding: 12px
  channel-row-dark:
    backgroundColor: "{colors.surface-dark}"
    textColor: "{colors.on-dark}"
    rounded: "{rounded.md}"
    padding: 12px
  channel-row-meta-dark:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.muted-dark}"
    rounded: "{rounded.xs}"
    padding: 4px
  channel-row-active-dark:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.signal-live-dark}"
    rounded: "{rounded.md}"
    padding: 12px
  channel-row-light:
    backgroundColor: "{colors.surface-light}"
    textColor: "{colors.on-light}"
    rounded: "{rounded.md}"
    padding: 12px
  channel-row-meta-light:
    backgroundColor: "{colors.neutral}"
    textColor: "{colors.muted-light}"
    rounded: "{rounded.xs}"
    padding: 4px
  filter-chip-dark:
    backgroundColor: "{colors.surface-dark}"
    textColor: "{colors.muted-dark}"
    rounded: "{rounded.sm}"
    padding: 8px
  filter-chip-selected:
    backgroundColor: "{colors.tertiary}"
    textColor: "{colors.on-tertiary}"
    rounded: "{rounded.sm}"
    padding: 8px
  error-banner:
    backgroundColor: "{colors.danger-bg}"
    textColor: "{colors.on-danger}"
    rounded: "{rounded.sm}"
    padding: 12px
---

## Overview

Reading this as: native iOS live television client for everyday viewers and cord-cutters, in a broadcast control-monitor visual language, dial ENERGY 2 / RHYTHM 2 / MOTION 1.

LayarTV rejects generic neon-purple gradients and heavy frosted-glass cards in favor of a broadcast master-control monitor aesthetic: crisp dark Studio Carbon surfaces for uninterrupted night viewing, paired with a full Daylight Paper light theme for daytime legibility. Every screen anchors on a single clear focal point: the 16:9 live player monitor stage above an indexed TV-guide list with a 3-digit tabular channel index (`001`, `002`) and a Broadcast Tally Vermilion on-air bar.

Design decisions and their one-line purposes (`antislop` R-31):
- **Palette**: Studio Carbon (`#111315`) keeps video edges neutral like a reference monitor while Broadcast Tally Vermilion (`#C93B1E`) signals live transmission and primary actions with zero rainbow noise.
- **Layout**: A pinned 16:9 monitor deck over an indexed TV-guide row list lets viewers zap channels continuously without losing video playback or reading truncated square-card titles.
- **Typography**: System SF Pro sans-serif keeps channel titles legible across scripts (`feedback_no_serif_fonts`), while SF Mono tabular digits align 3-digit channel indices and auto-skip countdowns without jitter.
- **Spacing**: Tight 8px and 12px guide row rhythm fits scannable channel lists on compact iPhones while preserving 44pt minimum touch targets (`R-03`).
- **Rows over square cards**: Horizontal guide rows display channel logo, full two-line name, feed resolution (`1080p`), category tag, and one-tap favorite button cleanly without text clipping.
- **Icons**: Standard Apple SF Symbols (`tv`, `play.fill`, `forward.end.fill`, `star`, `exclamationmark.triangle`) match native iOS media controls without decorative sparkle or robot glyphs (`R-04`).

## Colors

- **Studio Carbon (`{colors.primary}`, `#111315`)**: Primary dark-mode canvas and monitor housing background.
- **Elevated Slate (`{colors.surface-dark}`, `#1A1E23`)**: Channel row surface, filter bar mat, and sheet containers in dark mode.
- **Warm Chalk (`{colors.on-dark}`, `#F4F3EF`)**: Primary dark-mode foreground text (>15:1 contrast on Studio Carbon).
- **Slate Muted (`{colors.muted-dark}`, `#A0A8B4`)**: Secondary metadata, stream groups, and offline labels on dark surfaces (>6.2:1 contrast).
- **Daylight Paper (`{colors.neutral}`, `#F5F4F0`)**: Warm matte light-mode background that avoids sterile blue-white glare.
- **Paper Card (`{colors.surface-light}`, `#FFFFFF`)**: Crisp light-mode row surface and neutral logo mat.
- **Deep Ink (`{colors.on-light}`, `#141619`)**: Primary light-mode foreground text (>16:1 contrast on Daylight Paper).
- **Graphite Muted (`{colors.muted-light}`, `#4E5562`)**: Secondary light-mode labels and metadata (>6.5:1 contrast).
- **Broadcast Vermilion (`{colors.tertiary}`, `#C93B1E`)**: Sole interaction and active-selection color (5.09:1 contrast with white `{colors.on-tertiary}`).
- **Vermilion Pressed (`{colors.tertiary-pressed}`, `#A32E16`)**: Active/pressed button state (6.95:1 contrast with white `{colors.on-tertiary}`).
- **Signal Live (`{colors.signal-live-dark}`, `#FF7A59`)**: High-contrast live status text on dark surfaces (>6.4:1 contrast).
- **Danger Fill (`{colors.danger-bg}`, `#3A1614`) & Error Ink (`{colors.on-danger}`, `#FFDAD4`)**: Stream recovery banner and broken-channel alerts (>9.5:1 contrast).

## Typography

All headings, navigation chrome, filter labels, and channel names use native SF Pro sans-serif (`SF Pro Display` for display titles, `SF Pro Text` for rows and metadata) with sentence case rather than tracked all-caps eyebrows. Serif fonts are strictly excluded. `SF Mono` with tabular figures (`index-mono`) is reserved solely for 3-digit channel indices (`001`), live auto-skip countdown seconds, and measured stream resolution labels (`1080p`).

## Layout

Base grid uses a 4px unit (`spacing.xs`).
- Compact portrait (iPhone): Top 16:9 Live Player Deck pinned cleanly above the country rail, category chip strip, search field, and indexed channel list, keeping horizontal padding at `16px` (`spacing.lg`) and row vertical rhythm at `12px` (`spacing.md`).
- Regular width (iPad and landscape): Adaptive two-column monitor layout with the Live Player Deck and Zapper controls on the left (48% width) and the scrollable channel guide on the right (52% width).
- Every clickable control meets at least a `44x44pt` touch target (`R-03`).

## Elevation & Depth

LayarTV relies on tonal surface stepping and crisp 1px hairline borders rather than drop shadows or multi-layer frosted glass (`R-10`, `R-12`). Only the live 16:9 video monitor stage uses subtle separation via background contrast (`#000000` inside `#111315` / `#F5F4F0`) and a thin `3px` Broadcast Vermilion tally bar when a stream is active.

## Shapes

Deliberate corner-radius hierarchy replaces uniform pill styling (`R-11`):
- `xs` (`4px`): Inline feed tags (`HD`, `1080p`, `OFFLINE`) and category indicators.
- `sm` (`8px`): Action buttons (`Retry`, `Skip Now`, `All Countries`), logo background mats, and error banners.
- `md` (`10px`): Channel guide rows and filter chips.
- `lg` (`14px`): Live video monitor frame and modal sheets.

## Components

- **`button-primary` & `button-primary-active`**: Only one primary vermilion action appears per recovery overlay or sheet (`Retry`, `Add Playlist`). Secondary actions (`Skip Now`, `Cancel`) use flat bordered surfaces.
- **`channel-row-dark` & `channel-row-light`**: Standard guide row pairing a 3-digit tabular index (`001`), a `44x44pt` neutral-matted channel logo (with a letter monogram fallback when missing), two-line title, category/feed tag, and a `44x44pt` favorite star toggle.
- **`channel-row-active-dark`**: Marks the currently tuned channel with a `3px` left Broadcast Vermilion tally bar and high-contrast `ON AIR` status text.
- **`filter-chip-dark` & `filter-chip-selected`**: Rounded `8px` (`sm`) horizontal country and category chips with accessible active/inactive states that never rely on color alone (paired with bold weight and border contrast).
- **`error-banner`**: Inline stream recovery overlay and list error banner offering immediate `Retry`, `Skip Now` (with live 5s countdown), and `Close` actions.

## Do's and Don'ts

- **Do** declare and reference colors exclusively via tokens (`DesignTokens.swift` mirroring `DESIGN.md`), supporting both dark (`Studio Carbon`) and light (`Daylight Paper`) modes cleanly.
- **Do** enforce `44x44pt` minimum tap areas, VoiceOver labels, and honest loading/empty/error states (`R-27`) on every view.
- **Do** render honest measured video dimensions (`1080p`, `720p`) only after `AVPlayerItem` reports a non-zero `presentationSize`.
- **Don't** use em dashes (`\u2014`) in UI strings, alerts, or documentation (`R-02`).
- **Don't** apply serif fonts, rainbow gradients, neon glows, decorative sparkles, or unverified channel counts (`R-01`, `R-04`, `R-17`).
- **Don't** place non-functional buttons or placeholder settings toggles (`R-26`).
