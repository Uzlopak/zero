// Checks the output of scripts/studio_opcodes_dpas.sh: every run of every code against dpas_rule, bit for bit.
// usage: ze_opcodes_dpas_codes <output of the script>    (exit 1: a line differs, or none was read)
#include "probe.hpp"
#include <charconv>
#include <cstdio>
#include <fstream>
#include <sstream>

int main(int argc, char** argv) {
  using namespace zero::opcodes;
  if (argc!=2) { std::fputs("usage: ze_opcodes_dpas_codes <output of studio_opcodes_dpas.sh>\n",stderr); return 2; }
  std::ifstream in(argv[1]);
  const Inputs inputs=forced_dpas_family().inputs;
  unsigned right=0, wrong=0;
  for (std::string line;std::getline(in,line);) {
    std::istringstream text(line);
    std::string kind, which, bar, word;
    uint32_t type=0, sub=0;
    text>>kind;
    if (kind=="known") text>>kind;
    if (!(text>>which>>type>>sub>>bar)) { std::printf("not a run: %s\n",line.c_str()); ++wrong; continue; }
    if (bar=="again") text>>bar;
    const bool real=kind=="float";
    // What the sources the line does not name stay: b, or hf.
    const DpasCode base{real?1u:4u,0}, named{type,sub};
    std::vector<uint32_t> got;
    if (text>>word && word=="control") got=dpas_rule(inputs,false,{4,0},{4,0});
    else do {
      uint32_t value=0;
      const auto [end,error]=std::from_chars(word.data(),word.data()+word.size(),value,16);
      if (error!=std::errc{} || end!=word.data()+word.size()) break;
      got.push_back(value);
    } while (text>>word);
    const bool one=which=="src1" || which=="both", two=which=="src2" || which=="both";
    if (got==dpas_rule(inputs,real,one?named:base,two?named:base)) ++right;
    else { std::printf("differs: %.100s\n",line.c_str()); ++wrong; }
  }
  std::printf("%u runs as the rule, %u not\n",right,wrong);
  return wrong || !right ? 1 : 0;
}
