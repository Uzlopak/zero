"""Generate independent first-layer BF16 captures from projected audio rows."""
import json
from pathlib import Path

import numpy as np
import torch
from qwen_asr.core.transformers_backend.configuration_qwen3_asr import Qwen3ASRTextConfig
from qwen_asr.core.transformers_backend.modeling_qwen3_asr import (
    Qwen3ASRThinkerTextDecoderLayer, Qwen3ASRThinkerTextRotaryEmbedding,
)
from safetensors import safe_open
from transformers import DynamicCache


@torch.inference_mode()
def capture_decoder(model, directory):
    config = Qwen3ASRTextConfig(**json.loads((model / "config.json").read_text())["thinker_config"]["text_config"])
    config._attn_implementation = "eager"
    layer = Qwen3ASRThinkerTextDecoderLayer(config, 0).eval().bfloat16()
    rotary = Qwen3ASRThinkerTextRotaryEmbedding(config)
    with safe_open(model / "model.safetensors", framework="pt", device="cpu") as source:
        for name, param in layer.named_parameters():
            param.copy_(source.get_tensor("thinker.model.layers.0." + name))
        embedding = source.get_tensor("thinker.model.embed_tokens.weight")
        # Cross the 512-key local-memory boundary with repeated real features.
        prefix = Path(directory) / "1100.tower.bf16"
        (Path(directory) / "long.tower.bf16").write_bytes((prefix.read_bytes() * 4)[:500 * 2048])
        for frames in (1, 100, 800, 1100, "long"):
            base = Path(directory) / str(frames)
            audio = torch.from_numpy(np.fromfile(base.with_suffix(".tower.bf16"), dtype=np.uint16))
            audio = audio.view(torch.bfloat16).reshape(-1, 1024)
            ids = [151644, 8948, 198, 151645, 198, 151644, 872, 198, 151669] + [151676] * len(audio)
            ids += [151670, 151645, 198, 151644, 77091, 198]
            x = embedding[ids].unsqueeze(0)
            x[0, 9:9+len(audio)] = audio
            cache = DynamicCache()

            def save(name, value):
                value.contiguous().view(torch.uint16).numpy().tofile(str(base) + "." + name + ".bf16")

            def forward(hidden, start):
                pos = torch.arange(start, start + hidden.size(1)).unsqueeze(0)
                bad = torch.arange(start + hidden.size(1))[None, :] > pos.T
                mask = torch.zeros_like(bad, dtype=hidden.dtype).masked_fill_(bad, -torch.inf)
                return layer(hidden, position_embeddings=rotary(hidden, pos), attention_mask=mask[None, None],
                             past_key_values=cache, use_cache=True, cache_position=pos[0])


            save("prefill", forward(x, 0))
            save("step", forward(embedding[9707].reshape(1, 1, -1), len(ids)))
            save("key", cache.layers[0].keys.transpose(1, 2))
            save("value", cache.layers[0].values.transpose(1, 2))
