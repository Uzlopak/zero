"""Replay normalized audio against the saved reference side of compare_transcripts.py."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile

import numpy as np
from qwen_asr.inference.utils import normalize_audio_input


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", type=Path, required=True)
    parser.add_argument("--build", type=Path, default=Path("build"))
    parser.add_argument("--reference", type=Path, required=True)
    parser.add_argument("clips", nargs="+", type=Path)
    args = parser.parse_args()
    records = {row["pcm_sha256"]: row for row in map(json.loads, args.reference.read_text().splitlines())}
    with tempfile.TemporaryDirectory(dir=args.build) as tmp:
        for i, clip in enumerate(args.clips):
            pcm = normalize_audio_input(str(clip)).astype("<f4")
            expected = records[hashlib.sha256(pcm.tobytes()).hexdigest()]["reference"]
            prefix = Path(tmp) / str(i)
            pcm.tofile(prefix.with_suffix(".f32"))
            np.asarray(expected["tokens"], dtype="<u4").tofile(prefix.with_suffix(".ids"))
            prefix.with_suffix(".txt").write_text(expected["language"] + "\n" + expected["text"], encoding="utf-8")
            print(i, clip, flush=True)
        env = dict(os.environ, ZERO_ASR_TEST_MODEL=str(args.model), ZERO_ASR_CORPUS=tmp)
        subprocess.run([args.build / "qwen_asr_transcriber_test", str(len(args.clips))], env=env, check=True)


if __name__ == "__main__":
    main()
