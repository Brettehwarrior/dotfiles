
#!/usr/bin/env bash
# cycle-monitors.sh: move each monitor's windows to the next monitor (wrapping around),
# preserving left-to-right order and restoring the originally focused window.
set -euo pipefail

# Monitor names, in the order Niri announces them
mapfile -t MONITORS < <(niri msg --json outputs | jq -r 'keys_unsorted[]')
N=${#MONITORS[@]}

# Nothing to cycle with fewer than two monitors
if (( N < 2 )); then
    exit 0
fi

# Remember the currently focused window before any moves change focus.
FOCUSED_WINDOW=$(
    niri msg --json windows |
        jq -r '.[] | select(.is_focused) | .id' |
        head -n1
)

# Map each workspace id to the output it lives on
declare -A ws_output
while IFS=$'\t' read -r ws_id out; do
    ws_output["$ws_id"]="$out"
done < <(niri msg --json workspaces | jq -r '.[] | [.id, .output] | @tsv')

# Map each monitor name to its position in MONITORS
declare -A mon_index
for i in "${!MONITORS[@]}"; do
    mon_index["${MONITORS[i]}"]=$i
done

# Build a sorted list of window ids for each monitor, indexed by monitor position
declare -a WIN_LIST
for i in "${!MONITORS[@]}"; do
    WIN_LIST[i]=""
done

while IFS=$'\t' read -r win_id ws_id; do
    out="${ws_output[$ws_id]:-}"
    [[ -n "$out" ]] || continue
    idx="${mon_index[$out]:-}"
    [[ -n "$idx" ]] || continue
    WIN_LIST[idx]+="$win_id "
done < <(niri msg --json windows | jq -r '
    [.[] | select(.workspace_id != null)]
    | sort_by(.layout.pos_in_scrolling_layout[0] // 0,
              .layout.pos_in_scrolling_layout[1] // 0)
    | .[] | [.id, .workspace_id] | @tsv')

# Move every window to the next monitor
for i in "${!MONITORS[@]}"; do
    dest=${MONITORS[(i + 1) % N]}
    for id in ${WIN_LIST[i]}; do
        niri msg action move-window-to-monitor --id "$id" "$dest"
    done
done

# Put each monitor's incoming windows into the saved order.
# Positions are 1-based. This assumes the destination was empty once
# every window had moved, which holds because all windows were moved out.
fix_order() {
    local dest=$1 ids=$2
    local pos=1
    for id in $ids; do
        niri msg action focus-window --id "$id"
        niri msg action move-column-to-index "$pos"
        pos=$((pos + 1))
    done
}

for j in "${!MONITORS[@]}"; do
    src=$(( (j - 1 + N) % N ))
    fix_order "${MONITORS[j]}" "${WIN_LIST[src]}"
done

# Restore focus to the window that was focused when the script started.
if [[ -n "$FOCUSED_WINDOW" ]]; then
    niri msg action focus-window --id "$FOCUSED_WINDOW"
fi
