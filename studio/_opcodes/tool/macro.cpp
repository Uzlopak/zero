// Two `dpas` or `dpasw` as a macro: the first carries {Atomic}, the second reads another src1. The manual forbids that (PRM vol.
// 2a: "same register for Src1"). Either the second reads its own src1, or the hardware reuses what the first one read.
// Kernels ../dpas_macro/ and ../dpasw_macro/: src2 of thread t is t's own, rows 4..8 of a `dpasw` come from its partner.
#include "probe.hpp"
#include <array>
#include <bit>
#include <random>
#include <stdfloat>

namespace zero::opcodes {
namespace {
constexpr uint32_t kBlock=64;  // dwords of one operand: eight registers

// FP16 whole numbers in -8..8, two a dword: every sum of products is exact in FP32.
std::vector<uint32_t> numbers(uint32_t seed, size_t dwords) {
  std::mt19937 rng(seed);
  std::vector<uint32_t> out(dwords,0);
  for (auto& word:out)
    for (uint32_t half=0;half<2;++half)
      word|=uint32_t(std::bit_cast<uint16_t>(std::float16_t(float(int(rng()%17)-8))))<<(16*half);
  return out;
}

float half(uint32_t word, uint32_t which) { return float(std::bit_cast<std::float16_t>(uint16_t(word>>(16*which)))); }

// One instruction: `count` rows of eight lanes, depth 8, two FP16 operands a step. Rows below `split` read src2 from
// w[0]; row split+k reads row k of w[1].
void product(const uint32_t* x, std::array<const uint32_t*,2> w, uint32_t count, uint32_t split, uint32_t* out) {
  for (uint32_t row=0;row<count;++row)
    for (uint32_t lane=0;lane<8;++lane) {
      float sum=0;
      for (uint32_t depth=0;depth<8;++depth)
        for (uint32_t o=0;o<2;++o)
          sum+=half(x[depth*8+lane],o)*half(w[row<split?0:1][(row<split?row:row-split)*8+depth],o);
      out[row*8+lane]=std::bit_cast<uint32_t>(sum);
    }
}

// Instruction i of the pair, on thread t, with src1 block `block`: a holds two src1 blocks, b two src2 blocks a thread.
void instruction(const Inputs& in, bool wide, uint32_t thread, uint32_t i, uint32_t block, uint32_t count, uint32_t* out) {
  const uint32_t* two=in.b.data()+size_t(2*i)*kBlock;
  const std::array<const uint32_t*,2> w=wide?std::array<const uint32_t*,2>{two,two+kBlock}
                                            :std::array<const uint32_t*,2>{two+thread*kBlock,two+thread*kBlock};
  product(in.a.data()+size_t(block)*kBlock,w,count,wide?count-count/2:count,out);
}

Family family(bool wide) {
  Family out{wide?"dpasw_macro":"dpas_macro",2,2048,{numbers(1,2*kBlock),numbers(2,4*kBlock)},{},true};
  uint32_t slot=0;
  for (const uint32_t count:{1u,2u,4u,8u})
    for (const bool atomic:{true,false}) {
      const std::string name="8x"+std::to_string(count)+(atomic?" atomic":" plain");
      out.probes.push_back({name,slot,2*count*8,[=](const Inputs& in, uint32_t thread, uint32_t* words) {
        instruction(in,wide,thread,0,0,count,words);
        instruction(in,wide,thread,1,1,count,words+count*8);
      },0});
      if (atomic)
        out.probes.push_back({name+", src1 of the first",slot+count,count*8,
                              [=](const Inputs& in, uint32_t thread, uint32_t* words) {
          instruction(in,wide,thread,1,0,count,words);
        },0});
      slot+=2*count;
    }
  return out;
}
}

std::vector<Family> macro_families() { return {family(false),family(true)}; }
}
