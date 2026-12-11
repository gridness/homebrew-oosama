# homebrew-oosama

My tap repository with formulas and casks I use

## Install

```bash
brew tap Gridness/oosama
brew install <formula>
```

Install the itch.io Butler CLI on macOS or Linux with:

```bash
brew install gridness/oosama/butler
```

Install Cloudflare's `cf` CLI on macOS or Linux.

```bash
brew install gridness/oosama/cloudflare-cli
cf --version
```

Install the Impeccable CLI on macOS or Linux with:

```bash
brew install gridness/oosama/impeccable
```

To use the Homebrew binary with an existing Impeccable skill installation, set
`IMPECCABLE_BIN` in the environment that launches your agent:

```bash
export IMPECCABLE_BIN="$(brew --prefix impeccable)/bin/impeccable"
```

Install NoSpeaker on macOS 12 or later with a Force Touch trackpad:

```bash
brew install gridness/oosama/nospeaker
```

Install Allpaper on an Apple Silicon Mac to use animated desktop and lock-screen wallpapers.

```bash
brew install gridness/oosama/allpaper
allpaper start
```

Install ZZZapper (`ZZZapper.app` menu-bar watcher and `zzzapper-watch` CLI) on Apple Silicon macOS:

```bash
brew install --cask gridness/oosama/zzzapper
```

## Upgrade

```bash
brew upgrade <formula>
```

## Automated updates

SpacetimeDB checks for new releases every six hours and pushes formula updates
directly to `main`.

Cloudflare CLI checks npm's `latest` tag every six hours, verifies the published
archive, and pushes formula updates directly to `main`.

Butler checks itch.io's stable download channels every six hours. When all four
macOS and Linux channels agree on a newer release, it validates their archives
and pushes the new version and checksums directly to `main`.

Impeccable checks for stable engine releases every six hours. It verifies the
macOS and Linux binaries for ARM64 and x86-64 before pushing formula updates to
`main`.

NoSpeaker checks GitHub for stable releases every six hours, verifies the
macOS archive, and pushes formula updates directly to `main`.

The workflows also support manual runs from the GitHub Actions tab.
