# Inkling expert-row correctness fixtures

The tests run offline. Each fixture contains expert 0, gate row 0, with 2304 coefficients from layer 0 (NVFP4) and layer 20 (native MXFP8, GGUF Q8_0).

The SafeTensors fixture contains the original row payloads and scales from `model.llm.layers.{0,20}.mlp.experts.w13_weight`, plus the layer 0 FP32 expert maximum and outer-scale denominator. Only the container header, shapes and offsets were rewritten to describe the two rows. The source checkpoint is [thinkingmachines/Inkling-2-Mini at fcd43a4](https://huggingface.co/thinkingmachines/Inkling-2-Mini/tree/fcd43a4241eb71e9f56f5f4d4bb125438cc613d9).

The GGUF fixture contains the first 1296 bytes of `blk.0.ffn_gate_up_exps.weight`, the first four bytes of its `.scale` tensor and the first 2448 bytes of `blk.20.ffn_gate_up_exps.weight`. The two local releases `Inkling-2-Mini-NVFP4.gguf` and `Inkling-2-Mini-UD-Q4_K_XL.gguf` contain identical bytes in those ranges. The small GGUF v3 directory describes the extracted rows.

| File | SHA-256 |
| --- | --- |
| expert-rows.safetensors | 3dad214f8c7450c2fcf9d5c80811e5d56c48136dc1cb4ed8e95310069825b47a |
| gguf-expert-rows.fixture | 96a3d4732a73a3c06e62a49564cbfa56aa55be97d8fb2484011f23c31cc8220d |

`native_gguf_probe MODEL.gguf` compares the same rows in a local complete GGUF against this native fixture. The NVFP4 check requires exact equality after gate-tile packing. The Q8_0 check accounts for INT8 rounding and the FP16 block scale.

`native_quant_gpu_test` dispatches each SIMD8 DPAS shader on nine 8×8×32 tiles covering all 2304 coefficients in its captured row. Each test checks the GPU output against a CPU dot product using the rounded input activations. It reports separately the difference from a dot product with the original FP32 inputs. The inference runner uses its existing production kernels.
