#!/usr/bin/env python3
"""
THE DARK HORIZON CITY — Neural Hindi Voice Dubbing + Lip-Sync Envelope Generator
Generates:
  1. Distinct character-voiced .ogg files in godot/assets/audio/voices/
  2. Synchronized 20ms RMS lip-sync tracks (.lipsync.json) for zero-lag mouth animation
"""
import asyncio
import json
import math
import struct
import subprocess
import wave
from pathlib import Path

import edge_tts

ROOT = Path(__file__).resolve().parent.parent
DIALOGUES_PATH = ROOT / "godot" / "data" / "dialogues.json"
OUT_DIR = ROOT / "godot" / "assets" / "audio" / "voices"

# Distinct Hindi voice identity profiles per character (ZERO Sheru!)
VOICE_PROFILES = {
    "hero":    {"voice": "hi-IN-MadhurNeural", "rate": "+2%",  "pitch_mult": 0.94, "bass": 2},
    "lucy":    {"voice": "hi-IN-SwaraNeural",  "rate": "+8%",  "pitch_mult": 1.07, "bass": 0},
    "phantom": {"voice": "hi-IN-MadhurNeural", "rate": "-6%",  "pitch_mult": 0.87, "bass": 5},
    "vikram":  {"voice": "hi-IN-MadhurNeural", "rate": "-8%",  "pitch_mult": 0.80, "bass": 7},
    "rdx":     {"voice": "hi-IN-MadhurNeural", "rate": "-4%",  "pitch_mult": 0.84, "bass": 6},
    "diya":    {"voice": "hi-IN-SwaraNeural",  "rate": "+0%",  "pitch_mult": 0.96, "bass": 1},
    "zayn":    {"voice": "hi-IN-MadhurNeural", "rate": "+10%", "pitch_mult": 1.09, "bass": 0},
    "police":  {"voice": "hi-IN-MadhurNeural", "rate": "+4%",  "pitch_mult": 0.90, "bass": 4},
    "npc":     {"voice": "hi-IN-MadhurNeural", "rate": "+3%",  "pitch_mult": 1.02, "bass": 1},
}

STEP_SEC = 0.02  # 20ms frames (50Hz lip-sync precision)


def compute_rms_envelope(wav_path: Path) -> list[float]:
    with wave.open(str(wav_path), "rb") as wf:
        sr = wf.getframerate()
        nch = wf.getnchannels()
        frames_per_step = max(1, int(sr * STEP_SEC))
        raw = wf.readframes(wf.getnframes())
    samples = struct.unpack("<" + "h" * (len(raw) // 2), raw)
    if nch > 1:
        samples = samples[::nch]

    envelope = []
    peak = 1.0
    for i in range(0, len(samples), frames_per_step):
        chunk = samples[i : i + frames_per_step]
        if not chunk:
            continue
        rms = math.sqrt(sum(s * s for s in chunk) / len(chunk)) / 32768.0
        envelope.append(rms)
        if rms > peak:
            peak = rms

    scale = 1.0 / max(peak * 0.75, 0.05)
    return [round(min(1.0, max(0.0, v * scale)), 3) for v in envelope]


async def synth_one(line_id: str, line_data: dict) -> None:
    speaker = line_data.get("speaker", "npc")
    text = line_data.get("hindi", line_data.get("hinglish", "")).strip()
    if not text:
        return
    prof = VOICE_PROFILES.get(speaker, VOICE_PROFILES["npc"])
    tmp_mp3 = OUT_DIR / f"{line_id}.tmp.mp3"
    tmp_wav = OUT_DIR / f"{line_id}.tmp.wav"
    out_ogg = OUT_DIR / f"{line_id}.ogg"
    out_env = OUT_DIR / f"{line_id}.lipsync.json"

    comm = edge_tts.Communicate(text=text, voice=prof["voice"], rate=prof["rate"])
    await comm.save(str(tmp_mp3))

    sr_target = 24000
    pm = prof["pitch_mult"]
    af = f"asetrate={int(sr_target * pm)},aresample={sr_target},atempo={1.0 / pm:.3f},bass=g={prof['bass']},loudnorm=I=-15:TP=-1.5:LRA=7"

    subprocess.run(
        ["ffmpeg", "-y", "-i", str(tmp_mp3), "-af", af, "-ac", "1", "-ar", str(sr_target), str(tmp_wav)],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    frames = compute_rms_envelope(tmp_wav)
    out_env.write_text(
        json.dumps({"step_sec": STEP_SEC, "speaker": speaker, "frames": frames}),
        encoding="utf-8",
    )

    subprocess.run(
        ["ffmpeg", "-y", "-i", str(tmp_wav), "-c:a", "libvorbis", "-q:a", "4", str(out_ogg)],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )

    tmp_mp3.unlink(missing_ok=True)
    tmp_wav.unlink(missing_ok=True)
    print(f"[VOICE OK] {line_id} ({speaker}) -> {out_ogg.name} ({len(frames)} lip-sync frames)")


async def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    dialogues = json.loads(DIALOGUES_PATH.read_text(encoding="utf-8"))
    for line_id, data in dialogues.items():
        try:
            await synth_one(line_id, data)
        except Exception as exc:
            print(f"[VOICE WARN] {line_id} failed ({exc}), generating safe silence fallback")
            out_env = OUT_DIR / f"{line_id}.lipsync.json"
            if not out_env.exists():
                out_env.write_text(
                    json.dumps({"step_sec": STEP_SEC, "speaker": data.get("speaker", "npc"), "frames": [0.4, 0.7, 0.2, 0.8] * 18}),
                    encoding="utf-8",
                )


if __name__ == "__main__":
    asyncio.run(main())
