#!/usr/bin/env bash

set -ouex pipefail

shopt -s nullglob

coprs=(
  bieszczaders/kernel-cachyos
  bieszczaders/kernel-cachyos-addons
  ublue-os/packages
  che/nerd-fonts
)

mkdir -p /var/roothome
dnf5 -y install dnf5-plugins
echo -n "max_parallel_downloads=20" >>/etc/dnf/dnf.conf

dnf5 -y install \
  https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
  https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

dnf5 -y install --nogpgcheck --repofrompath \
  'terra,https://repos.fyralabs.com/terra$releasever' terra-release{,-extras,-mesa}

for copr in "${coprs[@]}"; do
  echo "Enabling copr: $copr"
  dnf5 -y copr enable "$copr"
done

# terra-bluez* and terra-wireplumber* are excluded: they provide the Fedora
# capability names but conflict with Fedora's bluez/wireplumber packages
# (named explicitly in hardware/thinkpad.sh and base/desktop.sh), and the
# Fedora builds are newer than the terra snapshots anyway. Terra's stable
# scx-tools/scx-scheds are excluded for the same reason: they conflict with
# the COPR -git packages named explicitly in base/core.sh, which stay the
# sole scx providers.
dnf5 -y config-manager setopt "*terra*".priority=4 "*terra*".exclude="nerd-fonts topgrade steam python3-protobuf terra-bluez terra-bluez-libs terra-bluez-cups terra-bluez-deprecated terra-bluez-hid2hci terra-bluez-mesh terra-bluez-obexd terra-wireplumber terra-wireplumber-libs scx-tools scx-scheds"
dnf5 -y config-manager setopt "terra-mesa".enabled=true
dnf5 -y config-manager setopt "*rpmfusion*".priority=5 "*rpmfusion*".exclude="mesa-*"
dnf5 -y config-manager setopt "*fedora*".exclude="mesa-* kernel-core-* kernel-modules-* kernel-uki-virt-*"
