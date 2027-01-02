# T-Rex Labs Homebrew tap

Homebrew packages for [T-Rex Labs](https://github.com/T-RexLabs).

## Rexy Terminal for macOS

This preview builds [Rexy Terminal](https://github.com/T-RexLabs/rexy/tree/d116622a8c3daa071147de42a151ff108970f044) from a checksummed source archive on macOS. Apple Silicon uses Homebrew’s Rust package. Intel Macs use a temporary, checksummed Rust 1.89 toolchain because Homebrew has [stopped building Intel bottles](https://docs.brew.sh/Support-Tiers). The initial compilation can take several minutes.

Install Rexy directly with [Homebrew](https://brew.sh/). The command adds this public tap automatically.

```sh
brew install t-rexlabs/tap/rexy
rexy --version
rexy --offline doctor --json
```

Homebrew identifies this preview as `0.2.0-pre1` so it can upgrade to the first stable `0.2.0` package. Rexy itself reports the source version `0.2.0`. Run `rexy --offline` in a project to try it without credentials. If you have an older source install, use `type -a rexy` to check which copy your shell selects.

## Updates

To check for an update, run `brew update` and then `brew outdated rexy`. Finish active tasks before upgrading. The next launch can restart the shared workspace servers.

```sh
brew upgrade rexy
```

For release announcements, select **Watch → Custom → Releases** on [Rexy](https://github.com/T-RexLabs/rexy). That subscription also covers SDK releases.

Run `brew uninstall rexy` to remove the package. User settings and sessions live outside the Homebrew installation.

## Rexy Desktop for macOS

Install the native app independently of Rexy Terminal. Select full Xcode 26 or
newer before installing. The formula builds from checksummed source, resolves
the pinned Swift and Rust dependencies and signs the app locally. Apple silicon
uses Homebrew Rust. Intel uses the same temporary Rust toolchain as Terminal.

```sh
brew install t-rexlabs/tap/rexy-desktop
brew test t-rexlabs/tap/rexy-desktop
rexy-desktop --version
rexy-desktop
```

The launcher opens `$(brew --prefix rexy-desktop)/libexec/Rexy.app`. Keep the app
there so the launcher follows upgrades. Desktop uses its own private helpers.
The `rexy` and `rexy-server` commands still belong to Terminal.

Quit Desktop before updating. Check **Settings → Advanced** after reopening.
A rebuilt local signature can require you to reconnect a saved key or renew
a macOS permission.

```sh
brew update
brew upgrade t-rexlabs/tap/rexy-desktop
rexy-desktop
```

Quit and run `brew uninstall t-rexlabs/tap/rexy-desktop` to remove only Desktop.
Homebrew leaves projects, conversation history, Library items and settings in place.
