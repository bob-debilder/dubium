"""Deposit accepted public Dubium papers; never upload drafts or overwrite editions."""
import csv
import hashlib
import os
from pathlib import Path
import re
import tempfile
import time

import internetarchive
import requests

BASE = "https://dubium.ca/"
WA = "https://web.archive.org"
ROOT = Path(__file__).resolve().parent.parent

def check(response):
    if not response.ok:
        raise RuntimeError(f"HTTP {response.status_code}")
    return response

def record(message):
    print(message, flush=True)
    if summary := os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(summary, "a", encoding="utf-8") as f:
            f.write(message + "\n\n")

def fetch_published(serial, suffix):
    url = BASE + serial + suffix
    for attempt in range(6):
        try:
            response = check(requests.get(url, timeout=30))
            body = response.content
            if suffix == ".pdf" and body.startswith(b"%PDF-"):
                return body
            if suffix == ".html" and serial.encode() in body and b"Accepted:</strong>" in body:
                return body
        except (requests.RequestException, RuntimeError):
            pass
        if attempt < 5:
            time.sleep(15)
    raise RuntimeError(f"Published {serial}{suffix} unavailable or not an accepted paper")

def archive_item(paper, files, key, secret):
    serial = paper["identifier"]
    url = BASE + serial + ".html"
    existing = check(requests.get("https://archive.org/metadata/" + serial, timeout=30)).json()
    metadata = existing.get("metadata", {})
    if metadata and (metadata.get("source") != url or metadata.get("publisher") != "Dubium"):
        raise RuntimeError("Archive identifier already belongs to an unrelated item")
    stored = {f["name"]: f.get("md5") for f in existing.get("files", [])}
    if all(file.name in stored for file in files):
        record(f"Archive edition already deposited: https://archive.org/details/{serial}")
        return
    missing = []
    for file in files:
        if file.name not in stored:
            missing.append(str(file))
        elif stored[file.name] != hashlib.md5(file.read_bytes()).hexdigest():
            raise RuntimeError("An archived file differs; preserve it and resolve the revision manually")
    if missing:
        responses = internetarchive.upload(serial, missing, metadata={
            "title": paper["title"],
            "creator": paper["authors"].split("; "),
            "date": paper["accepted"],
            "publisher": "Dubium",
            "description": "Accepted scholarly satire from Dubium. Fictional research, not medical advice.",
            "subject": ["satire", "philosophy", "Dubium", serial],
            "source": url,
            "mediatype": "texts",
            "language": "eng",
        }, access_key=key, secret_key=secret, retries=2)
        for response in responses:
            check(response)
        record(f"Archive deposit submitted: https://archive.org/details/{serial}")

def wayback(url, accepted, key, secret):
    # Avoid repeat capture requests for already archived accepted URLs.
    r = check(requests.get("https://archive.org/wayback/available", params={"url": url}, timeout=30)).json()
    closest = r.get("archived_snapshots", {}).get("closest", {})
    if (closest.get("available") and closest.get("status") == "200"
            and closest.get("timestamp", "")[:8] >= accepted.replace("-", "")):
        return closest["url"]
    headers = {"Accept": "application/json", "Authorization": f"LOW {key}:{secret}"}
    response = check(requests.post(WA + "/save/", headers=headers, data={"url": url}, timeout=90)).json()
    job = response.get("job_id")
    if not job or not re.fullmatch(r"[A-Za-z0-9_-]+", job):
        raise RuntimeError("Wayback did not return a capture job")
    for _ in range(18):
        time.sleep(10)
        status = check(requests.get(WA + "/save/status/" + job, headers=headers, timeout=30)).json()
        if status.get("status") == "success" and re.fullmatch(r"\d{14}", status.get("timestamp", "")):
            return f"{WA}/web/{status['timestamp']}/{url}"
        if status.get("status") == "error":
            raise RuntimeError("Wayback reported a capture error")
    raise RuntimeError("Wayback capture still pending; retry after checking the archive")

def main():
    key = os.environ.get("IA_ACCESS_KEY")
    secret = os.environ.get("IA_SECRET_KEY")
    if not (key and secret):
        record("Archiving skipped: configure IA_ACCESS_KEY and IA_SECRET_KEY as repository secrets.")
        return
    papers = list(csv.DictReader((ROOT / "manuscript-register.csv").open(encoding="utf-8")))
    failed = False
    for paper in papers:
        serial = paper["identifier"]
        if not re.fullmatch(r"Dubium-\d{4}", serial) or not paper["accepted"]:
            continue
        if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", paper["accepted"]):
            raise RuntimeError("Invalid acceptance date in register")
        with tempfile.TemporaryDirectory() as tmp:
            files = []
            try:
                for suffix in (".html", ".pdf"):
                    file = Path(tmp) / (serial + suffix)
                    file.write_bytes(fetch_published(serial, suffix))
                    files.append(file)
                archive_item(paper, files, key, secret)
            except Exception as exc:
                # Do not dump HTTP requests or credentials to public logs.
                record(f"{serial}: deposit failed ({type(exc).__name__}). Check archive item and retry.")
                failed = True
                continue
            for file in files:
                try:
                    capture = wayback(BASE + file.name, paper["accepted"], key, secret)
                    record(f"{serial}: Wayback {capture}")
                except Exception as exc:
                    record(f"{serial} {file.suffix}: capture failed or pending ({type(exc).__name__}).")
                    failed = True
    if failed:
        raise SystemExit(1)

if __name__ == "__main__":
    main()
