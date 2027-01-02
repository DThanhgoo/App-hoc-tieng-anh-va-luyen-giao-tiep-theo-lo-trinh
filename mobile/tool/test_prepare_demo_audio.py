import csv
import tempfile
import unittest
import zipfile
from pathlib import Path

from prepare_demo_audio import prepare_audio


class PrepareDemoAudioTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.root = Path(self.temporary.name)

    def tearDown(self):
        self.temporary.cleanup()

    def write_csv(self, name, fields, rows):
        path = self.root / name
        with path.open("w", encoding="utf-8", newline="") as output:
            writer = csv.DictWriter(output, fieldnames=fields, lineterminator="\n")
            writer.writeheader()
            writer.writerows(rows)
        return path

    def make_inputs(self, include_audio=True, demo_word="hello"):
        vocabulary = self.write_csv(
            "vocabulary.csv",
            ("id", "word"),
            ({"id": "a1_l001_0001", "word": "hello"},),
        )
        manifest = self.write_csv(
            "manifest.csv",
            ("id", "word", "file", "status"),
            (
                {
                    "id": "a1_l001_0001",
                    "word": "hello",
                    "file": "hello.mp3",
                    "status": "OK_ZIP",
                },
            ),
        )
        demo = self.write_csv(
            "demo.csv",
            ("id", "word"),
            ({"id": "a1_l001_0001", "word": demo_word},),
        )
        archive = self.root / "audio.zip"
        with zipfile.ZipFile(archive, "w") as output:
            if include_audio:
                output.writestr("audio/a1/hello.mp3", b"sample audio")
                output.writestr("audio/a1/unrelated.mp3", b"not selected")
        return vocabulary, manifest, archive, demo

    def test_extracts_only_reviewed_demo_audio(self):
        inputs = self.make_inputs()
        output = self.root / "prepared"

        counts, missing = prepare_audio(*inputs, output)

        self.assertEqual(counts["copied"], 1)
        self.assertEqual(missing, [])
        self.assertEqual((output / "hello.mp3").read_bytes(), b"sample audio")
        self.assertEqual(list(output.glob("*.mp3")), [output / "hello.mp3"])

    def test_reports_missing_zip_audio_for_tts_fallback(self):
        inputs = self.make_inputs(include_audio=False)
        output = self.root / "prepared"

        counts, missing = prepare_audio(*inputs, output)

        self.assertEqual(counts["missing_zip"], 1)
        self.assertEqual(missing, ["hello"])
        self.assertEqual(list(output.glob("*.mp3")), [])

    def test_rejects_demo_id_and_word_mismatch(self):
        inputs = self.make_inputs(demo_word="goodbye")

        with self.assertRaisesRegex(ValueError, "Demo không khớp"):
            prepare_audio(*inputs, self.root / "prepared")

    def test_includes_requested_words_and_reports_unavailable_sources(self):
        inputs = self.make_inputs()

        counts, missing = prepare_audio(
            *inputs,
            self.root / "prepared",
            include_words=("hello", "unknown"),
        )

        self.assertEqual(counts["targets"], 2)
        self.assertEqual(counts["copied"], 1)
        self.assertEqual(counts["missing_source"], 1)
        self.assertEqual(missing, ["unknown"])


if __name__ == "__main__":
    unittest.main()
