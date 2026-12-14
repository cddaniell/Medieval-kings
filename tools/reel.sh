#!/usr/bin/env bash
# The optional argument --mix-only encodes an existing sequence.
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$(mktemp -d)"
if [ "${1:-}" != "--mix-only" ]; then
    godot --audio-driver Dummy --fixed-fps 30 -s tests/reel.gd
fi
godot --headless --fixed-fps 30 -s tests/reel.gd -- --timing
mkdir -p build
touch build/.gdignore
python3 - <<'PY'
import math, wave
from pathlib import Path
from array import array
with wave.open('assets/audio/passo.wav', 'rb') as source:
    assert source.getsampwidth()==2 and source.getnchannels()==1
    sr=source.getframerate()
    boot=array('h',source.readframes(source.getnframes()))
sound=array('h',[0])*int(sr*21)
for line in Path("/tmp/km-motion/contacts.txt").read_text().splitlines():
    frame, speed = map(float,line.split())
    start=round(frame*sr/30)
    tone=(.91 if frame<90 else 1.16)+.056*math.sin(frame)
    gain=10**((-11+3.8*speed)/20)
    for j in range(int(len(boot)/tone)):
        sound[start+j]=round(boot[int(j*tone)]*gain)
with wave.open('/tmp/km-motion/steps.wav','wb') as out:
    out.setparams((1,2,sr,0,'NONE','NONE'))
    out.writeframes(sound.tobytes())
PY
ffmpeg -nostdin -v error -y -framerate 30 -i /tmp/km-motion/%04d.jpg -i assets/audio/vale.ogg -i assets/audio/brisa.ogg -i /tmp/km-motion/steps.wav \
    -filter_complex '[1:a]volume=-10dB[m];[2:a]volume=-6dB[b];[m][b][3:a]amix=inputs=3:duration=shortest:normalize=0,afade=t=in:d=0.4,afade=t=out:st=19.7:d=1.3[snd]' \
    -map 0:v -map '[snd]' -c:v libx264 -threads 2 -crf 22 -preset fast -pix_fmt yuv420p -movflags +faststart -c:a aac -b:a 160k -t 21 build/Passeio.mp4
