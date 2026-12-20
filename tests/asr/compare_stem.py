"""Compare native BF16 rows to the pinned Qwen3-ASR input to encoder layer 0."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile

import torch
from qwen_asr.core.transformers_backend.modeling_qwen3_asr import (
    Qwen3ASRAudioEncoder, Qwen3ASRAudioEncoderConfig,
)
from qwen_asr.inference.utils import normalize_audio_input
from safetensors import safe_open
from transformers import WhisperFeatureExtractor


class Captured(Exception):
    """Stop the CPU oracle as soon as the first block sees its input."""


@torch.inference_mode()
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", type=Path, required=True)
    parser.add_argument("--build", type=Path, default=Path("build"))
    parser.add_argument("wav", type=Path)
    args = parser.parse_args()
    torch.set_num_threads(4)
    config = json.loads((args.model / "config.json").read_text())["thinker_config"]["audio_config"]
    tower = Qwen3ASRAudioEncoder(Qwen3ASRAudioEncoderConfig(**config)).eval().bfloat16()
    with safe_open(args.model / "model.safetensors", framework="pt", device="cpu") as source:
        for name, param in tower.named_parameters():
            if name.startswith("conv"):
                param.copy_(source.get_tensor("thinker.audio_tower." + name))
    extractor = WhisperFeatureExtractor.from_pretrained(args.model, local_files_only=True)
    waveform = normalize_audio_input(str(args.wav))
    mel = extractor(waveform, sampling_rate=16000, padding=True, truncation=False,
                    return_tensors="pt").input_features[0]
    if mel.shape[1] < 1100:
        raise ValueError("use at least 11 seconds of speech")

    def capture(_layer, inputs):
        inputs[0].contiguous().view(torch.uint16).numpy().tofile(path.with_suffix(".rows.bf16"))
        raise Captured

    tower.layers[0].register_forward_pre_hook(capture)
    with tempfile.TemporaryDirectory(dir=args.build) as tmp:
        for frames in (1, 8, 9, 99, 100, 101, 201, 246, 799, 800, 801, 1100):
            path = Path(tmp) / str(frames)
            x = mel[:, :frames].contiguous()
            x.numpy().tofile(path.with_suffix(".mel.f32"))
            try:
                tower(x.bfloat16(), feature_lens=torch.tensor([frames]))
            except Captured:
                continue
            raise RuntimeError("the reference did not reach the first encoder block")
        env = dict(os.environ, ZERO_ASR_TEST_MODEL=str(args.model), ZERO_ASR_STEM_REFERENCE=tmp)
        subprocess.run([args.build / "qwen_asr_stem_test"], env=env, check=True)


if __name__ == "__main__":
    main()
