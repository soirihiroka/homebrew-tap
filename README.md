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

[Shrimply](https://github.com/soirihiroka/shrimply) requires macOS 15 or later.
Dev supports both Intel and Apple Silicon. Tumbleweed 0.2.1 is available for
Apple Silicon. Intel support starts with the first Tumbleweed release that
ships both Mac archives. Homebrew selects the matching archive automatically.

```sh
brew install --cask soirihiroka/tap/shrimply
brew install --cask soirihiroka/tap/shrimply-dev
```

The two channels can be installed together. Both casks remove quarantine
on installation and upgrade because the apps are ad-hoc signed. This bypasses
the Gatekeeper quarantine check.

The macOS release workflow updates the tap after publishing both ZIPs.
A daily check at 06:17 UTC retries missed updates. Each architecture has its
own SHA-256 checksum.
