from math import exp, pi, sin
from pathlib import Path
from random import Random
import struct
import wave


SAMPLE_RATE = 48_000
OUTPUT = Path(__file__).resolve().parents[1] / "assets" / "music_samples"


def write_wav(name: str, samples: list[float]) -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUTPUT / name), "wb") as output:
        output.setnchannels(1)
        output.setsampwidth(2)
        output.setframerate(SAMPLE_RATE)
        frames = (max(-1.0, min(1.0, sample)) for sample in samples)
        output.writeframes(
            b"".join(struct.pack("<h", round(sample * 32767)) for sample in frames)
        )


def kick() -> list[float]:
    duration = 0.22
    phase = 0.0
    samples = []
    for index in range(round(SAMPLE_RATE * duration)):
        time = index / SAMPLE_RATE
        frequency = 42 + 115 * exp(-time * 22)
        phase += 2 * pi * frequency / SAMPLE_RATE
        samples.append(0.82 * exp(-time * 19) * sin(phase))
    return samples


def snare() -> list[float]:
    random = Random(17)
    samples = []
    for index in range(round(SAMPLE_RATE * 0.18)):
        time = index / SAMPLE_RATE
        envelope = exp(-time * 24)
        tone = sin(2 * pi * 185 * time)
        samples.append(0.62 * envelope * (0.28 * tone + 0.72 * random.uniform(-1, 1)))
    return samples


def closed_hat() -> list[float]:
    random = Random(31)
    previous = 0.0
    samples = []
    for index in range(round(SAMPLE_RATE * 0.065)):
        time = index / SAMPLE_RATE
        noise = random.uniform(-1, 1)
        high_pass = noise - 0.82 * previous
        previous = noise
        samples.append(0.42 * exp(-time * 48) * high_pass)
    return samples


write_wav("kick.wav", kick())
write_wav("snare.wav", snare())
write_wav("closed_hat.wav", closed_hat())
print(f"Generated built-in music samples in {OUTPUT}")
