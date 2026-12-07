#pragma once
// `zero --prompt` and `zero --conversation` on Qwen4 models.

namespace zero {
// Whether --model names a Qwen4 model; unreadable files are not claimed.
bool is_qwen4_command(int argc, const char* const* argv);
// Runs on the CPU reference until the GPU kernels exist.
int run_qwen4_cli(int argc, char** argv);
}
