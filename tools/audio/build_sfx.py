"""Synthesizes the placeholder sound effects. Same output every run."""
import math
import random
import struct
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parents[2] / "assets" / "audio"
RATE = 44100


def noise(seconds, decay, cutoff, rng, gain=1.0):
    """A burst of low-passed noise that dies away."""
    out, held = [], 0.0
    alpha = 1.0 - math.exp(-2.0 * math.pi * cutoff / RATE)
    for i in range(int(seconds * RATE)):
        held += alpha * (rng.uniform(-1.0, 1.0) - held)
        out.append(held * math.exp(-i / RATE / decay) * gain)
    return out


def tone(seconds, decay, start, end, gain=1.0):
    """A sine sliding from one pitch to another."""
    out, phase, count = [], 0.0, int(seconds * RATE)
    for i in range(count):
        phase += 2.0 * math.pi * (start + (end - start) * i / count) / RATE
        out.append(math.sin(phase) * math.exp(-i / RATE / decay) * gain)
    return out


def mix(*layers):
    """Adds (delay in seconds, samples) layers."""
    out = [0.0] * max(int(d * RATE) + len(s) for d, s in layers)
    for delay, samples in layers:
        for i, value in enumerate(samples, int(delay * RATE)):
            out[i] += value
    return out


def growl(seconds, start, end, rate, rng):
    """A voice-like buzz: a few harmonics, wobbling, with grit."""
    out, phase, count = [], 0.0, int(seconds * RATE)
    grit = noise(seconds, seconds * 4.0, 1400, rng, 0.5)
    for i in range(count):
        t = i / RATE
        phase += 2.0 * math.pi * (start + (end - start) * i / count) / RATE
        buzz = math.sin(phase) + 0.5 * math.sin(2 * phase) + 0.35 * math.sin(3 * phase)
        wobble = 0.65 + 0.35 * math.sin(2.0 * math.pi * rate * t)
        envelope = min(1.0, t / 0.04) * min(1.0, (seconds - t) / (seconds * 0.4))
        out.append((buzz * wobble + grit[i]) * envelope)
    return out


