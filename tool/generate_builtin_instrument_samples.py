#!/usr/bin/env python3
"""Generate the small, self-contained synthesized instrument one-shots."""

import math
import random
import struct
import wave
from pathlib import Path

RATE = 44100
OUTPUT = Path(__file__).resolve().parents[1] / "assets" / "music_samples"
_BREATH_RANDOM = random.Random(812)
_BREATH_NOISE = [_BREATH_RANDOM.uniform(-1.0, 1.0) for _ in range(round(RATE * 1.2))]


def envelope(t, attack, decay, sustain, release, duration):
    if t < attack:
        return t / max(attack, 1e-6)
    release_start = duration - release
    if t >= release_start:
        return sustain * max(0.0, (duration - t) / max(release, 1e-6))
    return sustain + (1.0 - sustain) * math.exp(-(t - attack) / max(decay, 1e-6))


def render(filename, duration, sample):
    OUTPUT.mkdir(parents=True, exist_ok=True)
    count = round(RATE * duration)
    with wave.open(str(OUTPUT / filename), "wb") as audio:
        audio.setnchannels(1)
        audio.setsampwidth(2)
        audio.setframerate(RATE)
        frames = bytearray()
        for index in range(count):
            value = max(-1.0, min(1.0, sample(index / RATE, index)))
            frames.extend(struct.pack("<h", round(value * 32767)))
        audio.writeframes(frames)


def piano(t, _index):
    fundamental = 261.63
    value = 0.0
    for partial in range(1, 15):
        # Slightly inharmonic partials and a long, natural-sounding decay.
        ratio = partial * math.sqrt(1 + 0.00012 * partial * partial)
        amplitude = (1 / partial**1.25) * math.exp(-t * (0.7 + partial * 0.075))
        value += amplitude * math.sin(2 * math.pi * fundamental * ratio * t)
    return 0.78 * (1 - math.exp(-t * 120)) * value


def brass(fundamental, brightness, duration):
    def sample(t, _index):
        vibrato_hz = 5.2
        vibrato_depth = 0.003
        phase_time = t + vibrato_depth * (1 - math.cos(2 * math.pi * vibrato_hz * t)) / (2 * math.pi * vibrato_hz)
        value = 0.0
        for partial in range(1, 18):
            formant = 0.45 + 0.9 * math.exp(-((partial - brightness) / 2.4) ** 2)
            amplitude = formant / partial**0.72 * math.exp(-partial / 22)
            value += amplitude * math.sin(2 * math.pi * fundamental * partial * phase_time)
        env = envelope(t, 0.055, 0.18, 0.82, 0.13, duration)
        return 0.24 * env * value

    return sample


def flute(t, index):
    fundamental = 523.25
    breath = _BREATH_NOISE[index]
    value = (
        math.sin(2 * math.pi * fundamental * t)
        + 0.19 * math.sin(2 * math.pi * fundamental * 2 * t + 0.15)
        + 0.055 * math.sin(2 * math.pi * fundamental * 3 * t)
    )
    env = envelope(t, 0.09, 0.2, 0.72, 0.16, 1.2)
    return env * (0.56 * value + 0.018 * breath)


def marimba(t, _index):
    fundamental = 523.25
    partials = ((1.0, 1.0, 3.0), (3.96, 0.36, 9.0), (9.85, 0.12, 18.0))
    value = sum(
        gain * math.exp(-t * decay) * math.sin(2 * math.pi * fundamental * ratio * t)
        for ratio, gain, decay in partials
    )
    return 0.78 * (1 - math.exp(-t * 180)) * value


def strings(t, _index):
    fundamental = 261.63
    value = 0.0
    for partial in range(1, 13):
        gain = math.exp(-partial / 5.8) / partial**0.78
        detune = 1 + (partial % 3 - 1) * 0.0012
        value += gain * math.sin(2 * math.pi * fundamental * partial * detune * t)
    env = envelope(t, 0.16, 0.28, 0.66, 0.2, 1.35)
    return 0.38 * env * value


def bass(t, _index):
    fundamental = 65.41
    value = sum(
        gain * math.sin(2 * math.pi * fundamental * partial * t)
        for partial, gain in ((1, 1.0), (2, 0.47), (3, 0.21), (4, 0.09), (5, 0.04))
    )
    attack = 1 - math.exp(-t * 140)
    click = 0.09 * math.exp(-t * 90) * math.sin(2 * math.pi * 1100 * t)
    return 0.62 * attack * math.exp(-t * 2.6) * value + click


render("piano_c4.wav", 1.8, piano)
render("trumpet_c4.wav", 1.15, brass(261.63, 5.0, 1.15))
render("trombone_g3.wav", 1.15, brass(196.00, 3.0, 1.15))
render("flute_c5.wav", 1.2, flute)
render("marimba_c5.wav", 0.9, marimba)
render("strings_c4.wav", 1.35, strings)
render("synth_bass_c2.wav", 0.8, bass)
