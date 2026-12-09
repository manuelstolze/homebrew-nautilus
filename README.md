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

## Bump a release

### Automatic bumps

A module release sends a notice to this tap. The `bump.yml` workflow runs
`scripts/receive-bump` and opens or updates one shared pull request with the
formula bumps. CI checks whether the installed module versions meet their
declared requirements. Review the pull request and merge it yourself; no
workflow merges it.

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

Then commit, push, merge, and run `brew upgrade` on each machine.
