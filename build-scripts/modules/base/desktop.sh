#!/usr/bin/env bash

set -ouex pipefail

shopt -s nullglob

# Desktop-userland packages, skipped for the headless Base variant
# (Containerfile only runs this module when DE != none).
packages=(
  xdg-user-dirs-gtk

  gvfs-mtp
  gvfs-smb
  ifuse
  jmtpfs

  libcamera
  libcamera-v4l2
  libcamera-gstreamer
  libcamera-tools
  libimobiledevice
  android-tools

  pipewire
  pipewire-pulseaudio
  pipewire-alsa
  pipewire-jack-audio-connection-kit
  wireplumber
  pipewire-plugin-libcamera

  @multimedia
  ffmpeg
  gstreamer1-plugins-base
  gstreamer1-plugins-good
  gstreamer1-plugins-bad-free
  gstreamer1-plugins-bad-free-libs
  qt6-qtmultimedia
  lame-libs
  libjxl
  ffmpegthumbnailer
  glycin-libs
  glycin-gtk4-libs
  glycin-loaders
  glycin-thumbnailer
  gdk-pixbuf2
  libopenraw

  @fonts
  jetbrains-mono-fonts
  fira-code-fonts
  dejavu-fonts-all
  nerd-fonts

  glx-utils
)

dnf5 -y install "${packages[@]}"
