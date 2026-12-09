# KDE Plasma Headset Switcher (`com.arkanis.headsetswitcher`)

A **KDE Plasma 6** widget for the desktop, panel (taskbar), and System Tray that lets you switch both **audio output (headphones)** and **input (microphone)** to a selected USB headset in a single click.

![USB Headset Switcher screenshot](assets/screenshot.png)

## Features

- Automatic discovery of USB headsets with paired audio output and microphone (via the native `org.kde.plasma.private.volume` / PipeWire API).
- One click sets both the default audio output and the default microphone to the selected headset.
- Moves active audio streams from physical devices to the newly selected headset while preserving virtual devices such as EasyEffects.
- Volume and mute status preview with quick mute toggle buttons for headphones and microphone.
- Mismatch detection when output and microphone are set to different devices.
- Flexible placement: shows the full headset list on the desktop, or a compact monochrome icon on a panel or in the System Tray (left-click toggles the switcher popup, middle-click toggles microphone mute).
- Status indicator dot on the panel/tray icon (red when the active microphone is muted, amber when output and microphone are on different devices).
- Content-fitted popup height when placed directly on a panel.
- Dedicated **Show icon in System Tray** setting (synchronized across widget instances) that hides only the System Tray icon while keeping any standalone panel or desktop widget visible.
- Keyboard navigation (`Tab`, `Enter`, `Space`) and screen reader accessibility support.
- Configuration options: USB-only filtering, hiding devices, and custom display names.

## Requirements

- **KDE Plasma 6** (with `kpackagetool6`)
- **PipeWire** or **PulseAudio** with Plasma's audio module (`plasma-pa` / `org.kde.plasma.private.volume`)
- `git`

## Installation

### Option 1: From GitHub Releases (`.plasmoid`)

Download the latest `com.arkanis.headsetswitcher-*.plasmoid` file from the [Releases](https://github.com/Arkanista/KDE-Plasma-Headset-Switcher/releases) page and install it:

```bash
kpackagetool6 -t Plasma/Applet -i com.arkanis.headsetswitcher-*.plasmoid
```

To upgrade an existing installation from a downloaded `.plasmoid` package:

```bash
kpackagetool6 -t Plasma/Applet -u com.arkanis.headsetswitcher-*.plasmoid
```

### Option 2: From Source

```bash
git clone https://github.com/Arkanista/KDE-Plasma-Headset-Switcher.git
cd KDE-Plasma-Headset-Switcher
./install.sh
```

## Updating

```bash
git pull
./install.sh
```

> **Tip:** If the widget is already loaded in your current Plasma session, restart Plasma Shell after updating so Plasma reloads the updated QML files and config schema from disk (`systemctl --user restart plasma-plasmashell`, or `plasmashell --replace >/dev/null 2>&1 & disown` if `plasmashell` runs outside systemd).

## Uninstalling

```bash
./install.sh --uninstall
```

## Adding to KDE Plasma (Desktop, Panel, or System Tray)

- **Desktop**: Right-click on the desktop and select **Add or Manage Widgets…** (or **Add Widgets…**), search for **USB Headset Switcher**, and drag it onto your desktop.
- **Panel directly**: Right-click the panel and select **Add or Manage Widgets…**, then drag **USB Headset Switcher** onto the panel. Left-click opens a compact popup sized tightly to the detected headsets; middle-click toggles microphone mute. (If you prefer using only the panel icon, you can hide the duplicate System Tray icon in Settings.)
- **System Tray**: Right-click the System Tray expander arrow → **Configure System Tray…** → **Entries**, find **USB Headset Switcher** (under *Hardware*), and set it to **Always shown** or **Shown when relevant**. Note that the System Tray uses Plasma's shared tray popup window size.

## Configuration

Right-click the widget and select **Configure USB Headset Switcher…** to:
- enable or disable USB-only filtering,
- require both headphones and microphone to be present,
- toggle moving active audio streams on switch,
- enable or disable automatic microphone hardware wake-up on switch (helps USB wireless headsets whose hardware capture mixer stays silent after sleep),
- show or hide the System Tray icon (affects only the System Tray icon, not standalone panel or desktop instances),
- hide specific devices or assign custom display names.

## Standalone Window Preview

```bash
plasmawindowed com.arkanis.headsetswitcher
```

## Building a `.plasmoid` Package

```bash
./build-plasmoid.sh
```

## License

Licensed under [GPL-3.0-or-later](LICENSE).
