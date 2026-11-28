#include "moe_reference.hpp"
#include "q4k_codec.hpp"
#include <iostream>
#include <string>

namespace zero { bool q4k_codec_tests(); bool run_moe_reference_tests(); }

int main(int argc, char** argv) {
  const std::string gate = argc > 1 ? argv[1] : "all";
  bool ok = true;
  if (gate == "all" || gate == "q4k_decode") ok = ok && zero::q4k_codec_tests();
  if (gate == "all" || gate == "fixtures") ok = ok && zero::run_moe_reference_tests();
  if (gate == "barrier_stress" || gate == "hardware") {
    std::cerr << gate << ": Vulkan integration requires the target runtime\n";
    return 2;
  }
  std::cout << (ok ? "PASS " : "FAIL ") << (gate == "all" ? "q4k_decode fixtures" : gate) << '\n';
  return ok ? 0 : 1;
}

