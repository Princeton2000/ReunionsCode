//
//  PrincetonTheme.swift
//  Princeton2000
//
//  Ignite's light and dark themes for the site, with colours read from the design system's Princeton 2000 theme (see ClassPalette.swift).
//  Ignite writes these into the page as Bootstrap's --bs-* variables.
//  Links are the brand orange for now so the site looks as it always has; Phase B moves them to ClassPalette.linkLight / linkDark.
//

import Foundation
import Ignite

struct PrincetonLightTheme: Theme {
    var colorScheme: ColorScheme = .light

    // Princeton orange as accent
    var accent: Color = Color(hex: ClassPalette.accentLight)
    var secondaryAccent: Color = Color(hex: ClassPalette.secondaryLight)

    // Link colors
    var link: Color = Color(hex: ClassPalette.accentLight)
    var hoveredLink: Color = Color(hex: ClassPalette.accentHoverLight)
}

struct PrincetonDarkTheme: Theme {
    var colorScheme: ColorScheme = .dark

    // Slightly brighter orange for dark mode
    var accent: Color = Color(hex: ClassPalette.accentDark)
    var secondaryAccent: Color = Color(hex: ClassPalette.secondaryDark)

    // Link colors
    var link: Color = Color(hex: ClassPalette.accentDark)
    var hoveredLink: Color = Color(hex: ClassPalette.accentHoverDark)
}
