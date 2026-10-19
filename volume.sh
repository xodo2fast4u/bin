#!/bin/bash
sink="@DEFAULT_AUDIO_SINK@"

case "$1" in
  up)   wpctl set-volume -l 1 "$sink" 1%+ ;;
  down) wpctl set-volume "$sink" 1%- ;;
  mute) wpctl set-mute "$sink" toggle ;;
esac

volume_line=$(wpctl get-volume "$sink")
percent=$(awk '{ printf "%d", $2 * 100 }' <<< "$volume_line")

if grep -q MUTED <<< "$volume_line"; then
  notify-send -t 1500 -h string:x-dunst-stack-tag:volume "Volume" "Muted"
else
  notify-send -t 1500 -h string:x-dunst-stack-tag:volume -h int:value:"$percent" "Volume" "${percent}%"
fi