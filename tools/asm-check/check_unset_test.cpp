#include "core/test_support.hpp"
#include "check_unset.hpp"
#include <string>
using namespace zero;

namespace {
std::vector<Finding> scan(const std::string& text, bool local_ids=false) {
  const auto program=test_value(parse_asm(text));
  AsmInfo info;
  info.local_ids=local_ids;
  return test_value(check_unset(program,info));
}
void one(const std::string& text, size_t line, std::string_view says) {
  const auto hits=scan(text);
  test_require(hits.size()==1 && hits[0].line==line && hits[0].rule=="unset" && hits[0].level==AsmLevel::error &&
      hits[0].message.find(says)!=std::string::npos,text);
}
void none(const std::string& text) { test_require(scan(text).empty(),text); }
const std::string end="(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
}

int main() {
  // A scalar read of an element no path writes: r7.2:uw is bytes 4-5, and only bytes 8-11 are written.
  const std::string dword="(W) mov (1|M0) r7.2<1>:ud 0x5:ud\n";
  one(dword+"(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n",2,"nothing writes");
  none(dword+"(W) mov (1|M0) r40.0<1>:ud r7.4<0;1,0>:uw\n");
  // Half of the element is enough, and so are a later write round a loop and a write on one path.
  none("(W) mov (1|M0) r73.0<1>:uw f0.0<0;1,0>:uw\n(W) mov (1|M0) r40.0<1>:ud r73.0<0;1,0>:ud\n");
  none("L1:\n(W) mov (1|M0) r40.0<1>:ud r7.0<0;1,0>:ud\n(W) mov (1|M0) r7.0<1>:ud 0x1:ud\n(W&f0.0) jmpi L1\n"
      "(W) mov (1|M0) r41.0<1>:ud r7.0<0;1,0>:ud\n");
  one("(W) mov (1|M0) r40.0<1>:ud r7.0<0;1,0>:ud\n",1,"nothing writes");
  none("(W&f0.0) jmpi L1\n(W) mov (1|M0) r7.0<1>:ud 0x1:ud\nL1:\n(W) mov (1|M0) r40.0<1>:ud r7.0<0;1,0>:ud\n");
  // What messages and indirect writes bring.
  none("(W) send.ugm (1|M0) r7 r127 null:0 0x0 0x02100500 {$1}\n(W) mov (1|M0) r40.0<1>:ud r7.0<0;1,0>:ud\n");
  none("(W) mov (1|M0) r[a0.0]<1>:ud 0x1:ud\n(W) mov (1|M0) r40.0<1>:ud r7.0<0;1,0>:ud\n");
  // Lanes nobody wrote are padding, and messages send whole registers.
  none("mov (8|M0) r40.0<1>:f r7.0<1;1,0>:f\n");
  none("(W) send.gtwy (1|M0) null r7 null:0 0x0 0x02000004 {$1}\n");
  // The thread start fills r0 and r1, and up to r4 with local ids.
  none("(W) mov (1|M0) r40.0<1>:ud r0.2<0;1,0>:ud\n(W) mov (1|M0) r40.0<1>:ud r1.3<0;1,0>:ud\n");
  one("(W) mov (1|M0) r40.0<1>:ud r3.0<0;1,0>:ud\n",1,"nothing writes");
  test_require(scan("(W) mov (1|M0) r40.0<1>:ud r3.0<0;1,0>:ud\n",true).empty(),"local ids");

  // The slip with the other half written: the dword is computed and never read, the word of the same name is read.
  const std::string both="(W) mov (1|M0) r7.1<1>:ud 0x1:ud\n"+dword;
  one(both+"(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n",3,"counts words");
  none(both+"(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n(W) mov (1|M0) r41.0<1>:ud r7.2<0;1,0>:ud\n");
  none(both+"(W) mov (1|M0) r40.0<1>:ud r7.4<0;1,0>:uw\n");
  // A single value read by every lane is the same slip.
  one(both+"(W) mul (8|M0) r40.0<1>:ud r41.0<1;1,0>:ud r7.2<0;1,0>:uw\n",3,"counts words");
  // A later use of the register reads other values: this dword was replaced before anything read it.
  const std::string reuse="(W) mov (8|M0) r7.0<1>:uw 0x32103210:uv\n(W) shl (8|M0) r40.0<1>:ud r7.0<1;1,0>:uw 3:uw\n";
  one(both+"(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n"+reuse,3,"counts words");
  // Not a slip: the word is read after the dword was replaced, or the dword is read on one way or a round later.
  none(both+reuse+"(W) mov (1|M0) r41.0<1>:ud r7.2<0;1,0>:uw\n");
  none(both+"(W&f0.0) jmpi L1\n(W) mov (1|M0) r41.0<1>:ud r7.2<0;1,0>:ud\nL1:\n(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n");
  none(both+"L1:\n(W) mov (1|M0) r41.0<1>:ud r7.2<0;1,0>:ud\n(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n"
      "(W) mov (1|M0) r7.2<1>:ud 0x1:ud\n(W&f0.0) jmpi L1\n");
  // Names used on purpose: a dword name that is read as a dword elsewhere (the last, unused advance of a pointer in
  // moe_q4k_f16), and one that is also written as a word (the archived dit_gemm).
  none(both+"(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n(W) mov (1|M0) r7.2<1>:ud 0x2:ud\n"
      "(W) mov (1|M0) r41.0<1>:ud r7.2<0;1,0>:ud\n");
  none(both+"(W) mov (1|M0) r7.2<1>:uw 0x4:uw\n(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n");
  none(both+"(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n(W&f0.0) mov (1|M0) r7.2<1>:ud 0x2:ud\n"
      "(W) mov (1|M0) r41.0<1>:ud r7.2<0;1,0>:ud\n");
  none(both+"(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n(W) send.ugm (1|M0) null r7 null:0 0x0 0x02000504 {$1}\n");

  // A dword that only its own update reads is never read either: the round bit of dflash2_topk_merge_ze, taken as
  // r7.3:uw (the upper half of r7.1) where r7.6:uw is its low half.
  const std::string bit="(W) mov (1|M0) r7.1<1>:ud 0x1:ud\n(W) mov (1|M0) r7.3<1>:ud 0x80000000:ud\nL1:\n"
      "(W) rol (1|M0) r7.3<1>:ud r7.3<0;1,0>:ud 1:uw\n";
  const std::string again="(W&f0.0) jmpi L1\n";
  one(bit+"(W) mov (1|M0) f0.1<1>:uw r7.3<0;1,0>:uw\n"+again,5,"counts words");
  none(bit+"(W) mov (1|M0) f0.1<1>:uw r7.6<0;1,0>:uw\n"+again);
  none(bit+"(W) mov (1|M0) f0.1<1>:uw r7.3<0;1,0>:uw\n(W) mov (8|M0) r40.0<1>:ud r7.3<0;1,0>:ud\n"+again);
  // An update that also sets a flag or the carry uses the value.
  const std::string word="(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:uw\n";
  none(both+word+"(W) add (1|M0) (ne)f0.0 r7.2<1>:ud r7.2<0;1,0>:ud -1:w\n");
  none(both+word+"(W) addc (1|M0) r7.2<1>:ud r7.2<0;1,0>:ud 0x1:ud {AccWrEn}\n");
  // What the update made is read through other bytes: the tile indices of vae_attn_scores, as low words.
  none(both+word+"(W) add (1|M0) r7.2<1>:ud r7.2<0;1,0>:ud 1:w\n(W) mov (1|M0) r41.0<1>:ud r7.4<0;1,0>:uw\n");
  // The same slip with a half float, and with a byte of a word.
  one(both+"(W) mov (1|M0) r40.0<1>:hf r7.2<0;1,0>:hf\n",3,"counts words");
  one("(W) mov (1|M0) r7.1<1>:uw 0x1:uw\n(W) mov (1|M0) r7.2<1>:uw 0x2:uw\n(W) mov (1|M0) r40.0<1>:ud r7.2<0;1,0>:ub\n",3,
      "counts bytes");

  // A 16-bit part of a pointer argument: the group count r4.7:ud of dflash2_topk_ze read as r4.7:uw, which is word 7,
  // in the second pointer. Three pointers at 0, 8 and 16 of the inline data, which the kernel copies to r4.
  const auto pointers=[](const std::string& text) {
    const auto program=test_value(parse_asm(text));
    AsmInfo info;
    info.inline_pointers=0x00FFFFFF;
    return test_value(check_unset(program,info));
  };
  const std::string copy="(W) mov (8|M0) r4.0<1>:ud r1.0<1;1,0>:ud\n";
  const auto take=[](std::string_view from) { return "(W) mul (1|M0) r40.0<1>:ud r0.1<0;1,0>:ud "+std::string(from)+"\n"; };
  const auto part=[&](const std::string& text, size_t line, AsmLevel level) {
    const auto hits=pointers(text);
    test_require(hits.size()==1 && hits[0].line==line && hits[0].rule=="unset" && hits[0].level==level &&
        hits[0].message.find("pointer argument")!=std::string::npos,text);
  };
  const auto clean=[&](const std::string& text) { test_require(pointers(text).empty(),text); };
  part(copy+take("r4.7<0;1,0>:uw"),2,AsmLevel::error);
  part(copy+take("r4.6<0;1,0>:uw"),2,AsmLevel::error);
  clean(copy+take("r4.14<0;1,0>:uw"));
  clean(copy+take("r4.7<0;1,0>:ud"));
  // The low 16 bits of a pointer are how one looks at its alignment.
  part(copy+take("r4.4<0;1,0>:uw"),2,AsmLevel::warning);
  part(copy+take("r4.8<0;1,0>:ub"),2,AsmLevel::warning);
  part(copy+take("r4.10<0;1,0>:ub"),2,AsmLevel::error);
  // A copy of the copy is still the pointer; what is computed from it, or loaded or written over it on some way, is not.
  part(copy+"(W) mov (2|M0) r6.0<1>:ud r4.2<1;1,0>:ud\n"+take("r6.3<0;1,0>:uw"),3,AsmLevel::error);
  clean(copy+"(W) add (1|M0) r6.1<1>:ud r4.3<0;1,0>:ud 0x1:ud\n"+take("r6.3<0;1,0>:uw"));
  clean(copy+"(W) mov (1|M0) r4.3<1>:ud 0x1:ud\n"+take("r4.7<0;1,0>:uw"));
  clean(copy+"(W&f0.0) mov (1|M0) r4.3<1>:ud 0x1:ud\n"+take("r4.7<0;1,0>:uw"));
  clean(copy+"(W&f0.0) jmpi L1\n(W) mov (1|M0) r4.3<1>:ud 0x1:ud\nL1:\n"+take("r4.7<0;1,0>:uw"));
  clean(copy+"(W) send.ugm (1|M0) r4 r127 null:0 0x0 0x02100500 {$1}\n"+take("r4.7<0;1,0>:uw"));
  // Lanes that take neighbouring words mean the words.
  clean(copy+"(W) mov (8|M0) r40.0<1>:ud r4.0<1;1,0>:uw\n");

  // A thread or group id of the header that is the thread's on one way here and overwritten on another. Kernels
  // take r0 as scratch on purpose (moe_q4k_f16), so an id replaced on every way is not a finding.
  const std::string id="(W) mov (1|M0) r40.0<1>:ud r0.2<0;1,0>:ud\n";
  const std::string replace="(W) mov (1|M0) r0.2<1>:ud 0x0:ud\n";
  one("(W&f0.0) mov (1|M0) r0.2<1>:ud 0x0:ud\n"+id,2,"header");
  one("(W&f0.0) jmpi L1\n"+replace+"L1:\n"+id,4,"header");
  one("L1:\n(W) add (1|M0) r0.6<1>:ud r0.6<0;1,0>:ud 0x1:ud\n(W&f0.0) jmpi L1\n",2,"header");
  none(replace+id);
  none(replace+"(W&f0.0) mov (1|M0) r0.2<1>:ud 0x1:ud\n"+id);
  none("(W&f0.0) jmpi L1\n"+replace+"(W) mov (8|M0) r0.0<1>:ud r1.0<1;1,0>:ud\nL1:\n"+id);
  none("(W&f0.0) mov (1|M0) r0.0<1>:ud 0x0:ud\n"+id);
  none("(W&f0.0) mov (1|M0) r0.2<1>:ud 0x0:ud\n(W) send.gtwy (1|M0) null r0 null:0 0x0 0x02000004 {$1}\n"+end);
  return 0;
}
