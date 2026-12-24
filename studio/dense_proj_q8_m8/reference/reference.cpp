// What `dense_proj_q8_m8` computes: y[t * n + r] = sum over the k/32 blocks of row r of scale * dot(int8 weights of
// row r, x[t]), for every token t < m and row r < n. Each row's k/16 sixteen-byte panels are split over 16 lanes
// (lane = panel index mod 16), each lane accumulates its panels in order, and the 16 lane sums are added in the
// kernel's tree (sum16). The rows come in tiles of eight (studio/q8_rows.hpp). Rows past n and the rest of y stay zero.
#include "studio/q8_rows.hpp"
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace {
// The kernel's order inside a panel: element 7 starts the chain, then 6, 5, 4, 3, 2, 1, 0, 11, 10, 9, 8, 15, 14, 13, 12.
constexpr int kPanelOrder[16]={7,6,5,4,3,2,1,0,11,10,9,8,15,14,13,12};

// fp16 at byte offset `at`, as the kernel's vload_half reads it.
float half_at(const std::vector<char>& bytes, size_t at) {
  _Float16 h;
  std::memcpy(&h,bytes.data()+at,2);
  return float(h);
}

float float_at(const std::vector<char>& bytes, size_t at) {
  float v;
  std::memcpy(&v,bytes.data()+at,4);
  return v;
}

// The 16-lane sum in the kernel's order: ((a0+a1)+(a2+a3))+((a4+a5)+(a6+a7)), then the upper eight the same way.
float sum16(const float* a) {
  const float low=((a[0]+a[1])+(a[2]+a[3]))+((a[4]+a[5])+(a[6]+a[7]));
  return low+(((a[8]+a[9])+(a[10]+a[11]))+((a[12]+a[13])+(a[14]+a[15])));
}
}

namespace zero {
Result<std::vector<char>> studio_reference_dense_proj_q8_m8(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: dense_proj_q8_m8 takes x, words, scales, y, k, n, m and outputs y");
  const auto x=inputs.find(args[0]), words=inputs.find(args[1]), scales=inputs.find(args[2]);
  if (x==inputs.end() || words==inputs.end() || scales==inputs.end())
    return failure("studio: dense_proj_q8_m8 needs x, words and scales as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[5],"n"));
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[6],"m"));
  if (k==0 || k%256!=0 || m==0 || m>8) return failure("studio: dense_proj_q8_m8 needs k a multiple of 256 and m in 1..8");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live=size_t(m)*n;
  if (spec.elements!=live || live*4>size || size_t(m)*k*4>x->second.size() ||
      studio_q8_stored(n)*k>words->second.size() || studio_q8_stored(n)*k/16>scales->second.size())
    return failure("studio: dense_proj_q8_m8 needs elements = m * n, and x, words, scales and y large enough for k, n and m");
  const auto weights=studio_q8_rows(words->second,n,k), halves=studio_q8_row_scales(scales->second,n,k);
  std::vector<char> out(size,0);
  const uint32_t panels=k/16;
  for (uint32_t t=0;t<m;++t) {
    for (uint32_t r=0;r<n;++r) {
      float lanes[16];
      for (uint32_t lane=0;lane<16;++lane) {
        float sum=0.f;
        for (uint32_t q=lane;q<panels;q+=16) {
          const size_t panel=size_t(r)*panels+q;
          // Panel p holds 16 signed bytes at p * 16; its scale is fp16 number p / 2 (two panels per block of 32).
          const size_t bytes=panel*16;
          const float scale=half_at(halves,(panel/2)*2);
          const size_t xat=(size_t(t)*k+size_t(q)*16)*4;
          float product=0.f;
          for (int i=0;i<16;++i) {
            const int e=kPanelOrder[i];
            const float w=float(int8_t(weights[bytes+e]));
            const float v=float_at(x->second,xat+size_t(e)*4);
            product = i==0 ? w*v : std::fma(w,v,product);
          }
          sum=std::fma(product,scale,sum);
        }
        lanes[lane]=sum;
      }
      const float total=sum16(lanes);
      std::memcpy(out.data()+(size_t(t)*n+r)*4,&total,4);
    }
  }
  return out;
}
}
