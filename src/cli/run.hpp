#pragma once
// `zero --prompt` and `zero --conversation` on Qwen4 models.

namespace zero {
// Runs on Level Zero; returns the exit code and prints any error.
int run_cli(int argc, char** argv);
}
