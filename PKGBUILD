# Módulo proprietário da Lenovo para o ELAN 04f3:0c4b, ThinkPad E14 Gen 4.
# O módulo é mantido byte a byte e registrado no pacman.
pkgname=thinkpad-elan-0c4b-tod
pkgver=0.0.8
pkgrel=1
pkgdesc="Módulo ELAN TOD para o sensor 04f3:0c4b do ThinkPad E14/E15 Gen 4"
arch=('x86_64')
url='https://support.lenovo.com/br/pt/downloads/ds560939'
license=('LicenseRef-Lenovo')
depends=('libfprint-tod' 'libcrypto.so=3-64' 'glibc' 'glib2' 'libusb' 'libgusb')
conflicts=('libfprint-2-tod1-elan')
options=('!strip' '!debug')
source=('https://download.lenovo.com/pccbbs/mobiles/r1slf01w.zip')
sha256sums=('87d7df1a4364d96f635dc85359d21f45afd9b6c56b3476be31d8e4c8f7e0960f')

package() {
  local plugin=libfprint-2-tod1-elan.so
  bsdtar -xOf libfprint-2-tod1-elan_0.0.8_Ubuntu22.04.zip "$plugin" > "$plugin"
  printf '%s  %s\n' a5060ccdfc0c613bd4522be29f87cd94f098e6b83294cf02cd5a958b24b27f80 "$plugin" | sha256sum --check
  install -Dm644 "$plugin" "$pkgdir/usr/lib/libfprint-2/tod-1/$plugin"
}
