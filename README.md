# homebrew-oosama

My tap repository with formulas and casks I use

## Install

```bash
brew tap Gridness/oosama
brew install <formula>
```

Install the Rea CLI with:

```bash
brew install gridness/oosama/rea
rea setup
```

Rea installs as a standalone binary distribution with its runtime and dependencies
included. Homebrew does not install Node.js, npm, or Bun. Native analysis uses a
separately configured Hopper, Ghidra, or IDA installation. See the
[upstream setup guide](https://github.com/morluto/rea/blob/main/docs/installation.md).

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

Rea checks for new stable releases every six hours and builds standalone archives
for macOS and Linux on ARM64 and x86-64. Each build tests the CLI, a JavaScript
analysis worker, agent setup, native PTY support, and the MCP server with runtime
tools absent from `PATH`. It publishes all four archives as a release in this tap
and pushes the formula URLs, version, and checksums directly to `main`.

Butler checks itch.io's stable download channels every six hours. When all four
macOS and Linux channels agree on a newer release, it validates their archives
and pushes the new version and checksums directly to `main`.

Impeccable checks for stable engine releases every six hours. It verifies the
macOS and Linux binaries for ARM64 and x86-64 before pushing formula updates to
`main`.

NoSpeaker checks GitHub for stable releases every six hours, verifies the
macOS archive, and pushes formula updates directly to `main`.

The workflows also support manual runs from the GitHub Actions tab.
