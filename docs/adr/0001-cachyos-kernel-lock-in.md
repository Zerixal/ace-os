# CachyOS kernel, permanently

AceOS images erase the Fedora bootc kernel and install the CachyOS kernel from the `bieszczaders/kernel-cachyos` COPR, version-locked so `distro-sync` cannot replace it, with Fedora's own kernel packages excluded in `dnf.sh`. We accept a non-Fedora-supported kernel — and exposure if that COPR stalls — because the tuned kernel is part of what this personal X390 system is. Reversing this touches the dnf exclusions, `kernel.sh`, and the initramfs rebuild, so it is a deliberate future decision, not a drive-by change.

## Consequences

- Daily rebuilds track the COPR: a lagging COPR ships a stale kernel indefinitely; a broken one fails CI visibly.
- No Secure Boot kernel-module signing: Secure Boot stays off on the X390, and CI cosign-signs the container image, not the kernel.
