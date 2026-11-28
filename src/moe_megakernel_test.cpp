#include "moe_reference.hpp"
#include "q4k_codec.hpp"
#include <iostream>
#include <exception>
#include <string>

namespace zero { bool q4k_codec_tests(); bool run_moe_reference_tests(); }
namespace zero { void run_vk_device_tests(); void run_vk_buffer_tests(); }

int main(int argc, char** argv) {
  const std::string gate = argc > 1 ? argv[1] : "all";
  bool ok = true;
  if (gate == "all" || gate == "q4k_decode") ok = ok && zero::q4k_codec_tests();
  if (gate == "all" || gate == "fixtures") ok = ok && zero::run_moe_reference_tests();
  if (gate == "hardware") {
    try {
      zero::run_vk_device_tests();
      zero::run_vk_buffer_tests();
      std::cout << "PASS hardware\n";
    } catch (const std::exception& e) {
      std::cerr << "FAIL hardware: " << e.what() << '\n';
      return 1;
    }
    return 0;
  }
  if (gate == "barrier_stress") {
    std::cerr << "barrier_stress: target shader dispatch harness unavailable\n";
    return 2;
  }
  std::cout << (ok ? "PASS " : "FAIL ") << (gate == "all" ? "q4k_decode fixtures" : gate) << '\n';
  return ok ? 0 : 1;
}

