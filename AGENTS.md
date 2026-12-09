# AGENTS.md

AceOS is a bootc-based immutable OS image built from a Fedora 44 base. It is a
personal OS for a single ThinkPad X390; the domain language lives in
[GLOSSARY.md](GLOSSARY.md) and hard-to-reverse decisions in `docs/adr/`.
This repo builds **one container image**; the Justfile turns that image into
disk/ISO artifacts via Bootc Image Builder (BIB). BIB is the single path to a
bootable image — keep build definitions in the `Containerfile`, not in a
parallel builder config.

## The module contract

Every concern is one script under `build-scripts/modules/`, invoked by its own
`RUN` in the `Containerfile`. That one-to-one mapping is the whole point:
separate `RUN`s mean separate cached layers, so editing one module rebuilds
that layer and everything after it, not the image.

To add a module:

1. Create `build-scripts/modules/<group>/<name>.sh`.
2. Add a `RUN` for it in `Containerfile`, positioned after every module it
   depends on.

Both steps, or the build breaks. The `RUN` body is always:

```
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=tmpfs,dst=/var --mount=type=tmpfs,dst=/tmp \
    /ctx/modules/<group>/<name>.sh
```

**Every module is executed directly, so it must be mode `0755` with a
`#!/usr/bin/env bash` shebang.** Both are load-bearing. The `RUN` body is a
command, not a `bash <path>` call, so a missing exec bit fails the build at
`exit status 126`; and without a shebang the kernel's ENOEXEC fallback picks the
interpreter, which silently runs these bash-only scripts (`shopt`, arrays)
under whatever `/bin/sh` happens to be. Git records the exec bit — check it with
`git ls-files -s build-scripts/modules`, not `ls`, which only shows the
working tree.

Module order in the `Containerfile` is the authoritative build order — there is
no driver script. Splitting a module's `systemctl enable` calls into a sibling
`services.sh` (as `de/kde/` does) keeps service changes from re-running the
package install; other modules enable their own units inline.

## Traps

**`base/kernel.sh` writes `/usr/lib/kernel/install.d/*.install` inline on
purpose.** Those files ship in `kernel-core`, and the module erases
`kernel-core`. `system-files/` is copied in *before* every `RUN`, so anything
placed there is deleted before `kernel.sh` runs. The general rule: a file that a
module's own package install would overwrite belongs in that module, not in
`system-files/`.

**`system-files/common/` is copied before the `RUN`s.** When a module and this
tree write the same path, the module wins. Keep module-written paths out of it.

**`/usr/etc` fails `bootc container lint`.** The final cleanup `RUN` removes it;
keep that guard last, after anything that might recreate it.

**TLP must never write intel_pstate opmode.** `hardware/power.sh` deliberately
sets no `CPU_DRIVER_OPMODE_*`: `ace-cpu-mode` (service + CLI, persisted state
in `/var/lib/ace-cpu-mode.state`) is the sole owner of the active/passive
switch. TLP lines for governors/caps/EPP assume that ownership; re-adding
opmode to `tlp.conf` would fight the manual switch at every boot/source change.

**Flavor overlays** are selected by `ARG IMAGE` (defaults to `OS_NAME`). If a
`system-files/<IMAGE>/` directory exists it is merged over `common`. That path
is dormant (nothing passes `IMAGE`). The in-use variant axis is `ARG DE`
(`kde` Baseline default, `niri`, `none` for headless Base): the Containerfile
runs DE modules conditionally and GHA builds a matrix from one commit —
never merge branches in CI, and only `main`'s KDE variant may publish
`latest`. The `kde` branch is the beta staging lane for the Baseline
(`beta` tags only, merged to `main` to promote, then reset).

## Verifying a change

**Full image builds belong to GitHub Actions.** A local `podman build` pulls
Fedora 44 and installs the whole desktop stack — tens of gigabytes and tens of
minutes — and it competes with the dev box for disk. Push a branch and let
`.github/workflows/build.yml` do it.

Locally, the cheap checks are:

- `podman build --target ctx .` builds only the context stage — no base image, no
  package installs. It proves every `/ctx/modules/...` path a `RUN` references
  resolves after a rename or move.
- `bash -n` over `build-scripts/` and `system-files/common/usr/libexec/ace-firstboot`
  catches syntax.
- `git ls-files -s build-scripts/modules` confirms every module is `100755`.
- Before adding any explicit package name, confirm it exists in the Fedora 44
  repos (primary repodata). Arch names do not transfer (`vulkan-intel`,
  `intel-microcode` — Fedora: `mesa-vulkan-drivers`, `microcode_ctl`), and a
  Terra `terra-*` replacement conflicts with the Fedora package of the same
  capability (see the exclude list in `base/dnf.sh`).

`just lint` and `just format` shellcheck and shfmt the scripts — those need
`just`, `shellcheck`, and `shfmt` on `PATH`, none of which are preinstalled here.

Note the toolchain split: `just build` shells out to `podman build`, while
`.github/workflows/build.yml` uses `buildah bud`. A change that works under one
can still fail under the other.
