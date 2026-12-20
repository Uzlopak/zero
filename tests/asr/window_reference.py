"""Generate CPU transcripts with the checkpoint's per-window audio attention boundaries."""
import argparse
import hashlib
import json
from pathlib import Path

import torch
from qwen_asr import Qwen3ASRModel
from qwen_asr.inference.utils import normalize_audio_input
from compare_transcripts import generate


def windowed(module, args, kwargs):
    # The eager attention implementation ignores cu_seqlens for FlashAttention.
    # Convert the model's boundaries to an equivalent block-diagonal mask.
    x, bounds = args[:2]
    window = torch.repeat_interleave(torch.arange(len(bounds) - 1), bounds.diff())
    mask = torch.zeros((len(x), len(x)), dtype=x.dtype)
    mask.masked_fill_(window[:, None] != window[None, :], -torch.inf)
    return args, dict(kwargs, attention_mask=mask[None, None])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", type=Path, required=True)
    parser.add_argument("clips", nargs="+", type=Path)
    args = parser.parse_args()
    torch.set_num_threads(4)
    model = Qwen3ASRModel.from_pretrained(
        str(args.model.resolve(strict=True)), dtype=torch.bfloat16, device_map="cpu",
        attn_implementation="eager", max_inference_batch_size=1, max_new_tokens=256)
    # The outer loader leaves nested modules on SDPA even when passed "eager".
    # Pin the same BF16 rounding points used by the independent layer captures.
    for layer in model.model.thinker.model.layers:
        layer.self_attn.config._attn_implementation = "eager"
    for layer in model.model.thinker.audio_tower.layers:
        layer.self_attn.config._attn_implementation = "eager"
        layer.register_forward_pre_hook(windowed, with_kwargs=True)
    for clip in args.clips:
        pcm = normalize_audio_input(str(clip))
        prompt = model._build_text_prompt(context="", force_language=None)
        inputs = model.processor(text=[prompt], audio=[pcm], return_tensors="pt", padding=True)
        reference = generate(model, inputs, inputs["input_features"])
        print(json.dumps(dict(clip=clip.name, pcm_sha256=hashlib.sha256(pcm.tobytes()).hexdigest(),
                              reference=reference), ensure_ascii=False), flush=True)


if __name__ == "__main__":
    main()
