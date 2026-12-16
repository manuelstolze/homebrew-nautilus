# Getting started with Nautilus from Homebrew

This guide takes you from `brew install` to your first specified change. It is
for a person who installs the Nautilus modules from this tap, not from source
checkouts.

It covers macOS with Homebrew only. Linux is not covered.

Each step lists the commands to run and links to the module's own docs for the
details.

## Glossary

- **Deck**: the folder where every Nautilus agent session starts, `~/nautilus`
  by default. It links the Bridge's skills for Claude Code and Pi.
- **Volume**: a Logbook Git repository that holds your change documents:
  specification, plan, and task list.
- **Catalog**: a Charts Git repository that lists your systems and repositories,
  with each repository's local path on this machine. A catalog's Git repository
  is often named `<name>-folio`.
- **Shelf**: a Library Git repository that holds knowledge entries, such as
  decisions, how-tos, and contacts.
- **Repository key**: the short uppercase prefix of a repository's change IDs,
  such as `ABC` in `ABC-0001`. The Logbook records it once per repository.
- **Root rule**: a volume, catalog, or shelf must lie outside the folder its
  module is installed in. With Homebrew, keep them out of `$(brew --prefix)`, for
  example under `~/nautilus-data`.

## Before you start

You need:

- **Git**, with a configured identity. Every Nautilus record is a Git
  repository, and each write commits. Configure your identity with:

  ```sh
  git config --global user.name "<name>"
  git config --global user.email "<email>"
  ```

