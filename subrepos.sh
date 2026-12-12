#!/usr/bin/env bash

set -euo pipefail

require_file() {
    if [[ ! -f "$1" || ! -s "$1" ]]; then
        echo "Missing or empty generated file: $1" >&2
        return 1
    fi
}

fetch() (
    local out="$1" url="$2"
    local tmp attempt
    tmp="$(mktemp "${out}.tmp.XXXXXX")"
    trap 'rm -f "$tmp"' EXIT
    for attempt in 1 2 3 4; do
        # Commons requires an identifying agent; avoid bursts on shared CI IPs.
        if [[ "$url" == https://upload.wikimedia.org/* ]]; then
            sleep 1
        fi
        if wget --user-agent='iter.ca-asset-bot/1.0 (https://github.com/syvb/iter.ca)' \
            --tries=1 --timeout=60 -O "$tmp" "$url" && [[ -s "$tmp" ]]; then
            mv -f "$tmp" "$out"
            return 0
        fi
        if (( attempt < 4 )); then
            sleep "$((15 * 2 ** (attempt - 1)))"
        fi
    done
    echo "Download failed: $url" >&2
    return 1
)

fetch_compressed() (
    local out="$1" url="$2"
    local tmp
    tmp="$(mktemp -d "${out}.tmp.XXXXXX")"
    trap 'rm -rf "$tmp"' EXIT
    fetch "$tmp/input" "$url"
    convert "$tmp/input" -define jpeg:extent=1MB "jpg:$tmp/output"
    mv -f "$tmp/output" "$out"
)

(

cd static

mkdir -p ext music
fetch music/unsudden-movements.flac 'https://archive.org/download/unsudden-movements/unsudden-movements.flac'
# Keep the original deployed (misspelled) URL working too.
cp music/unsudden-movements.flac music/unsuddentmovements.flac

rm -rf transform-playground
git clone https://github.com/syvb/transform-playground.git
rm -rf transform-playground/.git

rm -rf bn
git clone https://github.com/syvb/bayesian-network.git bn
rm -rf bn/.git

(
    rm -rf segme segmerepo
    git clone https://github.com/syvb/segme.git segmerepo
    cd segmerepo
    wasm-pack build -t no-modules
    mv pkg public
)
mv segmerepo/public segme
rm -rf segmerepo

(
    cd ext
    rm -f ./*.{jpg,svg}
    fetch Circuit-playground-sideview.jpg https://upload.wikimedia.org/wikipedia/commons/4/4a/Circuit-playground-sideview.jpg
    convert Circuit-playground-sideview.jpg -resize 611x 611px-Circuit-playground-sideview.jpg
    fetch Adam7-mul.svg https://upload.wikimedia.org/wikipedia/commons/6/66/Adam7-mul.svg
    fetch Tennis-points.svg https://upload.wikimedia.org/wikipedia/commons/b/bc/Tennis-points.svg
    fetch HAP-ac2-Ports.jpg https://upload.wikimedia.org/wikipedia/commons/b/b2/HAP-ac2-Ports.jpg
    fetch GTG-initial.png https://upload.wikimedia.org/wikipedia/commons/d/d6/GTG-initial.png
    fetch Atan2definition.svg https://upload.wikimedia.org/wikipedia/commons/a/ad/Atan2definition.svg
    fetch rust-format.pdf 'https://archive.org/download/rust-format/rust-format.pdf'
    fetch rust-format.fig 'https://archive.org/download/rust-format/rust-format.fig'
    fetch PXL_20260401_021311254.RAW-01.COVER_pixelated.jpg 'https://archive.org/download/lifelogging-2026-03-31/PXL_20260401_021311254.RAW-01.COVER_pixelated.jpg'
    fetch PXL_20260401_032729461.RAW-01.COVER.jpg 'https://archive.org/download/lifelogging-2026-03-31/PXL_20260401_032729461.RAW-01.COVER.jpg'
    fetch PXL_20260401_032801897.RAW-01.COVER.jpg 'https://archive.org/download/lifelogging-2026-03-31/PXL_20260401_032801897.RAW-01.COVER.jpg'
    fetch PXL_20260401_032815315.RAW-01.COVER.jpg 'https://archive.org/download/lifelogging-2026-03-31/PXL_20260401_032815315.RAW-01.COVER.jpg'
    fetch PXL_20260401_032826782.RAW-01.COVER.jpg 'https://archive.org/download/lifelogging-2026-03-31/PXL_20260401_032826782.RAW-01.COVER.jpg'
    fetch_compressed inds-main.jpg 'https://gist.github.com/user-attachments/assets/4d86b7a6-4776-4813-9f42-835a830a72fc'
    fetch bad-math-poster.jpg 'https://archive.org/download/scom-photos/bad-math-poster.jpg'
    fetch andon-bathroom.jpg 'https://archive.org/download/scom-photos/andon-bathroom.jpg'
    fetch andon-soap.jpg 'https://archive.org/download/scom-photos/andon-soap.jpg'
    fetch andon-storage.jpg 'https://archive.org/download/scom-photos/andon-storage.jpg'
    fetch sessions-floor-3.jpg 'https://archive.org/download/scom-photos/sessions-floor-3.jpg'
    fetch sessions-book-table.jpg 'https://archive.org/download/scom-photos/sessions-book-table.jpg'
    fetch sessions-test-card-front.jpg 'https://archive.org/download/scom-photos/sessions-test-card-front.jpg'
    fetch sessions-test-card-back.jpg 'https://archive.org/download/scom-photos/sessions-test-card-back.jpg'
    fetch sessions-game-play.jpg 'https://archive.org/download/scom-photos/sessions-game-play.jpg'
    fetch sessions-game-terminal.jpg 'https://archive.org/download/scom-photos/sessions-game-terminal.jpg'
    fetch sessions-lobby.jpg 'https://archive.org/download/scom-photos/sessions-lobby.jpg'
    fetch sessions-lunch.jpg 'https://archive.org/download/scom-photos/sessions-lunch.jpg'
    fetch sessions-lunch-menu.jpg 'https://archive.org/download/scom-photos/sessions-lunch-menu.jpg'
    fetch sessions-outside.jpg 'https://archive.org/download/scom-photos/sessions-outside.jpg'
    fetch sessions-terminal-devices.jpg 'https://archive.org/download/scom-photos/sessions-terminal-devices.jpg'
    fetch sessions-posthog.jpg 'https://archive.org/download/scom-photos/sessions-posthog.jpg'
    fetch lighthaven-night.jpg 'https://archive.org/download/scom-photos/lighthaven-night.jpg'
    # Every Buttondown image the site shows, as the newsletter copies (content/update/) do, under its name on Buttondown
    # (themes/smitop/layouts/partials/buttondown-images.html).
    mkdir -p buttondown
    mapfile -t urls < <(grep -rhoEs "https://assets\.buttondown\.email/images/[^/\"'?<>[:space:]]+(\?[^\"'<>[:space:]]*)?" \
        ../../content | sed 's/&amp;/\&/g' | sort -u)
    for url in "${urls[@]}"; do
        name="${url%%\?*}"
        fetch "buttondown/${name##*/}" "$url"
    done
)

rm -rf fmat
mkdir -p fmat
cd ../binformats
# The Rust helper doesn't check conversion exit statuses. Never accept stale PNGs.
rm -rf public/png
BINFORMATS_URI_PREFIX="/fmat/" cargo run gen_png .
for name in idat-raw idat defiltered inter-idat inter-{1..7}; do
    require_file "public/png/$name.png"
done
# The helper also ignores failures removing its intermediate PPM files.
find public/png -type f -name '*.ppm' -delete
cp -r public/* ../static/fmat/
cd ../static
rm -f fmat/*/index.html

(
    cd pngcomp
    ./gen.sh
)

# /where/ is rendered from the travel spreadsheet's Apps Script export.
fetch where/stays.json 'https://script.google.com/macros/s/AKfycbwY0BcIwkuSHr14Ad5KzmHa5rfM9OerVqJdqTTr_Oa9fAcmyYjwCWfdDl0RM6TQLWPT/exec'
rm -f where/index.html # never accept a stale page
node where/gen.js where/stays.json where/index.html
rm where/stays.json

# Social preview card for the homepage, rendered from editable HTML.
rm -f ext/og-home.png ext/og-home-raw.png # never accept a stale card
node ../og/gen.js ../og/home.html ext/og-home-raw.png
zopflipng -y ext/og-home-raw.png ext/og-home.png
rm ext/og-home-raw.png

for entrypoint in transform-playground/index.html bn/index.html segme/index.html \
    segme/pkg/segme.js segme/pkg/segme_bg.wasm pngcomp/index.html where/index.html \
    ext/og-home.png; do
    require_file "$entrypoint"
done

)
