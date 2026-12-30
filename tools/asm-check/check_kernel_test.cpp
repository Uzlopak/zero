#include "core/test_support.hpp"
#include "check_kernel.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> run(decltype(&check_registers) rule, const std::string& text, const AsmInfo& info) {
  const auto program=test_value(parse_asm(text));
  return test_value(rule(program,info));
}
const std::string kLow="(W) add (8|M0) r20.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f\n";
}

int main() {
  AsmInfo large;
  large.grf=256;
  const auto unused=run(check_registers,kLow,large);
  test_require(unused.size()==1 && unused[0].rule=="registers" && unused[0].level==AsmLevel::speed,"256 registers, r40 the last");
  test_require(run(check_registers,kLow,AsmInfo{}).empty(),"128 registers");
  test_require(run(check_registers,"(W) add (8|M0) r200.0<1>:f r30.0<1;1,0>:f r40.0<1;1,0>:f\n",large).empty(),"a high one");
  // A 256-byte load into r124 reaches r131; a dpas writes eight registers.
  test_require(run(check_registers,"(W) send.ugm (1|M0) r124 r10 null:0 0x0 0x0280F580 {$1}\n",large).empty(),"a load");
  test_require(run(check_registers,"dpas.8x8 (8|M0) r124:f null:f r40.0:bf r50.0:bf {$2}\n",large).empty(),"a dpas");
  test_require(run(check_registers,"(W) mov (8|M0) r20.0<1>:ud r[a0.0]<1;1,0>:ud\n",large).empty(),"indirect may reach any");

  AsmInfo spilling;
  spilling.spill=1024;
  const auto spills=run(check_spills,kLow,spilling);
  test_require(spills.size()==1 && spills[0].rule=="spills" && spills[0].level==AsmLevel::speed,"spills");
  test_require(run(check_spills,kLow,AsmInfo{}).empty(),"none");

  AsmInfo grouped;
  grouped.group={192,1,1};
  grouped.barriers=1;
  const auto slots=run(check_slots,kLow,grouped);
  test_require(slots.size()==1 && slots[0].rule=="slots" &&
      slots[0].message=="24 threads a group leave 8 of the 128 thread slots of an Xe core idle","24 threads into 128");
  grouped.group={256,1,1};
  test_require(run(check_slots,kLow,grouped).empty(),"32 threads");
  grouped.group={192,1,1};
  grouped.barriers=0;
  test_require(run(check_slots,kLow,grouped).empty(),"no barrier and no SLM: threads go anywhere");
  grouped.slm=1024;
  test_require(run(check_slots,kLow,grouped).size()==1,"SLM keeps the group on one core");

  AsmInfo large_group=grouped;
  large_group.group={1024,1,1};
  large_group.grf=256;
  const auto over=run(check_slots,kLow,large_group);
  test_require(over.size()==1 && over[0].level==AsmLevel::error,"128 threads with a barrier into 64 slots");
  AsmInfo memory;
  memory.slm=65537;
  const auto local=run(check_slots,kLow,memory);
  test_require(local.size()==1 && local[0].level==AsmLevel::error,"more SLM than a group gets");
  // What the kernel uses, .ze_info has to declare.
  const std::string slm_load="(W) send.slm (1|M0) r20 r10 null:0 0x0 0x0210C500 {$1}\n";
  const auto undeclared=run(check_slots,slm_load,AsmInfo{});
  test_require(undeclared.size()==1 && undeclared[0].level==AsmLevel::error && undeclared[0].line==1,"SLM and no slm_size");
  AsmInfo declared;
  declared.slm=1024;
  test_require(run(check_slots,slm_load,declared).empty(),"declared");
  AsmInfo passed;
  passed.slm_argument=true;
  test_require(run(check_slots,slm_load,passed).empty(),"the host passes the size");
  test_require(run(check_slots,"(W) send.slm (1|M0) r2 r9 null:0 0x0 0x0210001F {$2}\n",AsmInfo{}).empty(),"a fence");
  const auto alone_bar=run(check_slots,kLow+"(W) sync.bar null\n",AsmInfo{});
  test_require(alone_bar.size()==1 && alone_bar[0].level==AsmLevel::error && alone_bar[0].line==2,"a barrier not declared");

  AsmInfo one;
  one.group={8,1,1};
  // A group of one thread shares a fused pair with another group: that matters only if something can differ there.
  const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
  test_require(run(check_slots,kLow+end,one).empty(),"one thread, nothing that could split the pair");
  const auto alone=run(check_slots,"(W) cmp (1|M0) (lt)f0.0 null<1>:ud r0.1<0;1,0>:ud 4:uw\n(W&f0.0) jmpi LEnd\n"+kLow+
      "LEnd:\n"+end,one);
  test_require(alone.size()==1 && alone[0].level==AsmLevel::report,"one thread and a jump on the group id");
  const auto matrix=run(check_slots,"dpasw.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf\n"+end,one);
  test_require(matrix.size()==1 && matrix[0].level==AsmLevel::report,"one thread and dpasw: the other group's rows");
  one.group={64,1,1};
  one.barriers=1;
  const auto few=run(check_slots,kLow,one);
  test_require(few.size()==1 && few[0].level==AsmLevel::report,"8 threads with a barrier: a larger group");
  AsmInfo partial;
  partial.group={12,1,1};
  const auto rest=run(check_slots,kLow,partial);
  test_require(rest.size()==1 && rest[0].level==AsmLevel::speed &&
      rest[0].message=="12 items a group on SIMD8 leave 4 lanes of the last thread idle","a partial sub-group");

  AsmInfo printing;
  printing.printf=true;
  test_require(run(check_spills,kLow,printing).size()==1,"printf");

  const auto info=test_value(parse_ze_info("kernels:\n  - name:            a\n    execution_env:\n      grf_count:       256\n"
      "      simd_size:       8\n      slm_size:        2048\n      spill_size:      64\n      private_size:    32\n"
      "    payload_arguments:\n      - arg_type:        printf_buffer\n        offset:          0\n","a"));
  test_require(info.grf==256 && info.slm==2048 && info.spill==64 && info.private_size==32 && info.printf,"the .ze_info keys");
  return 0;
}
