//
//  ClassPalette.swift
//  Princeton2000
//
//  The class's colours, read from the design system's "Princeton 2000" theme at build time, as hex strings.
//  This file imports DesignTokens and not Ignite on purpose: both have a `Theme`, and the rest of the site only needs the strings.
//  No colour is written out anywhere else in Sources (a test fails on a literal); change a colour in the theme, not here.
//

import DesignTokens

enum ClassPalette {
    private static let theme = Theme.princeton2000

    /// The brand orange (the logo's), in light and in dark.
    static let accentLight = theme.palette.accent.light.hex
    static let accentDark = theme.palette.accent.dark?.hex ?? theme.palette.accent.light.hex

    /// The site's hover orange, light and dark.
    static let accentHoverLight = theme.palette.extras["accentHover"]?.light.hex ?? accentLight
    static let accentHoverDark = theme.palette.extras["accentHover"]?.dark?.hex ?? accentDark

    /// The near-black (`secondary`), light and dark.
    static let secondaryLight = theme.palette.extras["secondary"]?.light.hex ?? theme.palette.ink.light.hex
    static let secondaryDark = theme.palette.extras["secondary"]?.dark?.hex ?? secondaryLight

    /// Link text that reads as text (4.5:1 or more), light and dark. Phase B of the adoption; not used by the site yet.
    static let linkLight = theme.palette.link.light.hex
    static let linkDark = theme.palette.link.dark?.hex ?? linkLight
}
