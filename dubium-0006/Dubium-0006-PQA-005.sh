#!/bin/bash
set -e

extract() {
    id="$1"
    title="$2"
    start="$3"
    duration="$4"

    ffmpeg -hide_banner -loglevel error -y \
        -ss "$start" \
        -i "audio/raw/${title}.m4a" \
        -t "$duration" \
        -c:a pcm_s16le \
        "audio/validation/${id}-original.wav"

    ffmpeg -hide_banner -loglevel error -y \
        -ss "$start" \
        -i "audio/vocals/htdemucs/${title}/vocals.wav" \
        -t "$duration" \
        -c:a pcm_s16le \
        "audio/validation/${id}-vocals.wav"

    echo "Created ${id}"
}

extract E001 "11 Trucker Speed" 60 15
extract E002 "11 Trucker Speed" 185 15
extract E003 "11 Trucker Speed" 255 40

extract E004 "13 Water In the Fuel" 60 15
extract E005 "13 Water In the Fuel" 205 15
extract E006 "13 Water In the Fuel" 245 55

echo "PQA-005 excerpt extraction complete."
