#!/usr/bin/env bash

set -ouex pipefail

shopt -s nullglob

packages=(
  intel-gpu-firmware
  intel-microcode
  linux-firmware
  intel-media-driver
  libva
  libva-utils
  mesa-dri-drivers
  mesa-va-drivers
  switcheroo-control
  vulkan-loader
  vulkan-tools
  vulkan-validation-layers
  intel-gpu-tools
  xrandr
  xset
)

dnf5 -y install "${packages[@]}"

systemctl enable switcheroo-control.service
