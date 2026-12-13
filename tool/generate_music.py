"""Generates assets/music/loop.wav, the original chiptune background loop.

The track is synthesized here from code, so it has no third-party license.
Run from the repository root: python3 tool/generate_music.py
"""

import math
import random
import struct
import wave

RATE = 22050
BPM = 110
EIGHTH = 60 / BPM / 2
BARS = 8
TOTAL = int(round(BARS * 8 * EIGHTH * RATE))

NOTES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def freq(name):
    """Frequency of a note such as 'A4' or 'C5'."""
    midi = 12 * (int(name[-1]) + 1) + NOTES[name[0]]
    return 440 * 2 ** ((midi - 69) / 12)


# A minor: Am - F - C - G, twice, with a second melodic phrase.
CHORDS = [
    ("A2", ["A4", "C5", "E5"]),
    ("F2", ["F4", "A4", "C5"]),
    ("C3", ["C5", "E5", "G5"]),
    ("G2", ["G4", "B4", "D5"]),
] * 2

# (note or None for a rest, length in eighths); each bar sums to 8.
MELODY = [
    [("A4", 2), ("C5", 1), ("E5", 1), ("D5", 2), ("C5", 2)],
    [("A4", 2), ("C5", 1), ("F5", 1), ("E5", 2), ("C5", 2)],
    [("G4", 2), ("C5", 1), ("E5", 1), ("G5", 2), ("E5", 2)],
    [("D5", 3), ("B4", 1), ("G4", 2), ("B4", 2)],
    [("E5", 2), ("A5", 2), ("G5", 1), ("E5", 1), ("C5", 2)],
    [("F5", 2), ("E5", 1), ("D5", 1), ("C5", 2), ("A4", 2)],
    [("E5", 1), ("G5", 1), ("E5", 1), ("C5", 1), ("D5", 2), ("E5", 2)],
    [("D5", 2), ("B4", 2), ("G4", 2), (None, 2)],
]


def pulse(phase, duty):
    return 1.0 if (phase % 1.0) < duty else -1.0


def triangle(phase):
    p = phase % 1.0
    return 4 * p - 1 if p < 0.5 else 3 - 4 * p


def envelope(t, length, attack=0.005, release=0.04, sustain=0.65):
    if t < attack:
        return t / attack
    level = sustain + (1 - sustain) * math.exp(-(t - attack) * 12)
    tail = length - t
    return level * (tail / release if tail < release else 1.0)


def add_tone(buf, start, length, hz, gain, voice):
    n0 = int(start * RATE)
    n = int(length * RATE)
    for i in range(n):
        if n0 + i >= TOTAL:
            break
        t = i / RATE
        buf[n0 + i] += gain * envelope(t, length) * voice(hz * t)


def add_kick(buf, start):
    n0 = int(start * RATE)
    for i in range(int(0.12 * RATE)):
        t = i / RATE
        hz = 110 * math.exp(-t * 30) + 45
        buf[n0 + i] += 0.35 * math.exp(-t * 28) * math.sin(2 * math.pi * hz * t)


def add_hat(buf, start, rng):
    n0 = int(start * RATE)
    for i in range(int(0.035 * RATE)):
        buf[n0 + i] += 0.06 * math.exp(-i / RATE * 120) * rng.uniform(-1, 1)


def render():
    buf = [0.0] * TOTAL
    rng = random.Random(7)
    bar_len = 8 * EIGHTH
    for bar, ((root, chord), phrase) in enumerate(zip(CHORDS, MELODY)):
        bar_start = bar * bar_len
        at = bar_start
        for note, eighths in phrase:
            length = eighths * EIGHTH
            if note:
                add_tone(buf, at, length * 0.92, freq(note), 0.22,
                         lambda p: pulse(p, 0.25))
            at += length
        for step in range(8):
            octave = 1 if step % 2 else 0
            add_tone(buf, bar_start + step * EIGHTH, EIGHTH * 0.9,
                     freq(root) * 2 ** octave, 0.30, triangle)
        for step in range(16):
            note = chord[step % 3]
            add_tone(buf, bar_start + step * EIGHTH / 2, EIGHTH / 2 * 0.8,
                     freq(note), 0.06, lambda p: pulse(p, 0.125))
        for beat in (0, 4):
            add_kick(buf, bar_start + beat * EIGHTH)
        for step in range(1, 8, 2):
            add_hat(buf, bar_start + step * EIGHTH, rng)
    peak = max(abs(x) for x in buf)
    return [x / peak * 0.8 for x in buf]


def main():
    samples = render()
    with wave.open("assets/music/loop.wav", "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(b"".join(
            struct.pack("<h", int(x * 32767)) for x in samples))


if __name__ == "__main__":
    main()
