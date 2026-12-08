#!/usr/bin/env bash

set -ouex pipefail

shopt -s nullglob

# Core packages for every variant, including headless Base.
packages=(
  @networkmanager-submodules
  NetworkManager-wifi
  iwlegacy-firmware
  iwlwifi-dvm-firmware
  iwlwifi-mvm-firmware

  alsa-firmware
  alsa-sof-firmware
  alsa-tools-firmware

  audit
  audispd-plugins
  cifs-utils
  firewalld
  fuse
  fuse-devel
  man-pages
  systemd-container
  unzip
  whois
  inotify-tools
  gum
  xdg-user-dirs
  xdg-terminal-exec

  git
  distrobox
  yq

  glibc-all-langpacks

  thermald
  power-profiles-daemon
  ksmtuned
  cachyos-ksm-settings
  cachyos-settings
  scx-scheds-git
  scx-tools-git
  scx-manager
  scxctl

  mesa*
  mesa-vulkan-drivers

  flatpak

  plymouth
  plymouth-system-theme
)

dnf5 -y install "${packages[@]}" --exclude=scx-tools-nightly --exclude=scx-scheds-nightly
