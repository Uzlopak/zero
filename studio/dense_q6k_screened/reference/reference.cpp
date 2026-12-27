// What `dense_q6k_screened` computes: for every row r < n, y[r] = the Q6_K dot of row r with x when the screen keeps
// the row (screen[r] >= screen[pick] - margin, pick = best[0] >= 0), else -inf. A kept row also raises
// `raised` to max(raised, key(y[r]) << 32 | ~r). key() sorts like the floats, both zeros as their bits say, NaN and
// +inf on top. The dot's order of additions is dense_q6k_head's (see that reference for the block layout).
// y beyond n is not written and stays zero.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <limits>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlockBytes=212;
constexpr unsigned kLanes=8;

float load_float(const char* at) {
  float value;
  std::memcpy(&value,at,4);
  return value;
}

// The 6-bit code of element e (0..255) of a block.
unsigned code_of(const unsigned char* block, unsigned e) {
  const unsigned h=e/128, p=(e%128)/32, j=e%32;
  const unsigned byte=block[64*h+32*(p%2)+j];
  const unsigned low=p<2 ? byte&15u : byte>>4;
  const unsigned top=(block[128+32*h+j]>>(2*p))&3u;
  return low|(top<<4);
}

float row_dot(const unsigned char* row, const char* x, size_t blocks) {
  float lanes[kLanes]={};
  for (size_t b=0;b<blocks;++b) {
    const unsigned char* block=row+b*kBlockBytes;
    uint16_t half;
    std::memcpy(&half,block+208,2);
    const float d=static_cast<float>(std::bit_cast<std::float16_t>(half));
    for (unsigned h=0;h<2;++h)
      for (unsigned p=0;p<4;++p)
        for (unsigned l=0;l<kLanes;++l) {
          const unsigned first=128*h+32*p+4*l;
          const float scale=d*float(static_cast<int8_t>(block[192+first/16]));
          float dot=0.f;
          for (int c=3;c>=0;--c) {
            const float xv=load_float(x+(b*256+first+c)*4);
            const float wq=float(int(code_of(block,first+c))-32);
            dot=c==3 ? wq*xv : std::fma(wq,xv,dot);
          }
          lanes[l]=std::fma(dot,scale,lanes[l]);
        }
  }
  float pair[4];
  for (unsigned i=0;i<4;++i) pair[i]=lanes[i]+lanes[i+4];
  return (pair[0]+pair[2])+(pair[1]+pair[3]);
}

uint32_t order_key(float score) {
  const uint32_t bits=std::bit_cast<uint32_t>(score), magnitude=bits&0x7fffffffu;
  if (magnitude>0x7f800000u || bits==0x7f800000u) return 0xffffffffu;
  return bits>>31 ? 0u-bits : bits|0x80000000u;
}
}

Result<std::vector<char>> studio_reference_dense_q6k_screened(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.back().args;
  if (args.size()!=9 || spec.outputs.size()!=2)
    return failure("studio: dense_q6k_screened takes x, weights, y, screen, best, k, n, margin, raised and outputs y, raised");
  // The bench cases write the screen in a stage of its own (tap_copy from a source), so that it is in L2 as in the model.
  const std::string screen_name=spec.stages.size()>1 ? spec.stages.front().args.at(0) : args[3];
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]), screen=inputs.find(screen_name), best=inputs.find(args[4]),
      raised=inputs.find(args[8]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[5],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[6],"n"));
  ZERO_ASSIGN(margin,parse_number<float>(args[7],"margin"));
  if (x==inputs.end() || w==inputs.end() || screen==inputs.end() || best==inputs.end() || raised==inputs.end())
    return failure("studio: dense_q6k_screened needs x, weights, screen, best and raised as inputs");
  if (!k || k%256 || !n || spec.elements!=n) return failure("studio: dense_q6k_screened needs k a multiple of 256 and elements = n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=k/256;
  if (size<size_t(n)*4 || x->second.size()<size_t(k)*4 || w->second.size()<size_t(n)*blocks*kBlockBytes ||
      screen->second.size()<size_t(n)*4 || best->second.size()<4 || raised->second.size()<8)
    return failure("studio: dense_q6k_screened buffers are too small for k and n");
  std::vector<char> y(size,0), top=raised->second;
  uint64_t highest;
  std::memcpy(&highest,top.data(),8);
  int32_t pick;
  std::memcpy(&pick,best->second.data(),4);
  if (pick>=0 && uint32_t(pick)>=n) return failure("studio: dense_q6k_screened best[0] is past the rows");
  const float threshold=pick<0 ? 0.f : load_float(screen->second.data()+size_t(pick)*4)-margin;
  const auto* weights=reinterpret_cast<const unsigned char*>(w->second.data());
  for (uint32_t r=0;r<n;++r) {
    float total=-std::numeric_limits<float>::infinity();
    if (pick>=0 && load_float(screen->second.data()+size_t(r)*4)>=threshold) {
      total=row_dot(weights+size_t(r)*blocks*kBlockBytes,x->second.data(),blocks);
      highest=std::max(highest,uint64_t(order_key(total))<<32|uint32_t(~r));
    }
    std::memcpy(y.data()+size_t(r)*4,&total,4);
  }
  std::memcpy(top.data(),&highest,8);
  y.insert(y.end(),top.begin(),top.end());
  return y;
}
}
