#!/usr/bin/env bash
# Liga uma ISO no QEMU sem tela (EFI), para fotos pelo QMP. Nada abre no monitor.
#   tools/testar-iso.sh _iso/solos-AAAAMMDD-amd64.iso [disco.qcow2]   liga
#   tools/testar-iso.sh foto docs/prints/x.png                         foto da tela
#   tools/testar-iso.sh clique X Y | texto "abc" | tecla ret            (ver tools/vm/vmctl.py)
#   tools/testar-iso.sh disco disco.qcow2                             liga só o disco (sistema instalado)
#   tools/testar-iso.sh parar
# Com um disco, ele é criado (25 GB) se não existir: serve para testar o instalador.
set -euo pipefail
cd "$(dirname "$0")/.."
SOCK=/tmp/solos-teste-qmp.sock
PID=/tmp/solos-teste.pid
OVMF=/usr/share/edk2/x64/OVMF_CODE.4m.fd
VARS=/tmp/solos-teste-vars.fd

case "${1:-}" in
  foto|clique|duplo|texto|tecla) exec python3 tools/vm/vmctl.py "$SOCK" "$@" ;;
  parar) [ -f "$PID" ] && kill "$(cat "$PID")" 2>/dev/null; rm -f "$PID" "$SOCK"; exit 0 ;;
esac

ISO=$1; DISCO=${2:-}
MIDIA=(-drive "file=$ISO,media=cdrom,readonly=on")
if [ "$ISO" = disco ]; then MIDIA=(); fi
[ -f "$PID" ] && kill "$(cat "$PID")" 2>/dev/null || true
# As variáveis EFI ficam entre ligações (a entrada de boot que o instalador grava).
[ "$ISO" = disco ] && [ -f "$VARS" ] || cp /usr/share/edk2/x64/OVMF_VARS.4m.fd "$VARS"
EXTRA=()
if [ -n "$DISCO" ]; then
  [ -f "$DISCO" ] || qemu-img create -f qcow2 "$DISCO" 25G >/dev/null
  EXTRA=(-drive "file=$DISCO,if=virtio")
fi
qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4G -display none -daemonize -pidfile "$PID" \
  -machine q35 \
  -drive "if=pflash,format=raw,readonly=on,file=$OVMF" -drive "if=pflash,format=raw,file=$VARS" \
  "${MIDIA[@]}" "${EXTRA[@]}" \
  -device virtio-vga -device qemu-xhci -device usb-tablet \
  -netdev user,id=n0 -device virtio-net-pci,netdev=n0 \
  -audiodev none,id=a0 -device intel-hda -device hda-duplex,audiodev=a0 \
  -qmp "unix:$SOCK,server,nowait"
echo "ligada; fotos com: tools/testar-iso.sh foto arquivo.png"
