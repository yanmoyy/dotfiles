#!/bin/bash
# Remember the keyboard input source used on each AeroSpace workspace
# and restore it when that workspace is focused again.

set -euo pipefail

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/aerospace-im"
mkdir -p "$state_dir"

im_select="$(command -v im-select || true)"
if [[ -z "$im_select" && -x /opt/homebrew/bin/im-select ]]; then
	im_select=/opt/homebrew/bin/im-select
fi
if [[ -z "$im_select" ]]; then
	exit 0
fi

safe_name() {
	printf '%s' "$1" | tr -c 'A-Za-z0-9._-' '_'
}

focused="${AEROSPACE_FOCUSED_WORKSPACE:-}"
prev="${AEROSPACE_PREV_WORKSPACE:-}"

if [[ -z "$focused" ]]; then
	focused="$(aerospace list-workspaces --focused 2>/dev/null || true)"
fi
if [[ -z "$focused" ]]; then
	exit 0
fi

# Switching workspaces does not change the input source, so the current
# language still belongs to the workspace that was just left.
if [[ -n "$prev" && "$prev" != "$focused" ]]; then
	"$im_select" > "$state_dir/$(safe_name "$prev")"
fi

saved="$state_dir/$(safe_name "$focused")"
if [[ -f "$saved" ]]; then
	target="$(cat "$saved")"
	current="$("$im_select")"
	if [[ -n "$target" && "$target" != "$current" ]]; then
		"$im_select" "$target"
	fi
fi
