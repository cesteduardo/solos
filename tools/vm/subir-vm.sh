#!/usr/bin/env bash
# Sobe a VM Debian 13 de construção (sem tela) e espera o SSH.
#
#   tools/vm/subir-vm.sh            sobe, se não estiver de pé
#   tools/vm/subir-vm.sh ssh 'cmd'  roda um comando lá dentro, como root
#
# A VM mora em ~/.cache/solos-vm: disco.qcow2 (sobre debian-13.qcow2, a imagem
# "genericcloud" do Debian), semente.iso (cloud-init feito de user-data e
# meta-data desta pasta, com a sua chave pública) e a chave privada "chave".
# Para criar do zero: baixar a imagem cloud do Debian 13, gerar a chave com
# ssh-keygen -t ed25519 -f chave, colar a pública em user-data e montar a
# semente com: xorriso -as genisoimage -o semente.iso -V cidata -J -r user-data meta-data
set -euo pipefail
VM=${SOLOS_VM:-$HOME/.cache/solos-vm}
SSH=(ssh -i "$VM/chave" -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR root@127.0.0.1)

if [ "${1:-}" = ssh ]; then shift; exec "${SSH[@]}" "$@"; fi

if [ -f "$VM/vm.pid" ] && kill -0 "$(cat "$VM/vm.pid")" 2>/dev/null; then
  echo "VM já está de pé."
else
  cd "$VM"
  qemu-system-x86_64 -enable-kvm -cpu host -smp 8 -m 8G -display none -daemonize \
    -pidfile vm.pid -drive file=disco.qcow2,if=virtio \
    -drive file=semente.iso,if=virtio,media=cdrom \
    -netdev user,id=n0,hostfwd=tcp:127.0.0.1:2222-:22 -device virtio-net-pci,netdev=n0 \
    -serial file:serial.log
fi
for _ in $(seq 60); do "${SSH[@]}" true 2>/dev/null && { echo "SSH pronto."; exit 0; }; sleep 2; done
echo "SSH não respondeu; veja $VM/serial.log" >&2; exit 1
