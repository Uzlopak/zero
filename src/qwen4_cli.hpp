#pragma once
// `zero --prompt` and `zero --conversation` on Qwen4 models.

namespace zero {
// Whether --model names a Qwen4 model; unreadable files are not claimed.
bool is_qwen4_command(int argc, const char* const* argv);
// Checks the model and the --ple engram. Inference is not implemented yet.
int run_qwen4_cli(int argc, char** argv);
}
