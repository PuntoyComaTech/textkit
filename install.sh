#!/bin/bash
# Install textkit for the current user: links the scripts into ~/.local/bin,
# installs the idle-stop timer and creates the config from the examples if missing.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

mkdir -p ~/.local/bin ~/.config/systemd/user "${XDG_CONFIG_HOME:-$HOME/.config}/textkit"
for f in bin/*; do ln -sfn "$PWD/$f" ~/.local/bin/"$(basename "$f")"; done
cp systemd/textkit-idle-stop.service systemd/textkit-idle-stop.timer ~/.config/systemd/user/

cfg="${XDG_CONFIG_HOME:-$HOME/.config}/textkit"
[[ -f $cfg/env ]] || cp config/env.example "$cfg/env"
[[ -f $cfg/words.txt ]] || cp config/words.example.txt "$cfg/words.txt"

systemctl --user daemon-reload
systemctl --user enable --now textkit-idle-stop.timer

for dep in curl jq gawk wl-paste wl-copy wtype notify-send xdg-terminal-exec; do
  command -v "$dep" >/dev/null || echo "Missing dependency: $dep"
done
echo "textkit installed. Bind the commands to keys (see README)."
