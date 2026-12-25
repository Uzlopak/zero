#include "ze/asm_waits.hpp"
#include <fstream>
#include <iostream>
#include <iterator>

// check_ze_waits FILE.asm ...   Prints each missing wait; exit status 1 if there is one, 2 if a file cannot be read.
int main(int argc, char** argv) {
  using namespace zero;
  if (argc<2) { std::cerr<<"usage: check_ze_waits FILE.asm ...\n"; return 2; }
  size_t total=0;
  for (int i=1;i<argc;++i) {
    std::ifstream file(argv[i],std::ios::binary);
    const std::string text{std::istreambuf_iterator<char>(file),{}};
    if (!file || text.empty()) { std::cerr<<argv[i]<<": cannot be read\n"; return 2; }
    const auto missing=find_missing_waits(text);
    if (!missing) { std::cerr<<argv[i]<<": "<<missing.error().message<<'\n'; return 2; }
    for (const auto& m:*missing)
      std::cout<<argv[i]<<':'<<m.line<<": "<<m.hazard<<" without a wait for line "<<m.earlier<<", "<<m.distance<<" instructions before\n";
    total+=missing->size();
  }
  return total!=0;
}
