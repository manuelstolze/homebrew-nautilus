# AGENTS.md

## Purpose

This Homebrew tap installs the five Nautilus modules from checked release
tarballs, outside any checkout. It is an install route, not a public release.

## Layout

- `Formula/nautilus-<module>.rb`: one formula per module. It installs the source
  tree into `libexec` and writes the `<module>` command. Every formula carries a
  one-line caveat that points to `docs/getting-started.md` on `main`.
- `docs/getting-started.md`: the guide from `brew install` to a first specified
  change, for macOS only.
- `scripts/bump`: pins a formula to a release tarball by its SHA-256 checksum.
- `scripts/receive-bump`: checks a release notice and updates the shared bump PR.
- `scripts/check-compat`: checks version requirements for installed commands.
- `.github/workflows/bump.yml`: receives module release notices.
- `.github/workflows/compat.yml`: checks formula compatibility on pull requests.
- `.github/workflows/style.yml`: runs `brew style` and ShellCheck.
- `.github/workflows/tests.yml`: builds changed formula bottles on macOS 26.
- `.github/workflows/publish.yml`: publishes bottles when a PR gets `pr-pull`.
- `.github/pull_request_template.md`: reminds reviewers how formula PRs land.

## Bump workflow

1. A module release notice starts `scripts/receive-bump`. It adds one commit to
   the shared `build/bump-formulas` branch and opens or updates one pull request.
   After `tests` passes, ask the change owner to add `pr-pull`. The publish
   workflow lands formula PRs; do not use the merge button.
2. The bump workflow uses `NAUTILUS_TAP_TOKEN` to push and open pull requests.
   The tap needs Contents and Pull requests read/write access. CI fetches public
   module release tarballs without a read token. The current token grants
   Contents and Pull requests read/write on all six selected repositories, plus
   Metadata read, and is stored as `NAUTILUS_TAP_TOKEN` in the tap and each
   module repository.
3. For a manual bump, first run `scripts/check-compat`, then
   `scripts/bump <formula> <tag>` with an explicit tag. It removes an old
   bottle block when it changes the version. Never pick the highest version
   number: tags from before the restart at `v0.1.0` are higher.
4. Run `brew reinstall <formula>` from the local tap.
5. Run `brew test <formula>`, or `<module> --version --json` where `brew test`
   cannot install its gems.
6. Commit and push the formula PR. After checks pass, ask the change owner to
   add `pr-pull`; after it lands, run `brew upgrade`.

## Formula PR landing

Never use the merge button or run `gh pr merge` on a PR that changes `Formula/`.
Wait for the `tests` check, then ask the change owner to add `pr-pull`.

## Commits and branches

- Commits: `<emoji> <type>(<scope>): <subject>`
- Branches: `<type>/<scope>_<slug>`

## Checks

- `brew style Formula/ scripts/`, as CI does inside the tap. Outside a tap it
  reports cops that do not apply to formulas.
- `shellcheck scripts/*`: `brew style` skips scripts without `.sh`.
