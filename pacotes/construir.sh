#!/usr/bin/env bash
# Monta o pacote solos-marca (sem compilar nada) e o deixa onde o live-build
# o pega: iso/config/packages.chroot/. Roda em qualquer Debian com dpkg-deb.
#   pacotes/construir.sh
set -euo pipefail
cd "$(dirname "$0")/.."
VERSAO=1.0.0~$(date +%Y%m%d%H%M)
FONTE=pacotes/solos-marca
OBRA=$(mktemp -d)
trap 'rm -rf "$OBRA"' EXIT

cp -a "$FONTE/raiz/." "$OBRA/"
mkdir -p "$OBRA/DEBIAN"
DESVIOS=$(grep -v -e '^#' -e '^$' "$FONTE/desvios.txt")

# Os nossos arquivos nos caminhos desviados (ver pacotes/solos-marca/desvios.txt).
poe() { install -D -m 644 "$1" "$OBRA$2"; }
poe "$FONTE/raiz/usr/lib/solos/os-release"  /usr/lib/os-release
poe marca/wallpapers/sol-claro.jpg          /usr/share/backgrounds/cutefishos/default.jpg
poe marca/wallpapers/sol-escuro.jpg         /usr/share/backgrounds/cutefishos/solos-escuro.jpg
poe marca/gerada/sol.svg                    /usr/share/cutefish-installer/logo.svg
poe marca/gerada/sol.svg                    /usr/share/cutefish-settings/images/logo.svg
poe marca/gerada/plymouth.png               /usr/share/plymouth/themes/cutefish-logo/logo.png
poe "$FONTE/desvios.txt"                    /usr/lib/solos/desvios.txt
chmod 755 "$OBRA/usr/lib/solos/renomear-textos"

for f in control preinst postinst postrm; do
  sed -e "s/@VERSAO@/$VERSAO/" "$FONTE/DEBIAN/$f" | awk -v d="$DESVIOS" '{ if ($0 == "@DESVIOS@") print d; else print }' > "$OBRA/DEBIAN/$f"
done
chmod 755 "$OBRA/DEBIAN/"{preinst,postinst,postrm}

# Gatilhos: quando um pacote do Cutefish trocar um destes arquivos, o
# postinst roda de novo e renomeia os textos.
{
  for d in calculator calendar clock compositor core disk-utility dm filemanager framework \
           installer preview settings system-monitor terminal text-editor toolkit video-player; do
    echo "interest-noawait /usr/share/locale/pt_BR/LC_MESSAGES/cutefish-$d.mo"
  done
  echo "interest-noawait /usr/share/applications/cutefish-installer.desktop"
  echo "interest-noawait /usr/share/wayland-sessions/cutefish-wayland.desktop"
  echo "activate-noawait update-initramfs"
} > "$OBRA/DEBIAN/triggers"

mkdir -p iso/config/packages.chroot
rm -f iso/config/packages.chroot/solos-marca_*.deb
dpkg-deb --root-owner-group -Zxz --build "$OBRA" "iso/config/packages.chroot/solos-marca_${VERSAO}_all.deb" >/dev/null
echo "ok: iso/config/packages.chroot/solos-marca_${VERSAO}_all.deb"
