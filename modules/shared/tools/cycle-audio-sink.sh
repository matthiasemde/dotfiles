# Switch the default PipeWire audio sink to the next one listed by `wpctl status`.
# Prints the description of the newly selected sink.

set -euo pipefail

mapfile -t sinks < <(list-audio-sinks)

if [[ ${#sinks[@]} -eq 0 ]]; then
  echo "cycle-audio-sink: no audio sinks found" >&2
  exit 1
fi

if [[ ${#sinks[@]} -eq 1 ]]; then
  echo "cycle-audio-sink: only one sink available: $(printf '%s' "${sinks[0]}" | cut -f2)"
  exit 0
fi

next=""
for i in "${!sinks[@]}"; do
  if [[ "${sinks[$i]}" == *$'\t'default ]]; then
    next="${sinks[$(( (i + 1) % ${#sinks[@]} ))]}"
    break
  fi
done
# No default marked (shouldn't happen): start from the first sink.
[[ -z "$next" ]] && next="${sinks[0]}"

id="${next%%$'\t'*}"
wpctl set-default "$id"
printf '%s\n' "$(printf '%s' "$next" | cut -f2)"
