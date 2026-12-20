#pragma once
#include "runner/ze.hpp"

namespace zero {
struct Qwen4Ze::Group {
  struct Entry { std::vector<std::pair<uintptr_t,uint32_t>> key;std::unique_ptr<Qwen4ZeVerify> verify;uint64_t used; };
  std::vector<Entry> entries;
  uint64_t clock=0;
  // Recordings hold pointers to both slots. Drop them before either slot rebinds its state.
  struct Prompt {
    Qwen4Ze* first=nullptr;
    Qwen4Ze* second=nullptr;
    uint32_t split=0;
    std::unique_ptr<Qwen4ZePrefill> graph;
    std::array<std::unique_ptr<Qwen4ZeMtpPrefill>,2> mtp;
  } prompt;
};
}
