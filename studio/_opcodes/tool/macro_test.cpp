#include "core/test_support.hpp"
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <set>

namespace zero::opcodes {
namespace {
constexpr uint32_t kTwo=0x4000, kThree=0x4200, kFive=0x4500, kSeven=0x4700, kEleven=0x4980, kThirteen=0x4a80;

const Probe& probe(const Family& family, const std::string& name) {
  const auto it=std::find_if(family.probes.begin(),family.probes.end(),[&](const Probe& p) { return p.name==name; });
  test_require(it!=family.probes.end(),"no probe "+name);
  return *it;
}

std::array<uint32_t,128> expected(const Family& family, const std::string& name, uint32_t thread) {
  std::array<uint32_t,128> out{};
  probe(family,name).expect(family.inputs,thread,out.data());
  return out;
}

// Lane 2, depth step 3: the first instruction has src1 2 and the second 3. src2 row 0 is 5 then 7 in the even thread,
// 11 then 13 in the odd one.
void known(Family& family) {
  family.inputs.a.assign(family.inputs.a.size(),0u);
  family.inputs.b.assign(family.inputs.b.size(),0u);
  family.inputs.a[3*8+2]=kTwo;
  family.inputs.a[64+3*8+2]=kThree;
  family.inputs.b[3]=kFive;
  family.inputs.b[64+3]=kEleven;
  family.inputs.b[128+3]=kSeven;
  family.inputs.b[192+3]=kThirteen;
}

uint32_t f(float value) { return std::bit_cast<uint32_t>(value); }

void shape(const Family& family) {
  test_require(family.on_request && family.threads==2 && family.thread_bytes==2048,
               family.name+": outside the manual, so only when named, on a fused pair");
  test_require(family.probes.size()==12,family.name+": three probes for each of four repeat counts");
  std::set<uint32_t> used;
  for (const auto& p:family.probes) {
    test_require((p.slot*8+p.words)*4<=family.thread_bytes,family.name+": "+p.name+" leaves its thread's output");
    if (p.name.find("of the first")!=std::string::npos) continue;  // reads the second's rows once more
    for (uint32_t s=p.slot;s<p.slot+p.words/8;++s) test_require(used.insert(s).second,family.name+": "+p.name+" overlaps");
  }
  test_require(used.size()==60,family.name+": r64 to r123");
  test_require(probe(family,"8x1 atomic").slot==0 && probe(family,"8x1 plain").slot==2 &&
               probe(family,"8x8 atomic").slot==28 && probe(family,"8x8 plain").slot==44,"the slots of the kernel");
}

void single(const Family& family) {
  for (const char* form:{"8x1 atomic","8x1 plain"}) {
    const auto t0=expected(family,form,0), t1=expected(family,form,1);
    test_require(t0[2]==f(10) && t0[8+2]==f(21),"each instruction with its own src1");
    test_require(t1[2]==f(22) && t1[8+2]==f(39),"dpas: each thread its own src2");
  }
  test_require(expected(family,"8x1 atomic, src1 of the first",0)[2]==f(14),"a reused src1");
  test_require(probe(family,"8x1 atomic, src1 of the first").slot==1,"the second instruction's rows");
}

void wide(const Family& family) {
  for (uint32_t thread=0;thread<2;++thread) {
    const auto two=expected(family,"8x2 atomic",thread);
    test_require(two[2]==f(10) && two[8+2]==f(22) && two[16+2]==f(21) && two[24+2]==f(39),
                 "dpasw: row 0 from the even thread's src2, row 1 from the odd one's");
    const auto reused=expected(family,"8x2 atomic, src1 of the first",thread);
    test_require(reused[2]==f(14) && reused[8+2]==f(26),"a reused src1");
  }
  const auto eight=expected(family,"8x8 plain",0);
  test_require(eight[2]==f(10) && eight[4*8+2]==f(22),"dpasw: rows 4-7 from the odd thread's first registers");
}
}
}

int main() {
  using namespace zero;
  using namespace zero::opcodes;
  auto families=macro_families();
  test_require(families.size()==2 && families[0].name=="dpas_macro" && families[1].name=="dpasw_macro","one kernel a form");
  for (Family& family:families) {
    test_require(family.inputs.a.size()==128 && family.inputs.b.size()==256,"two src1 blocks, two src2 blocks a thread");
    test_require(!std::equal(family.inputs.a.begin(),family.inputs.a.begin()+64,family.inputs.a.begin()+64),
                 "the two src1 blocks differ");
    shape(family);
    known(family);
  }
  single(families[0]);
  wide(families[1]);
}
