"""
Tixo Sound Generator
====================
Generates all 8 game sounds using only Python stdlib (wave + math).
No dependencies needed. Outputs .wav files to assets/sounds/.

Sounds generated:
  tap.wav           — cell placement pop (X or O placed)
  win.wav           — victory ascending fanfare
  draw.wav          — neutral draw chime
  lose.wav          — loss descending melody
  timer_tick.wav    — per-second timer tick
  timer_danger.wav  — last-3-seconds urgent pulse
  button.wav        — UI button click
  tournament_win.wav — tournament champion fanfare
"""

import wave
import math
import struct
import os

SAMPLE_RATE = 44100
OUT_DIR = os.path.join(os.path.dirname(__file__), "assets", "sounds")


# ─── Low-level helpers ────────────────────────────────────────────────────────

def sine(freq: float, t: float, amplitude: float = 1.0) -> float:
    return amplitude * math.sin(2 * math.pi * freq * t)

def envelope(t: float, duration: float, attack: float = 0.005, release: float = 0.08) -> float:
    """Simple attack-sustain-release envelope (0.0 → 1.0)."""
    if t < attack:
        return t / attack
    if t > duration - release:
        return max(0.0, (duration - t) / release)
    return 1.0

def render(samples: list[float], filename: str) -> None:
    """Write a list of float samples (–1.0 to +1.0) to a mono 16-bit WAV."""
    peak = max(abs(s) for s in samples) or 1.0
    normalized = [s / peak for s in samples]
    path = os.path.join(OUT_DIR, filename)
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)   # 16-bit
        wf.setframerate(SAMPLE_RATE)
        for s in normalized:
            clamped = max(-1.0, min(1.0, s * 0.85))
            wf.writeframes(struct.pack("<h", int(clamped * 32767)))
    print(f"  ✓  {filename}  ({len(samples) / SAMPLE_RATE * 1000:.0f} ms)")


def note_samples(
    freq: float,
    duration: float,
    amplitude: float = 1.0,
    attack: float = 0.005,
    release: float = 0.06,
    harmonics: bool = False,
) -> list[float]:
    """Generate one sustained note as samples."""
    n = int(SAMPLE_RATE * duration)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = envelope(t, duration, attack, release)
        if harmonics:
            s = (sine(freq, t, 0.60)
               + sine(freq * 2, t, 0.25)
               + sine(freq * 3, t, 0.10))
        else:
            s = sine(freq, t)
        out.append(s * env * amplitude)
    return out


def concat(*parts: list[float]) -> list[float]:
    result = []
    for p in parts:
        result.extend(p)
    return result


def silence(duration: float) -> list[float]:
    return [0.0] * int(SAMPLE_RATE * duration)


# ─── Sound definitions ────────────────────────────────────────────────────────

def make_tap():
    """Short percussive pop — cell placement."""
    # Quick tone with very fast decay
    n = int(SAMPLE_RATE * 0.09)
    samples = []
    freq = 820.0
    for i in range(n):
        t = i / SAMPLE_RATE
        env = math.exp(-t * 40)  # exponential decay
        noise_mod = 1 + 0.08 * math.sin(2 * math.pi * 1800 * t)
        s = sine(freq * noise_mod, t) * env
        samples.append(s)
    render(samples, "tap.wav")


def make_button():
    """Soft UI button click — very short."""
    n = int(SAMPLE_RATE * 0.045)
    samples = []
    freq = 620.0
    for i in range(n):
        t = i / SAMPLE_RATE
        env = math.exp(-t * 80)
        s = sine(freq, t) * env * 0.7
        samples.append(s)
    render(samples, "button.wav")


def make_timer_tick():
    """Per-second tick — high, very short."""
    n = int(SAMPLE_RATE * 0.030)
    samples = []
    freq = 1100.0
    for i in range(n):
        t = i / SAMPLE_RATE
        env = math.exp(-t * 120)
        s = sine(freq, t) * env * 0.5
        samples.append(s)
    render(samples, "timer_tick.wav")


