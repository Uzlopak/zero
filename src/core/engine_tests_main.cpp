// Gates for the engine's shared, device-free units: `engine_tests GATE`, or every gate without an argument.
#include "core/status.hpp"

#include <iostream>
#include <string>
#include <string_view>

namespace zero {
bool run_status_tests();
bool run_gguf_tests();
bool run_tokenizer_tests();
bool run_tokenizer_model_test(const std::string& path);
bool run_q8_codec_tests();
bool run_model_chat_tests();
bool run_safetensors_tests();
}

int main(int argc, char** argv) {
  if (!zero::run_status_tests()) return 1;
  const std::string_view gate = argc > 1 ? argv[1] : "all";
  if (gate == "tokenizer" && argc == 4 && std::string_view(argv[2]) == "--model")
    return zero::run_tokenizer_model_test(argv[3]) ? 0 : 1;
  if (argc > 2 || (gate == "tokenizer" && argc != 2)) {
    std::cerr << "usage: engine_tests [gate | tokenizer --model FILE]\n";
    return 1;
  }
  const bool all = gate == "all";
  bool known = all;
  const auto run = [&](std::string_view name, bool (*test)()) {
    if (!all && gate != name) return true;
    known = true;
    return test();
  };
  const bool passed = run("gguf", zero::run_gguf_tests) && run("tokenizer", zero::run_tokenizer_tests) &&
      run("q8_codec", zero::run_q8_codec_tests) && run("model_chat", zero::run_model_chat_tests) &&
      run("safetensors", zero::run_safetensors_tests);
  if (!known) {
    std::cerr << "FAIL " << gate << ": unknown test gate\n";
    return 1;
  }
  return passed ? 0 : 1;
}
