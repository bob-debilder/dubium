from pathlib import Path
import numpy as np
import pandas as pd
import librosa

recordings = {
    "R001": "11 Trucker Speed",
    "R002": "13 Water In the Fuel"
}

sr = 22050
frame_length = 2048
hop_length = 256

output = Path("audio/processed")
output.mkdir(parents=True, exist_ok=True)

for recording_id, title in recordings.items():

    source = (
        Path("audio/vocals/htdemucs")
        / title
        / "vocals.wav"
    )

    print(f"\nProcessing {recording_id}: {title}",
          flush=True)

    y, sr_actual = librosa.load(
        source, sr=sr, mono=True
    )

    f0, voiced, probability = librosa.pyin(
        y,
        fmin=librosa.note_to_hz("C2"),
        fmax=librosa.note_to_hz("C5"),
        sr=sr_actual,
        frame_length=frame_length,
        hop_length=hop_length,
        resolution=0.1
    )

    time = librosa.frames_to_time(
        np.arange(len(f0)),
        sr=sr_actual,
        hop_length=hop_length
    )

    midi = librosa.hz_to_midi(f0)

    data = pd.DataFrame({
        "recording_id": recording_id,
        "frame": np.arange(len(f0)),
        "time_seconds": time,
        "frequency_hz": f0,
        "pitch_midi": midi,
        "voiced": voiced.astype(int),
        "voiced_probability": probability
    })

    destination = output / f"{recording_id}-pitch.csv"
    data.to_csv(destination, index=False, na_rep="NA")

    print(f"Frames: {len(data)}")
    print(f"Voiced proportion: {np.mean(voiced):.4f}")

    if np.any(voiced):
        print(f"Median F0: {np.nanmedian(f0):.2f} Hz")
        print(f"Minimum F0: {np.nanmin(f0):.2f} Hz")
        print(f"Maximum F0: {np.nanmax(f0):.2f} Hz")

    print(f"Saved: {destination}", flush=True)

print("\nPitch extraction complete.")
