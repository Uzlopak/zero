// What `moe_q4k_row` computes: for each route slot s, y[s][r] = sum over the 512 channels of W[e][r][k] * x[s][k], where
// e = routes[s] and W is Q4_K (d*scale*q - dmin*min per 32-channel sub-block). The weights are the interleaved
// Q4_K layout of qwen4_ze_interleave_q4k: 8 rows form a group, and each group holds, per 256-channel block, a
// 1152-byte chunk with d, dmin, the 12 scale bytes and 128 q bytes per row. The sums run in the kernel's order:
// per block and sub-block, the sums of q*x and of x on the matrix engine (studio/dpas.hpp), then two fused multiply-adds with the scale and
// the minimum (sub-blocks in increasing order), exactly as the kernel's mad instructions chain.
#include "studio/dpas.hpp"
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr size_t rows=2048, channels=512, blocks=channels/256, group_bytes=blocks*1152, slot_bytes=channels*2;

float half(const char* p) {
  _Float16 value;
  std::memcpy(&value,p,2);
  return float(value);
}

// The 6-bit scale and minimum of sub-block j, from the 12 packed scale bytes of Q4_K.
void scale_min(unsigned j, const unsigned char* s, unsigned& scale, unsigned& minimum) {
  if (j<4) {
    scale=s[j]&63u;
    minimum=s[j+4]&63u;
    return;
  }
  scale=(s[j+4]&0xfu)|((s[j-4]>>6u)<<4u);
  minimum=(s[j+4]>>4u)|((s[j]>>6u)<<4u);
}
}

Result<std::vector<char>> studio_reference_moe_q4k_row(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=1) return failure("studio: moe_q4k_row takes tiles, weights, routes, y and outputs y");
  const auto tiles=inputs.find(args[0]), weights=inputs.find(args[1]), routes=inputs.find(args[2]);
  if (tiles==inputs.end() || weights==inputs.end() || routes==inputs.end())
    return failure("studio: moe_q4k_row needs tiles, weights and routes as inputs");
  const auto& launch=spec.stages.front().launch;
  const size_t used=launch.grid[2];
  if (launch.grid[0]*launch.group[0]!=rows || launch.group[1]!=1 || launch.group[2]!=1 || used==0)
    return failure("studio: moe_q4k_row covers 2048 rows in x and one route per z");
  const size_t expert_bytes=rows*blocks/8*1152;
  if (weights->second.size()==0 || weights->second.size()%expert_bytes) return failure("studio: moe_q4k_row weights are not whole experts");
  const size_t experts=weights->second.size()/expert_bytes;
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (spec.elements!=used*rows || used*rows*4>size || used*slot_bytes>tiles->second.size() || used*4>routes->second.size())
    return failure("studio: moe_q4k_row needs elements = used * 2048 within its buffers");
  std::vector<char> out(size,0);
  const auto& w=weights->second;
  const auto& x=tiles->second;
  for (size_t slot=0;slot<used;++slot) {
    uint32_t expert;
    std::memcpy(&expert,routes->second.data()+slot*4,4);
    if (expert>=experts) return failure("studio: moe_q4k_row route names an expert past the weights");
    for (size_t r=0;r<rows;++r) {
      const size_t lane=r%8, group=expert*rows/8+r/8;
      float y=0;
      for (size_t b=0;b<blocks;++b) {
        const char* chunk=w.data()+(group*blocks+b)*1152;
        const float d=half(chunk+2*lane), dmin=half(chunk+16+2*lane);
        unsigned char packed[12];
        for (size_t i=0;i<12;++i) packed[i]=static_cast<unsigned char>(chunk[32+32*(i/4)+4*lane+i%4]);
        for (unsigned j=0;j<8;++j) {
          unsigned scale=0, minimum=0;
          scale_min(j,packed,scale,minimum);
          float qv[32], xv[32];
          for (unsigned l=0;l<32;++l) {
            const auto byte=static_cast<unsigned char>(chunk[128+256*(j/2)+32*(l/4)+4*lane+l%4]);
            const unsigned q=j%2?byte>>4u:byte&0xfu;
            qv[l]=float(q);
            xv[l]=half(x.data()+slot*slot_bytes+(b*256+j*32+l)*2);
          }
          const float qsum=Dpas::add32(0.f,xv,qv), xsum=Dpas::add32(0.f,xv,kDpasOnes);
          const float step=float(scale)*d, offset=float(minimum)*(-dmin);
          y=std::fma(step,qsum,y);
          y=std::fma(offset,xsum,y);
        }
      }
      std::memcpy(out.data()+(slot*rows+r)*4,&y,4);
    }
  }
  return out;
}
}
