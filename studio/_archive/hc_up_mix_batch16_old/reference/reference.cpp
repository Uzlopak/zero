// What `hc_up_mix_batch16` computes, for tokens t < m and channels c < width, with four streams s:
// gate[t][s][c] is the dot product of the Q6_K row s * width + c (one 212-byte block, k = 256) with the 256
// values of token t in x, stored in tiles of eight tokens: value i is float (t / 8) * 8 * xstride + i * 8 + t % 8; normed = (residual[(4t + s) * width + c] * norms[4t + s]) * w[s * width + c];
// mixed[t][c] = (sum over s of normed / (1 + exp(-gate))) / 4. The dot product is summed in the order of
// the kernel's 8-value groups (h, o, q) with fma; exp is the plain library function.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlock=212, kStreams=4, kValues=256;

float float_at(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}

// Value p (0..255) of a Q6_K block: the 4-bit low part from ql, the 2-bit high part from qh (bits 2q..2q+1
// of qh[32h + l]), minus 32; p = 128h + 32q + l.
void decode_block(const unsigned char* block, float* values) {
  for (size_t p=0;p<kValues;++p) {
    const size_t h=p/128, q=(p%128)/32, l=p%32;
    const unsigned char ql=block[64*h+32*(q&1)+l];
    const unsigned char low=q<2 ? (ql&0x0F) : (ql>>4);
    const unsigned char high=(block[128+32*h+l]>>(2*q))&3;
    values[p]=float(int(low|(high<<4))-32);
  }
}
}

Result<std::vector<char>> studio_reference_hc_up_mix_batch16(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=1 || args[5]!=spec.outputs[0])
    return failure("studio: hc_up_mix_batch16 takes x, weights, residual, w, norms, mixed, m, width, xstride and outputs mixed");
  const auto input=[&](const std::string& name) -> const std::vector<char>* {
    const auto it=inputs.find(name);
    return it==inputs.end() ? nullptr : &it->second;
  };
  const auto x=input(args[0]), weights=input(args[1]), residual=input(args[2]), w=input(args[3]), norms=input(args[4]);
  if (!x || !weights || !residual || !w || !norms)
    return failure("studio: hc_up_mix_batch16 needs x, weights, residual, w and norms as inputs");
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[6],"m"));
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[7],"width"));
  ZERO_ASSIGN(xstride,parse_number<uint32_t>(args[8],"xstride"));
  size_t out_size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) out_size=buffer.bytes;
  if (!m || !width || xstride<kValues || spec.elements!=size_t(m)*width)
    return failure("studio: hc_up_mix_batch16 needs m, width > 0, xstride >= 256 and elements = m * width");
  if (x->size()<size_t(m+7)/8*8*xstride*4 || weights->size()<kStreams*width*kBlock ||
      residual->size()<kStreams*size_t(m)*width*4 || w->size()<kStreams*size_t(width)*4 ||
      norms->size()<kStreams*size_t(m)*4 || out_size<size_t(m)*width*4)
    return failure("studio: hc_up_mix_batch16 buffers are smaller than m, width and xstride imply");

  std::vector<char> out(out_size,0);
  std::vector<float> gate(size_t(m)*kStreams), wq(kValues), xs(kValues);
  for (size_t c=0;c<width;++c) {
    for (size_t s=0;s<kStreams;++s) {
      const auto* block=reinterpret_cast<const unsigned char*>(weights->data())+(s*width+c)*kBlock;
      uint16_t bits=uint16_t(block[208]|(block[209]<<8));
      const float d=float(std::bit_cast<std::float16_t>(bits));
      decode_block(block,wq.data());
      for (size_t t=0;t<m;++t) {
        float acc=0.f;
        for (size_t h=0;h<2;++h)
          for (size_t o=0;o<4;++o)
            for (size_t q=0;q<4;++q) {
              const size_t base=128*h+32*q+8*o;
              const float scale=d*float(static_cast<signed char>(block[192+8*h+2*q+o/2]));
              float part=0.f;
              for (size_t j=0;j<8;++j) part=std::fma(wq[base+j],float_at(*x,t/8*8*xstride+(base+j)*8+t%8),part);
              acc=std::fma(part,scale,acc);
            }
        gate[t*kStreams+s]=acc;
      }
    }
    for (size_t t=0;t<m;++t) {
      float sum=0.f;
      for (size_t s=0;s<kStreams;++s) {
        const size_t at=t*kStreams+s;
        const float normed=float_at(*residual,at*width+c)*float_at(*norms,at)*float_at(*w,s*width+c);
        sum+=normed/(1.0f+std::exp(-gate[at]));
      }
      const float mixed=sum/float(kStreams);
      std::memcpy(out.data()+(t*width+c)*4,&mixed,4);
    }
  }
  return out;
}
}
