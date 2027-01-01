#!/bin/bash
set -euo pipefail
archive=$1
register=$2
dir="$HOME/Library/Input Methods"
app="$dir/YuiMac.app"
marker="$HOME/.local/state/yuime/managed-archive"

# Never take ownership of a developer, pkg or Homebrew installation.
if [[ -e "$app" || -L "$app" ]]; then
  # A local install may have replaced a previously managed bundle.
  if [[ -L "$app" || ! -f "$marker" ]] ||
    ! read -r inode previous <"$marker" ||
    [[ "$inode" != "$(/usr/bin/stat -f %i "$app")" || "$previous" == "$archive" ]]; then
    exec "$register" "$app"
  fi
fi

/bin/mkdir -p "$dir" "${marker%/*}"
stage=$(/usr/bin/mktemp -d "$dir/.yuime.XXXXXXXX")
/usr/bin/ditto -x -k "$archive" "$stage"
/usr/bin/codesign --verify --strict -R='anchor apple generic and certificate leaf[subject.OU] = "4LMTSU8RLS" and identifier "dev.yuiga.inputmethod.YuiMac"' "$stage/YuiMac.app"
if [[ -d "$app" ]]; then
  /bin/mv "$app" "$stage/previous.app"
fi
if ! /bin/mv "$stage/YuiMac.app" "$app"; then
  if [[ -d "$stage/previous.app" ]]; then /bin/mv "$stage/previous.app" "$app"; fi
  exit 1
fi
printf '%s %s\n' "$(/usr/bin/stat -f %i "$app")" "$archive" >"$marker"
/bin/rm -r "$stage"
exec "$register" "$app"
