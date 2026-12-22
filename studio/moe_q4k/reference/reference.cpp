// What `moe_q4k` computes: for each route slot, y[slot * n + row] is the dot product of row `row` of expert
// routes[slot] (Q4_K, 256-value blocks) with that slot's input x[slot * stride ..]. The sum runs over blocks, then
// over the eight 32-value sub-blocks, then over 4-value groups, each group as one dot product, in that order.
// Weights are stored as qwen4_ze_interleave_q4k lays them out: groups of eight rows, 1152 bytes per block.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
// One block of eight rows, 1152 bytes. d and dmin are u16 per row. The 12 scale bytes of a row are three u32 words
// per row, word-major. The 128 quant bytes are 32 dwords, grouped as [4 pairs of 32 bytes][8 dwords][8 rows].
constexpr size_t kBlockBytes=1152;

float half_at(const char* block, size_t offset) {
  uint16_t bits;
  std::memcpy(&bits,block+offset,2);
  return static_cast<float>(std::bit_cast<std::float16_t>(bits));
}

// Byte i (0..11) of a row's scale block, that is raw bytes 4..15 of its 144-byte Q4_K block.
uint32_t scale_byte(const char* block, size_t lane, size_t i) {
  return uint8_t(block[32+32*(i/4)+4*lane+i%4]);
}

// Byte t (0..127) of a row's quant block, that is raw bytes 16..143 of its Q4_K block.
uint32_t quant_byte(const char* block, size_t lane, size_t t) {
  return uint8_t(block[128+256*(t/32)+32*((t%32)/4)+4*lane+t%4]);
}

// Q4_K scale and minimum of sub-block j, from the packed 12 bytes of a row.
void scale_min(const char* block, size_t lane, size_t j, uint32_t& scale, uint32_t& minimum) {
  if (j<4) {
    scale=scale_byte(block,lane,j)&63u;
    minimum=scale_byte(block,lane,j+4)&63u;
  } else {
    scale=(scale_byte(block,lane,j+4)&15u)|((scale_byte(block,lane,j-4)>>6)<<4);
    minimum=(scale_byte(block,lane,j+4)>>4)|((scale_byte(block,lane,j)>>6)<<4);
  }
}
}

Result<std::vector<char>> studio_reference_moe_q4k(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& stage=spec.stages.front();
  const auto& args=stage.args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: moe_q4k takes x, weights, routes, y, k, n, stride and outputs y");
  const auto x=inputs.find(args[0]), weights=inputs.find(args[1]), routes=inputs.find(args[2]);
  if (x==inputs.end() || weights==inputs.end() || routes==inputs.end())
    return failure("studio: moe_q4k needs x, weights and routes as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[5],"n"));
  ZERO_ASSIGN(stride,parse_number<uint32_t>(args[6],"stride"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t used=stage.launch.grid[1];
  if (!k || k%256 || !n || n%8 || stride<k || !used) return failure("studio: moe_q4k needs k a multiple of 256, n of 8, stride >= k");
  const size_t blocks=k/256;
  const size_t expert_bytes=size_t(n)*blocks*144;
  if (!weights->second.size() || weights->second.size()%expert_bytes) return failure("studio: moe_q4k weights are not whole experts");
  const size_t experts=weights->second.size()/expert_bytes;
  if (spec.elements!=used*n || size<used*n*4) return failure("studio: moe_q4k needs elements = slots * n, within y");
  if (x->second.size()<((used-1)*stride+k)*4 || routes->second.size()<used*4)
    return failure("studio: moe_q4k needs x for every slot and one route per slot");
  std::vector<char> out(size,0);
  for (size_t slot=0;slot<used;++slot) {
    uint32_t expert;
    std::memcpy(&expert,routes->second.data()+slot*4,4);
    if (expert>=experts) return failure("studio: moe_q4k route names an expert that is not in the weights");
    for (size_t row=0;row<n;++row) {
      const size_t lane=row%8;
      float sum=0.f;
      for (size_t b=0;b<blocks;++b) {
        const char* block=weights->second.data()+((size_t(expert)*(n/8)+row/8)*blocks+b)*kBlockBytes;
        const float d=half_at(block,2*lane), dmin=half_at(block,16+2*lane);
        for (size_t j=0;j<8;++j) {
          uint32_t scale,minimum;
          scale_min(block,lane,j,scale,minimum);
          const float step=d*float(scale), floor=dmin*float(minimum);
          for (size_t w=0;w<8;++w) {
            float weight[4], input[4];
            for (size_t c=0;c<4;++c) {
              const size_t v=4*w+c;
              const uint32_t q=(quant_byte(block,lane,(j/2)*32+v)>>(4*(j&1)))&15u;
              weight[c]=std::fma(step,float(q),-floor);
              float value;
              std::memcpy(&value,x->second.data()+(slot*stride+b*256+j*32+v)*4,4);
              input[c]=value;
            }
            float dot=weight[3]*input[3];
            dot=std::fma(weight[2],input[2],dot);
            dot=std::fma(weight[1],input[1],dot);
            dot=std::fma(weight[0],input[0],dot);
            sum=sum+dot;
          }
        }
      }
      const size_t at=(slot*n+row)*4;
      std::memcpy(out.data()+at,&sum,4);
    }
  }
  return out;
}
}
