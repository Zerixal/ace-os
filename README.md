# AceOS

An immutable, container-native Linux desktop built with [bootc](https://bootc.dev/)
on Fedora 44, with a CachyOS kernel and KDE Plasma. AceOS is a personal system
for a ThinkPad X390 (Intel graphics), not a general-purpose distribution.

AceOS is delivered as a single OCI image and updated atomically with rollback.
It is built as a sequence of modules in `Containerfile` order, so changing one
concern rebuilds that layer and everything after it.

---

## Features

### Desktop
- **KDE Plasma** with **SDDM**, booting straight into a Plasma **Wayland** session
- First-boot setup that completes the primary account (creating it only if the
  installer did not), grants `sudo`, and configures greeter autologin — then
  stands itself down so it never runs twice
- Plymouth boot splash

### Kernel and boot
- **CachyOS kernel**, version-locked so `distro-sync` cannot replace it
- Reproducible, host-independent initramfs rebuilt with `dracut --reproducible`
  (`--no-hostonly`, ostree + FIDO2 included), so build-host state never leaks
  into a shipped image

### Power and thermals
- **TLP** owns CPU policy: **turbo disabled**, frequency capped at 100% on AC and
  70% on battery, with separate energy-performance preferences per power source
- **Governor Mode (opt-in):** `sudo ace-cpu-mode passive [governor]` switches
  intel_pstate to passive so kernel governors (`performance` on AC,
  `conservative` on battery by default) become available; `ace-cpu-mode active`
  switches back. The choice persists across reboots/upgrades, turbo stays
  disabled, and caps/EPP preferences apply in Active Mode only
- `thermald` for thermal throttling
- `scx` (sched-ext) scheduler tooling
- KSM memory deduplication via `ksmtuned`
- **ThinkPad battery conservation**: charge thresholds pinned to 75–100% through
  `thinkpad_acpi`

### Graphics
- Intel media driver with **VA-API** hardware video acceleration
- Mesa with **Vulkan** (loader, tools, validation layers)
- `switcheroo-control` for hybrid graphics

### Laptop hardware
- **Bluetooth** (BlueZ, for wireless mice/keyboards/headsets)
- **fwupd / LVFS** firmware updates, including UEFI capsule updates
- **Thunderbolt** dock authorisation via `bolt`
- **NVMe** health tooling and `cryptsetup` for self-encrypting (Opal) SSDs
- Broad firmware coverage: `linux-firmware`, Intel GPU firmware, ALSA firmware,
  Intel Wi-Fi firmware

### Audio and media
- **PipeWire** with WirePlumber — including a JACK compatibility layer
- `libcamera` for webcams, including the GStreamer and V4L2 paths
- Playback and encoding via ffmpeg, GStreamer, and QtMultimedia

### Networking
- NetworkManager with VPN, Wi-Fi, and broadband submodules
- `firewalld`, `cifs-utils` for SMB shares

### Security
- `audit` and `audispd-plugins`
- fscrypt/LUKS tooling via `cryptsetup`

### Files and removable media
- `gvfs` for MTP, SMB, and archives
- `libimobiledevice` and `android-tools` for iOS and Android devices
- `fuse`

### Containers and apps
- `systemd-container` and **Distrobox**
- **Flatpak**

### Fonts and localisation
- JetBrains Mono, Fira Code, DejaVu, Nerd Fonts
- Full glibc language-pack coverage

---

## Building

Full image builds run in **GitHub Actions** — push a branch and let
`.github/workflows/build.yml` do it. A local `podman build` pulls Fedora 44 and
installs the entire desktop stack, which is tens of gigabytes.

Every concern is one script under `build-scripts/modules/`, invoked by its own
`RUN` in the `Containerfile`. Module order in the `Containerfile` is the
authoritative build order.

```
build-scripts/modules/
  base/         dnf.sh  kernel.sh  packages.sh  system.sh
  de/kde/       packages.sh  services.sh
  hardware/     display.sh  thinkpad.sh  power.sh
  initramfs.sh
```

Configuration that no package install overwrites lives in `system-files/`. A file
that a module's own package install would overwrite belongs inline in that
module — see the traps in [AGENTS.md](AGENTS.md).

See [AGENTS.md](AGENTS.md) for the module contract and the traps that will bite
when editing it.

---

## Variants

One codebase (`main`) builds three desktop variants from the same commit —
GitHub Actions selects with the `DE` build arg, there are no per-variant
branches or Containerfiles:

| Variant | `DE` | Tags | Notes |
| --- | --- | --- | --- |
| KDE (Baseline, default) | `kde` | `latest`, `kde`, dated | Shipped image; the ISO installs this |
| Niri | `niri` | `niri`, dated | Minimal: compositor + SDDM + portals + polkit agent |
| Base | `none` | `base`, dated | Headless core only, no UI stack or greeter |

The daily scheduled build publishes only KDE/`latest`; pushes to `main` build
every variant. The `kde` branch is the **beta lane** for the next Baseline:
it builds `beta`-tagged KDE images only and is merged to `main` to promote —
it never moves `latest`.

## Current status

Honest gaps, so nothing here is a surprise:

- **No NVIDIA support.** Graphics target is Intel only.
- **No VPN client.** No Tailscale, Cloudflare WARP, WireGuard, or OpenVPN client
  is installed; only NetworkManager's generic VPN submodules ship.
- **No Secure Boot kernel-module signing.** CI cosign-signs the container image,
  not the kernel.
- **No Nix, and no `systemd-homed`.**
- **Polkit rules and `/etc/skel` defaults are not yet added**, so a first-boot
  account gets stock Plasma and unconfigured GUI actions.
- The ISO installer pulls its image from the registry at install time; see
  `disk_config/iso.toml`.
