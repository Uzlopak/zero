// What `moe_q4k_m8` computes: for each token row i < m * used, y[i][r] = w_e[r] . x[i] over k inputs, where the expert
// e = routes[t][slot] of token t = i / used and slot = i % used. Every row is written once: the group of the first token
// routing to an expert computes the others' rows too, with the same operations. Expert matrices are Q4_K rows stored
// eight to a group (qwen4_ze_interleave_q4k): group g = e * (n / 8) + r / 8 holds, per 256-value block b, 1152 bytes at
// (g * blocks + b) * 1152. Lane l = r % 8 of the group owns row r. Its header is d (half, at 2l), dmin (half, at 16 + 2l),
// and the 12 packed scale bytes s[k] at 32 + 32 * (k / 4) + 4l + k % 4. Its nibbles of pair p (0..3), word w (0..7),
// byte c (0..3) are at 128 + 256p + 32w + 4l + c; sub-block 2p takes their low nibbles and 2p + 1 their high ones,
// so value 4w + c of sub-block j is nibble c of word w. The sum follows the shipped asm: per sub-block, each word's four
// values form a dot (the product of value 3, then fused multiply-adds of values 2, 1, 0) that is added to the row's sum.
// Elements beyond the rows stay zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlock=1152;

float half_at(const unsigned char* p) {
  uint16_t bits;
  std::memcpy(&bits,p,2);
  return static_cast<float>(std::bit_cast<std::float16_t>(bits));
}

float float_at(const char* p) {
  float v;
  std::memcpy(&v,p,4);
  return v;
}

// The 6-bit scale and minimum of sub-block j from the 12 packed scale bytes.
void scale_min(const unsigned char* s, unsigned j, uint32_t& scale, uint32_t& minimum) {
  if (j<4) {
    scale=s[j]&63u;
    minimum=s[j+4]&63u;
  } else {
    scale=(s[j+4]&15u)|((s[j-4]>>6)<<4);
    minimum=(s[j+4]>>4)|((s[j]>>6)<<4);
  }
}
}

Result<std::vector<char>> studio_reference_moe_q4k_m8(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=1) return failure("studio: moe_q4k_m8 takes x, weights, routes, y, k, n, stride, used, m and outputs y");
  const auto x=inputs.find(args[0]), weights=inputs.find(args[1]), routes=inputs.find(args[2]);
  if (x==inputs.end() || weights==inputs.end() || routes==inputs.end())
    return failure("studio: moe_q4k_m8 needs x, weights and routes as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[5],"n"));
  ZERO_ASSIGN(stride,parse_number<uint32_t>(args[6],"stride"));
  ZERO_ASSIGN(used,parse_number<uint32_t>(args[7],"used"));
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[8],"m"));
  if (!k || k%256 || !n || n%8 || !used || !m || m>8 || stride<k)
    return failure("studio: moe_q4k_m8 needs k a multiple of 256, n a multiple of 8, stride >= k, m <= 8");
  const size_t rows=size_t(m)*used;
  if (spec.elements!=rows*n) return failure("studio: moe_q4k_m8 needs elements = m * used * n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=k/256;
  if (size<rows*n*4 || x->second.size()<((rows-1)*stride+k)*4 || routes->second.size()<size_t(m)*2*used*4)
    return failure("studio: moe_q4k_m8 buffers are too small for m, used, k, n and stride");
  std::vector<char> out(size,0);
  const auto* packed=reinterpret_cast<const unsigned char*>(weights->second.data());
  for (uint32_t i=0;i<rows;++i) {
    const uint32_t t=i/used, own=i%used;
    uint32_t expert;
    std::memcpy(&expert,routes->second.data()+(size_t(t)*2*used+own)*4,4);
    if ((size_t(expert)*(n/8)+n/8)*blocks*kBlock>weights->second.size())
      return failure("studio: moe_q4k_m8 expert id beyond its weights");
    for (uint32_t r=0;r<n;++r) {
      const unsigned char* group=packed+(size_t(expert)*(n/8)+r/8)*blocks*kBlock;
      const uint32_t lane=r%8;
      float sum=0.f;
      for (uint32_t b=0;b<blocks;++b) {
        const unsigned char* blk=group+b*kBlock;
        const float d=half_at(blk+2*lane), dmin=half_at(blk+16+2*lane);
        unsigned char scales[12];
        for (uint32_t s=0;s<12;++s) scales[s]=blk[32+32*(s/4)+4*lane+s%4];
        for (uint32_t j=0;j<8;++j) {
          uint32_t scale, minimum;
          scale_min(scales,j,scale,minimum);
          const float step=d*float(scale), floor_=dmin*float(minimum);
          const unsigned char* pair=blk+128+256*(j/2);
          for (uint32_t w=0;w<8;++w) {
            float dot=0.f;
            for (uint32_t c=4;c-->0;) {
              const unsigned byte=pair[32*w+4*lane+c];
              const unsigned q=(j&1) ? byte>>4 : byte&15u;
              const float value=std::fma(float(q),step,-floor_);
              const float xv=float_at(x->second.data()+(size_t(i)*stride+b*256+j*32+4*w+c)*4);
              dot=c==3 ? value*xv : std::fma(value,xv,dot);
            }
            sum+=dot;
          }
        }
      }
      std::memcpy(out.data()+(size_t(i)*n+r)*4,&sum,4);
    }
  }
  return out;
}
}
