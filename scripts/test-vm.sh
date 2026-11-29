#!/bin/bash
# shellcheck disable=SC2054  # les virgules font partie des options QEMU
# test-vm.sh — machine virtuelle de test pour les ISO XanaOS (QEMU/KVM).
#
#   scripts/test-vm.sh [options] [fichier.iso]
#
#   --arm64        machine ARM 64 bits (QEMU « virt », UEFI AAVMF) ; choisi
#                  d'office pour une ISO *-arm64.iso. Sur un PC x86, le
#                  processeur ARM est émulé (TCG) : tout est 5 à 20 fois plus lent
#   --bios         démarrage BIOS (SeaBIOS) au lieu d'UEFI (x86 seulement)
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
# Dépendances : qemu-system-x86 qemu-utils ovmf swtpm (sudo apt install …) ;
# pour --arm64 : qemu-system-arm qemu-efi-aarch64.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
arch='' firmware=uefi-sb new=false display=(-display gtk,zoom-to-fit=on) dir="$ROOT/build/vm" iso=''
while (($#)); do
	case "$1" in
		--arm64) arch=arm64 ;;
		--bios) firmware=bios ;;
		--no-sb) firmware=uefi ;;
		--new) new=true ;;
		--vnc) display=(-display none -vnc 127.0.0.1:5) ;;
		--dir) dir="${2:?}"; shift ;;
		-h|--help) sed -n '3,22p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
		-*) echo "Option inconnue : $1" >&2; exit 2 ;;
		*) iso="$(readlink -f "$1")" ;;
	esac
	shift
done
[[ -n "$arch" ]] || case "$iso" in *-arm64.iso) arch=arm64 ;; *) arch=amd64 ;; esac
if [[ "$arch" == arm64 ]]; then
	[[ "$firmware" != bios ]] || { echo '--bios : pas de BIOS sur ARM, UEFI seulement.' >&2; exit 2; }
	[[ "$dir" != "$ROOT/build/vm" ]] || dir="$ROOT/build/vm-arm64"
	exec_arm64=true
else
	exec_arm64=false
	[[ -e /dev/kvm ]] || { echo '/dev/kvm absent : activer la virtualisation (VT-x/AMD-V) dans le BIOS.' >&2; exit 1; }
fi

mkdir -p "$dir"
if $new; then rm -rf "${dir:?}/disk.qcow2" "$dir/vars.fd" "$dir/tpm"; fi
[[ -f "$dir/disk.qcow2" ]] || qemu-img create -q -f qcow2 "$dir/disk.qcow2" 40G

if $exec_arm64; then
	if [[ "$(uname -m)" == aarch64 && -e /dev/kvm ]]; then
		accel=(-enable-kvm -cpu host)
	else
		# Émulation : pauth-impdef accélère nettement les noyaux arm64 récents.
		accel=(-accel tcg,thread=multi,tb-size=1024 -cpu max,pauth-impdef=on)
	fi
	if [[ "$firmware" == uefi-sb ]]; then
		code=/usr/share/AAVMF/AAVMF_CODE.secboot.fd vars=/usr/share/AAVMF/AAVMF_VARS.ms.fd
	else
		code=/usr/share/AAVMF/AAVMF_CODE.no-secboot.fd vars=/usr/share/AAVMF/AAVMF_VARS.fd
	fi
	[[ -f "$code" ]] || { echo "$code absent : sudo apt install qemu-system-arm qemu-efi-aarch64" >&2; exit 1; }
	[[ -f "$dir/vars.fd" ]] || cp "$vars" "$dir/vars.fd"
	args=(-name xanaos-test-arm64 -machine virt "${accel[@]}" -smp 4 -m 8192
	      -drive "if=pflash,format=raw,unit=0,readonly=on,file=$code"
	      -drive "if=pflash,format=raw,unit=1,file=$dir/vars.fd")
	firmware="arm64 $firmware"
else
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
fi

# TPM 2.0 (requis par certains tests : déverrouillage LUKS par TPM, Windows en double amorçage…)
mkdir -p "$dir/tpm"
if ! pgrep -f "swtpm socket --tpmstate dir=$dir/tpm" >/dev/null; then
	swtpm socket --tpmstate "dir=$dir/tpm" --ctrl "type=unixio,path=$dir/tpm/sock" --tpm2 -d
fi
if $exec_arm64; then tpm_dev=tpm-tis-device; else tpm_dev=tpm-tis; fi
args+=(-chardev "socket,id=chrtpm,path=$dir/tpm/sock" -tpmdev emulator,id=tpm0,chardev=chrtpm -device "$tpm_dev,tpmdev=tpm0")

args+=(-drive "file=$dir/disk.qcow2,if=none,id=hd0,discard=unmap" -device virtio-blk-pci,drive=hd0,bootindex=1)
if [[ -n "$iso" ]]; then
	args+=(-drive "file=$iso,media=cdrom,readonly=on,if=none,id=cd0")
	# La machine ARM « virt » n'a pas de contrôleur IDE.
	if $exec_arm64; then args+=(-device virtio-scsi-pci -device scsi-cd,drive=cd0,bootindex=0)
	else args+=(-device ide-cd,drive=cd0,bootindex=0); fi
fi
if $exec_arm64; then gpu=virtio-gpu-pci; else gpu=virtio-vga; fi
args+=(-device "$gpu,xres=1280,yres=800" -device qemu-xhci -device usb-tablet -device usb-kbd
       -nic user,model=virtio-net-pci -audiodev pipewire,id=snd0 -device intel-hda -device hda-duplex,audiodev=snd0
       -device virtio-serial -chardev "socket,path=$dir/qga.sock,server=on,wait=off,id=qga0"
       -device virtserialport,chardev=qga0,name=org.qemu.guest_agent.0
       -serial "file:$dir/serial.log" -qmp "unix:$dir/qmp.sock,server,nowait")

echo "VM : $dir  (firmware : $firmware${iso:+, ISO : $(basename "$iso")})"
if $exec_arm64; then qemu=qemu-system-aarch64; else qemu=qemu-system-x86_64; fi
exec "$qemu" "${args[@]}" "${display[@]}"
