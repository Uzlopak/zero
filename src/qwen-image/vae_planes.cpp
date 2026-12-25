#include "core/parallel.hpp"
#include "qwen-image/vae_planes.hpp"
#include <algorithm>

namespace zero::qwen_image {
Result<std::vector<float>> to_planes(const Planes& p, std::span<const float> planar) {
  if (!p.channels || planar.size()!=size_t(p.channels)*p.height*p.width)
    return failure("Qwen-Image VAE: image size differs from its shape",ErrorCode::validation);
  std::vector<float> out(p.values(),0.0f);
  size_t at=0;
  for (uint32_t c=0;c<p.channels;++c)
    for (uint32_t y=0;y<p.height;++y)
      for (uint32_t x=0;x<p.width;++x) out[p.index(c,y,x)]=planar[at++];
  return out;
}

Result<std::vector<float>> from_planes(const Planes& p, std::span<const float> blocked) {
  if (!p.channels || blocked.size()!=p.values())
    return failure("Qwen-Image VAE: buffer size differs from its shape",ErrorCode::validation);
  std::vector<float> out;
  out.reserve(size_t(p.channels)*p.height*p.width);
  for (uint32_t c=0;c<p.channels;++c)
    for (uint32_t y=0;y<p.height;++y)
      for (uint32_t x=0;x<p.width;++x) out.push_back(blocked[p.index(c,y,x)]);
  return out;
}

Result<PackedConv> pack_conv(const Conv& c) {
  const size_t taps=size_t(c.kernel)*c.kernel;
  if (!c.inputs || !c.outputs || (c.kernel!=1 && c.kernel!=3) || c.inputs%16 ||
      c.weight.size()!=size_t(c.outputs)*c.inputs*taps || c.bias.size()!=c.outputs)
    return failure("Qwen-Image VAE: convolution shapes differ",ErrorCode::validation);
  const size_t tiles=(c.outputs+15)/16, groups=c.inputs/16;
  PackedConv out{std::vector<_Float16>(tiles*taps*groups*2*64*2),std::vector<float>(tiles*16,0.0f)};
  // Each tile and tap fills a stretch of its own.
  const size_t stretch=groups*256;
  ZERO_CHECK(parallel_ranges(tiles*taps,std::max(size_t(1),(size_t(1)<<16)/stretch),[&](size_t first,size_t last)->Status {
    for (size_t piece=first;piece<last;++piece) {
      const size_t tile=piece/taps, tap=piece%taps;
      size_t at=piece*stretch;
      for (size_t g=0;g<groups;++g)
        for (size_t upper=0;upper<2;++upper)
          for (size_t i=0;i<8;++i)
            for (size_t lane=0;lane<8;++lane)
              for (size_t half=0;half<2;++half) {
                const size_t o=tile*16+upper*8+lane, in=g*16+2*i+half;
                out.weights[at++]=o<c.outputs?static_cast<_Float16>(c.weight[(o*c.inputs+in)*taps+tap]):_Float16(0);
              }
    }
    return {};
  }));
  for (size_t o=0;o<c.outputs;++o) out.bias[o]=c.bias[o];
  return out;
}

ConvGrid conv_grid(uint32_t height, uint32_t width, uint32_t output_groups) {
  const uint32_t pairs=(output_groups+1)/2, chunks=(pairs+8)/9, chunk=(pairs+chunks-1)/chunks;
  return {chunk,{((width+63)/64*height*chunk+31)/32,1,chunks}};
}

FusedGrid fused_grid(uint32_t height, uint32_t width, uint32_t output_groups) {
  FusedGrid g; g.chunk=(output_groups+1)/2;
  g.blocks=std::min(7u,ConvGrid::threads/2/g.chunk);  // 4 KB of sums a block in 32 KB
  g.groups={((width+63)/64*height+g.blocks-1)/g.blocks,1,1};
  return g;
}

bool fuses(const Planes& in, uint32_t outputs) {
  // With 576 inputs (studio/vae_conv_prep) the convolution itself sets the pace and nothing is gained.
  return in.width%8==0 && outputs%16==0 && outputs>=112 && outputs<=288 && in.channels<=288;
}
}
