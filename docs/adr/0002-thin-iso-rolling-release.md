# Thin ISO and rolling :latest release

The ISO is only an installer: BIB builds an Anaconda ISO whose kickstart runs `bootc switch --mutate-in-place --transport registry ghcr.io/aceday/ace-os:latest`, so the ISO embeds no OS payload and only rebuilds when the installer config changes. `main` publishes `:latest` (daily scheduled rebuilds included), and that rolling tag is the Release — there is no pinned, versioned release artefact. We accept that installs need registry/network access, that the OS received can differ from the ISO downloaded, and that the registry is hardcoded to `aceday` (a fork's ISO would install upstream AceOS), because a thin ISO is always fresh and never needs rebuilding when the Image changes.

## Consequences

- The previous Deployment/Image state must stay recoverable: a bad daily Release is fixed by rolling back, never by reinstalling.
- Fork-correct ISOs are an explicit non-goal while AceOS is a personal OS.
