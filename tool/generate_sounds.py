#!/usr/bin/env python3
"""Generate EXIT RUSH sound effects as small WAV files.

All tones are synthesised here (sine blips, a noise pop, short
arpeggios) so the game needs no copyrighted audio assets.
Run: python3 tool/generate_sounds.py
"""
import math
import os
import random
import struct
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")


def write_wav(name, samples):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name)
    frames = b"".join(
        struct.pack("<h", max(-32767, min(32767, int(s * 32767))))
        for s in samples
    )
    with wave.open(path, "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(frames)
    print(path, len(samples), "samples")


def tone(freq, seconds, volume=0.5, slide_to=None):
    count = int(RATE * seconds)
    samples = []
    phase = 0.0
    for i in range(count):
        t = i / RATE
        f = freq if slide_to is None else freq + (slide_to - freq) * (i / count)
        phase += 2 * math.pi * f / RATE
        envelope = math.sin(math.pi * i / count) ** 0.7
        samples.append(volume * envelope * math.sin(phase))
    return samples


def sequence(notes):
    samples = []
    for freq, seconds in notes:
        samples.extend(tone(freq, seconds, volume=0.45))
    return samples


def pop():
    rng = random.Random(7)
    count = int(RATE * 0.16)
    samples = []
    phase = 0.0
    for i in range(count):
        # Fast pitch drop + a little noise = balloon pop.
        freq = 900 - 650 * (i / count)
        phase += 2 * math.pi * freq / RATE
        envelope = (1 - i / count) ** 1.6
        noise = rng.uniform(-0.35, 0.35) * (1 - i / count)
        samples.append(envelope * (0.65 * math.sin(phase) + noise))
    return samples


def main():
    write_wav("tap.wav", tone(660, 0.09, volume=0.4, slide_to=880))
    write_wav("pop.wav", pop())
    write_wav("blocked.wav", tone(220, 0.22, volume=0.5, slide_to=140))
    write_wav("win.wav", sequence([(523, 0.13), (659, 0.13), (784, 0.13), (1047, 0.28)]))
    write_wav("lose.wav", sequence([(392, 0.18), (330, 0.18), (262, 0.34)]))


if __name__ == "__main__":
    main()
