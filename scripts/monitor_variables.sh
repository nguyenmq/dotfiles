#!/bin/bash

# Prints i3 `set $monitor_<name> <output>` lines by matching the EDIDs listed in
# the config file against the outputs xrandr currently reports.
#
# Config format, one entry per line (blank lines and # comments are ignored):
#
#   internal = <edid>
#   left = <edid>
#   right = <edid>
#
# A name may be listed more than once (e.g. the left monitor at work and the
# one at home); the first EDID that is connected wins. Names with no connected
# match fall back to the internal output, or to i3's `primary` output.

CONFIG="${MONITORS_CONFIG:-${HOME}/.dotfiles/.dotter/monitors.conf}"

if ! which xrandr &> /dev/null; then
    echo "# WARNING: xrandr not detected"
    exit 0
fi

if [[ ! -r "$CONFIG" ]]; then
    echo "# WARNING: monitor config not found at $CONFIG"
    exit 0
fi

# EDID (lowercase hex) -> output name, for every connected output
declare -A edid_outputs
while read -r output edid; do
    edid_outputs["$edid"]="$output"
done < <(xrandr --prop | awk '
    /^[^ \t]/ { output = $1; next }
    /^\tEDID:/ { reading = 1; edid = ""; next }
    reading && /^\t\t[0-9a-fA-F]+$/ { edid = edid $1; next }
    reading { print output, tolower(edid); reading = 0 }
    END { if (reading) print output, tolower(edid) }
')

# monitor name -> output name, keeping config order for stable output
declare -A monitors
names=()
while IFS='=' read -r name edid; do
    name="${name//[[:space:]]/}"
    edid="${edid//[[:space:]]/}"
    [[ -z "$name" || "$name" == \#* ]] && continue

    [[ -v "monitors[$name]" ]] || names+=("$name")
    if [[ -z "${monitors[$name]}" ]]; then
        monitors["$name"]="${edid_outputs[${edid,,}]}"
    fi
done < "$CONFIG"

fallback="${monitors[internal]:-primary}"
for name in "${names[@]}"; do
    output="${monitors[$name]}"
    if [[ -z "$output" ]]; then
        echo "# WARNING: no connected output for '$name', using $fallback"
        output="$fallback"
    fi
    echo "set \$monitor_${name} ${output}"
done