- **Homebrew** on macOS. See [brew.sh](https://brew.sh).
- **Your code host's command line**, logged in: `gh auth login` for GitHub or
  `glab auth login` for GitLab. Agents open merge requests with it.
- **Claude Code**, logged in, so that `claude auth status` reports
  `loggedIn: true`. After the install below, run once:

  ```sh
  bridge settings --trust-repository on
  ```

  Claude then does not stop new worktrees at its trust question; see
  [Claude and repository trust](https://github.com/manuelstolze/nautilus-bridge/blob/main/guide/herdr-setup.md#claude-and-repository-trust).

To use Pi instead of Claude Code, see the Bridge's
[Herdr setup](https://github.com/manuelstolze/nautilus-bridge/blob/main/guide/herdr-setup.md#harness-models).

## Install

Tap the public repository, trust the tap, and install the five formulas:

```sh
brew tap manuelstolze/nautilus
brew trust --tap manuelstolze/nautilus
brew install nautilus-bridge nautilus-charts nautilus-logbook nautilus-library nautilus-lookout
```

On macOS 26 or newer with Apple Silicon, Homebrew pours a bottle. Older macOS
versions and Intel Macs build from source, which needs access to the npm registry
and takes longer.

Then open a new shell, so that `bridge`, `charts`, `logbook`, `library`, and
`lookout` are on your `PATH`. Check one:

```sh
bridge --version
```

The [README](../README.md#update) shows how to update and uninstall.

## Set up your records

Set up one Logbook volume, one Charts catalog, and one Library shelf, in that
order. For each, either create a new one or take one you already keep in Git.

Keep every data remote private: volumes, catalogs, and shelves describe your
work, and a shelf can hold contacts. For a new one, first create an empty private
repository on your code host, with no README and no first commit. Choose each
local path outside the module's install folder (the root rule); the examples use
`~/nautilus-data`. Replace the names, paths, and remotes with your own.

### 1. A Logbook volume

New volume: create an empty remote first, then initialize the volume and push
the initial commit. Create the parent folder if needed. Without a remote, omit
`--remote`; the volume stays on this machine.

```sh
mkdir -p ~/nautilus-data/logbook
logbook init private ~/nautilus-data/logbook/private --remote <url>
```

Existing volume: create the parent folder if needed, then copy it from its
remote.

```sh
mkdir -p ~/nautilus-data/logbook
logbook clone private ~/nautilus-data/logbook/private --remote <url>
```

See the Logbook's
[getting started](https://github.com/manuelstolze/nautilus-logbook/blob/main/docs/getting-started.md).

### 2. A Charts catalog

New catalog, pushed to an empty remote:

```sh
charts catalog create work --path ~/nautilus-data/charts/work --remote git@github.com:<owner>/<catalog-remote>.git
```

Existing catalog:

```sh
charts catalog clone work --path ~/nautilus-data/charts/work --remote git@github.com:<owner>/<catalog-remote>.git
```

`charts catalog list` shows it. See the Charts
[getting started](https://github.com/manuelstolze/nautilus-charts/blob/main/docs/getting-started.md).

### 3. A Library shelf

New shelf, pushed to an empty remote:

```sh
library shelf create work --path ~/nautilus-data/library/work --remote git@github.com:<owner>/<shelf-remote>.git
```

Existing shelf:

```sh
library shelf clone work --path ~/nautilus-data/library/work --remote git@github.com:<owner>/<shelf-remote>.git
```

`library shelf list` shows it. See the Library's
[getting started](https://github.com/manuelstolze/nautilus-library/blob/main/docs/getting-started.md).

## Set up your deck

Create the deck, `~/nautilus` by default, and go there:

```sh
bridge deck init
cd ~/nautilus
```

Start every agent session in the deck: run `claude` (or `pi`) from this folder.
The deck links the Bridge's skills, such as `bridge-specify`, where the harness
finds them; see [The deck](https://github.com/manuelstolze/nautilus-bridge/blob/main/guide/changes.md#the-deck).

## Add your first repository

Pick a code repository you have cloned, for example `~/code/shop-storefront`.
Add it to your catalog with its local path, which must be the root of a Git
repository:

```sh
charts add repository shop-storefront --catalog work \
  --data '{"name":"Shop storefront","description":"Storefront web app.","remote":"git@github.com:<owner>/shop-storefront.git","default-branch":"main"}' \
  --local-path ~/code/shop-storefront
```

Lookout needs the default branch to check the repository.

Then record its repository key in your volume:

```sh
logbook key add ABC --repo shop-storefront --volume private
```

A key is two to five uppercase letters or digits, starting with a letter.

For a guided entry instead, start a session in the deck and ask for the
`bridge-charts-onboard` skill. The Charts
[structure](https://github.com/manuelstolze/nautilus-charts/blob/main/docs/structure.md)
lists every entry field.

## Smoke test

```sh
bridge prepare shop-storefront --json
lookout check
```

`bridge prepare` reports the repository's ID, key, local path, and volume, and
its `needs_owner` list is empty. A `key-missing` item there means the key record
is missing. `lookout check` checks the agent readiness of every repository in
your catalog and saves the report; `lookout show` prints it again. A healthy row
has a status other than `not checked`. If a row says `not checked` with `no
default branch in Charts`, Charts has no default branch recorded for that
repository. Set it with:

```sh
charts set shop-storefront --catalog work --data '{"default-branch":"main"}'
```

See the Lookout's
[readiness checks](https://github.com/manuelstolze/nautilus-lookout/blob/main/docs/readiness.md).

## Your first change

Ask for a readiness change, which makes the repository agent-ready. Start
Claude Code in the deck and ask for it in your own words:

```sh
cd ~/nautilus
claude "Use bridge-specify for a readiness request for shop-storefront."
```

Inside Herdr, one command opens that session for you; outside Herdr it stops
with `not-in-herdr`:

```sh
bridge specify shop-storefront --readiness
```

The session drafts a specification and a plan from the Lookout's missing checks,
and records them in your volume. You approve the specification and plan, then
the task list. Only then can an agent implement the change. See
[The life of a change](https://github.com/manuelstolze/nautilus-bridge/blob/main/guide/overview.md#the-life-of-a-change).

## To delegate

This section is optional: every step above works without Herdr. To hand an
approved change to an agent that implements it in its own worktree, install
[Herdr](https://herdr.dev) and run your session in the deck inside it. See the
Bridge's [Herdr setup](https://github.com/manuelstolze/nautilus-bridge/blob/main/guide/herdr-setup.md)
and [delegate](https://github.com/manuelstolze/nautilus-bridge/blob/main/guide/delegate.md).

## Second machine

On each further machine, follow [Before you start](#before-you-start),
[Install](#install), and [Set up your deck](#set-up-your-deck) as above. Then
take the same records from their remotes instead of creating new ones:

```sh
charts catalog clone work --path ~/nautilus-data/charts/work --remote git@github.com:<owner>/<catalog-remote>.git
library shelf clone work --path ~/nautilus-data/library/work --remote git@github.com:<owner>/<shelf-remote>.git
```

For each Logbook volume, create the parent folder if needed, then clone it
from its remote:

```sh
mkdir -p ~/nautilus-data/logbook
logbook clone private ~/nautilus-data/logbook/private --remote <url>
```

Local paths stay on each machine, so record this machine's clone of each
repository:

```sh
charts set shop-storefront --catalog work --local-path ~/code/shop-storefront
```

Agents claim changes under the machine's name, the lowercased host name. When
that is not the name you want, set `NAUTILUS_MACHINE` in your shell profile, for
example `export NAUTILUS_MACHINE=laptop`; see the Bridge's
[environment variables](https://github.com/manuelstolze/nautilus-bridge/blob/main/guide/operations.md#environment-variables).

## Where to go next

Each module's repository and docs explain it in depth:

- [nautilus-bridge](https://github.com/manuelstolze/nautilus-bridge): the
  [overview](https://github.com/manuelstolze/nautilus-bridge/blob/main/guide/overview.md)
  of the whole stack and the
  [operations](https://github.com/manuelstolze/nautilus-bridge/blob/main/guide/operations.md)
  guide.
- [nautilus-charts](https://github.com/manuelstolze/nautilus-charts): the
  [getting started](https://github.com/manuelstolze/nautilus-charts/blob/main/docs/getting-started.md)
  and [structure](https://github.com/manuelstolze/nautilus-charts/blob/main/docs/structure.md).
- [nautilus-logbook](https://github.com/manuelstolze/nautilus-logbook): the
  [getting started](https://github.com/manuelstolze/nautilus-logbook/blob/main/docs/getting-started.md)
  and [structure](https://github.com/manuelstolze/nautilus-logbook/blob/main/docs/structure.md).
- [nautilus-library](https://github.com/manuelstolze/nautilus-library): the
  [getting started](https://github.com/manuelstolze/nautilus-library/blob/main/docs/getting-started.md)
  and [structure](https://github.com/manuelstolze/nautilus-library/blob/main/docs/structure.md).
- [nautilus-lookout](https://github.com/manuelstolze/nautilus-lookout): the
  [readiness checks](https://github.com/manuelstolze/nautilus-lookout/blob/main/docs/readiness.md)
  and [structure](https://github.com/manuelstolze/nautilus-lookout/blob/main/docs/structure.md).

Every command describes itself with `<command> describe --json`.

To update, run `brew update` and `brew upgrade`. When a module tells you to run
`git pull && npm ci`, that advice is for source checkouts: with Homebrew, run
`brew upgrade` instead.
