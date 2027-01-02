#!/usr/bin/env python3
"""Extract only reviewed-demo and explicitly requested lesson audio."""

import argparse
import csv
import re
import shutil
import sys
import zipfile
from collections import Counter
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[2]
DEMO_CSV = (
    REPOSITORY_ROOT
    / "docs"
    / "handoff"
    / "cao_tri_vocabulary"
    / "vocabulary_demo_reviewed.csv"
)
DEFAULT_OUTPUT = REPOSITORY_ROOT / "mobile" / "assets" / "vocabulary_audio"
ID_PATTERN = re.compile(r"^(a1|a2|b1|b2)_l\d+_\d+$")


def read_csv(path, required_fields):
    with path.open(encoding="utf-8-sig", newline="") as source:
        reader = csv.DictReader(source, strict=True)
        if reader.fieldnames is None or not set(required_fields).issubset(
            reader.fieldnames
        ):
            raise ValueError(f"CSV thiếu cột yêu cầu: {path}")
        rows = list(reader)
    if any(None in row or None in row.values() for row in rows):
        raise ValueError(f"CSV có dòng sai số cột: {path}")
    return rows


def word_key(word):
    return word.strip().casefold()


def filename_slug(word):
    slug = re.sub(r"[^a-z0-9]+", "_", word.strip().lower()).strip("_")
    if not slug:
        raise ValueError(f"Từ không thể tạo tên asset an toàn: {word!r}")
    return slug


def prepare_audio(
    vocabulary_csv,
    manifest_csv,
    archive_path,
    demo_csv,
    output,
    include_words=(),
):
    vocabulary = read_csv(vocabulary_csv, ("id", "word"))
    manifest = read_csv(manifest_csv, ("id", "word", "file", "status"))
    demo = read_csv(demo_csv, ("id", "word"))

    vocabulary_by_id = {}
    vocabulary_by_word = {}
    for row in vocabulary:
        if not ID_PATTERN.fullmatch(row["id"]) or not row["word"].strip():
            raise ValueError(f"Dòng từ vựng không hợp lệ: {row['id']}")
        if row["id"] in vocabulary_by_id:
            raise ValueError(f"ID từ vựng trùng: {row['id']}")
        key = word_key(row["word"])
        if key in vocabulary_by_word:
            raise ValueError(f"Từ vựng trùng, không thể ánh xạ audio: {row['word']}")
        vocabulary_by_id[row["id"]] = row
        vocabulary_by_word[key] = row

    manifest_by_id = {}
    for row in manifest:
        if row["id"] in manifest_by_id:
            raise ValueError(f"ID manifest trùng: {row['id']}")
        if not ID_PATTERN.fullmatch(row["id"]):
            raise ValueError(f"ID manifest không hợp lệ: {row['id']}")
        manifest_by_id[row["id"]] = row

    targets = {}
    for row in demo:
        source = vocabulary_by_id.get(row["id"])
        if source is None or word_key(source["word"]) != word_key(row["word"]):
            raise ValueError(f"Demo không khớp CSV nguồn: {row['id']}")
        targets[word_key(row["word"])] = row["word"]

    for word in (word.strip() for word in include_words):
        if word:
            targets[word_key(word)] = word

    output.mkdir(parents=True, exist_ok=True)
    counts = Counter(targets=len(targets))
    missing = []

    with zipfile.ZipFile(archive_path) as archive:
        archive_names = set(archive.namelist())
        output_slugs = set()
        for key, word in targets.items():
            source = vocabulary_by_word.get(key)
            if source is None:
                counts["missing_source"] += 1
                missing.append(word)
                continue

            slug = filename_slug(word)
            if slug in output_slugs:
                raise ValueError(f"Tên asset trùng sau chuẩn hóa: {slug}")
            output_slugs.add(slug)

            audio = manifest_by_id.get(source["id"])
            if audio is None or word_key(audio["word"]) != key:
                counts["missing_manifest"] += 1
                missing.append(word)
                continue
            if audio["status"] != "OK_ZIP":
                counts["missing_manifest"] += 1
                missing.append(word)
                continue

            filename = Path(audio["file"])
            if (
                filename.name != audio["file"]
                or filename.suffix.lower() != ".mp3"
                or not ID_PATTERN.fullmatch(source["id"])
            ):
                raise ValueError(f"Đường dẫn audio không hợp lệ: {audio['file']}")
            level = source["id"].split("_", 1)[0]
            archive_name = f"audio/{level}/{filename.name}"
            if archive_name not in archive_names:
                counts["missing_zip"] += 1
                missing.append(word)
                continue

            info = archive.getinfo(archive_name)
            if info.file_size <= 0:
                counts["missing_zip"] += 1
                missing.append(word)
                continue

            destination = output / f"{slug}.mp3"
            with archive.open(info) as source_file, destination.open("wb") as target:
                shutil.copyfileobj(source_file, target)
            counts["copied"] += 1

    return counts, sorted(set(missing), key=str.casefold)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--vocabulary", required=True, type=Path)
    parser.add_argument("--manifest", required=True, type=Path)
    parser.add_argument("--archive", required=True, type=Path)
    parser.add_argument("--demo", type=Path, default=DEMO_CSV)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument(
        "--include-word",
        action="append",
        default=[],
        help="Add an exact English lesson word; may be supplied more than once.",
    )
    args = parser.parse_args(argv)

    counts, missing = prepare_audio(
        args.vocabulary,
        args.manifest,
        args.archive,
        args.demo,
        args.output,
        args.include_word,
    )
    print(
        "Audio preparation:",
        ", ".join(f"{key}={value}" for key, value in counts.items()),
    )
    if missing:
        print("No local recording; Flashcards will use TTS:", ", ".join(missing))
    return 0


if __name__ == "__main__":
    sys.exit(main())
