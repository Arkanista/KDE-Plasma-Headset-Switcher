# USB Headset Switcher (`com.arkanis.headsetswitcher`)

A **KDE Plasma 6** desktop widget that lets you switch both **audio output (headphones)** and **input (microphone)** to a selected USB headset in a single click.

![USB Headset Switcher screenshot](assets/screenshot.png)

## Features

- Automatic discovery of USB headsets with paired audio output and microphone (via the native `org.kde.plasma.private.volume` / PipeWire API).
- One click sets both the default audio output and the default microphone to the selected headset.
- Moves active audio streams from physical devices to the newly selected headset while preserving virtual devices such as EasyEffects.
- Volume and mute status preview with quick mute toggle buttons for headphones and microphone.
- Mismatch detection when output and microphone are set to different devices.
- Keyboard navigation (`Tab`, `Enter`, `Space`) and screen reader accessibility support.
- Configuration options: USB-only filtering, hiding devices, and custom display names.

## Requirements

- **KDE Plasma 6** (with `kpackagetool6`)
- **PipeWire** or **PulseAudio** with Plasma's audio module (`plasma-pa` / `org.kde.plasma.private.volume`)
- `git`

## Installation

```bash
git clone https://github.com/Arkanista/plasma-headset-switcher.git
cd plasma-headset-switcher
./install.sh
```

## Updating

```bash
git pull
./install.sh
```

> **Tip:** If the widget is already loaded in your current Plasma session, restart Plasma Shell (`systemctl --user restart plasma-plasmashell`) after updating so Plasma reloads the updated QML files from disk.

## Uninstalling

```bash
./install.sh --uninstall
```

## Adding to KDE Plasma (Desktop, Panel, or System Tray)

- **Desktop**: Right-click on the desktop and select **Add or Manage Widgets…** (or **Add Widgets…**), search for **USB Headset Switcher**, and drag it onto your desktop.
- **System Tray**: Right-click the System Tray expander arrow → **Configure System Tray…** → **Entries**, find **USB Headset Switcher** (under *Hardware*), and set it to **Always shown** or **Shown when relevant**.
- **Panel directly**: Right-click the panel and select **Add or Manage Widgets…**, then drag **USB Headset Switcher** onto the panel. Left-click opens the switcher popup; middle-click toggles microphone mute.

## Configuration

Right-click the widget and select **Configure USB Headset Switcher…** to:
- enable or disable USB-only filtering,
- require both headphones and microphone to be present,
- toggle moving active audio streams on switch,
- show or hide the System Tray icon,
- hide specific devices or assign custom display names.

## Standalone Window Preview

```bash
plasmawindowed com.arkanis.headsetswitcher
```

## License

Licensed under [GPL-3.0-or-later](LICENSE).
