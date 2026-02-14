#!/bin/bash

ASSETS="$HOME/.config/waybar/assets"
NUM_FRAMES=5
CSS="$HOME/.config/waybar/lizard.css"
INDEX_FILE="/tmp/lizrd_index"

if [[ ! -f "$INDEX_FILE" ]]; then
  echo 0 > "$INDEX_FILE"
fi

get_next_index() {
  local idx
  idx=$(<"$INDEX_FILE")
  idx=$(( (idx + 1) % NUM_FRAMES ))
  echo "$idx" > "$INDEX_FILE"
  echo "$idx"
}

write_css() {
  local idx="$1"
  local image="Lizard_${idx}.png"
  local ts=$(date +%s) # Use timestamp to bust the cache
  cat > "$CSS" <<EOF
#custom-lizard {
  min-width: 48px;
  min-height: 48px;
  background-image: url("file://$ASSETS/$image?ts=$ts");
  background-repeat: no-repeat;
  background-size: contain;
  background-position: center;
}
EOF
}

TMP_FILE=$(mktemp /tmp/waybar_lizard.XXXXXX)
libinput debug-events | grep --line-buffered pressed > "$TMP_FILE" &

while inotifywait -qqe modify "$TMP_FILE"; do
  idx=$(get_next_index)
  write_css "$idx"
  : > "$TMP_FILE"
done

rm "$TMP_FILE"
