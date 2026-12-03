# How this site is styled

Two files carry the whole look. Both are in `Assets/css/`.

| File | What it is | Who edits it |
|---|---|---|
| `tokens.css` | Every colour and typeface, as CSS custom properties (`--ink`, `--background`, `--extra-brand`, `--type-body-family`, ...), in light and dark. Generated from the class's design-system theme, **Princeton 2000**. | Nobody. Run `./scripts/sync-tokens.sh`. To change a colour, change the theme (the `DesignTokens` package), release it, and run the script. |
| `site.css` | The rules that use those properties. About 200 lines, in numbered sections, each rule with a reason. | You. Use only `var(--...)`; never a colour or a font name. |

`fonts.css` holds the `@font-face` declarations (the font files are in `Assets/fonts`). Bootstrap, `ignite-core` and the icon font come with Ignite.

## The rules (a test fails if one is broken: `Tests/SiteTests`)

- No colour literal in `site.css`, the Swift sources or the Includes (`#hex`, `rgb()`, `hsl()`). Use a token. The one exception is other companies' logos' brand colours, in `Sources/Themes/BrandColors.swift`.
- No font name and no `@font-face` in `site.css`. Use a `--type-*` token.
- No Ignite class (`ignite-*`) in `site.css`. Style plain elements and our own class names, so the file can move to another platform.
- `site.css` never redefines a token. `tokens.css` is exactly what the theme emits.
- `tokens.css` is linked before `site.css`, and `site.css` only consumes it.

## Our class names (the contract with any template engine)

These are the names `site.css` styles. A page, in Ignite today or Ghost later, carries them.

| Class | Where | Look |
|---|---|---|
| `site-title` | The name in the header ("Princeton 2000") | Display face, brand orange, centred |
| `site-kicker` | The motto under it | Small, letter-spaced, body ink |
| `tayLennon` | Anything set in the display face | `--type-display-family` |
| `fade-in-image` | A picture that fades in | 5 s fade |

Plain elements are styled directly: `a`, `b`, `strong`, `body`. Bootstrap components that are adjusted (and go when Bootstrap does): the navbar and dropdown (`.nav-link`, `.dropdown-*`), the accordion (`.accordion-*`, the FAQ), and the badge (`.text-bg-primary`). Logos of music services and the pictures that invert in dark mode are matched by file name (section 7 of `site.css`).

## Moving to Ghost

Copy `tokens.css` and `site.css` into the theme's `assets/css/` and link them in `default.hbs`, `tokens.css` first. Give the templates the class names above. Replace the "BRIDGE" sections with Ghost's own (`kg-` cards, the portal). To let editors change the accent in Ghost's settings, write `var(--ghost-accent-color, var(--extra-brand))` where `site.css` now has `var(--extra-brand)` (Ghost supplies `--ghost-accent-color`; the token is the fallback).

## Accessible colours

The logo orange is the baseline for links and navigation, and it is 2.7:1 on white, under the 4.5:1 that text needs. The theme holds a readable alternative (`--link`, a darker orange, 5.1:1; and `--extra-link-hover`). It is built and tested on the branch `accessible-links` and is meant to be offered as a switch (a toggle on the page, or the visitor's own `prefers-contrast: more` setting), not as the baseline.

## Changing the look

1. Change the theme in the `DesignTokens` package (`Theme.princeton2000`), with its tests.
2. Release it; set the version in `Package.swift`.
3. `./scripts/sync-tokens.sh`, then `swift test`.
4. Build and look on staging before production (`./deploy.sh --stage-only`).
