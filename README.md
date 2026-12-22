# homebrew-tap

Homebrew tap for [Cliq](https://github.com/DuroCodes/cliq) and [Clippy](https://github.com/DuroCodes/clippy), compiled from source on macOS and installed directly into `/Applications` (with CLI binaries linked into `PATH`).

## Install

```sh
brew install durocodes/tap/cliq
brew install durocodes/tap/clippy
```

Or tap once:

```sh
brew tap durocodes/tap
brew install cliq clippy
```

## Casks

| Cask | Description | Dependencies |
| --- | --- | --- |
| `cliq` | Tiny cross-platform autoclicker | `rust` |
| `clippy` | Tiny video crop and trim tool | `ffmpeg`, `rust` |
