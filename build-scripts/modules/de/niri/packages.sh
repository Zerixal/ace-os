#!/usr/bin/env bash

set -ouex pipefail

shopt -s nullglob

# Minimal Niri variant: compositor + SDDM greeter + portals + polkit agent.
# No shell/DMS layer in v1.
packages=(
  niri
  sddm
  xdg-desktop-portal-wlr
  xdg-desktop-portal-gtk
  polkit-kde-agent
)

dnf5 -y install "${packages[@]}"
