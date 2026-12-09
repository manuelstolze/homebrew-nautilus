# homebrew-nautilus

Homebrew tap: formulas that install the Nautilus modules from their release tags.

New here? Follow the [getting-started guide](docs/getting-started.md).

| Formula | Command |
| --- | --- |
| `nautilus-bridge` | `bridge` |
| `nautilus-charts` | `charts` |
| `nautilus-logbook` | `logbook` |
| `nautilus-library` | `library` |
| `nautilus-lookout` | `lookout` |

Each command runs on Homebrew's `node@26`, whatever Node your shell has active.

## Install

Install the public tap and trust it before installing the formulas:

```sh
brew tap manuelstolze/nautilus
brew trust --tap manuelstolze/nautilus
brew install nautilus-bridge nautilus-charts nautilus-logbook nautilus-library nautilus-lookout
```

Homebrew asks for confirmation unless you pass `--yes`. `--build-from-source` is
not needed.

Next, set up your records and deck with the [getting-started guide](docs/getting-started.md).

## Switch an existing tap

If your tap uses SSH, you can switch it to the public HTTPS remote:

```sh
brew tap --custom-remote manuelstolze/nautilus https://github.com/manuelstolze/homebrew-nautilus
```

Keeping the SSH remote also still works. Switching is optional.

## Update

```sh
brew update
brew upgrade
```

## Uninstall

```sh
brew uninstall nautilus-bridge nautilus-charts nautilus-logbook nautilus-library nautilus-lookout
brew untap manuelstolze/nautilus
```

## Switch from linked checkouts

Remove the five links in `~/.local/bin`, so they no longer shadow the Homebrew
commands. Check first that they are links into your checkouts:

```sh
ls -l ~/.local/bin/{bridge,charts,logbook,library,lookout}
rm ~/.local/bin/{bridge,charts,logbook,library,lookout}
```

Then [install](#install), open a new shell, and run `bridge deck init` so the
deck links point at the installed Bridge.

## How a PR lands

For a formula PR, wait until the `tests` check passes, then ask the change owner
to add the `pr-pull` label. The bottle checksums exist only after CI builds the
bottles. The merge button cannot add the commit that records those checksums.

The `pr-pull` label starts the publish workflow. It uploads the bottles, adds or
updates each formula's `bottle do` block, pushes that commit to `main`, and
closes the PR. The PR shows as closed by the workflow, and its commits are on
`main`. Do not merge a formula PR with the merge button.

If publishing fails, fix the cause, then remove and re-add `pr-pull`, or run
`gh workflow run publish.yml -f pull_request=<N>`. The workflow leaves a failed
PR open. PRs that do not change a formula still land with the merge button.

If a formula PR was merged with the merge button, its formula is on `main`
without a bottle. Run `gh workflow run publish.yml -f pull_request=<N> -f merged=true`.
It downloads the bottles from the PR's `tests` run, adds the `bottle do` block,
and pushes it to `main`.

On macOS 26 or newer with Apple Silicon, Homebrew pours a bottle. Older macOS
versions and Intel Macs build from source.

## Bump a release

### Automatic bumps

A module release sends a notice to this tap. The `bump.yml` workflow runs
`scripts/receive-bump` and opens or updates one shared pull request with the
formula bumps. CI checks whether the installed module versions meet their
declared requirements. The `tests` workflow builds bottles for changed formulas
and keeps them as artifacts. `scripts/bump` removes an old `bottle do` block
when it changes a formula's version. After checks pass, ask the change owner to
add `pr-pull`; do not merge the formula PR with the merge button.

The bump workflow uses the `NAUTILUS_TAP_TOKEN` secret to push and open pull
requests. Module repositories also use it to send release notices. The tap needs
Contents and Pull requests read/write access. The current token grants Contents
and Pull requests read/write access to all six selected repositories, plus
Metadata read access. It is stored as `NAUTILUS_TAP_TOKEN` in the tap and each
module repository. The style and compatibility workflows fetch public source
tarballs without a read token. The module repositories therefore have more write
access than these workflows need.

### Manual fallback

Run the compatibility check before a manual bump. Then work in the local tap,
on a branch:

```sh
cd "$(brew --repository manuelstolze/nautilus)"
scripts/check-compat
scripts/bump nautilus-logbook <tag>   # for example v0.2.0
brew reinstall nautilus-logbook
brew test nautilus-logbook
```

`scripts/bump` pins the downloaded release tarball by its SHA-256 checksum. It
fails without changes when the tag does not download, and prints `unchanged`
when the formula is already at that tag.

Where `brew test` cannot install its gems, run the same check directly and
compare the version with the formula's:

```sh
"$(brew --prefix)/bin/logbook" --version --json
```

Then commit and push the formula PR. After its checks pass, ask the change
owner to add `pr-pull`; run `brew upgrade` on each machine after it lands.
