// What `dpas` and `dpasw` should compute, for every pair of operand precisions.
// Packing: each channel takes `ops` operands a depth step, 32 / (the wider type's bits), at most 8. Both sides hold their
// operands tight, so the narrower side uses fewer bits a step. src1 has a dword a channel in each register, src2 is one
// run of dwords: eight (the depth) a row when it is the wider side.
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <random>
#include <stdfloat>

namespace zero::opcodes {
namespace {
struct Type { const char* name; uint32_t bits; bool sign; };
constexpr std::array<Type,6> kIntegers{{{"b",8,true},{"ub",8,false},{"s4",4,true},{"u4",4,false},{"s2",2,true},{"u2",2,false}}};
constexpr Type kHf{"hf",16,true}, kBf{"bf",16,true};
constexpr uint32_t kBlock=64;  // dwords of one operand: eight registers

// The blocks of one type in a and b: integers, then fp16, then bf16.
uint32_t block_of(const Type& t) { return t.bits<16?0u:t.name[0]=='h'?1u:2u; }

float number(uint32_t word, uint32_t shift, const Type& t) {
  const uint32_t raw=(word>>shift)&(t.bits<32?(1u<<t.bits)-1:~0u);
  if (t.name[0]=='b' && t.name[1]=='f') return raw&0x7f80u ? std::bit_cast<float>(raw<<16) : 0.f;  // denormal: zero
  if (t.name[0]=='h') return float(std::bit_cast<std::float16_t>(uint16_t(raw)));
  const bool negative=t.sign && (raw>>(t.bits-1))&1u;
  return float(negative?int32_t(raw)-int32_t(1u<<t.bits):int32_t(raw));
}

// `rows` result rows of eight channels. Rows below `split` read src2 from w[0]; row split+k reads row k of w[1].
// Every input is a small number, so a float sums the integer products exactly (at most 8*8*255*255 < 2^24).
void dot(const uint32_t* x, std::array<const uint32_t*,2> w, Type one, Type two, uint32_t rows, uint32_t split,
         uint32_t* out) {
  const uint32_t ops=std::min(8u,32u/std::max(one.bits,two.bits));
  const bool real=one.bits==16;
  for (uint32_t row=0;row<rows;++row)
    for (uint32_t lane=0;lane<8;++lane) {
      float sum=0;
      for (uint32_t depth=0;depth<8;++depth)
        for (uint32_t o=0;o<ops;++o) {
          const uint32_t p=(depth*ops+o)*one.bits, q=(((row<split?row:row-split)*8+depth)*ops+o)*two.bits;
          sum+=number(x[p/32*8+lane],p%32,one)*number(w[row<split?0:1][q/32],q%32,two);
        }
      if (std::fpclassify(sum)==FP_SUBNORMAL) sum=0;
      out[row*8+lane]=real?std::bit_cast<uint32_t>(sum):uint32_t(int32_t(sum));
    }
}

std::string label(uint32_t rows, const Type& one, const Type& two) {
  return "8x"+std::to_string(rows)+" "+one.name+"*"+two.name;
}

// Random bits for the integer blocks, whole numbers in -8..8 for the float ones.
std::vector<uint32_t> operands(uint32_t seed, uint32_t copies) {
  std::mt19937 rng(seed);
  std::vector<uint32_t> out(size_t(kBlock)*3*copies);
  for (size_t i=0;i<out.size();++i) {
    const uint32_t kind=uint32_t(i/(kBlock*copies));
    if (kind==0) { out[i]=rng(); continue; }
    for (uint32_t half=0;half<2;++half) {
      const float value=float(int(rng()%17)-8);
      const uint32_t bits=kind==1?std::bit_cast<uint16_t>(std::float16_t(value)):std::bit_cast<uint32_t>(value)>>16;
      out[i]|=bits<<(16*half);
    }
  }
  return out;
}

// src1 of `one` from a, src2 of `two` from b; with `copies` 2, thread t's rows lie in the t-th block of each kind.
Probe probe(uint32_t slot, uint32_t rows, uint32_t split, uint32_t copies, Type one, Type two) {
  Probe p{label(rows,one,two),slot,rows*8,{},0};
  p.expect=[=](const Inputs& in, uint32_t, uint32_t* out) {
    const uint32_t* x=in.a.data()+block_of(one)*kBlock;
    const uint32_t* w=in.b.data()+block_of(two)*kBlock*copies;
    dot(x,{w,w+(copies-1)*kBlock},one,two,rows,split,out);
  };
  return p;
}
}

Family dpas_family() {
  Family family{"dpas",1,1792,{operands(1,1),operands(2,1)},{}};
  for (uint32_t i=0;i<6;++i)
    for (uint32_t j=0;j<6;++j) family.probes.push_back(probe(i*6+j,1,8,1,kIntegers[i],kIntegers[j]));
  family.probes.push_back(probe(36,1,8,1,kHf,kHf));
  family.probes.push_back(probe(37,1,8,1,kBf,kBf));
  family.probes.push_back(probe(38,1,8,1,kHf,kBf));
  family.probes.push_back(probe(39,1,8,1,kBf,kHf));
  family.probes.push_back(probe(40,8,8,1,kIntegers[0],kIntegers[0]));
  family.probes.push_back(probe(48,8,8,1,kBf,kBf));
  return family;
}

// Only the top bit of a type code counts: ub or b, with the float bit hf or bf. The sub field picks 8, 4, 2 or again 4
// bits of an integer and does nothing to a float.
std::vector<uint32_t> dpas_rule(const Inputs& in, bool real, DpasCode one, DpasCode two) {
  const auto type=[real](DpasCode code) {
    const bool top=code.type&4u;
    if (real) return top?kBf:kHf;
    const uint32_t narrow=code.sub==3?1u:code.sub;  // 0: 8 bits, 1: 4, 2: 2
    return kIntegers[2*narrow+(top?0u:1u)];
  };
  std::vector<uint32_t> out(kBlock,0);
  dot(in.a.data(),{in.b.data(),in.b.data()},type(one),type(two),8,8,out.data());
  return out;
}

// The control is b*b; scripts/studio_opcodes_dpas.sh rewrites the type fields of its one `dpas`, so this runs only when
// named. a is src1: a word a lane at depth 0, chosen to be finite as bytes and as FP16 or BF16 halves. b is src2: row r
// holds its weight at depth 0, one-hot bytes for the integer codes, 1.0 in one half or byte for the others.
Family forced_dpas_family() {
  const std::array<uint32_t,8> x{0x34993c11,0x38aa4022,0x3abb4233,0xbcccc444,0x3ddd4555,0x3eee4666,0x3f124777,0xc123c888};
  const std::array<uint32_t,8> w{0x00000001,0x00000100,0x00010000,0x01000000,0x00003c00,0x3c000000,0x00003f80,0x3f800000};
  Inputs in{std::vector<uint32_t>(kBlock,0),std::vector<uint32_t>(kBlock,0)};
  for (uint32_t n=0;n<8;++n) { in.a[n]=x[n]; in.b[n*8]=w[n]; }
  Family family{"forced_dpas",1,512,std::move(in),{probe(0,8,8,1,kIntegers[0],kIntegers[0]),
                {"copy of x (the kernel ran)",8,8,[](const Inputs& i, uint32_t, uint32_t* out) {
                   std::copy_n(i.a.begin(),8,out); },0}},true};
  family.probes[0].name="rows";
  return family;
}

// The systolic depths below 8, which the manual forbids on Alchemist though it has codes for them. The GPU ignores the
// field: each of these computes depth 8, so that is what all four expect.
std::vector<Family> depth_families() {
  const std::array<std::pair<Type,Type>,6> forms{{{kIntegers[0],kIntegers[0]},{kIntegers[1],kIntegers[3]},
      {kIntegers[2],kIntegers[2]},{kHf,kHf},{kBf,kBf},{kIntegers[5],kIntegers[0]}}};
  std::vector<Family> families;
  for (const uint32_t depth:{1u,2u,4u,8u}) {
    Family family{"dpas_"+std::to_string(depth)+"x8",1,1792,{operands(1,1),operands(2,1)},{},depth<8};
    for (uint32_t i=0;i<forms.size();++i) {
      family.probes.push_back(probe(8*i,8,8,1,forms[i].first,forms[i].second));
      family.probes.back().name.front()=char('0'+depth);
    }
    families.push_back(std::move(family));
  }
  return families;
}

// Both threads run the same instruction: rows 0-3 take src2 from registers 0-3 of the even thread, rows 4-7 from
// registers 0-3 of the odd one.
Family dpasw_family() {
  Family family{"dpasw",2,2048,{operands(1,1),operands(2,2)},{}};
  const std::array<std::pair<Type,Type>,7> pairs{{{kHf,kHf},{kBf,kBf},{kIntegers[0],kIntegers[0]},
      {kIntegers[3],kIntegers[0]},{kIntegers[2],kIntegers[0]},{kIntegers[5],kIntegers[0]},{kIntegers[3],kIntegers[3]}}};
  for (uint32_t i=0;i<pairs.size();++i) family.probes.push_back(probe(i*8,8,4,2,pairs[i].first,pairs[i].second));
  return family;
}
}
