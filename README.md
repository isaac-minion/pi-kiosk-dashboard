# Raspberry Pi Kiosk Dashboard

A robust, Wayland-native Chromium kiosk dashboard specifically optimized for Raspberry Pi and GNOME.

## Features
- **Native Wayland GPU Acceleration:** Bypasses XWayland entirely to ensure smooth font rendering and hardware-accelerated drawing on the Pi.
- **Boot Race Condition Fixes:** Delays startup for a clean 25 seconds when the Pi boots up to prevent Chromium from crashing or white-screening before the display server finishes loading.
- **HDMI Hotplug Debouncing:** Actively monitors the Linux `udevadm` DRM subsystem for monitor disconnects/reconnects and safely restarts the Wayland Chromium surface to prevent black screens.
- **Incognito & SHM Fixes:** Uses `--disable-dev-shm-usage` to prevent memory exhaustion on the Pi's tiny `/dev/shm` partition and `--incognito` to prevent "Restore Pages?" white overlays from ruining your kiosk setup.

## Usage

You can launch it manually:
```bash
~/dashboard/start_dashboard.sh
```

Or copy `dashboard.desktop.example` to `~/.config/autostart/dashboard.desktop` to have it load gracefully on boot!
