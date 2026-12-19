# HyperClix Flatpak

Standalone Flatpak / Flathub packaging repository for [ZeroFormStudio/HyperClix](https://github.com/ZeroFormStudio/HyperClix) (`xyz.zeroform.HyperClix`).

## Local Build & Test

```bash
flatpak install flathub \
  org.gnome.Platform//50 \
  org.gnome.Sdk//50 \
  org.freedesktop.Sdk.Extension.rust-stable//25.08 \
  org.freedesktop.Sdk.Extension.node24//25.08 \
  org.freedesktop.Sdk.Extension.llvm20//25.08

flatpak-builder --user --install --force-clean build-dir xyz.zeroform.HyperClix.yml
flatpak run xyz.zeroform.HyperClix
```

## Updating Offline Sources

Whenever `Cargo.lock` or `ui/pnpm-lock.yaml` changes in `ZeroFormStudio/HyperClix`:

```bash
./generate-sources.sh <tag-or-commit-sha>
```

## Sandbox Notes

- **Out of the box**: LAN & BLE-to-LAN interconnectivity, screen mirroring (VA-API + `codecs-extra`), audio playback, PipeWire virtual camera, MiShare file transfer (`~/Downloads/HyperClix`), XDG Portal notifications, autostart (`Portal.Background`), and system tray.
- **Wi-Fi Direct (P2P)**: Requires the optional host `hyperclix-p2pd` system service (`xyz.zeroform.HyperClix.P2P`).
- **Wayland Background Clipboard Sync**: Restricted by Wayland `wp_security_context_v1` inside Flatpak. Advanced users may opt in via XWayland with:
  ```bash
  flatpak override --user --socket=x11 xyz.zeroform.HyperClix
  ```
