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

You need SSH access to GitHub for the tap and the module repositories.

```sh
brew tap manuelstolze/nautilus ssh://git@github.com/manuelstolze/homebrew-nautilus.git
brew trust --tap manuelstolze/nautilus
brew install nautilus-bridge nautilus-charts nautilus-logbook nautilus-library nautilus-lookout
```

Homebrew asks for confirmation unless you pass `--yes`. `--build-from-source` is
not needed.

Next, set up your records and deck with the [getting-started guide](docs/getting-started.md).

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

Work in the local tap, on a branch:

```sh
cd "$(brew --repository manuelstolze/nautilus)"
scripts/bump nautilus-logbook <tag>   # for example v0.2.0
brew reinstall nautilus-logbook
brew test nautilus-logbook
```

`scripts/bump` fails without changes when the tag does not exist, and prints
`unchanged` when the formula is already at that tag.

Where `brew test` cannot install its gems, run the same check directly and
compare the version with the formula's:

```sh
"$(brew --prefix)/bin/logbook" --version --json
```

Then commit, push, merge, and run `brew upgrade` on each machine.
