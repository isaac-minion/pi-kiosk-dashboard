#!/bin/bash
export XDG_RUNTIME_DIR=/run/user/$(id -u)
export WAYLAND_DISPLAY=wayland-0
export DISPLAY=:0

# Start the python background server if it isn't running (just in case!)
pgrep -f "python3 -m http.server 8000" > /dev/null || (cd /home/isaac/dashboard && python3 -m http.server 8000 &)

# Added --disable-gpu to prevent the Wayland white screen bug on Pi
# Added & at the end so it doesn't block the terminal (or me!)
chromium --disable-gpu --enable-features=UseOzonePlatform --ozone-platform=wayland --kiosk --disable-session-crashed-bubble --disable-infobars http://localhost:8000/index.html &
