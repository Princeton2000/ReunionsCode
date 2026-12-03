#!/bin/sh
# Regenerates Assets/css/tokens.css from the DesignTokens package (the Princeton 2000 theme, under :root: Ignite
# gives us no way to put a theme-name attribute on the page).
# tokens.css is generated and committed, never edited by hand; a test fails if it drifts from a fresh emit.
set -eu
cd "$(dirname "$0")/.."
out="$(mktemp -d)"
swift run design-tokens emit --theme princeton2000 --format css --scope :root "$out"
cp "$out/themes/princeton2000.css" Assets/css/tokens.css
rm -rf "$out"
