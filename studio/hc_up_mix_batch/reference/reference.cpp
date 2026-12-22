// What `hc_up_mix_batch` computes, for tokens t < m and channels c < width, with four streams s:
// gate[t][s][c] is the dot product of the Q6_K block of row s * width + c (212 bytes, k = 256) with
// x[t * xstride .. + 256], summed in the kernel's order: for each half h, scale group o and quarter q, an eight-term
// fma chain from zero, then acc = fma(chain, d * scale, acc). normed = (residual[(4t + s) * width + c] * norms[4t + s])
// * w[s * width + c]; mixed[t][c] = (sum over s, in order, of normed / (1 + exp(-gate))) / 4, with std::exp.
// Outputs past m * width stay zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
constexpr size_t kBlock=212, kStreams=4, kValues=256;

float float_at(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}

// Value p = 128h + 32q + l of a Q6_K block: low 4 bits from ql, high 2 bits from qh, minus 32.
void decode(const unsigned char* block, float* values) {
  for (size_t p=0;p<kValues;++p) {
    const size_t h=p/128, q=(p%128)/32, l=p%32;
    const unsigned char ql=block[64*h+32*(q&1)+l];
    const unsigned low=q<2 ? (ql&0x0Fu) : (ql>>4);
    const unsigned high=(block[128+32*h+l]>>(2*q))&3u;
    values[p]=float(int(low|(high<<4))-32);
  }
}
}

Result<std::vector<char>> studio_reference_hc_up_mix_batch(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=1 || args[5]!=spec.outputs[0])
    return failure("studio: hc_up_mix_batch takes x, weights, residual, w, norms, mixed, m, width, xstride and outputs mixed");
  const auto input=[&](const std::string& name) -> const std::vector<char>* {
    const auto it=inputs.find(name);
    return it==inputs.end() ? nullptr : &it->second;
  };
  const auto x=input(args[0]), weights=input(args[1]), residual=input(args[2]), w=input(args[3]), norms=input(args[4]);
  if (!x || !weights || !residual || !w || !norms)
    return failure("studio: hc_up_mix_batch needs x, weights, residual, w and norms as inputs");
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[6],"m"));
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[7],"width"));
  ZERO_ASSIGN(xstride,parse_number<uint32_t>(args[8],"xstride"));
  size_t out_size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) out_size=buffer.bytes;
  if (!m || !width || width%32 || xstride<kValues || spec.elements!=size_t(m)*width)
    return failure("studio: hc_up_mix_batch needs m > 0, width a multiple of 32, xstride >= 256 and elements = m * width");
  if (x->size()<size_t(m)*xstride*4 || weights->size()<kStreams*size_t(width)*kBlock ||
      residual->size()<kStreams*size_t(m)*width*4 || w->size()<kStreams*size_t(width)*4 ||
      norms->size()<kStreams*size_t(m)*4 || out_size<size_t(m)*width*4)
    return failure("studio: hc_up_mix_batch buffers are smaller than m, width and xstride imply");

  std::vector<char> out(out_size,0);
  std::vector<float> gate(size_t(m)*kStreams), wq(kValues);
  const auto* blocks=reinterpret_cast<const unsigned char*>(weights->data());
  for (size_t c=0;c<width;++c) {
    for (size_t s=0;s<kStreams;++s) {
      const unsigned char* block=blocks+(s*width+c)*kBlock;
      const float d=float(std::bit_cast<std::float16_t>(uint16_t(block[208]|(block[209]<<8))));
      decode(block,wq.data());
      for (size_t t=0;t<m;++t) {
        float acc=0.f;
        for (size_t h=0;h<2;++h)
          for (size_t o=0;o<4;++o)
            for (size_t q=0;q<4;++q) {
              const size_t base=128*h+32*q+8*o;
              const float scale=d*float(static_cast<signed char>(block[192+8*h+2*q+o/2]));
              float part=0.f;
              for (size_t j=0;j<8;++j) part=std::fma(wq[base+j],float_at(*x,t*xstride+base+j),part);
              acc=std::fma(part,scale,acc);
            }
        gate[t*kStreams+s]=acc;
      }
    }
    for (size_t t=0;t<m;++t) {
      float sum=0.f;
      for (size_t s=0;s<kStreams;++s) {
        const size_t at=t*kStreams+s;
        const float normed=(float_at(*residual,at*width+c)*float_at(*norms,at))*float_at(*w,s*width+c);
        sum+=normed/(1.0f+std::exp2(-gate[at]*1.442695f));
      }
      const float mixed=sum/float(kStreams);
      std::memcpy(out.data()+(t*width+c)*4,&mixed,4);
    }
  }
  return out;
}
}
