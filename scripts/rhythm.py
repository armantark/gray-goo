"""Play the rhythm section directly so a notation import cannot quantize its phrasing."""

from collections import defaultdict
import math
from pathlib import Path
import random
import subprocess

import mido

from sfz_player import Note, RATE

BANKS = {
    "piano": "SalamanderGrandPiano-V3+20200602.sf2",
    "guitar": "SpanishClassicalGuitar-20190618.sf2",
    "kit": "MuldjordKit 20201018.sf2",
}
# General MIDI to the stereo kit. Side stick, pedal hat and splash stay on Muse Percussion.
KIT = {36: 48, 38: 50, 42: 52, 46: 53, 51: 54, 49: 58, 50: 61, 48: 62, 41: 64}


def split(track, notes, parts):
    if any(m.type == "note_on" and m.channel == 9 for m in track):
        return split_kit(track, notes, parts)
    program = next((m.program for m in track if m.type == "program_change"), None)
    instrument = {0: "piano", 24: "guitar"}.get(program)
    if instrument:
        parts[instrument].extend(notes)
        return None
    return track


def split_kit(track, notes, parts):
    """Keep the original time of every event that stays on the MuseScore staff."""
    selected = [n for n in notes if n[2] in KIT]
    if not selected:
        return track
    parts["kit"].extend(selected)
    if len(notes) == len(selected):
        return None
    remainder = mido.MidiTrack()
    skipped = 0
    for msg in track:
        if msg.type in ("note_on", "note_off") and msg.note in KIT:
            skipped += msg.time
        else:
            remainder.append(msg.copy(time=msg.time + skipped))
            skipped = 0
    return remainder


def touch(instrument, key, rank, chord_size, strum, on_beat, rng):
    """Return the attack offset in seconds and change in MIDI velocity."""
    if instrument == "bass" or (instrument == "kit" and key == 36):
        return (.001 if instrument == "bass" else 0), (3 if on_beat else -4)
    if instrument == "kit":
        delay = rng.uniform(.001, .007) if key == 38 else rng.uniform(-.004, .004)
        accent = 2 if on_beat else -10
        if key in (42, 46, 49, 51):
            accent -= 12
        return delay, accent
    return rank * strum + rng.uniform(-.004, .004), (4 if rank == chord_size - 1 else -3)


def phrase(instrument, notes, piece, beat_ticks, clock):
    """Shape four-bar phrases while keeping each chord on a shared pulse."""
    rng = random.Random(f"{piece}:{instrument}")
    chords = defaultdict(list)
    for start, stop, key, velocity in notes:
        chords[start].append((key, stop, velocity))
    for tick, chord in sorted(chords.items()):
        beat = tick / beat_ticks
        # Same seed at the same tick across the whole band, especially bass and kick.
        pulse = random.Random(f"{piece}:{tick}").uniform(-.003, .003)
        swell = 5 * math.sin(math.tau * (beat / 16 - .16))
        strum = rng.uniform(.002, .004) if instrument == "guitar" else 0
        for rank, (key, stop, velocity) in enumerate(sorted(chord)):
            delay, accent = touch(instrument, key, rank, len(chord), strum, tick % beat_ticks == 0, rng)
            force = round(velocity + swell + accent + rng.uniform(-4, 4))
            start = max(0., clock(tick) + pulse + delay)
            length = clock(stop) - clock(tick)
            if instrument == "guitar":
                length *= rng.uniform(.78, .93)
            yield Note(start, start + length, key, max(1, min(force, 127)))


def render(instrument, notes, output):
    """Schedule in tenths of a millisecond on the measured MuseScore clock."""
    bank = Path(__file__).resolve().parents[1] / ".tooling/banks" / BANKS[instrument]
    if not bank.is_file():
        raise FileNotFoundError(bank)
    events, next_start = [], {}
    for note in sorted(notes, key=lambda n: n.start, reverse=True):
        key = KIT[note.pitch] if instrument == "kit" else note.pitch
        start = round(note.start * 10000)
        stop = round(note.stop * 10000)
        # Release a repeated key before its next attack, even on a pushed chord.
        events.extend([(start, note.velocity, key), (min(stop, next_start.get(key, stop)), 0, key)])
        next_start[key] = start
    track = mido.MidiTrack([mido.MetaMessage("set_tempo", tempo=500000)])
    previous = 0
    for tick, velocity, key in sorted(events):
        track.append(mido.Message("note_on", note=key, velocity=velocity, time=tick - previous))
        previous = tick
    midi = output.with_suffix(".midi")
    mido.MidiFile(type=0, ticks_per_beat=5000, tracks=[track]).save(midi)
    subprocess.run(["fluidsynth", "-niq", "-r", str(RATE), "-R", "0", "-C", "0", "-g", ".2",
                    "-T", "wav", "-O", "float", "-F", str(output), str(bank), str(midi)], check=True)
