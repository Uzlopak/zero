#include "moe_reference.hpp"
#include <chrono>
#include <iostream>
#include <string>

int main(int argc, char** argv) {
  const std::string mode = argc > 1 ? argv[1] : "--bench-active";
  if (mode != "--bench-active" && mode != "--bench-suite") {
    std::cerr << "usage: megakernel_bench --bench-active|--bench-suite\n";
    return 2;
  }
  std::cout << "benchmark unavailable: Vulkan runtime/compiler is not installed in this environment\n";
  return 2;
}

