#!/bin/bash
# shellcheck disable=SC2054  # les virgules font partie des options QEMU
# test-vm.sh — machine virtuelle de test pour les ISO XanaOS (QEMU/KVM).
#
#   scripts/test-vm.sh [options] [fichier.iso]
#
#   --bios         démarrage BIOS (SeaBIOS) au lieu d'UEFI
#   --no-sb        UEFI sans Secure Boot (par défaut : Secure Boot actif,
#                  clés Microsoft, comme un PC du commerce)
#   --new          efface le disque et les variables UEFI de la VM
#   --vnc          affichage VNC sur 127.0.0.1:5905 au lieu d'une fenêtre
#   --dir DOSSIER  dossier de la VM (défaut : build/vm)
#
# Sans ISO, la VM démarre sur son disque (système installé). Le dossier de
# la VM contient le disque (40 Gio, qcow2), les variables UEFI, l'état du TPM
# et deux sockets : qmp.sock (contrôle QEMU) et qga.sock (qemu-guest-agent,
# présent dans le Live : commandes root dans l'invité sans passer par l'écran).
# Dépendances : qemu-system-x86 qemu-utils ovmf swtpm (sudo apt install …).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
firmware=uefi-sb new=false display=(-display gtk,zoom-to-fit=on) dir="$ROOT/build/vm" iso=''
while (($#)); do
	case "$1" in
		--bios) firmware=bios ;;
		--no-sb) firmware=uefi ;;
		--new) new=true ;;
		--vnc) display=(-display none -vnc 127.0.0.1:5) ;;
		--dir) dir="${2:?}"; shift ;;
		-h|--help) sed -n '3,18p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
		-*) echo "Option inconnue : $1" >&2; exit 2 ;;
		*) iso="$(readlink -f "$1")" ;;
	esac
	shift
done
[[ -e /dev/kvm ]] || { echo '/dev/kvm absent : activer la virtualisation (VT-x/AMD-V) dans le BIOS.' >&2; exit 1; }

mkdir -p "$dir"
if $new; then rm -rf "${dir:?}/disk.qcow2" "$dir/vars.fd" "$dir/tpm"; fi
[[ -f "$dir/disk.qcow2" ]] || qemu-img create -q -f qcow2 "$dir/disk.qcow2" 40G

args=(-name xanaos-test -enable-kvm -cpu host -smp 4 -m 8192)
case "$firmware" in
	bios) args+=(-machine q35) ;;
	uefi|uefi-sb)
		if [[ "$firmware" == uefi-sb ]]; then
			code=/usr/share/OVMF/OVMF_CODE_4M.secboot.fd vars=/usr/share/OVMF/OVMF_VARS_4M.ms.fd
			args+=(-machine q35,smm=on -global driver=cfi.pflash01,property=secure,value=on)
		else
			code=/usr/share/OVMF/OVMF_CODE_4M.fd vars=/usr/share/OVMF/OVMF_VARS_4M.fd
			args+=(-machine q35)
		fi
		[[ -f "$dir/vars.fd" ]] || cp "$vars" "$dir/vars.fd"
		args+=(-drive "if=pflash,format=raw,unit=0,readonly=on,file=$code"
		       -drive "if=pflash,format=raw,unit=1,file=$dir/vars.fd") ;;
esac

# TPM 2.0 (requis par certains tests : déverrouillage LUKS par TPM, Windows en double amorçage…)
mkdir -p "$dir/tpm"
if ! pgrep -f "swtpm socket --tpmstate dir=$dir/tpm" >/dev/null; then
	swtpm socket --tpmstate "dir=$dir/tpm" --ctrl "type=unixio,path=$dir/tpm/sock" --tpm2 -d
fi
args+=(-chardev "socket,id=chrtpm,path=$dir/tpm/sock" -tpmdev emulator,id=tpm0,chardev=chrtpm -device tpm-tis,tpmdev=tpm0)

args+=(-drive "file=$dir/disk.qcow2,if=none,id=hd0,discard=unmap" -device virtio-blk-pci,drive=hd0,bootindex=1)
[[ -z "$iso" ]] || args+=(-drive "file=$iso,media=cdrom,readonly=on,if=none,id=cd0" -device ide-cd,drive=cd0,bootindex=0)
args+=(-device virtio-vga,xres=1280,yres=800 -device qemu-xhci -device usb-tablet -device usb-kbd
       -nic user,model=virtio-net-pci -audiodev pipewire,id=snd0 -device intel-hda -device hda-duplex,audiodev=snd0
       -device virtio-serial -chardev "socket,path=$dir/qga.sock,server=on,wait=off,id=qga0"
       -device virtserialport,chardev=qga0,name=org.qemu.guest_agent.0
       -serial "file:$dir/serial.log" -qmp "unix:$dir/qmp.sock,server,nowait")

echo "VM : $dir  (firmware : $firmware${iso:+, ISO : $(basename "$iso")})"
exec qemu-system-x86_64 "${args[@]}" "${display[@]}"
