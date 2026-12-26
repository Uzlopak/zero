#include "core/test_support.hpp"
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <set>

namespace zero::opcodes {
namespace {
const Probe& probe(const Family& family, const std::string& name) {
  const auto it=std::find_if(family.probes.begin(),family.probes.end(),[&](const Probe& p) { return p.name==name; });
  test_require(it!=family.probes.end(),"no probe "+name);
  return *it;
}

std::array<uint32_t,64> expected(const Family& family, const Probe& p, uint32_t thread=0) {
  std::array<uint32_t,64> out{};
  p.expect(family.inputs,thread,out.data());
  return out;
}

void clear(Family& family) {
  std::fill(family.inputs.a.begin(),family.inputs.a.end(),0u);
  std::fill(family.inputs.b.begin(),family.inputs.b.end(),0u);
}

void layout(const Family& family) {
  std::set<uint32_t> used;
  for (const auto& p:family.probes) {
    test_require((p.slot*8+p.words)*4<=family.thread_bytes,family.name+": "+p.name+" leaves its thread's output");
    for (uint32_t s=p.slot;s<p.slot+(p.words+7)/8;++s) test_require(used.insert(s).second,family.name+": "+p.name+" overlaps");
  }
}

void integers() {
  Family family=dpas_family();
  clear(family);
  std::fill(family.inputs.a.begin(),family.inputs.a.begin()+64,0x01010101u);
  std::fill(family.inputs.b.begin(),family.inputs.b.begin()+64,0x02020202u);
  // Depth 8, four bytes a step.
  test_require(expected(family,probe(family,"8x1 b*b"))[0]==64,"s8 by s8");
  std::fill(family.inputs.a.begin(),family.inputs.a.begin()+64,0xffffffffu);
  test_require(expected(family,probe(family,"8x1 b*b"))[0]==uint32_t(-64),"a signed byte");
  test_require(expected(family,probe(family,"8x1 ub*b"))[0]==64*255,"an unsigned byte");
}

void narrow() {
  Family family=dpas_family();
  clear(family);
  // 2 bits against 8, as screen_pair uses it: depth step 4 is byte 0 of the channel's dword in the second register.
  family.inputs.a[8]=1;    // src1: register 1, lane 0, field 0
  family.inputs.b[4]=5;    // src2: depth step 4, byte 0
  test_require(expected(family,probe(family,"8x1 u2*b"))[0]==5,"u2 by s8 packing");
  // 4 by 4: eight operands a step, a whole dword each side.
  clear(family);
  family.inputs.a[0]=0x90000000u;  // lane 0, step 0, field 7
  family.inputs.b[0]=0x30000000u;
  test_require(expected(family,probe(family,"8x1 u4*u4"))[0]==27,"u4 by u4 packing");
  test_require(expected(family,probe(family,"8x1 s4*u4"))[0]==uint32_t(-21),"a signed nibble");
}

void floats() {
  Family family=dpas_family();
  clear(family);
  std::fill(family.inputs.a.begin()+64,family.inputs.a.begin()+128,0x3c003c00u);   // fp16 1.0
  std::fill(family.inputs.a.begin()+128,family.inputs.a.end(),0x3f803f80u);        // bf16 1.0
  std::fill(family.inputs.b.begin()+64,family.inputs.b.begin()+128,0x40004000u);   // fp16 2.0
  std::fill(family.inputs.b.begin()+128,family.inputs.b.end(),0x40404040u);        // bf16 3.0
  test_require(expected(family,probe(family,"8x1 hf*hf"))[0]==std::bit_cast<uint32_t>(32.f),"fp16");
  test_require(expected(family,probe(family,"8x1 bf*bf"))[0]==std::bit_cast<uint32_t>(48.f),"bf16");
  test_require(expected(family,probe(family,"8x1 hf*bf"))[0]==std::bit_cast<uint32_t>(48.f),"mixed");
}

void fused_pair() {
  Family family=dpasw_family();
  clear(family);
  std::fill(family.inputs.a.begin(),family.inputs.a.begin()+64,0x01010101u);
  std::fill(family.inputs.b.begin(),family.inputs.b.begin()+64,0x01010101u);        // thread 0's rows
  std::fill(family.inputs.b.begin()+64,family.inputs.b.begin()+96,0x02020202u);     // thread 1's registers 0-3
  std::fill(family.inputs.b.begin()+96,family.inputs.b.begin()+128,0x03030303u);    // and 4-7
  for (uint32_t thread=0;thread<2;++thread) {
    const auto out=expected(family,probe(family,"8x8 b*b"),thread);
    test_require(out[0]==32 && out[31]==32,"rows 0-3 come from the even thread");
    test_require(out[32]==64 && out[63]==64,"rows 4-7 from the odd one's first four registers");
  }
}

// The kernel whose one `dpas.8x8` a script rewrites: row r has its weight at depth 0 only, so a result shows which
// elements of the lane's word were multiplied by which of the weight's.
void forced() {
  const Family family=forced_dpas_family();
  test_require(family.on_request,"rewritten codes may hang");
  test_require(family.probes.size()==2 && family.probes[0].words==64 && family.probes[1].slot==8,"64 results and x");
  test_require(family.inputs.a.size()==64 && family.inputs.b.size()==64,"eight registers each");
  for (uint32_t i=8;i<64;++i) test_require(family.inputs.a[i]==0,"one depth of x");
  for (uint32_t i=0;i<64;++i) test_require(i%8==0 || family.inputs.b[i]==0,"one depth of the weights");
  test_require(family.inputs.b[0]==0x00000001u && family.inputs.b[32]==0x00003c00u,"rows 0 and 4");
  std::array<uint32_t,64> out{};
  family.probes[0].expect(family.inputs,0,out.data());
  for (uint32_t lane=0;lane<8;++lane) {
    const uint32_t x=family.inputs.a[lane];
    test_require(out[lane]==uint32_t(int32_t(int8_t(x))),"row 0 takes byte 0");
    test_require(out[32+lane]==uint32_t(60*int32_t(int8_t(x>>8))),"row 4 takes byte 1, times 0x3c");
  }
}

// What the GPU gave for the codes without a name: only the top bit of a type code counts (ub or b, hf or bf), the sub
// field 3 is 4 bits, BF16 denormals and subnormal results are zero.
void codes() {
  const Inputs in=forced_dpas_family().inputs;
  const auto rule=[&](bool real, uint32_t one, uint32_t s1, uint32_t two, uint32_t s2) {
    return dpas_rule(in,real,{one,s1},{two,s2});
  };
  std::array<uint32_t,64> control{};
  forced_dpas_family().probes[0].expect(in,0,control.data());
  test_require(rule(false,4,0,4,0)==std::vector<uint32_t>(control.begin(),control.end()),"b*b is the control");
  test_require(rule(false,6,3,7,2)==rule(false,4,1,4,2),"q, d and w codes are signed; 3 is 4 bits");
  test_require(rule(false,2,0,3,1)==rule(false,0,0,0,1),"ud and uq codes are unsigned");
  test_require(rule(false,0,0,0,0)!=std::vector<uint32_t>(control.begin(),control.end()),"ub is not b");
  test_require(rule(true,3,2,2,1)==rule(true,1,0,1,0) && rule(true,6,1,7,3)==rule(true,5,0,5,0),"hf or bf, no sub field");
  // Row 0 weighs by 0x0001: 2^-24 as HF, a denormal as BF16. Lane 4's low half is 0x4555.
  test_require(rule(true,1,0,1,0)[4]!=0 && rule(true,5,0,5,0)[4]==0,"a denormal BF16 operand is zero");
}

// Systolic depths below 8, one a kernel. The GPU ignores the depth field: every one computes depth 8, where src1 takes a
// register a depth step and row r its 8 dwords of src2 from dword r*8 on.
void depths() {
  const auto families=depth_families();
  const std::array<const char*,4> names{"dpas_1x8","dpas_2x8","dpas_4x8","dpas_8x8"};
  test_require(families.size()==names.size(),"four depths");
  for (uint32_t i=0;i<4;++i) {
    const Family& family=families[i];
    test_require(family.name==names[i] && family.on_request==(i<3),"depths the manual forbids run only when named");
    test_require(family.probes.size()==6 && family.thread_bytes==1792,"six forms");
    for (uint32_t k=0;k<6;++k) test_require(family.probes[k].slot==8*k && family.probes[k].words==64,"eight rows each");
    Inputs in{std::vector<uint32_t>(192,0),std::vector<uint32_t>(192,0)};
    in.a[7*8+3]=5;               // the eighth depth step, lane 3
    in.b[2*8+7]=7;               // row 2, its eighth dword
    std::array<uint32_t,64> out{};
    family.probes[0].expect(in,0,out.data());
    test_require(out[2*8+3]==35 && std::count(out.begin(),out.end(),0u)==63,"b*b at depth 8, whatever the field says");
  }
}

void comparison() {
  const Probe exact{"x",0,1,{},0}, loose{"y",0,1,{},1e-3f};
  const uint32_t one=std::bit_cast<uint32_t>(1.f), near=one+1;
  test_require(!matches(exact,{&near,1},{&one,1}),"bits");
  test_require(matches(loose,{&near,1},{&one,1}),"tolerance");
}
}
}

int main() {
  using namespace zero::opcodes;
  layout(dpas_family());
  layout(dpasw_family());
  integers();
  narrow();
  floats();
  fused_pair();
  forced();
  codes();
  depths();
  comparison();
}
