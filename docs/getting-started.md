# Getting started with Nautilus from Homebrew

This guide takes you from `brew install` to your first specified change. It is
for a person who installs the Nautilus modules from this tap, not from source
checkouts, and who has SSH access to the Nautilus repositories.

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
