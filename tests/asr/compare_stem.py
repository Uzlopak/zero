"""Compare native BF16 rows to the pinned Qwen3-ASR stem, encoder and first decoder block."""
import argparse
import json
import os
from pathlib import Path
import shutil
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
    parser.add_argument("--encoder", action="store_true", help="also check layer 0 and the complete audio tower")
    parser.add_argument("--decoder", action="store_true", help="also check first-block prefill, KV and a cached step")
    parser.add_argument("--save-projected", type=Path, help="export validated BF16 rows for asr_decoder_bench")
    parser.add_argument("wav", type=Path)
    args = parser.parse_args()
    args.encoder = args.encoder or args.decoder
    if args.save_projected and not args.encoder:
        parser.error("--save-projected requires --encoder or --decoder")
    torch.set_num_threads(4)
    config = json.loads((args.model / "config.json").read_text())["thinker_config"]["audio_config"]
    tower = Qwen3ASRAudioEncoder(Qwen3ASRAudioEncoderConfig(**config)).eval().bfloat16()
    tower.config._attn_implementation = "eager"
    with safe_open(args.model / "model.safetensors", framework="pt", device="cpu") as source:
        for name, param in tower.named_parameters():
            if args.encoder or name.startswith("conv"):
                param.copy_(source.get_tensor("thinker.audio_tower." + name))
    extractor = WhisperFeatureExtractor.from_pretrained(args.model, local_files_only=True)
    waveform = normalize_audio_input(str(args.wav))
    mel = extractor(waveform, sampling_rate=16000, padding=True, truncation=False,
                    return_tensors="pt").input_features[0]
    if mel.shape[1] < 1100:
        raise ValueError("use at least 11 seconds of speech")

    def save(name, value):
        value.contiguous().view(torch.uint16).numpy().tofile(Path(tmp) / (name + ".bf16"))

    def capture(layer, inputs):
        hidden = inputs[0]
        save(f"{frames}.rows", hidden)
        if args.encoder:
            # Eager attention ignores cu_seqlens. Evaluate each independent
            # inference window separately so a tail never sees another window.
            def attend(x):
                boundaries = torch.tensor([0, len(x)], dtype=torch.int32)
                return x + layer.self_attn(layer.self_attn_layer_norm(x), cu_seqlens=boundaries)
            save(f"{frames}.attention", torch.cat([attend(x) for x in hidden.split(104)]))
            # Call forward directly to avoid recursively firing the capture hook.
            def block(x):
                boundaries = torch.tensor([0, len(x)], dtype=torch.int32)
                return layer.forward(x, cu_seqlens=boundaries)[0]
            save(f"{frames}.block", torch.cat([block(x) for x in hidden.split(104)]))
            def project(x):
                boundaries = torch.tensor([0, len(x)], dtype=torch.int32)
                for encoder_layer in tower.layers:
                    x = encoder_layer.forward(x, cu_seqlens=boundaries)[0]
                return tower.proj2(tower.act(tower.proj1(tower.ln_post(x))))
            save(f"{frames}.tower", torch.cat([project(x) for x in hidden.split(104)]))
            if frames == 1100:
                attn = layer.self_attn
                for name, op in (("norm", layer.self_attn_layer_norm), ("q", attn.q_proj),
                                 ("k", attn.k_proj), ("v", attn.v_proj), ("out", attn.out_proj)):
                    save(name + ".weight", op.weight)
                    save(name + ".bias", op.bias)
                for n in (1, 2, 13, 39, 103, 104):
                    x = hidden[:n]
                    save(f"{n}.input", x)
                    normalized = layer.self_attn_layer_norm(x)
                    save(f"{n}.norm", normalized)
                    for name in ("q", "k", "v"):
                        save(f"{n}.{name}", getattr(attn, name + "_proj")(normalized))
                    hook = attn.out_proj.register_forward_pre_hook(lambda _, v: save(f"{n}.context", v[0]))
                    save(f"{n}.result", attend(x))
                    hook.remove()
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
        if args.encoder:
            env["ZERO_ASR_ROW6_REFERENCE"] = tmp
            for name in ("norm", "linear", "attention"):
                subprocess.run([args.build / f"qwen_asr_encoder_{name}_test", args.build / "ze"],
                               env=env, check=True)
            subprocess.run([args.build / "qwen_asr_encoder_test"], env=env, check=True)
        if args.decoder:
            from decoder_reference import capture_decoder
            capture_decoder(args.model, tmp)
            subprocess.run([args.build / "qwen_asr_decoder_test"], env=env, check=True)
        if args.save_projected:
            args.save_projected.mkdir(parents=True, exist_ok=True)
            for frames in (1, 100, 800, 1100):
                name = f"{frames}.tower.bf16"
                shutil.copyfile(Path(tmp) / name, args.save_projected / name)


if __name__ == "__main__":
    main()
