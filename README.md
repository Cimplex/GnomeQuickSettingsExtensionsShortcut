# Quick Settings Extensions Shortcut

Adds an Extensions button next to the Settings gear in the row of round buttons at the top of GNOME's Quick Settings menu. Click it to open GNOME's Extensions app.

The button uses the same style as the buttons around it and the Extensions app's symbolic icon. Like the Settings button, it is hidden on the login screen, and it hides itself if the Extensions app is not installed. Turning the extension off removes the button.

## What you need

- GNOME Shell 50 or 51 (tested on 50.6 under Wayland and 51.1 headless).
- GNOME's Extensions app (`org.gnome.Extensions`). Most distributions ship it as `gnome-extensions-app`.

## Install

```bash
git clone https://github.com/Cimplex/GnomeQuickSettingsExtensionsShortcut.git
cd GnomeQuickSettingsExtensionsShortcut
./install.sh
```

Run it as your normal user, without `sudo`. Log out and back in so GNOME Shell finds the extension, then turn it on:

```bash
gnome-extensions enable quick-settings-extensions-shortcut@cimplex
```

To remove it, run `./uninstall.sh`.

## Build a zip

```bash
./pack.sh
```

This writes `dist/quick-settings-extensions-shortcut@cimplex.shell-extension.zip`. Install it with `gnome-extensions install --force <zip>`.

## Test

```bash
./check.sh           # syntax checks
./check.sh --shell   # also runs the extension in a throwaway headless GNOME Shell
```

The headless test uses a private D-Bus and private settings, so it does not touch your session. It checks that the button sits right after Settings, opens the Extensions app, and is removed when the extension is turned off.

## License

GPL-2.0-or-later. See [LICENSE](LICENSE).
