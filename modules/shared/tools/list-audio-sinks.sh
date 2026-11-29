# List PipeWire audio sinks, one per line, as:
#   id<TAB>description<TAB>node.name<TAB>default
# The last field is "default" for the current default sink, empty otherwise.
# The node.name column is what goes into dotfiles.audio.disabledSinks.
# Sinks disabled via WirePlumber (node.disabled = true) never appear here.

set -euo pipefail

wpctl status | awk '
  /Sinks:/ && !done { ins = 1; next }
  ins && (/Sources:/ || /Filters:/ || /Devices:/ || /Clients:/) { ins = 0; done = 1 }
  ins { print }
' | while IFS= read -r raw; do
  # Strip box-drawing characters (non-ASCII bytes under LC_ALL=C) and trim leading space.
  line="$(printf '%s' "$raw" | LC_ALL=C tr -cd '[:print:]\t ')"
  line="${line#"${line%%[![:space:]]*}"}"
  [[ -z "$line" ]] && continue

  def=""
  if [[ "$line" == \** ]]; then
    def="default"
    line="${line#\*}"
    line="${line#"${line%%[![:space:]]*}"}"
  fi

  # Sink lines look like: 62. UMC202HD 192k Line A                [vol: 1.15]
  if [[ "$line" =~ ^([0-9]+)\.[[:space:]]+(.*)$ ]]; then
    id="${BASH_REMATCH[1]}"
    desc="${BASH_REMATCH[2]}"
    # drop trailing "[vol: x]" / "[MUTE]" markers, but keep e.g. "[DELL S2721QS]"
    while [[ "$desc" =~ ^(.+)\[(vol:[^]]*|MUTE)\]$ ]]; do
      desc="${BASH_REMATCH[1]}"
    done
    desc="${desc%"${desc##*[![:space:]]}"}"   # trim trailing whitespace
    nodename="$(wpctl inspect "$id" | awk -F'"' '/node\.name = /{ print $2; exit }')"
    printf '%s\t%s\t%s\t%s\n' "$id" "$desc" "$nodename" "$def"
  fi
done
