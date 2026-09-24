# /// script
# requires-python = ">=3.11"
# dependencies = ["mido==1.3.3", "numpy==2.2.6", "soundfile==0.13.1"]
# ///
"""Engrave the Sugar Water sing-along voice and render it as a guide over the game track.

Run: uv run scripts/build_voice_guide.py

Writes to builds/music/voice: the part as PDF and PNG pages, the game track as WAV,
the guide voice alone, and the guide mixed over the game track. All three WAVs start
at the Ogg's first sample, so they line up in any audio editor.

MuseScore renders the guide with MS Basic Voice Oohs, because no Muse Sounds choir is
installed. The guide is practice audio and never ships in the game.
"""

import json

import mido
import numpy as np
import soundfile as sf

from build_music import LIMIT, PIECES, RATE, ROOT, SOURCE, WORK, loudness, render, run

NAME = "sugar_water_voice"
OUT = WORK / "voice"
GAME_TRACK = ROOT / "assets/audio/particle_shuffle.ogg"
# The guide sits a little under the band: loud enough to follow, quiet enough to sing over.
VOICE_RELATIVE_LU = -2.0
# MuseScore sounds notes a few milliseconds late; more than this would put the guide off the beat.
MAX_LATENESS_MS = 30


def first_note_seconds(midi_path):
    elapsed = 0.0
    for message in mido.MidiFile(midi_path):
        elapsed += message.time
        if message.type == "note_on" and message.velocity:
            return elapsed
    raise ValueError(f"no notes in {midi_path}")


def first_onset_seconds(audio):
    """Where the first note starts to sound; Voice Oohs takes about 40 ms to reach a tenth of its peak."""
    level = np.abs(audio).max(axis=1)
    return int(np.argmax(level >= .001 * level.max())) / RATE


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for stale in OUT.glob("*"):
        stale.unlink()
    run("lilypond", "-dno-point-and-click", "--formats=pdf,png", "-dresolution=100",
        "-o", str(OUT / NAME), str(SOURCE / (NAME + ".ly")))
    midi, dry, wet, summed = OUT / (NAME + ".midi"), *(WORK / f"voice-guide-{step}.wav" for step in ("dry", "wet", "summed"))
    sounds = render(midi, dry, "ms-basic")
    voice, _ = sf.read(dry, dtype="float32", always_2d=True)
    lateness_ms = (first_onset_seconds(voice) - first_note_seconds(midi)) * 1000
    assert 0 <= lateness_ms < MAX_LATENESS_MS, ("guide lateness ms", lateness_ms)

    backing = OUT / "game-track.wav"
    run("sox", str(GAME_TRACK), "-b", "24", str(backing))
    run("sox", str(dry), "-e", "floating-point", "-b", "32", str(wet), *PIECES["particle_shuffle"][2])
    band, _ = sf.read(backing, dtype="float32", always_2d=True)
    voice, _ = sf.read(wet, dtype="float32", always_2d=True)
    voice = np.pad(voice, ((0, max(0, len(band) - len(voice))), (0, 0)))[:len(band)]
    sf.write(wet, voice, RATE, subtype="FLOAT")
    gain_db = loudness(backing)[0] + VOICE_RELATIVE_LU - loudness(wet)[0]
    guide = voice * 10 ** (gain_db / 20)
    assert np.abs(guide).max() < 1, ("guide clips", float(np.abs(guide).max()))
    mix = OUT / "voice-guide-mix.wav"
    sf.write(OUT / "voice-guide.wav", guide, RATE, subtype="PCM_24")
    sf.write(summed, band + guide, RATE, subtype="FLOAT")
    run("ffmpeg", "-y", "-v", "error", "-i", str(summed), "-af",
        f"alimiter=limit={LIMIT}:attack=5:release=80:level=0", "-c:a", "pcm_s24le", str(mix))
    report = {"voice_sound": sounds, "lateness_ms": round(lateness_ms, 1), "voice_gain_db": round(gain_db, 2),
              "seconds": round(len(band) / RATE, 3), "mix_lufs_peak": loudness(mix),
              "files": sorted(str(path.relative_to(ROOT)) for path in OUT.glob("*"))}
    print(json.dumps(report, indent=2), flush=True)


if __name__ == "__main__":
    main()
