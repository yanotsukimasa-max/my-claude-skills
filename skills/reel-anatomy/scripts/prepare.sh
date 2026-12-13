#!/bin/bash
# Usage: prepare.sh <video file> <output dir>
# Writes: info.txt, frames/ (1 per second), scenes.txt (cut times), contact sheets, audio.wav if audio exists
set -u
IN="$1"; OUT="$2"
mkdir -p "$OUT/frames" "$OUT/sheets"

DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$IN")
VSIZE=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 "$IN")
FPS=$(ffprobe -v error -select_streams v:0 -show_entries stream=r_frame_rate -of csv=p=0 "$IN")
ACOUNT=$(ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$IN" | wc -l)
{
  echo "duration_sec=$DUR"
  echo "video_size=$VSIZE"
  echo "frame_rate=$FPS"
  echo "audio_tracks=$ACOUNT"
} > "$OUT/info.txt"

# One frame per second: frames/f_0000.jpg is 0s, f_0001.jpg is 1s, ...
ffmpeg -v error -y -i "$IN" -vf "fps=1,scale=540:-2" -start_number 0 -q:v 3 "$OUT/frames/f_%04d.jpg"

# Cut (scene change) times
ffmpeg -v info -i "$IN" -vf "select='gt(scene,0.30)',showinfo" -an -f null - 2>&1 \
  | grep -o 'pts_time:[0-9.]*' | cut -d: -f2 > "$OUT/scenes.txt"

# Contact sheets: 12 one-second frames per sheet (4x3), for a quick overview
ffmpeg -v error -y -i "$IN" -vf "fps=1,scale=270:-2,tile=4x3" -start_number 0 -q:v 4 "$OUT/sheets/sheet_%02d.jpg"

# Audio, if any (16 kHz mono, ready for speech recognition)
if [ "$ACOUNT" -gt 0 ]; then
  ffmpeg -v error -y -i "$IN" -vn -ac 1 -ar 16000 "$OUT/audio.wav"
  ffmpeg -v info -i "$IN" -vn -af volumedetect -f null - 2>&1 | grep -E "mean_volume|max_volume" >> "$OUT/info.txt"
fi

echo "frames=$(ls "$OUT/frames" | wc -l)" >> "$OUT/info.txt"
echo "cuts=$(wc -l < "$OUT/scenes.txt")" >> "$OUT/info.txt"
cat "$OUT/info.txt"
