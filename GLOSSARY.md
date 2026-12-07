# AceOS

AceOS is a personal operating system for a single ThinkPad X390. It exists to give that machine one opinionated, immutable desktop, built and published as a single image.

## Language

**AceOS**:
The personal operating system itself: the **Image**, its **Artifacts**, and the **Deployment** they produce on the X390.
_Avoid_: Ace OS, ace, distro

**Image**:
The single operating-system payload that is built, published, and updated atomically. Everything bootable is derived from an **Image**.
_Avoid_: container (for the OS itself), ISO

**Artifact**:
A bootable disk or installer form derived from an **Image** for placing a **Deployment** on a machine.
_Avoid_: image (for a disk or ISO), installer image

**Module**:
One concern of the **Image**, settled and built as one discrete step. Changing a **Module** rebuilds its step and the steps after it, not the whole **Image** from scratch.
_Avoid_: script (without qualification), package set

**Flavor**:
An optional variation of the **Image** built from the same code as the **Baseline**, differing only in the desktop environment selection. The default selection is the **Baseline** (KDE); the other Flavors are Niri and Base.
_Avoid_: variant, profile, edition

**Deployment**:
A running AceOS on a machine: the immutable **Image** underneath, with mutable runtime state on top.
_Avoid_: install (for the running system), host

**Installation**:
The placing of an **Artifact** onto a machine so it becomes a **Deployment**. Whether an **Installation** creates the **Primary Account**, or leaves that to **First Boot**, depends on the path taken.
_Avoid_: setup (for the whole process), provisioning

**Baseline**:
The unconditional form of the **Image**: the one configuration that serves the X390, with no variation.
_Avoid_: default, stock

**First Boot**:
The first boot of a new **Deployment**, at which missing provisioning for the **Primary Account** happens exactly once. If the **Primary Account** already exists unambiguously, **First Boot** completes its missing provisioning without asking again; if none exists, **First Boot** creates it.
_Avoid_: first login, OOBE

**Primary Account**:
The single human account that owns the desktop session on a **Deployment**. A **Deployment** is expected to have exactly one.
_Avoid_: user account, admin user (when meaning the Primary Account)

**Active Mode**:
AceOS's default CPU policy mode, in which performance level and energy preference are set directly. Turbo is disabled in Active Mode.
_Avoid_: performance mode (when meaning Active Mode), intel_pstate mode

**Governor Mode**:
The opt-in CPU policy mode in which a named governor algorithm chooses the operating frequency. Turbo stays disabled in Governor Mode, and the direct performance caps of Active Mode do not apply.
_Avoid_: passive mode, disabled pstate, manual mode

**Beta**:
A pre-release staging build of the **Baseline**, promoted to a **Release** only by merging to the Baseline line. A **Beta** never replaces the current **Release** on its own.
_Avoid_: dev build, testing variant

**Release**:
A published state of the **Image** made available to **Deployments** as their next update. AceOS **Releases** roll continuously; they are not pinned versions.
_Avoid_: version (for a rolling Release), snapshot
