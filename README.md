# homebrew-tap

Homebrew tap for [molcajete](https://github.com/molcajete-dev/molcajete), [molcajete-sunshine](https://github.com/molcajete-dev/molcajete-sunshine), and [molcajete-voxl](https://github.com/molcajete-dev/molcajete-voxl) (macOS Apple Silicon with VideoToolbox and Linux `x86_64` / `aarch64`).

## Install

```sh
brew tap molcajete-dev/tap

# Core daemon (molcajeted) + gateway (molcajete-gateway)
brew install molcajete-dev/tap/molcajete
brew services start molcajete

# Optional: run molcajete-gateway as a background service
brew install molcajete-dev/tap/molcajete-gateway
brew services start molcajete-gateway

# Optional: Sunshine / Apollo / Moonlight external protocol plugin
brew install molcajete-dev/tap/molcajete-sunshine
brew services start molcajete-sunshine

# Optional: voxl external protocol plugin
brew install molcajete-dev/tap/molcajete-voxl
brew services start molcajete-voxl
```

## Formulae

- `molcajete`: installs `molcajeted`, `molcajete-gateway`, and the `molcajeted` background service (`$(brew --prefix)/etc/molcajete/`).
- `molcajete-gateway`: background service wrapper for `molcajete-gateway`.
- `molcajete-sunshine`: installs `molcajete-sunshine` and its background service (listening on `127.0.0.1:4830` by default).
- `molcajete-voxl`: installs `molcajete-voxl` and its background service (listening on `127.0.0.1:4832` by default).