def write(name, samples, peak):
    top = max(abs(s) for s in samples) or 1.0
    fade = min(200, len(samples))
    for i in range(fade):  # no click at the end
        samples[-1 - i] *= i / fade
    with wave.open(str(OUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(b"".join(struct.pack("<h", int(s / top * peak * 32767)) for s in samples))


MUSIC_RATE = 22050


def note(semitones):
    """Frequency that many semitones from A2."""
    return 110.0 * 2.0 ** (semitones / 12.0)


def voice(out, start, seconds, frequency, gain, shape="saw", attack=0.01):
    """Adds one note into a looping buffer, wrapping its tail round to the start."""
    count = int(seconds * MUSIC_RATE)
    offset = int(start * MUSIC_RATE)
    phase = 0.0
    low = 0.0
    for i in range(count):
        phase = (phase + frequency / MUSIC_RATE) % 1.0
        if shape == "saw":
            raw = 2.0 * phase - 1.0
        elif shape == "square":
            raw = 1.0 if phase < 0.5 else -1.0
        else:
            raw = math.sin(2.0 * math.pi * phase)
        low += 0.18 * (raw - low)
        t = i / MUSIC_RATE
        envelope = min(1.0, t / attack) * min(1.0, (seconds - t) / (seconds * 0.5))
        out[(offset + i) % len(out)] += low * envelope * gain


def drum(out, start, kind, rng, gain):
    if kind == "kick":
        phase = 0.0
        for i in range(int(0.22 * MUSIC_RATE)):
            t = i / MUSIC_RATE
            phase += 2.0 * math.pi * (45.0 + 90.0 * math.exp(-t / 0.03)) / MUSIC_RATE
            out[(int(start * MUSIC_RATE) + i) % len(out)] += math.sin(phase) * math.exp(-t / 0.08) * gain
    else:
        length, decay = (0.16, 0.05) if kind == "snare" else (0.04, 0.012)
        held = 0.0
        for i in range(int(length * MUSIC_RATE)):
            white = rng.uniform(-1.0, 1.0)
            held += 0.5 * (white - held)
            value = held if kind == "snare" else white - held
            out[(int(start * MUSIC_RATE) + i) % len(out)] += value * math.exp(-i / MUSIC_RATE / decay) * gain


def track(bpm, chords, bass, lead, drums, rng):
    """Eight bars of four beats: pads on the chords, an eighth-note bass and a lead."""
    beat = 60.0 / bpm
    bar = beat * 4.0
    out = [0.0] * int(bar * len(chords) * MUSIC_RATE)
    for index, chord in enumerate(chords):
        at = index * bar
        for tone_in_chord in chord:
            voice(out, at, bar * 1.2, note(tone_in_chord + 12), 0.10, "saw", 0.3)
        for step, offset in enumerate(bass):
            if offset is not None:
                voice(out, at + step * beat / 2.0, beat * 0.45, note(chord[0] - 12 + offset), 0.32, "square")
        for step, offset in enumerate(lead[index % len(lead)]):
            if offset is not None:
                voice(out, at + step * beat / 2.0, beat * 0.9, note(offset + 24), 0.09, "sine", 0.02)
        for step in range(8):
            for kind, steps, gain in drums:
                if step in steps:
                    drum(out, at + step * beat / 2.0, kind, rng, gain)
    return out


def write_music(name, samples):
    top = max(abs(s) for s in samples) or 1.0
    with wave.open(str(OUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(MUSIC_RATE)
        file.writeframes(b"".join(struct.pack("<h", int(s / top * 0.55 * 32767)) for s in samples))


def build_music():
    """Original loops: a slow one for the Aerie, a driving one for rounds, a heavy one
    for bosses."""
    rng = random.Random(1999)
    n = None
    write_music("music_hub", track(
        72, [(0, 3, 7), (-4, 0, 3), (3, 7, 10), (-2, 2, 5)] * 2,
        [0, n, n, n, 0, n, 7, n],
        [[12, n, n, 10, n, 7, n, n], [n, n, 8, n, 12, n, n, n], [15, n, 14, n, 10, n, n, n], [n] * 8],
        [("hat", (2, 6), 0.08)], rng))
    write_music("music_combat", track(
        118, [(0, 3, 7), (0, 3, 7), (-4, 0, 3), (-2, 2, 5)] * 2,
        [0, 0, 12, 0, 0, 10, 0, 12],
        [[n, n, 12, n, 15, n, 12, n], [n] * 8, [n, n, 8, n, 12, n, 14, n], [n] * 8],
        [("kick", (0, 4, 5), 0.8), ("snare", (2, 6), 0.35), ("hat", (1, 3, 5, 7), 0.15)], rng))
    write_music("music_boss", track(
        140, [(0, 3, 6), (1, 4, 7), (0, 3, 6), (-2, 1, 4)] * 2,
        [0, 0, 0, 12, 0, 0, 13, 12],
        [[12, n, 13, n, 12, n, 6, n], [13, n, 16, n, 13, n, 7, n]],
        [("kick", (0, 2, 4, 6), 0.9), ("snare", (2, 6), 0.45), ("hat", (1, 3, 5, 7), 0.22)], rng))
    print("Wrote music loops")


def build():
    OUT.mkdir(parents=True, exist_ok=True)
    rng = random.Random(2088)
    sounds = {
        "tally9_fire": (mix((0, noise(0.22, 0.035, 5000, rng)), (0, tone(0.18, 0.05, 220, 60, 0.7))), 0.6),
        "breaker_fire": (mix((0, noise(0.5, 0.09, 2500, rng)), (0, tone(0.4, 0.12, 130, 35, 1.0))), 0.8),
        "reload": (mix((0, noise(0.05, 0.008, 3000, rng)), (0.12, noise(0.07, 0.012, 1500, rng))), 0.35),
        "shell": (mix((0, noise(0.06, 0.01, 2200, rng)), (0.02, tone(0.05, 0.015, 700, 400, 0.4))), 0.35),
        "hit": (tone(0.06, 0.015, 1800, 1400), 0.25),
        "head_hit": (mix((0, tone(0.1, 0.03, 2600, 2400)), (0, tone(0.1, 0.02, 3900, 3700, 0.5))), 0.3),
        "kill": (mix((0, tone(0.12, 0.04, 900, 500)), (0.05, tone(0.16, 0.05, 600, 250))), 0.35),
        "melee": (noise(0.18, 0.06, 900, rng), 0.4),
        "step": (noise(0.09, 0.018, 600, rng), 0.18),
        "land": (mix((0, noise(0.16, 0.035, 500, rng)), (0, tone(0.12, 0.04, 100, 55, 0.6))), 0.4),
        "slide": (noise(0.7, 0.3, 1100, rng), 0.28),
        "climb": (mix((0, noise(0.12, 0.04, 900, rng)), (0.14, noise(0.1, 0.03, 600, rng))), 0.3),
        "hurt": (mix((0, tone(0.25, 0.08, 160, 80)), (0, noise(0.12, 0.03, 700, rng, 0.6))), 0.55),
        # Added last so the noise in the sounds above does not change.
        "hornet_fire": (mix((0, noise(0.12, 0.018, 6500, rng)), (0, tone(0.1, 0.025, 320, 110, 0.5))), 0.5),
        "explosion": (mix((0, noise(1.1, 0.25, 1200, rng)), (0, tone(0.9, 0.22, 90, 28, 1.6))), 0.9),
        "husk_idle": (growl(0.9, 95, 70, 11, rng), 0.4),
        "husk_aggro": (growl(0.7, 130, 240, 17, rng), 0.55),
        "husk_attack": (growl(0.4, 210, 110, 23, rng), 0.6),
        "husk_die": (growl(0.8, 160, 45, 8, rng), 0.5),
        "spit": (mix((0, noise(0.35, 0.1, 900, rng)), (0, tone(0.25, 0.1, 320, 90, 0.6))), 0.5),
        "screech": (mix((0, tone(0.9, 0.6, 900, 1900, 0.7)), (0, tone(0.9, 0.5, 1330, 2400, 0.4)),
                        (0, noise(0.9, 0.4, 5000, rng, 0.3))), 0.7),
        "leap": (mix((0, tone(0.3, 0.12, 140, 520, 0.8)), (0, noise(0.2, 0.05, 2000, rng, 0.5))), 0.5),
        "clank": (mix((0, tone(0.25, 0.06, 1480, 1450, 0.7)), (0, tone(0.3, 0.09, 612, 600, 0.6)),
                      (0, noise(0.08, 0.02, 7000, rng, 0.8))), 0.55),
        "round_start": (mix((0, tone(1.6, 0.7, 110, 110)), (0.25, tone(1.4, 0.6, 164.8, 164.8, 0.8)),
                            (0.5, tone(1.2, 0.5, 220, 217, 0.7))), 0.45),
        "round_end": (mix((0, tone(0.9, 0.4, 330, 330)), (0.3, tone(1.0, 0.45, 247, 247, 0.9)),
                          (0.6, tone(1.4, 0.6, 165, 162, 0.9))), 0.4),
        "longhaul_fire": (mix((0, noise(0.6, 0.12, 2600, rng)), (0, tone(0.5, 0.16, 140, 40, 1.4))), 0.85),
        "meridian_fire": (mix((0, noise(0.16, 0.03, 3800, rng)), (0, tone(0.1, 0.04, 220, 90, 0.8))), 0.55),
        "grinder_fire": (mix((0, noise(0.2, 0.045, 2400, rng)), (0, tone(0.14, 0.06, 130, 55, 1.2))), 0.65),
        "hammerfall_fire": (mix((0, noise(0.5, 0.09, 2000, rng)), (0, tone(0.4, 0.13, 170, 45, 1.5))), 0.85),
        "flux_fire": (mix((0, noise(0.35, 0.1, 900, rng)), (0, tone(0.45, 0.2, 90, 520, 0.9))), 0.7),
        "static_lance_fire": (mix((0, noise(0.6, 0.18, 5200, rng, 0.2)), (0, tone(0.5, 0.2, 900, 120, 1.0)),
                                  (0.05, tone(0.4, 0.15, 1400, 300, 0.6))), 0.75),
        "jukebox": (mix(*[(i * 0.32, tone(0.5, 0.3, f, f, 0.8)) for i, f in
                          enumerate((220, 262, 330, 294, 262, 220, 196, 220, 262, 330, 392, 330, 294, 262, 220))]), 0.4),
    }
    for name, (samples, peak) in sounds.items():
        write(name, samples, peak)
        print(f"Wrote assets/audio/{name}.wav")
    build_music()


if __name__ == "__main__":
    build()
