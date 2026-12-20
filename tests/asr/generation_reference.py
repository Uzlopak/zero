"""Capture full Qwen3-ASR greedy decoding from validated BF16 encoder outputs."""
import argparse
import json
from pathlib import Path

import numpy as np
import torch
from qwen_asr.core.transformers_backend.configuration_qwen3_asr import Qwen3ASRTextConfig
from qwen_asr.core.transformers_backend.modeling_qwen3_asr import (
    Qwen3ASRThinkerTextDecoderLayer, Qwen3ASRThinkerTextRotaryEmbedding, Qwen3ASRTextRMSNorm,
)
from safetensors import safe_open
from transformers import DynamicCache


@torch.inference_mode()
def capture(model, directory):
    torch.set_num_threads(4)
    cfg = Qwen3ASRTextConfig(**json.loads((model / "config.json").read_text())["thinker_config"]["text_config"])
    cfg._attn_implementation = "eager"
    rotary = Qwen3ASRThinkerTextRotaryEmbedding(cfg)
    norm = Qwen3ASRTextRMSNorm(cfg.hidden_size, eps=cfg.rms_norm_eps).eval().bfloat16()
    with safe_open(model / "model.safetensors", framework="pt", device="cpu") as source:
        embedding = source.get_tensor("thinker.model.embed_tokens.weight")
        head = source.get_tensor("thinker.lm_head.weight")
        norm.weight.copy_(source.get_tensor("thinker.model.norm.weight"))
        layers = []
        for i in range(cfg.num_hidden_layers):
            layer = Qwen3ASRThinkerTextDecoderLayer(cfg, i).eval().bfloat16()
            for name, param in layer.named_parameters():
                param.copy_(source.get_tensor(f"thinker.model.layers.{i}." + name))
            layers.append(layer)
        for frames in (1, 100, 800, 1100):
            audio = torch.from_numpy(np.fromfile(directory / f"{frames}.tower.bf16", dtype=np.uint16))
            audio = audio.view(torch.bfloat16).reshape(-1, 1024)
            ids = [151644, 8948, 198, 151645, 198, 151644, 872, 198, 151669] + [151676] * len(audio)
            ids += [151670, 151645, 198, 151644, 77091, 198]
            x = embedding[ids].unsqueeze(0)
            x[0, 9:9+len(audio)] = audio
            cache = DynamicCache()
            start = 0
            tokens = []
            for step in range(5):
                def save(name, value):
                    value.contiguous().view(torch.uint16).numpy().tofile(directory / f"{frames}.{step}.{name}.bf16")

                pos = torch.arange(start, start + x.size(1)).unsqueeze(0)
                bad = torch.arange(start + x.size(1))[None, :] > pos.T
                mask = torch.zeros_like(bad, dtype=x.dtype).masked_fill_(bad, -torch.inf)
                angles = rotary(x, pos)
                for i, layer in enumerate(layers):
                    x = layer(x, position_embeddings=angles, attention_mask=mask[None, None],
                              past_key_values=cache, use_cache=True, cache_position=pos[0])
                    if step == 0:
                        save(f"layer{i}", x)
                save("hidden", x)
                out = norm(x[:, -1:])
                save("norm", out)
                logits = torch.nn.functional.linear(out, head)
                save("logits", logits)
                token = int(logits.argmax())
                tokens.append(token)
                start += x.size(1)
                x = embedding[token].reshape(1, 1, -1)
            print(frames, tokens, flush=True)
            np.array(tokens, dtype=np.uint32).tofile(directory / f"{frames}.tokens")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", type=Path, required=True)
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()
    capture(args.model, args.directory)
