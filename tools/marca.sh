#!/usr/bin/env bash
# Gera as peças da marca que o solos-marca entrega no lugar das do Cutefish.
#   marca/gerada/sol.svg        o sol (ponto vermelho), no lugar do peixe (instalador, Sobre)
#   marca/gerada/plymouth.png   "solOS." branco com o ponto vermelho, 256x120, para o boot
# Precisa de magick (ImageMagick) com suporte a woff2.
set -euo pipefail
cd "$(dirname "$0")/.."
VERMELHO='#E3362E'
cat > marca/gerada/sol.svg <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="60" viewBox="0 0 128 60">
  <circle cx="64" cy="30" r="24" fill="$VERMELHO"/>
</svg>
SVG
# Mede o texto "solOS" e põe o ponto vermelho colado, como no grbrands.com.br.
FONTE=marca/Inter-SemiBold.woff2
TAM=64
# Espaçamento -0,04em como a .marca-solos da vitrine; as duas partes são
# aparadas e encostadas pela base, com 3 px entre o S e o ponto.
magick -background none -fill white -font "$FONTE" -pointsize $TAM -kerning -2.5 label:'solOS' -trim +repage /tmp/solos-palavra.png
magick -background none -fill "$VERMELHO" -font "$FONTE" -pointsize $TAM label:'.' -trim +repage /tmp/solos-ponto.png
magick /tmp/solos-palavra.png -size 3x1 xc:none /tmp/solos-ponto.png -background none -gravity south +append +repage \
  -gravity center -background none -extent 256x120 marca/gerada/plymouth.png
rm -f /tmp/solos-palavra.png /tmp/solos-ponto.png
echo "ok: marca/gerada/sol.svg, marca/gerada/plymouth.png"
