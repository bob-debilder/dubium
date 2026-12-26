from pathlib import Path
import numpy as np
import pandas as pd
import librosa

recordings = {
    "R001": "11 Trucker Speed",
    "R002": "13 Water In the Fuel"
}

treatments = {
    "T001": ("C2", "C5"),
    "T002": ("E2", "C5"),
    "T003": ("C3", "C5"),
    "T004": ("C2", "C6"),
    "T005": ("E2", "C6"),
    "T006": ("C3", "C6")
}

sr = 22050
frame_length = 2048
hop_length = 256

output = Path("audio/processed/PQA-002")
output.mkdir(parents=True, exist_ok=True)

summary = []

for rid, title in recordings.items():

    source = (
        Path("audio/vocals/htdemucs")
        / title / "vocals.wav"
    )

    y, _ = librosa.load(source, sr=sr, mono=True)

    for tid, (low, high) in treatments.items():

        print(
            f"\n{rid} {tid}: {low} to {high}",
            flush=True
        )

        f0, voiced, probability = librosa.pyin(
            y,
            fmin=librosa.note_to_hz(low),
            fmax=librosa.note_to_hz(high),
            sr=sr,
            frame_length=frame_length,
            hop_length=hop_length,
            resolution=0.1
        )

        midi = librosa.hz_to_midi(f0)

        time = librosa.frames_to_time(
            np.arange(len(f0)),
            sr=sr,
            hop_length=hop_length
        )

        d = pd.DataFrame({
            "recording_id": rid,
            "treatment_id": tid,
            "frame": np.arange(len(f0)),
            "time_seconds": time,
            "frequency_hz": f0,
            "pitch_midi": midi,
            "voiced": voiced.astype(int),
            "voiced_probability": probability
        })

        d.to_csv(
            output / f"{rid}-{tid}.csv",
            index=False,
            na_rep="NA"
        )

        keep = voiced & np.isfinite(midi)
        pitch = midi[keep]

        lower = librosa.note_to_midi(low)
        upper = librosa.note_to_midi(high)

        result = {
            "recording_id": rid,
            "treatment_id": tid,
            "lower_midi": lower,
            "upper_midi": upper,
            "frames": len(d),
            "voiced_frames": int(keep.sum()),
            "voiced_proportion": keep.mean(),
            "median_midi": np.median(pitch),
            "lower_boundary": np.mean(
                pitch <= lower + 0.5
            ),
            "upper_boundary": np.mean(
                pitch >= upper - 0.5
            ),
            "median_voiced_probability":
                np.median(probability[keep])
        }

        summary.append(result)

        pd.DataFrame(summary).to_csv(
            output / "PQA-002-summary.csv",
            index=False
        )

        print(
            f"Voiced proportion: "
            f"{result['voiced_proportion']:.4f}"
        )
        print(
            f"Lower boundary: "
            f"{result['lower_boundary']:.4f}"
        )
        print(
            f"Upper boundary: "
            f"{result['upper_boundary']:.4f}"
        )

print("\nPQA-002 complete.", flush=True)
