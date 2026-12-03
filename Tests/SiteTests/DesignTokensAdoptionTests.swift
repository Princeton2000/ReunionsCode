import Testing
import Foundation
import DesignTokens

/// The site's look comes from one theme, `Theme.princeton2000` in the DesignTokens package. Two CSS files carry it: `tokens.css`, generated and
/// never edited, and `site.css`, hand-written and made only of `var(--…)`. These tests keep it that way. See `STYLE.md`.
@Suite("DesignTokens adoption")
struct DesignTokensAdoptionTests {

    private static let root = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func read(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    /// The stylesheet with its comments removed: a comment styles nothing, and the explanations in site.css are free to name what they forbid.
    private static func readCSS(_ path: String) throws -> String {
        let text = try read(path)
        return text.replacing(try Regex(#"/\*[\s\S]*?\*/"#), with: "")
    }

    private static func exists(_ path: String) -> Bool {
        FileManager.default.fileExists(atPath: root.appendingPathComponent(path).path)
    }

    /// Third-party brand colours (Apple Music red, Spotify green) are not ours to put in a theme; they live in one named file.
    private static let brandColourFile = "BrandColors.swift"

    // MARK: tokens.css

    @Test("tokens.css equals a fresh emit of the Princeton 2000 theme under :root")
    func tokensAreCurrent() throws {
        #expect(try Self.read("Assets/css/tokens.css") == (try ThemeCSSEmitter.emit(.princeton2000, scope: ":root")))
    }

    @Test("tokens.css is scoped to :root (Ignite offers no way to put a theme attribute on the page) and follows the OS dark setting")
    func tokensAreScoped() throws {
        let css = try Self.read("Assets/css/tokens.css")
        #expect(css.contains("\n:root {\n  color-scheme: light;"))
        #expect(!css.contains("data-theme-name"))
        #expect(css.contains("@media (prefers-color-scheme: dark) {"))
    }

    @Test("the link text reads on the page and on the surface at 4.5:1 or more, light and dark, in the generated file")
    func linkContrast() throws {
        let css = try Self.read("Assets/css/tokens.css")
        func value(_ name: String, in block: Substring) throws -> RGB {
            let pattern = try Regex("  --\(name): (#[0-9A-Fa-f]{6});")
            let match = try #require(block.firstMatch(of: pattern), "no --\(name)")
            return try #require(RGB(hex: String(match.output[1].substring ?? "")), "--\(name) is not a colour")
        }
        let darkStart = try #require(css.range(of: "@media (prefers-color-scheme: dark) {")?.lowerBound)
        let light = css[css.startIndex..<darkStart]
        let dark = css[darkStart...]
        for (appearance, block) in [("light", light), ("dark", dark)] {
            let link = try value("link", in: block)
            for ground in ["background", "surface"] {
                #expect(link.contrastRatio(with: try value(ground, in: block)) >= 4.5, Comment(rawValue: "\(appearance) link on \(ground)"))
            }
        }
    }

    // MARK: site.css

    @Test("site.css exists, and the two files it replaces are gone")
    func siteCSSReplacesTheOldFiles() {
        #expect(Self.exists("Assets/css/site.css"), "Assets/css/site.css")
        #expect(!Self.exists("Assets/css/theme.css"), "theme.css is replaced by site.css")
        #expect(!Self.exists("Assets/css/layout.css"), "layout.css is replaced by site.css")
    }

    @Test("site.css holds no colour literals; every colour comes from the tokens")
    func siteCSSHasNoLiterals() throws {
        let css = try Self.readCSS("Assets/css/site.css")
        let literal = try Regex(#"#[0-9a-fA-F]{3,8}\b|rgba?\(|hsla?\("#)
        let hits = css.matches(of: literal).map { String(css[$0.range]) }
        #expect(hits.isEmpty, "colour literals in site.css: \(hits)")
    }

    @Test("site.css refers only to custom properties that tokens.css defines, or that Bootstrap defines")
    func customPropertiesAreDefined() throws {
        let site = try Self.read("Assets/css/site.css")
        let tokens = try Self.read("Assets/css/tokens.css")
        let use = try Regex(#"var\((--[a-z0-9-]+)"#)
        let names = Set(site.matches(of: use).compactMap { $0.output[1].substring.map(String.init) })
        let missing = names.filter { !$0.hasPrefix("--bs-") && !tokens.contains("\($0):") }.sorted()
        #expect(missing.isEmpty, "undefined in tokens.css: \(missing)")
    }

    @Test("site.css names no font family and declares no @font-face: type comes from the --type-* tokens, and fonts.css holds the faces")
    func noFontNames() throws {
        let css = try Self.readCSS("Assets/css/site.css")
        let literal = css.split(whereSeparator: \.isNewline).filter { $0.contains("font-family:") && !$0.contains("var(") }
        #expect(literal.isEmpty, "font-family without a token: \(literal)")
        #expect(!css.contains("@font-face"))
        #expect(!css.contains("Libre Franklin") && !css.contains("TAYLennon"))
    }

    @Test("site.css styles our own class names, never an Ignite one, so it can move to another platform")
    func noIgniteSelectors() throws {
        let css = try Self.readCSS("Assets/css/site.css")
        #expect(!css.contains(".ignite-") && !css.contains("ig-main-content"), "Ignite class names in site.css")
    }

    @Test("site.css writes each animation once, without vendor prefixes")
    func noVendorPrefixes() throws {
        let css = try Self.readCSS("Assets/css/site.css")
        let prefixed = try Regex(#"(?mi)@-(webkit|moz|o|ms)-keyframes|^\s*-(webkit|moz|o|ms)-animation"#)
        #expect(css.firstMatch(of: prefixed) == nil, "vendor-prefixed animation in site.css")
    }

    @Test("site.css does not redefine a token")
    func siteCSSDoesNotShadowTokens() throws {
        let site = try Self.read("Assets/css/site.css")
        let tokens = try Self.read("Assets/css/tokens.css")
        let definition = try Regex(#"(?m)^\s*(--[a-z0-9-]+)\s*:"#)
        let defined = Set(tokens.matches(of: definition).compactMap { $0.output[1].substring.map(String.init) })
        let shadowed = site.matches(of: definition).compactMap { $0.output[1].substring.map(String.init) }.filter(defined.contains)
        #expect(shadowed.isEmpty, "site.css redefines: \(Set(shadowed).sorted())")
    }

    // MARK: Layout and Swift

    @Test("the layout links tokens.css before site.css, so site.css only consumes the tokens")
    func layoutLinksTokensFirst() throws {
        let layout = try Self.read("Sources/Layouts/MainLayout.swift")
        let tokens = try #require(layout.range(of: "/css/tokens.css")?.lowerBound, "tokens.css is not linked")
        let site = try #require(layout.range(of: "/css/site.css")?.lowerBound, "site.css is not linked")
        #expect(tokens < site)
        #expect(!layout.contains("/css/theme.css") && !layout.contains("/css/layout.css"))
    }

    @Test("Swift sources hold no colour literals, so an inline style cannot bypass the tokens; third-party brand colours live in one file")
    func swiftSourcesHaveNoLiterals() throws {
        let sources = Self.root.appendingPathComponent("Sources")
        let literal = try Regex(#"#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b(?![0-9a-zA-Z])"#)
        let enumerator = try #require(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        var offenders: [String] = []
        for case let url as URL in enumerator where url.pathExtension == "swift" && url.lastPathComponent != Self.brandColourFile {
            let text = try String(contentsOf: url, encoding: .utf8)
            for line in text.split(whereSeparator: \.isNewline) where !line.trimmingCharacters(in: .whitespaces).hasPrefix("//") {
                if line.contains(literal) { offenders.append("\(url.lastPathComponent): \(line.trimmingCharacters(in: .whitespaces))") }
            }
        }
        #expect(offenders.isEmpty, "colour literals in Swift: \(offenders)")
    }

    @Test("the Includes hold no colour literals either, except the third-party logos' own marks")
    func includesHaveNoLiterals() throws {
        let includes = Self.root.appendingPathComponent("Includes")
        let literal = try Regex(#"#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b(?![0-9a-zA-Z])"#)
        let enumerator = try #require(FileManager.default.enumerator(at: includes, includingPropertiesForKeys: nil))
        var offenders: [String] = []
        for case let url as URL in enumerator where url.pathExtension == "html" && !url.lastPathComponent.hasSuffix("_logo.html") {
            let text = try String(contentsOf: url, encoding: .utf8)
            if text.contains(literal) { offenders.append(url.lastPathComponent) }
        }
        #expect(offenders.isEmpty, "colour literals in Includes: \(offenders)")
    }
}