def make_timer_danger():
    """Urgent double-pulse when timer < 3 s."""
    def pulse(freq, dur):
        n = int(SAMPLE_RATE * dur)
        out = []
        for i in range(n):
            t = i / SAMPLE_RATE
            env = math.exp(-t * 30)
            # slight vibrato for urgency
            vib = 1 + 0.015 * math.sin(2 * math.pi * 14 * t)
            out.append(sine(freq * vib, t) * env)
        return out

    samples = concat(
        pulse(1320, 0.055),
        silence(0.030),
        pulse(1320, 0.055),
        silence(0.060),
    )
    render(samples, "timer_danger.wav")


def make_win():
    """Triumphant ascending arpeggio — C5 E5 G5 C6."""
    C5, E5, G5, C6 = 523.25, 659.25, 783.99, 1046.50
    gap = 0.025

    samples = concat(
        note_samples(C5, 0.18, harmonics=True),
        silence(gap),
        note_samples(E5, 0.18, harmonics=True),
        silence(gap),
        note_samples(G5, 0.18, harmonics=True),
        silence(gap),
        note_samples(C6, 0.45, attack=0.01, release=0.20, harmonics=True),
    )
    render(samples, "win.wav")


def make_lose():
    """Descending sad drop — C5 A4 F4."""
    C5, A4, F4 = 523.25, 440.00, 349.23

    samples = concat(
        note_samples(C5, 0.20, harmonics=True),
        silence(0.02),
        note_samples(A4, 0.20, harmonics=True),
        silence(0.02),
        note_samples(F4, 0.38, release=0.18, harmonics=True),
    )
    render(samples, "lose.wav")


def make_draw():
    """Neutral wobbling two-note chime — bittersweet."""
    G4, E4 = 392.0, 329.63

    samples = concat(
        note_samples(G4, 0.22, harmonics=True),
        silence(0.03),
        note_samples(E4, 0.38, release=0.20, harmonics=True),
    )
    render(samples, "draw.wav")


def make_tournament_win():
    """Extended fanfare — triumphant multi-note sequence."""
    C5, E5, G5, E5b, C6, G5b, C6b = (
        523.25, 659.25, 783.99, 622.25, 1046.50, 739.99, 1174.66
    )
    gap = 0.018

    samples = concat(
        # Opening call
        note_samples(C5,  0.12, harmonics=True),
        silence(gap),
        note_samples(E5,  0.12, harmonics=True),
        silence(gap),
        note_samples(G5,  0.12, harmonics=True),
        silence(gap),
        # Big chord hit
        note_samples(C6,  0.20, harmonics=True),
        silence(0.04),
        # Second phrase — higher
        note_samples(G5,  0.10, harmonics=True),
        silence(gap),
        note_samples(C6,  0.10, harmonics=True),
        silence(gap),
        # Glorious long resolution
        note_samples(C6b, 0.60, attack=0.015, release=0.30, harmonics=True),
    )
    render(samples, "tournament_win.wav")


# ─── Main ─────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    os.makedirs(OUT_DIR, exist_ok=True)
    print(f"\nGenerating Tixo sounds → {OUT_DIR}\n")

    make_button()
    make_tap()
    make_timer_tick()
    make_timer_danger()
    make_draw()
    make_lose()
    make_win()
    make_tournament_win()

    print("\nAll sounds generated! ✅")
    print("\nPlaying each sound:\n")

    import subprocess, time
    sounds = [
        ("button.wav",          "🔘 button click"),
        ("tap.wav",             "🎯 cell tap (place mark)"),
        ("timer_tick.wav",      "⏱  timer tick"),
        ("timer_danger.wav",    "⚠️  timer danger pulse"),
        ("draw.wav",            "🤝 draw"),
        ("lose.wav",            "😤 lose"),
        ("win.wav",             "🏆 win"),
        ("tournament_win.wav",  "👑 tournament champion"),
    ]

    for filename, label in sounds:
        path = os.path.join(OUT_DIR, filename)
        print(f"  {label}  →  {filename}")
        subprocess.run(["afplay", path])
        time.sleep(0.3)

    print("\nDone! 🎵")
