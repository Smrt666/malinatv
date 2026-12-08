
#!/bin/sh
set -e

# Find the virtual terminal used by the graphical Wayland session.
find_graphical_vt() {
    for sid in $(loginctl list-sessions --no-legend | awk '{print $1}'); do
        session_type=$(loginctl show-session "$sid" -p Type --value 2>/dev/null || true)
        session_vt=$(loginctl show-session "$sid" -p VTNr --value 2>/dev/null || true)

        case "$session_vt" in
            ''|*[!0-9]*) continue ;;
        esac

        if [ "$session_type" = "wayland" ] && [ "$session_vt" -gt 0 ]; then
            echo "$session_vt"
            return 0
        fi
    done

    return 1
}

# Wait up to 60 seconds for the graphical session.
graphical_vt=""
attempt=0

while [ "$attempt" -lt 60 ]; do
    graphical_vt=$(find_graphical_vt || true)

    if [ -n "$graphical_vt" ]; then
        break
    fi

    attempt=$((attempt + 1))
    sleep 1
done

if [ -z "$graphical_vt" ]; then
    echo "Could not find graphical Wayland session after 60 seconds."
    exit 1
fi

# Temporarily switch away from the graphical desktop.
console_vt=2
if [ "$graphical_vt" = "$console_vt" ]; then
    console_vt=1
fi

restore_desktop() {
    chvt "$graphical_vt" || true
}
trap restore_desktop EXIT

chvt "$console_vt"
sleep 2

# Apply JVC television overscan compensation.
/usr/bin/modetest -M vc4 \
    -w 35:"left margin":45 \
    -w 35:"right margin":55 \
    -w 35:"top margin":24 \
    -w 35:"bottom margin":30

sleep 1
chvt "$graphical_vt"
trap - EXIT

echo "HDMI margins applied successfully."
