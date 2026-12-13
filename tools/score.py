"""Render a short original modal lute piece and valley ambience. Offline build tool."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000
ASSETS = Path(__file__).resolve().parents[1] / "assets" / "audio"
rng = np.random.default_rng(1264)
def write(name, signal):
    with wave.open(str(ASSETS / (name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes((np.clip(signal, -1, 1) * 32767).astype("<i2").tobytes())

def times(length):
    return np.arange(int(length * RATE)) / RATE

def add(track, start, part):
    np.add.at(track, (int(start * RATE) + np.arange(len(part))) % len(track), part)

def pluck(note):
    t = times(3.0)
    w = 2*np.pi*440*(2**((note-69)/12))*t
    envelope = (1-np.exp(-t*240))*np.exp(-t*2.25)
    return envelope*(np.sin(w)+0.43*np.sin(2*w+0.11)*np.exp(-t*3)+0.16*np.sin(3.002*w))

t = times(48)
song = np.zeros_like(t)
for bar, (bass, melody) in enumerate([
    (50,[62,65,69,72]), (48,[67,64,62,60]), (43,[58,62,65,67]), (45,[64,62,60,57]),
    (46,[62,65,70,69]), (48,[67,64,67,72]), (50,[69,65,64,62]), (45,[60,57,55,57]),
    (50,[69,72,74,77]), (48,[76,72,69,67]), (43,[70,67,65,62]), (45,[64,67,69,72]),
    (46,[70,65,62,65]), (48,[67,72,69,64]), (45,[65,64,60,57]), (50,[62,57,62,50])
]):
    for offset, key in [(0,bass), (1.5,bass+7)]:
        add(song, bar*3+offset, pluck(key)*0.22)
    for offset, key in zip([0.05,0.73,1.55,2.06], melody):
        add(song, bar*3+offset, pluck(key)*0.17)
song += np.roll(song, int(RATE*0.35))*0.16
write("vale", song)
wind = np.convolve(rng.normal(size=len(t)), np.ones(100)/100, mode="same")*(0.47+np.sin(t*np.pi/4)*0.12)
for when in [1,1.35,1.67,9,9.21,16.9,17.19,17.56,27,27.6,38,38.22,38.5,44]:
    u = times(0.18)
    add(wind, when, np.sin(np.pi*2*(rng.uniform(1750,2370)*u+2050*u*u))*np.sin(u*np.pi/0.18)**3*0.072)
write("brisa", wind)
u = times(0.21)
write("passo", np.convolve(rng.normal(size=len(u)),np.ones(14)/14,mode="same")*np.exp(-u*24))
write("sino", (pluck(81)+pluck(93)*0.32+pluck(100)*0.08)*0.56)
