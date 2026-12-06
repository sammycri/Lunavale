#!/usr/bin/env bash
# Run the tour under a separate Godot user directory on Linux.
set -eu
id="${1:-todos}"
case "$id" in
  todos|post|return_fair|linen|boats|light_night|stones|marsh_vigil|broth|root_celebration) ;;
  *) printf '%s\n' 'Festa desconhecida. Use todos para escolher.' >&2; exit 2 ;;
esac
if [ "$#" -gt 1 ]; then
    printf '%s\n' 'Passe um único identificador de festa.' >&2
    exit 2
fi
project=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
base="${XDG_DATA_HOME:-$HOME/.local/share}/Lunavale/Passeios"
mkdir -p "$base"
base=$(CDPATH= cd -- "$base" && pwd)
export XDG_DATA_HOME="$base/dados"
export XDG_CONFIG_HOME="$base/config"
export XDG_CACHE_HOME="$base/cache"
export LUNAVALE_FESTIVAL_HOME="$base"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
exec "${GODOT_BIN:-godot}" --path "$project" res://tools/festival_tour/visit.tscn -- "--festival-tour=$id"
