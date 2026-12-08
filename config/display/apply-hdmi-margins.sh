
#!/bin/bash
set -e

# Find the virtual terminal used by the graphical Wayland session.
find_graphical_vt() {
    while read -r sid _; do
        [ -n "$sid" ] || continue

        session_type=$(loginctl show-session "$sid" -p Type --value 2>/dev/null || true)
        session_vt=$(loginctl show-session "$sid" -p VTNr --value 2>/dev/null || true)

        if [ "$session_type" = "wayland" ] &&
           [[ "$session_vt" =~ ^[0-9]+$ ]] &&
           [ "$session_vt" -gt 0 ]; then
            echo "$session_vt"
            return 0
        fi
    done < <(loginctl list-sessions --no-legend)

    return 1
}

# Wait up to 60 seconds for the graphical session.
graphical_vt=""
for attempt in {1..60}; do
    graphical_vt=$(find_graphical_vt || true)
    [ -n "$graphical_vt" ] && break
    sleep 1
done

if [ -z "$graphical_vt" ]; then
    echo "Could not find the graphical Wayland session."
    exit 1
fi

# Use a different VT temporarily.
console_vt=2
if [ "$graphical_vt" = "$console_vt" ]; then
    console_vt=1
fi

# Always attempt to return to the graphical desktop.
restore_desktop() {
    chvt "$graphical_vt" || true
}
trap restore_desktop EXIT

chvt "$console_vt"
sleep 2

# Apply the JVC TV overscan compensation.
/usr/bin/modetest -M vc4 \
    -w 35:"left margin":45 \
    -w 35:"right margin":55 \
    -w 35:"top margin":24 \
    -w 35:"bottom margin":30

sleep 1
chvt "$graphical_vt"
trap - EXIT

echo "HDMI margins applied successfully."
