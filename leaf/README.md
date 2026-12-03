# leaf

## Overview

leaf configuration managed by this repository.

Managed files:

- `config.toml`
- `themes/ocean-clear.toml`

`dots link` links them into the XDG config path.

## Getting Started

```sh
dots link
```

## Setup / Basic Usage

Config path:

```txt
~/.config/leaf/config.toml
```

Current config uses:

- `themes/ocean-clear.toml` theme
    - It is the `ocean` theme with a transparent background.
    - `"reset"` uses the terminal default background, so terminal opacity shows through.
    - It is set by path. Reason: leaf 1.28 does not look up theme names in `themes/`.
- `coda +{$line} {$path}` as Ctrl+E editor
- file watch mode enabled

## Important Commands

```sh
leaf
```

## Trouble Shooting

Confirm the symlink:

```sh
readlink "$HOME/.config/leaf/config.toml"
```

If the setting is not reflected, confirm leaf is reading the expected XDG config path.

## My Recommendation

Keep this file minimal. The original generated sample had duplicate `watch` keys, which is invalid TOML and should not be committed as-is.
