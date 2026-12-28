#pragma once
#include "core/status.hpp"
#include <array>
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
struct StudioBuffer {
  std::string name;
  size_t bytes=0;
  bool noise=false;  // else zero
  bool edges=false;  // noise with extreme values mixed in
  bool bits=false;   // noise as raw random 32-bit words, for integer inputs
  bool bf16=false;   // noise as pairs of bf16 values, for weights
  bool fp16=false;   // likewise fp16
  bool low=false;    // fp16 scaled by 2^-10, as the rounding errors beside FP16 values
  bool small=false;  // noise scaled by 2^-16
  bool iq4xs=false;  // random IQ4_XS units whose block scales are small, so projections stay finite
  bool nvfp4=false;  // random NVFP4 rows of 256 values (144 bytes), with scales as the encoder writes them
  bool positive=false;  // nvfp4 with no sign bit in any code, so that sums of values do not cancel
  std::vector<uint32_t> words;  // fixed first values, the rest zero
  std::string as;               // what an output holds, for the error figure: fp16, bf16, i16, i8; empty: float
  bool input() const { return noise || !words.empty(); }
};
struct StudioLaunch { std::array<uint32_t,3> grid{1,1,1}, group{1,1,1}; };
// Another shipped kernel on the same data. It may take its arguments differently: empty, as the stage does.
struct StudioSibling { StudioLaunch launch; std::vector<std::string> args; };
struct StudioStage {
  std::string kernel;
  StudioLaunch launch;                           // of the shipped kernel
  std::map<std::string,StudioLaunch> variants;   // those that launch differently
  std::map<std::string,StudioSibling> siblings;  // run on the same data
  std::set<std::string> own;                     // variants whose numbers may differ from shipped (numerics: own)
  std::vector<std::string> args;                 // a buffer's name, a 32-bit integer, or a float (with a '.')
};
// One case file: what to allocate, which kernels to run in order, and what they produce.
struct StudioCase {
  std::string name;
  std::vector<StudioBuffer> buffers;
  std::vector<StudioStage> stages;
  std::vector<std::string> outputs;
  std::string reference;  // what the kernel computes, on the CPU (reference.hpp); empty: compare with shipped
  size_t elements=0;      // how many the grids cover, for the reference
  float tolerance=0;      // of the shipped kernel against the reference, relative; 0 and absolute 0: equal bits
  float absolute=0;       // added to it, for results near zero
  std::string loose;      // why this kernel is allowed either; empty: bit-exact, the rule
  bool truth=false;       // the reference can also compute in double: GPU and CPU float are measured against that
  bool precise=false;     // set by the runner to ask the reference for it
};
[[nodiscard]] Result<StudioCase> parse_studio_case(std::string_view yaml);
}
