# T-Rex Labs Homebrew tap

Homebrew packages for [T-Rex Labs](https://github.com/T-RexLabs).

## Rexy for macOS

This preview builds [Rexy Terminal](https://github.com/T-RexLabs/rexy/tree/d116622a8c3daa071147de42a151ff108970f044) from a checksummed source archive on macOS. Apple Silicon uses Homebrew’s Rust package. Intel Macs use a temporary, checksummed Rust 1.89 toolchain because Homebrew has [stopped building Intel bottles](https://docs.brew.sh/Support-Tiers). The initial compilation can take several minutes.

While this tap is private, use a GitHub account with access and a configured SSH key.

```sh
brew tap t-rexlabs/tap git@github.com:T-RexLabs/homebrew-tap.git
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
