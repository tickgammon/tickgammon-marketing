#!/bin/bash
# Vidéo de lancement des Missions du jour (vertical 1080x1920, FR/EN/ES) → videos/missions2027/
# Usage : bash generator/missions2027/build.sh
set -e
cd "$(dirname "$0")"
OUT="../../videos/missions2027"; TMP="/tmp/tgm_mis"; mkdir -p "$OUT" "$TMP"
python3 - > "$TMP/ev.json" <<'PY'
import json
ev={'pop':[],'click':[],'ting':[],'whoosh':[],'tada':[],'chime':[],'bells':[]}
def cut(t): ev['whoosh'].append(t-0.2); ev['pop']+=[[t+0.1,900],[t+0.35,1200]]
ev['bells']+=[[0.2,1.2]]; ev['pop']+=[[0.95,800],[1.3,900],[1.65,1000]]; ev['ting']+=[3.0,3.55,4.1]; ev['click'].append(2.0)
cut(5.5); ev['pop']+=[[5.9,800],[6.3,950],[6.7,1100]]; ev['tada'].append(7.3); cut(10.5); ev['chime'].append(11.2)
print(json.dumps(ev))
PY
python3 ../audio.py 15 "$TMP/ev.json" "$TMP/audio.wav" 41
for L in fr en es; do node render.js missions "$L" "$TMP/f_$L" & done; wait
for L in fr en es; do
  ffmpeg -loglevel error -y -framerate 30 -i "$TMP/f_$L/f%04d.jpg" -i "$TMP/audio.wav" \
    -vf "scale=1080:1920:flags=lanczos,format=yuv420p" -c:v libx264 -preset medium -b:v 8M -maxrate 8M -bufsize 16M \
    -af "loudnorm=I=-14:TP=-1.5:LRA=11" -c:a aac -b:a 160k -ar 44100 -shortest -movflags +faststart \
    "$OUT/missions_${L}_vertical.mp4"
  rm -rf "$TMP/f_$L"
done
ls -la "$OUT"
