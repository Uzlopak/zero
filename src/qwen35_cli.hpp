#pragma once
// `zero --prompt` and `zero --conversation` on Qwen3.5 models.

namespace zero {
// Whether --model names a Qwen3.5 model; unreadable files are not claimed.
bool is_qwen35_command(int argc, const char* const* argv);
int run_qwen35_cli(int argc, char** argv);
}
