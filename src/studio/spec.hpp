#pragma once
#include "core/status.hpp"
#include <array>
#include <cstdint>
#include <map>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
struct StudioBuffer {
  std::string name;
  size_t bytes=0;
  bool noise=false;  // else zero
  bool edges=false;  // noise with extreme values mixed in
};
struct StudioLaunch { std::array<uint32_t,3> grid{1,1,1}, group{1,1,1}; };
struct StudioStage {
  std::string kernel;
  StudioLaunch launch;                           // of the shipped kernel
  std::map<std::string,StudioLaunch> variants;   // those that launch differently
  std::vector<std::string> args;                 // a buffer's name or a 32-bit integer
};
// One case file: what to allocate, which kernels to run in order, and what they produce.
struct StudioCase {
  std::string name;
  std::vector<StudioBuffer> buffers;
  std::vector<StudioStage> stages;
  std::vector<std::string> outputs;
  std::string reference;  // what the kernel computes, on the CPU (reference.hpp); empty: compare with shipped
  size_t elements=0;      // how many the grids cover, for the reference
};
[[nodiscard]] Result<StudioCase> parse_studio_case(std::string_view yaml);
}
