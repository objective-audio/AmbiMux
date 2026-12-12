#!/bin/bash
# Build the release binary and install it to ~/.local/bin.
# Adds ~/.local/bin to ~/.zprofile when that PATH line is missing.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

swift build -c release

BIN_DIR="${HOME}/.local/bin"
mkdir -p "$BIN_DIR"
cp -f "${ROOT}/.build/release/ambimux" "${BIN_DIR}/ambimux"
chmod +x "${BIN_DIR}/ambimux"

ZPROFILE="${HOME}/.zprofile"
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'

if [[ -f "$ZPROFILE" ]] && grep -Fqx "$PATH_LINE" "$ZPROFILE"; then
  echo "PATH: ${ZPROFILE} already contains ~/.local/bin"
else
  if [[ -f "$ZPROFILE" ]] && grep -q 'brew shellenv' "$ZPROFILE"; then
    tmp="$(mktemp)"
    awk -v line="$PATH_LINE" '
      { print }
      /brew shellenv/ && !inserted { print line; inserted = 1 }
    ' "$ZPROFILE" > "$tmp"
    chmod "$(stat -f '%Lp' "$ZPROFILE")" "$tmp"
    mv "$tmp" "$ZPROFILE"
  elif [[ -f "$ZPROFILE" ]] && [[ -s "$ZPROFILE" ]]; then
    printf '\n%s\n' "$PATH_LINE" >> "$ZPROFILE"
  else
    printf '%s\n' "$PATH_LINE" >> "$ZPROFILE"
  fi
  echo "PATH: added ~/.local/bin to ${ZPROFILE}"
fi

echo "installed: ${BIN_DIR}/ambimux"
echo "Open a new terminal, then run: ambimux --help"
