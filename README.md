# wps-closer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)
[![Python](https://img.shields.io/badge/Python-3.14+-blue.svg)](https://www.python.org/)

`wps-closer` permanently kills `WPS Office` background processes on **X11** the moment you close its last window (click the `X` button), so nothing keeps running in the background.

## Overview

`WPS Office` is a popular `Microsoft Office` alternative on Linux, but it is proprietary and tends to keep background services running (updaters, cloud sync, quick-launch helpers) even after you close the window. For privacy-conscious users handling sensitive documents, that lingering footprint is undesirable.

`wps-closer` is a small background daemon for X11. It watches the list of open windows and, as soon as the last `WPS Office` window is closed, it kills the WPS process. No GUI, no menu bar — it just runs and cleans up after you.

## Features

- **Watch WPS windows over X11** — reads the window manager's `_NET_CLIENT_LIST` via `python-xlib` and tracks `wpsoffice` windows.
- **Kill on last close** — when the final WPS window is unmapped (closed), it runs `flatpak kill cn.wps.wps_365`.
- **Runs as a systemd user service** — starts on login and auto-restarts on failure (`Restart=on-failure`, `RestartSec=5`).
- **Zero manual steps** — once installed it runs in the background; you just close the window as normal.
- **Self-contained install** — runtime dependencies are vendored in `packages/`, so no venv or `pip` is required at runtime.
- **One-line install / uninstall** — `install.sh` and `uninstall.sh` set up and tear down everything.

## Requirements

- Linux running an **X11** session (it uses the Xlib/X11 API, not Wayland)
- **WPS Office installed as the Flatpak** with app ID `cn.wps.wps_365` (the kill command is `flatpak kill cn.wps.wps_365`)
- `systemd` (for the per-user service)

## Installation

- **uv**

```bash
git clone https://github.com/dorisivity/wps-closer.git
cd wps-closer
./install.sh
```

The installer will:

1. Copy the source and vendored dependencies into `~/.local/share/wps-closer`
2. Create a `wps-closer` command in `~/.local/bin`
3. Generate `~/.config/systemd/user/wps-closer.service` (substituting your `$HOME`) and start it
4. Install a `~/.config/autostart` entry so the service starts at login

Verify it is running:

```bash
systemctl --user status wps-closer.service
```

## Usage

There is nothing to operate. Once installed, `wps-closer` runs in the background and watches WPS Office windows. When you close the last WPS window (click the `X` button), the `WPS Office` processes are killed automatically.

To run it in the foreground (e.g. to watch the logs) instead of via the service:

```bash
python3 src/wps_closer/__main__.py
```

## Configuration

There is no user configuration file — behavior is built into the program. The key values it relies on are:

| Item                 | Value                                       |
| -------------------- | ------------------------------------------- |
| WPS X11 window class | `wpsoffice`                                 |
| Kill command         | `flatpak kill cn.wps.wps_365`               |
| systemd service      | `~/.config/systemd/user/wps-closer.service` |
| Command              | `~/.local/bin/wps-closer`                   |

## Uninstall

```bash
./uninstall.sh
```

This stops and disables the systemd service, removes the `~/.local/bin/wps-closer` symlink, the installed files under `~/.local/share/wps-closer`, and the autostart entry.

## Development

The project uses [`uv`](https://github.com/astral-sh/uv) as the build backend and lockfile. Runtime dependencies are pinned in `requirements.txt` and vendored into `packages/`.

```bash
uv sync                  # create .venv from the lockfile
python3 src/wps_closer/__main__.py   # run in the foreground
```

## License

Released under the [MIT License](./LICENSE).
