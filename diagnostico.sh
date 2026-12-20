#!/usr/bin/env bash
# Somente leitura. Não solicita senha, não acessa modelos biométricos.
set -eu
export LC_ALL=C
sensor=''
for dev in /sys/bus/usb/devices/*; do
  [[ -r $dev/idVendor && -r $dev/idProduct ]] || continue
  if [[ $(<"$dev/idVendor") == 04f3 && $(<"$dev/idProduct") == 0c4b ]]; then
    sensor=$dev
    break
  fi
done
if [[ -z $sensor ]]; then
  echo 'ELAN 04f3:0c4b ausente. Confira o ID USB antes de instalar.'
  exit 2
fi
echo 'ELAN 04f3:0c4b detectado.'
if ! command -v pacman >/dev/null; then
  echo 'É necessário um sistema com pacman.'
  exit 3
fi
status=0
for pkg in fprintd libfprint-tod thinkpad-elan-0c4b-tod; do
  pacman -Q "$pkg" 2>/dev/null || { echo "Pacote ausente — $pkg"; status=1; }
done
for lib in libcrypto.so.3 libfprint-2-tod.so.1 libfprint-2/tod-1/libfprint-2-tod1-elan.so; do
  [[ -r /usr/lib/$lib ]] || { echo "Biblioteca ausente — $lib"; status=1; }
done
if (( status == 0 )); then
  echo 'Componentes presentes. Use fprintd-verify para testar uma digital cadastrada.'
fi
exit "$status"
