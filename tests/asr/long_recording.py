"""Build a sparse-speech WAV crossing the production chunk boundary and check the join."""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile
import wave


def read(path):
    with wave.open(str(path), "rb") as src:
        if (src.getframerate(), src.getsampwidth(), src.getnchannels()) != (16000, 2, 1):
            raise ValueError(f"{path} must be 16 kHz mono PCM16")
        return src.readframes(src.getnframes())


def boundary(path, left, right):
    # The first all-zero energy window in the search starts at 1195 seconds.
    if len(left) > 1195 * 32000 or len(right) <= 3 * 32000:
        raise ValueError("use a short first clip and a second clip longer than 3 s")
    with wave.open(str(path), "wb") as dst:
        dst.setparams((1, 2, 16000, 0, "NONE", ""))
        dst.writeframesraw(bytes(1195 * 32000 - len(left)))
        dst.writeframesraw(left)
        dst.writeframesraw(bytes(2 * 32000))
        dst.writeframesraw(right)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bench", type=Path)
    parser.add_argument("model", type=Path)
    parser.add_argument("corpus", type=Path)
    parser.add_argument("--result", type=Path, help="check a saved boundary benchmark JSON line")
    args = parser.parse_args()

    def run(wav):
        data = subprocess.check_output([args.bench, args.model, wav, "1", "128"], text=True)
        return json.loads(data)

    left, right = (args.corpus / name for name in ("jfk.wav", "asr_zh.wav"))
    with tempfile.TemporaryDirectory() as tmp:
        wav = Path(tmp) / "boundary.wav"
        boundary(wav, read(left), read(right))
        result = json.loads(args.result.read_text()) if args.result else run(wav)
        print(json.dumps(result, ensure_ascii=False), flush=True)
        a, b = [run(path)["transcription"] for path in (left, right)]
        actual = result["transcription"]
        if result["audio_seconds"] <= 1200 or any(t["exhausted"] for t in (a, b, actual)):
            raise SystemExit("short or truncated boundary run")
        if actual["language"] != "English,Chinese" or actual["text"] != a["text"] + b["text"]:
            raise SystemExit(f"joined transcript differs from isolated speech: {a} {b}")


if __name__ == "__main__":
    main()
