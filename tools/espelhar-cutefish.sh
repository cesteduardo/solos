#!/usr/bin/env bash
# Guarda os pacotes do Cutefish de hoje numa Release do GitHub (cutefish-AAAAMMDD),
# para a construção não depender do nightly continuar igual amanhã.
#   tools/espelhar-cutefish.sh          baixa na VM, traz e sobe a Release
# Para construir com o espelho: baixar os .deb da Release para
# iso/config/packages.chroot/ (o live-build instala os de lá) e anotar no PLANO.md.
set -euo pipefail
cd "$(dirname "$0")/.."
DATA=$(date +%Y%m%d)
TAG=cutefish-$DATA
LOCAL=_obra/$TAG
mkdir -p "$LOCAL"
tools/vm/subir-vm.sh ssh "set -e; rm -rf /root/espelho && mkdir -p /root/espelho/lists /root/espelho/debs && cd /root/espelho
curl -fsS https://download.cutefish.org/debian/dists/trixie-nightly/main/binary-amd64/Packages.xz | xz -dc > Packages
awk '/^Filename:/{print \$2}' Packages | while read -r f; do curl -fsS -o debs/\$(basename \$f) https://download.cutefish.org/debian/\$f; done
cp Packages debs/Packages-amd64; ls debs | wc -l; du -sh debs"
scp -q -i ~/.cache/solos-vm/chave -P 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR 'root@127.0.0.1:/root/espelho/debs/*' "$LOCAL/"
gh release view "$TAG" >/dev/null 2>&1 || gh release create "$TAG" --title "Pacotes do Cutefish de $DATA" \
  --notes "Espelho do nightly https://download.cutefish.org/debian trixie-nightly (amd64) em $DATA." >/dev/null
gh release upload "$TAG" "$LOCAL"/* --clobber
echo "ok: release $TAG"
