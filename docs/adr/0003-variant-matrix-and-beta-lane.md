# Variant matrix on one trunk, kde branch as beta lane

Desktop variants (KDE Baseline, Niri, headless Base) are built by one codebase on `main`: the `Containerfile` takes `ARG DE=kde|niri|none`, runs DE modules conditionally, and GitHub Actions builds a matrix from a single commit — `main`'s KDE variant alone publishes `latest`, the ISO keeps installing it, and CI never merges branches. We rejected long-lived per-variant branches because they diverge and rot (the previous `kde`/`niri` branches froze 57 commits behind on a deleted build architecture and had to be archive-tagged and recreated), and per-variant Containerfiles because build definitions must stay in one place. The recreated `kde` branch survives only as a short-lived beta lane: `beta`-tagged KDE builds, merged to `main` to promote, then reset.

## Consequences

- Daily scheduled builds publish only the KDE default (`latest`); variant builds beyond that happen on pushes to `main` and manual dispatch, to cap CI cost.
- A fix landing on `main` reaches every variant at once; there is nothing to cherry-pick, and nothing to rebase.
- Long-lived feature branches are unsupported: experiments are short-lived topic branches (or the beta lane), merged or deleted.
