#include "core/test_support.hpp"
#include "check_entry.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(const std::string& text, uint32_t entry) {
  AsmInfo info;
  if (entry) info.second_entry=entry;
  const auto program=test_value(parse_asm(text));
  return test_value(check_entry(program,info));
}
// `used` instructions of the first entry, `nops` behind them, then the code both entries share.
std::string kernel(int used, int nops) {
  std::string text="L0:\n";
  for (int i=0;i<used;++i) text+="(W) add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 0x1:ud\n";
  for (int i=0;i<nops;++i) text+="        nop\n";
  return text+"(W) mov (8|M0) r3.0<1>:ud r0.0<1;1,0>:ud\n";
}
}

int main() {
  // 9 instructions end at byte 144: no earlier multiple of 64 than 192 holds them.
  test_require(run(kernel(9,3),192).empty(),"padded as far as needed");
  const auto early=run(kernel(8,4),192);
  test_require(early.size()==1 && early[0].rule=="entry" && early[0].level==AsmLevel::speed && early[0].line==14,"128 holds it");
  test_require(early[0].message=="the first entry's code ends at byte 128: the second entry could start at byte 128, not 192, "
      "4 nops fewer (offset_to_skip_per_thread_data_load and _entry move with it)","the message");
  test_require(run(kernel(8,0),128).empty(),"no padding at all");
  // A compacted instruction takes 8 bytes: 7 + one of them end at byte 120.
  auto compacted=kernel(7,4);
  compacted.insert(4,"(W) mov (8|M0) r4.0<1>:ud r0.0<1;1,0>:ud {Compacted}\n");
  compacted.insert(compacted.rfind("(W) mov"),"        nop {Compacted}\n");
  test_require(run(compacted,192).size()==1,"compacted instructions are half as long");
  // A sync.nop is not padding.
  auto waiting=kernel(8,3);
  waiting.insert(waiting.find("        nop"),"        sync.nop null {$0.dst}\n");
  test_require(run(waiting,192).empty(),"a sync.nop is code");

  test_require(run(kernel(8,4),0).empty(),"one entry");
  const auto inside=run(kernel(8,3),184);
  test_require(inside.size()==1 && inside[0].level==AsmLevel::error,"not a multiple of 64");
  auto shifted=kernel(8,4);
  shifted.insert(4,"(W) mov (8|M0) r4.0<1>:ud r0.0<1;1,0>:ud {Compacted}\n");
  const auto between=run(shifted,192);
  test_require(between.size()==1 && between[0].level==AsmLevel::error,"no instruction starts there");
  const auto past=run(kernel(2,0),192);
  test_require(past.size()==1 && past[0].level==AsmLevel::error,"past the end");

  const auto info=test_value(parse_ze_info("kernels:\n  - name: k\n    execution_env:\n"
      "      simd_size:       8\n      offset_to_skip_per_thread_data_load: 192\n","k"));
  test_require(info.second_entry && *info.second_entry==192,"read from .ze_info");
}
