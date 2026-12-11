#!/usr/bin/env python3
"""Synthesises Slither Out's original sound effects and music loop.

Every sound is built from sine/noise maths in this script, so there are
no third-party, licensed or downloaded audio assets. Output goes to
assets/audio/ (WAV for effects; the music loop is converted to AAC .m4a
with macOS `afconvert` when available to keep the app small).

Usage: python3 tool/generate_sounds.py
"""
import math
import os
import random
import shutil
import struct
import subprocess
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio')


def write(name, samples, volume=0.8):
    peak = max(1e-9, max(abs(s) for s in samples))
    scale = volume / peak
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name + '.wav')
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b''.join(
            struct.pack('<h', int(max(-1, min(1, s * scale)) * 32767)) for s in samples))
    return path


def n(sec):
    return int(sec * RATE)


def tone(freq, dur, decay=6.0, partials=((1, 1.0), (2.0, 0.3), (3.0, 0.1)), attack=0.004):
    out = []
    for i in range(n(dur)):
        t = i / RATE
        env = math.exp(-decay * t) * min(1.0, t / attack)
        out.append(env * sum(a * math.sin(2 * math.pi * freq * m * t) for m, a in partials))
    return out


def mix(*tracks):
    length = max(off + len(t) for t, off in tracks)
    out = [0.0] * length
    for track, off in tracks:
        for i, s in enumerate(track):
            out[off + i] += s
    return out


def tap():
    # Soft wooden "tok".
    return tone(980, 0.07, decay=60, partials=((1, 1.0), (1.5, 0.35)))


def slither():
    # Breathy rising swish with a light pluck at the start.
    rnd = random.Random(11)
    d = 0.34
    out, lp, phase = [], 0.0, 0.0
    for i in range(n(d)):
        t = i / RATE
        cutoff = 0.08 + 0.5 * (t / d)
        lp += cutoff * ((rnd.random() * 2 - 1) - lp)
        f = 260 + 520 * (t / d) ** 1.5
        phase += 2 * math.pi * f / RATE
        env = math.sin(math.pi * t / d) ** 1.3
        out.append(env * (0.9 * lp + 0.35 * math.sin(phase)))
    return mix((out, 0), ([s * 0.5 for s in tone(660, 0.12, decay=30)], 0))


def bump():
    # Rubbery boing-thud.
    out, phase = [], 0.0
    d = 0.24
    for i in range(n(d)):
        t = i / RATE
        f = 210 * math.exp(-5 * t) + 70
        phase += 2 * math.pi * f / RATE
        env = math.exp(-11 * t) * min(1.0, t / 0.003)
        out.append(env * (math.sin(phase) + 0.25 * math.sin(2 * phase)))
    return out


def undo():
    out, phase = [], 0.0
    d = 0.18
    for i in range(n(d)):
        t = i / RATE
        f = 820 - 380 * t / d
        phase += 2 * math.pi * f / RATE
        out.append(math.sin(math.pi * t / d) * math.sin(phase))
    return out


def hint():
    return mix((tone(1046.5, 0.5, 6), 0), (tone(1318.5, 0.45, 6), n(0.08)),
               (tone(1568.0, 0.4, 7), n(0.16)))


def vision():
    return mix((tone(784.0, 0.35, 9, ((1, 1.0), (2, 0.2))), 0),
               (tone(1174.7, 0.3, 9, ((1, 1.0),)), n(0.06)))


def success():
    notes = [523.25, 659.25, 783.99, 1046.5, 1318.5]
    tracks = [(tone(f, 1.0, 3.5), n(0.1 * i)) for i, f in enumerate(notes)]
    tracks.append((tone(261.63, 1.3, 2.5, ((1, 0.6), (2, 0.2))), 0))
    return mix(*tracks)


def star():
    return mix((tone(1760.0, 0.4, 8), 0), (tone(2637.0, 0.35, 9, ((1, 0.6),)), n(0.04)))


def music():
    """A calm 21-second seamless loop: soft pad, marimba-like pentatonic
    melody and a gentle bass, in D major pentatonic at 84 BPM."""
    bpm = 84
    beat = 60 / bpm
    chords = [  # D, Bm, G, A
        (146.83, 220.00, 293.66),
        (123.47, 185.00, 246.94),
        (98.00, 146.83, 196.00),
        (110.00, 164.81, 220.00),
    ]
    melody = [  # scale degrees in D pentatonic per eighth note, -1 = rest
        [4, -1, 2, 3, 4, -1, 5, -1],
        [3, -1, 2, -1, 1, 2, -1, -1],
        [2, -1, 3, 4, 5, -1, 4, 3],
        [4, -1, -1, 2, 3, -1, 1, -1],
    ]
    scale = [293.66, 329.63, 369.99, 440.00, 493.88, 587.33]
    bar = 4 * beat
    loops = 2
    total = n(bar * 4 * loops)
    out = [0.0] * total
    for rep in range(loops):
        for b, chord in enumerate(chords):
            start = n((rep * 4 + b) * bar)
            length = n(bar)
            for k in range(length):
                t = k / RATE
                env = min(1.0, t / 0.35, (bar - t) / 0.35)
                pad = sum(math.sin(2 * math.pi * f * t) + 0.2 * math.sin(2 * math.pi * f * 2.003 * t)
                          for f in chord[1:])
                out[start + k] += 0.06 * env * pad
            # Bass on beats 1 and 3.
            for beat_i in (0, 2):
                note = tone(chord[0] / 2 * 2, beat * 1.6, 2.5, ((1, 1.0), (2, 0.25)), attack=0.01)
                off = start + n(beat_i * beat)
                for k, s in enumerate(note):
                    if off + k < total:
                        out[off + k] += 0.16 * s
            # Marimba-ish melody.
            for step, deg in enumerate(melody[b]):
                if deg < 0:
                    continue
                f = scale[deg]
                note = tone(f, beat * 1.2, 7, ((1, 1.0), (4.0, 0.12), (10.0, 0.03)))
                off = start + n(step * beat / 2)
                for k, s in enumerate(note):
                    if off + k < total:
                        out[off + k] += 0.2 * s
    return out


if __name__ == '__main__':
    write('tap', tap(), 0.45)
    write('slither', slither(), 0.6)
    write('bump', bump(), 0.8)
    write('undo', undo(), 0.45)
    write('hint', hint(), 0.5)
    write('vision', vision(), 0.5)
    write('success', success(), 0.65)
    write('star', star(), 0.5)
    wav = write('music_loop', music(), 0.42)
    if shutil.which('afconvert'):
        m4a = wav[:-4] + '.m4a'
        subprocess.run(['afconvert', '-f', 'm4af', '-d', 'aac', '-b', '64000', wav, m4a], check=True)
        os.remove(wav)
    print('Sounds written to', os.path.abspath(OUT))
