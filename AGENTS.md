# AGENTS.md

## Purpose

This private Homebrew tap installs the five Nautilus modules from checked release
tags, outside any checkout. It is an install route, not a public release.

## Layout

- `Formula/nautilus-<module>.rb`: one formula per module. It installs the source
  tree into `libexec` and writes the `<module>` command. Every formula carries a
  one-line caveat that points to `docs/getting-started.md` on `main`.
- `docs/getting-started.md`: the guide from `brew install` to a first specified
  change, for macOS only.
- `scripts/bump`: pins a formula to a release tag.
- `.github/workflows/style.yml`: runs `brew style`.

## Bump workflow

1. Run `scripts/bump <formula> <tag>` with an explicit tag. Never pick the highest
   version number: tags from before the restart at `v0.1.0` are higher.
2. Run `brew reinstall <formula>` from the local tap.
3. Run `brew test <formula>`, or `<module> --version --json` where `brew test`
   cannot install its gems.
4. Commit, push, and after the merge run `brew upgrade`.

## Commits and branches

- Commits: `<emoji> <type>(<scope>): <subject>`
- Branches: `<type>/<scope>_<slug>`

## Checks

- `brew style Formula/ scripts/`, as CI does inside the tap. Outside a tap it
  reports cops that do not apply to formulas.
- `shellcheck scripts/bump`: `brew style` skips scripts without `.sh`.
