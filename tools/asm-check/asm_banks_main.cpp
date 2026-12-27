#include "asm_banks.hpp"
#include <algorithm>
#include <format>
#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
#include <tuple>

// check_ze_banks [-l] FILE.asm ...   Counts the float add, mul and mad whose register reads collide, the files with the most
// clocks lost in loops first; -l names the lines. A report, not a test: exit status 2 if a file cannot be read, else 0.
int main(int argc, char** argv) {
  using namespace zero;
  const bool lines=argc>1 && std::string_view(argv[1])=="-l";
  const int first=lines ? 2 : 1;
  if (argc<=first) { std::cerr<<"usage: check_ze_banks [-l] FILE.asm ...\n"; return 2; }
  struct File { std::string name; BankReport report; };
  std::vector<File> files;
  for (int i=first;i<argc;++i) {
    std::ifstream file(argv[i],std::ios::binary);
    const std::string text{std::istreambuf_iterator<char>(file),{}};
    if (!file || text.empty()) { std::cerr<<argv[i]<<": cannot be read\n"; return 2; }
    auto report=find_bank_reads(text);
    if (!report) { std::cerr<<argv[i]<<": "<<report.error().message<<'\n'; return 2; }
    files.push_back({argv[i],std::move(*report)});
  }
  std::ranges::stable_sort(files,std::greater{},[](const File& f) { return std::tuple(f.report.lost_in_loops,f.report.lost_outside); });
  for (const auto& [name,report]:files) {
    if (lines)
      for (const auto& h:report.hits) {
        std::cout<<name<<':'<<h.line<<": "<<(h.loop ? "[loop] " : "");
        if (h.first==h.second) std::cout<<"three registers of one parity\n";
        else std::cout<<'r'<<h.first<<" and r"<<h.second<<" collide\n";
      }
    std::cout<<std::format("{}: {} float add/mul/mad, {} collide, {} of one parity; clocks lost: {:.0f} in loops, {:.0f} outside\n",name,
        report.instructions,report.collisions,report.one_parity,report.lost_in_loops/100.0,report.lost_outside/100.0);
  }
  return 0;
}
