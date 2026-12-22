# homebrew-tap

Homebrew formulas for [Cliq](https://github.com/DuroCodes/cliq) and [Clippy](https://github.com/DuroCodes/clippy), compiled from source on macOS.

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

## Formulas

| Formula  | Description                     | Runtime deps |
| -------- | ------------------------------- | ------------ |
| `cliq`   | Tiny cross-platform autoclicker | —            |
| `clippy` | Tiny video crop and trim tool   | `ffmpeg`     |

## App bundles

Each formula also builds a `.app` bundle inside its Cellar prefix. Link them into `/Applications` if you want to launch them outside the terminal:

```sh
ln -sf "$(brew --prefix cliq)/Cliq.app" /Applications/Cliq.app
ln -sf "$(brew --prefix clippy)/Clippy.app" /Applications/Clippy.app
```
