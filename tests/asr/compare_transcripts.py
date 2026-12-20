"""Opt-in differential test for the native frontend using the pinned Qwen CPU reference."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile

import numpy as np
import torch
from qwen_asr import Qwen3ASRModel
from qwen_asr.inference.utils import normalize_audio_input, parse_asr_output


def generate(model, inputs, features):
    batch = dict(inputs, input_features=features.to(model.model.dtype))
    result = model.model.generate(**batch, max_new_tokens=256, do_sample=False)
    ids = result.sequences[:, inputs["input_ids"].shape[1]:]
    tokens = ids[0].tolist()
    eos = model.model.generation_config.eos_token_id
    if not tokens or tokens[-1] not in ([eos] if isinstance(eos, int) else eos):
        raise RuntimeError("incomplete generation")
    raw = model.processor.batch_decode(
        ids, skip_special_tokens=True, clean_up_tokenization_spaces=False
    )[0]
    language, text = parse_asr_output(raw)
    return dict(tokens=tokens, language=language, text=text)


def compare(model, build, path):
    pcm = normalize_audio_input(str(path))
    prompt = model._build_text_prompt(context="", force_language=None)
    inputs = model.processor(text=[prompt], audio=[pcm], return_tensors="pt", padding=True)
    reference = inputs["input_features"]
    frames = len(pcm) // 160
    if reference.shape != (1, 128, frames) or not torch.isfinite(reference).all():
        raise ValueError(f"invalid reference features for {path}")
    mask = inputs["feature_attention_mask"]
    if mask.shape != (1, frames) or not torch.all(mask == 1):
        raise ValueError(f"unexpected padding or truncation for {path}")
    with tempfile.TemporaryDirectory(dir=build) as temp:
        root = Path(temp)
        pcm.astype("<f4").tofile(root / "speech.pcm.f32")
        reference.numpy().astype("<f4").tofile(root / "speech.mel.f32")
        output = root / "native.f32"
        env = dict(os.environ, ZERO_ASR_FEATURE_REFERENCE_DIR=temp,
                   ZERO_ASR_FEATURE_ONLY="speech", ZERO_ASR_FEATURE_OUTPUT=str(output))
        env.pop("ZERO_ASR_FEATURE_DUMP", None)
        run = subprocess.run([build / "qwen_asr_features_test", build / "ze"], env=env)
        native = torch.from_numpy(np.fromfile(output, dtype="<f4").reshape(reference.shape))
    if not torch.isfinite(native).all():
        raise ValueError(f"nonfinite native features for {path}")
    delta = (native.double() - reference.double()).abs()
    # Use the same mask, prompt, model and cast point for both sets of features.
    expected = generate(model, inputs, reference)
    actual = generate(model, inputs, native)
    return dict(clip=path.name, pcm_sha256=hashlib.sha256(pcm.tobytes()).hexdigest(),
                frames=native.shape[-1], max_abs=delta.max().item(), mean_abs=delta.mean().item(),
                feature_pass=run.returncode == 0, reference=expected, native=actual,
                exact=expected == actual)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build", type=Path, default=Path("build"))
    parser.add_argument("--model", type=Path, required=True)
    parser.add_argument("clips", nargs="+", type=Path)
    args = parser.parse_args()
    torch.set_num_threads(4)
    model = Qwen3ASRModel.from_pretrained(
        str(args.model.resolve(strict=True)), dtype=torch.bfloat16, device_map="cpu",
        attn_implementation="eager", max_inference_batch_size=1, max_new_tokens=256)
    passed = True
    for clip in args.clips:
        result = compare(model, args.build.resolve(), clip.resolve(strict=True))
        print(json.dumps(result, ensure_ascii=False), flush=True)
        passed &= result["feature_pass"] and result["exact"]
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
