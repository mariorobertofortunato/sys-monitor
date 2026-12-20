# System Monitor

A GNOME Shell extension for compact, real-time system monitoring in the top panel and popup.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![GNOME](https://img.shields.io/badge/GNOME-45--51-4a90d9.svg)

## Features

- **CPU usage and temperature** - usage in the panel, with history and temperature in the popup
- **GPU monitoring** - NVIDIA (`nvidia-smi`), AMD (DRM sysfs), and Intel (`intel_gpu_top`)
- **RAM and swap** - usage percentages in the panel and details in the popup
- **Network speeds** - live upload and download speeds
- **History graphs** - CPU, GPU, RAM, swap, and network metrics in the popup
- **Configurable display** - choose panel metrics, popup graphs, refresh interval, and whether panel values are shown

The compact layout is the only layout. Status colors are always enabled; there is no
monochrome option. Panel and popup visibility remain independently configurable.

## Panel and popup

The panel shows icon-based CPU, RAM, swap, and network metrics. Disable **Show values**
to show only the icons. Click the panel button to open the popup; the popup contains
the graphs and detailed readings.

## Installation

This fork has its own extension UUID and is independently maintained. To build and
install it from source:

```bash
git clone https://github.com/mariorobertofortunato/sys-monitor.git
cd sys-monitor
make pack
```

The installer enables the extension. If GNOME does not load it immediately, log out
and back in, then enable it from Extensions or run:

```bash
gnome-extensions enable sysmonitor@mariorobertofortunato
```

To build the distributable ZIP without installing:

```bash
make pack-zip
```

The package is written to `dist/sysmonitor@mariorobertofortunato.shell-extension.zip`.

## Configuration

Open **Extensions → System Monitor → Settings**:

| Setting | Description | Default |
|---------|-------------|---------|
| Refresh interval | Update frequency (1-10 seconds) | 2s |
| Show values | Show numbers next to panel icons | Enabled |
| Panel: CPU | Display CPU usage in the panel | Enabled |
| Panel: RAM | Display RAM usage in the panel | Enabled |
| Panel: Swap | Display swap usage in the panel | Enabled |
| Panel: Network | Display upload and download speeds in the panel | Enabled |
| Popup: CPU graph | Display the CPU graph and temperature | Enabled |
| Popup: RAM graph | Display the RAM graph | Enabled |
| Popup: GPU graph | Display GPU load when supported | Enabled |
| Popup: Swap graph | Display the swap graph | Enabled |
| Popup: Network graphs | Display upload and download graphs | Enabled |

## Requirements

- **GNOME Shell:** 45, 46, 47, 48, 49, 50, or 51
- **GPU support (optional):**
  - NVIDIA: `nvidia-smi` must be in `PATH`
  - AMD: `gpu_busy_percent` sysfs interface on a DRM card
  - Intel: `intel_gpu_top` from `intel-gpu-tools`; access to performance counters is required

The extension reads local system data from `/proc` and `/sys`. It has no external
runtime dependencies except the optional GPU utilities.

## Translations

UI strings use gettext. Translations are in `po/` and are compiled into the package
with `gnome-extensions pack --podir=po`.

- Spanish (Spain) is included in `po/es.po`.
- To add a language, copy `po/es.po` to `po/<lang>.po`, translate it, and run
  `./scripts/build-locale.sh`.

## Validation and packaging

Run syntax, schema, metadata, translation, and package-integrity checks with:

```bash
make check
```

Build the extension package with:

```bash
make pack-zip
```

## License and attribution

This project is derived from the MIT-licensed System Monitor extension by
[@talhasiddique7](https://github.com/talhasiddique7). MIT permits modification and
redistribution, including publication of derivative extensions, provided its
copyright and license notice are retained. See [LICENSE](LICENSE).

This fork is independently maintained by
[@mariorobertofortunato](https://github.com/mariorobertofortunato).
