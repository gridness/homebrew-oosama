# homebrew-oosama

My tap repository with formulas and casks I use

## Install

```bash
brew tap Gridness/oosama
brew install <formula>
```

Install DeskDive on macOS or Linux with:

```bash
brew install gridness/oosama/deskdive
```

Install the itch.io Butler CLI on macOS or Linux with:

```bash
brew install gridness/oosama/butler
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

Install Allpaper (menu bar app + `allpaper` CLI) on an Apple Silicon Mac to use animated desktop and lock-screen wallpapers:

```bash
brew install --cask gridness/oosama/allpaper
xattr -dr com.apple.quarantine /Applications/Allpaper.app
allpaper start
```

Install Touchy (menu bar app + `touchy` CLI) on an Apple Silicon Mac with a built-in trackpad:

```bash
brew install --cask gridness/oosama/touchy
xattr -dr com.apple.quarantine /Applications/Touchy.app
```

## Upgrade

```bash
brew upgrade <formula>
```

## Automated updates

### Third-party upstreams (scheduled)

DeskDive checks GitHub for stable releases every six hours, verifies the macOS
and Linux release archives against GitHub digests and `SHA256SUMS`, inspects
their executables, and pushes formula updates directly to `main`.

SpacetimeDB checks for new releases every six hours and pushes formula updates
directly to `main`.

Butler checks itch.io's stable download channels every six hours. When all four
macOS and Linux channels agree on a newer release, it validates their archives
and pushes the new version and checksums directly to `main`.

Impeccable checks for stable engine releases every six hours. It verifies the
macOS and Linux binaries for ARM64 and x86-64 before pushing formula updates to
`main`.

NoSpeaker checks GitHub for stable releases every six hours, verifies the
macOS archive, and pushes formula updates directly to `main`.

### Reusable release bumper (first-party apps)

`allpaper`, `touchy`, `upsclr`, and `cargo-cleaner` bump this tap through the
reusable workflow `.github/workflows/bump.yml`:

```yaml
update-homebrew:
  needs: build-and-publish
  if: always() && needs.build-and-publish.result == 'success'
  uses: gridness/homebrew-oosama/.github/workflows/bump.yml@main
  with:
    file: Casks/<name>.rb # or Formula/<name>.rb
    version: ${{ needs.build-and-publish.outputs.version }}
    # sha256 is optional; omit for multi-arch files or to read digests from GitHub Releases
  secrets:
    token: ${{ secrets.HOMEBREW_TAP_TOKEN }}
```

The workflow skips forks, prereleases, and downgrades, checks syntax with
`ruby -c`, and retries push with `git pull --rebase`. You can also run a manual
bump from the Actions tab via `Manual bump`.
