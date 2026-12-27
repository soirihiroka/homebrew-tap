# Soiri's Homebrew tap

## Craic

[Craic](https://github.com/soirihiroka/craic) for Apple Silicon and macOS 14+.

```sh
brew install --cask soirihiroka/tap/craic
```

```sh
brew update
brew upgrade --cask soirihiroka/tap/craic
```

Craic is ad-hoc signed. The cask removes quarantine on install and upgrade.
The tap checks daily for new Craic development builds.

## Shrimply

[Shrimply](https://github.com/soirihiroka/shrimply) for Apple Silicon and macOS 15+.

Install Tumbleweed or Dev. The two channels can be installed together.

```sh
brew install --cask soirihiroka/tap/shrimply
brew install --cask soirihiroka/tap/shrimply-dev
```

```sh
brew update
brew upgrade --cask soirihiroka/tap/shrimply
brew upgrade --cask soirihiroka/tap/shrimply-dev
```

Both casks remove quarantine automatically on every install and upgrade because
Shrimply is ad-hoc signed. This bypasses the Gatekeeper quarantine check.
To apply the hook to an existing Tumbleweed installation, run

```sh
brew update
brew reinstall --cask soirihiroka/tap/shrimply
```

The Shrimply macOS CI calls this tap's reusable updater after successfully
publishing a release. A deploy key scoped to this tap authorizes the update.
The daily check at 06:17 UTC remains as a fallback. Both paths use Homebrew
livecheck and `brew bump-cask-pr`, selecting the newest release with a completed Apple Silicon ZIP
for each channel. Automated commits use UTC author and committer dates.
