#!/bin/bash
# Wrap everything in a background subshell so the script exits instantly
{
    export DISPLAY=${DISPLAY:-:0}
    export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0}
    export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
    export PATH=$PATH:/snap/bin

    cd /home/isaac/dashboard

    # If the system just booted (uptime < 120s), wait 25 seconds for GNOME to fully initialize
    # This prevents the "purple screen with no text" issue where Chromium's GPU process
    # crashes because the Wayland compositor isn't fully ready yet.
    UPTIME=$(cat /proc/uptime | awk '{print int($1)}')
    if [ "$UPTIME" -lt 120 ]; then
        sleep 25
    fi

    # Start the python background server if it isn't running
    if ! pgrep -f "python3 -m http.server 8000" > /dev/null; then
        python3 -m http.server 8000 > /dev/null 2>&1 &
    fi

    for i in {1..30}; do
        if curl -s http://localhost:8000/index.html > /dev/null; then
            break
        fi
        sleep 1
    done

    launch_chromium() {
        # Gracefully kill existing kiosk instances
        pkill -f "chromium.*http://localhost:8000/index.html"
        sleep 3
        
        # Launch Chromium with Native Wayland flags.
        nohup chromium --enable-features=UseOzonePlatform --ozone-platform=wayland --disable-dev-shm-usage --incognito --kiosk --disable-session-crashed-bubble --disable-infobars http://localhost:8000/index.html > /dev/null 2>&1 &
    }

    # Launch immediately
    launch_chromium

    # Set up our DRM hotplug monitor for HDMI disconnects/reconnects
    LAST_RUN=$(date +%s)

    stdbuf -oL udevadm monitor --environment --subsystem-match=drm | while read -r line; do
        if echo "$line" | grep -q "HOTPLUG=1"; then
            CURRENT_TIME=$(date +%s)
            TIME_DIFF=$((CURRENT_TIME - LAST_RUN))
            
            # Debounce: only restart if it's been at least 15 seconds since the last restart
            if [ "$TIME_DIFF" -gt 15 ]; then
                LAST_RUN=$CURRENT_TIME
                # Wait 5 seconds for the desktop environment to resize/detect the display
                sleep 5
                launch_chromium
            fi
        fi
    done
} &
