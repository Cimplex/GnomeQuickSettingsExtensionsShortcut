#!/usr/bin/env bash
# Runs inside dbus-run-session with private XDG directories (see run.sh).
set -u
UUID=quick-settings-extensions-shortcut@cimplex
gsettings set org.gnome.shell enabled-extensions "['$UUID', 'qse-test-helper@local']"
gsettings set org.gnome.shell welcome-dialog-last-shown-version '999'

gnome-shell --headless --wayland --no-x11 --virtual-monitor 1280x800 > "$SHELL_LOG" 2>&1 &
SHELL_PID=$!
ev() { gdbus call --session -d org.gnome.Shell -o /org/gnome/Shell -m org.gnome.Shell.Eval "$1" 2>&1; }
for _ in $(seq 1 150); do
    ev 1 | grep -q true && break
    sleep 0.2
done
sleep 1

fail=0
check() {   # check NAME EXPECTED JS
    local got
    got=$(ev "$3")
    if [[ "$got" == "(true, '$2')" ]]; then echo "PASS $1"; else echo "FAIL $1: got $got, want $2"; fail=1; fi
}
ROW='Main.panel.statusArea.quickSettings._system._systemItem.child'
ITEMS="$ROW.get_children().filter(c => c.constructor.name === 'ExtensionsItem')"
NEXT_TO_SETTINGS="(() => { const k = $ROW.get_children(); const i = k.findIndex(c => '_settingsApp' in c); return k[i + 1]?.constructor.name; })()"

check 'button sits right after Settings' '"ExtensionsItem"' "$NEXT_TO_SETTINGS"
check 'uses the icon-button style' '"icon-button"' "$ITEMS[0].style_class"
check 'uses a symbolic icon' '"org.gnome.Extensions-symbolic"' "$ITEMS[0].child.gicon.get_names()[0]"
check 'is visible' 'true' "$ITEMS[0].visible"
check 'has an accessible name' '"Extensions"' "$ITEMS[0].accessible_name"

ev "Main.panel.statusArea.quickSettings.menu.open(); $ITEMS[0].emit('clicked', 1)" >/dev/null
for _ in $(seq 1 50); do
    ev "Shell.AppSystem.get_default().lookup_app('org.gnome.Extensions.desktop').get_state() !== Shell.AppState.STOPPED" | grep -q "'true'" && break
    sleep 0.2
done
check 'clicking opens the Extensions app' 'true' "Shell.AppSystem.get_default().lookup_app('org.gnome.Extensions.desktop').get_state() !== Shell.AppState.STOPPED"
check 'clicking closes Quick Settings' 'false' "Main.panel.statusArea.quickSettings.menu.isOpen"

gnome-extensions disable "$UUID"; sleep 0.5
check 'disable removes the button' '0' "$ITEMS.length"
gnome-extensions enable "$UUID"; sleep 0.5
check 're-enable adds exactly one button' '1' "$ITEMS.length"
gnome-extensions disable "$UUID"; gnome-extensions enable "$UUID"; gnome-extensions disable "$UUID"; sleep 0.5
check 'repeated toggles leave no button' '0' "$ITEMS.length"

kill "$SHELL_PID"; wait "$SHELL_PID" 2>/dev/null
fusermount3 -u "$XDG_RUNTIME_DIR/doc" 2>/dev/null || fusermount -u "$XDG_RUNTIME_DIR/doc" 2>/dev/null || true
[[ $fail -eq 0 ]]
