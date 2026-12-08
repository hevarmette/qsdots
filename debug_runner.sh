#!/usr/bin/env bash
# debug_runner.sh - read-only diagnostics for the caelestia_heath quickshell setup.
# Run on the Hyprland machine: bash debug_runner.sh 2>&1 | tee /tmp/caelestia_debug.txt

section() { printf '\n===== %s =====\n' "$1"; }

STATE_HEATH="$HOME/.local/state/caelestia_heath"
STATE_STOCK="$HOME/.local/state/caelestia"
CONF_HEATH="$HOME/.config/caelestia_heath"

section "Running quickshell processes"
pgrep -a qs || echo "no qs process running"

section "CAELESTIA_* / XDG_DATA_DIRS in running qs environment"
for pid in $(pgrep -x qs); do
    echo "--- pid $pid ---"
    tr '\0' '\n' < "/proc/$pid/environ" 2>/dev/null | grep -E '^(CAELESTIA_|XDG_DATA_DIRS)' || echo "none found"
done

section "Other idle/lock daemons and caelestia services"
pgrep -a hypridle || echo "hypridle not running"
systemctl --user list-units 2>/dev/null | grep -i caelestia || echo "no caelestia user units"

section "Config file (shell.json)"
ls -l "$CONF_HEATH/shell.json" 2>&1
if command -v jq >/dev/null; then
    jq '.general.idle' "$CONF_HEATH/shell.json" 2>&1
else
    echo "(jq not installed, skipping JSON validation)"
fi

section "Wallpaper state"
ls -la "$STATE_HEATH" 2>&1
ls -l "$STATE_HEATH/wallpaper" 2>&1
echo "path.txt (heath): $(cat "$STATE_HEATH/wallpaper/path.txt" 2>&1)"
echo "path.txt (stock): $(cat "$STATE_STOCK/wallpaper/path.txt" 2>&1)"
target="$(cat "$STATE_HEATH/wallpaper/path.txt" 2>/dev/null)"
[ -n "$target" ] && ls -l "$target" 2>&1
find "$HOME/.local/state" -name path.txt -path '*wallpaper*' 2>/dev/null

section "Colour scheme state"
ls -l "$STATE_HEATH/scheme.json" "$STATE_STOCK/scheme.json" 2>&1

section "Launcher prerequisites"
echo "XDG_DATA_DIRS (this shell): ${XDG_DATA_DIRS:-unset}"
command -v app2unit || echo "app2unit NOT installed"
command -v caelestia || echo "caelestia CLI NOT installed"
ls -l "$STATE_HEATH/apps.sqlite" 2>&1
echo ".desktop files in /usr/share/applications: $(ls /usr/share/applications/*.desktop 2>/dev/null | wc -l)"

section "Quickshell log (config/desktop/error lines)"
qs log -c caelestia_heath 2>&1 | grep -i -E 'config|shell\.json|desktop|entries|error|warn' | tail -50

section "Done"
