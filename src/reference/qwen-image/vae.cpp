#include "core/parallel.hpp"
#include "reference/qwen-image/ops.hpp"
#include "reference/qwen-image/vae.hpp"
#include <algorithm>
#include <cmath>

namespace zero::qwen_image {
namespace {
Image blank(uint32_t channels, uint32_t height, uint32_t width) {
  return {channels,height,width,std::vector<float>(size_t(channels)*height*width,0.0f)};
}

// RMS norm over the channels of each pixel, times gamma.
Image channel_norm(const Image& in, std::span<const float> gamma) {
  Image out=in;
  const size_t pixels=size_t(in.height)*in.width;
  for (size_t p=0;p<pixels;++p) {
    float sum=0;
    for (size_t c=0;c<in.channels;++c) sum+=in.values[c*pixels+p]*in.values[c*pixels+p];
    const float factor=1.0f/std::sqrt(sum/static_cast<float>(in.channels)+1e-12f);
    for (size_t c=0;c<in.channels;++c) out.values[c*pixels+p]*=factor*gamma[c];
  }
  return out;
}

void silu(Image& image) {
  for (float& x:image.values) x=x/(1.0f+std::exp(-x));
}

Status add(Image& to, const Image& from) {
  if (to.values.size()!=from.values.size() || to.channels!=from.channels)
    return failure("Qwen-Image VAE: residual shapes differ",ErrorCode::validation);
  for (size_t i=0;i<to.values.size();++i) to.values[i]+=from.values[i];
  return {};
}

Result<Image> residual(const ResidualBlock& block, const Image& x) {
  if (x.channels!=block.gamma_in.size()) return failure("Qwen-Image VAE: block input width differs");
  Image h=channel_norm(x,block.gamma_in);
  silu(h);
  ZERO_ASSIGN(first,convolve(block.first,h));
  h=channel_norm(first,block.gamma_out);
  silu(h);
  ZERO_ASSIGN(out,convolve(block.second,h));
  if (block.shortcut.outputs) {
    ZERO_ASSIGN(shortcut,convolve(block.shortcut,x));
    ZERO_CHECK(add(out,shortcut));
  } else ZERO_CHECK(add(out,x));
  return out;
}

// One head over all pixels, without a mask.
Result<Image> attend(const auto& v, const Image& x) {
  ZERO_ASSIGN(qkv,convolve(v.to_qkv,channel_norm(x,v.attention_gamma)));
  const size_t pixels=size_t(x.height)*x.width, width=x.channels;
  std::array<std::vector<float>,3> parts;
  for (size_t part=0;part<3;++part) {
    parts[part].resize(pixels*width);
    for (size_t p=0;p<pixels;++p)
      for (size_t c=0;c<width;++c) parts[part][p*width+c]=qkv.values[(part*width+c)*pixels+p];
  }
  ZERO_ASSIGN(mixed,attention(parts[0],parts[1],parts[2],x.channels,x.channels,false));
  Image planar=blank(x.channels,x.height,x.width);
  for (size_t p=0;p<pixels;++p)
    for (size_t c=0;c<width;++c) planar.values[c*pixels+p]=mixed[p*width+c];
  ZERO_ASSIGN(out,convolve(v.projection,planar));
  ZERO_CHECK(add(out,x));
  return out;
}

// The strided convolution pads only the right and bottom edge, so it is every second value, from 1 on, of the ordinary one.
Image odd_pixels(const Image& in) {
  Image out=blank(in.channels,in.height/2,in.width/2);
  for (size_t c=0;c<out.channels;++c)
    for (size_t y=0;y<out.height;++y)
      for (size_t x=0;x<out.width;++x)
        out.values[(c*out.height+y)*out.width+x]=in.values[(c*in.height+2*y+1)*in.width+2*x+1];
  return out;
}

// AvgDown3D of one frame: the (channel, time, row, column) grid of 2x2 pixels, in groups of consecutive entries, one mean a
// group. With temporal 2 the frame is the last time step and the one before is zero. Side 1 only groups channels.
Image average_down(const Image& in, uint32_t channels, uint32_t temporal, uint32_t side) {
  Image out=blank(channels,in.height/side,in.width/side);
  const size_t group=size_t(in.channels)*temporal*side*side/channels;
  for (size_t c=0;c<in.channels;++c)
    for (size_t dy=0;dy<side;++dy)
      for (size_t dx=0;dx<side;++dx) {
        const size_t o=(((c*temporal+temporal-1)*side+dy)*side+dx)/group;
        for (size_t y=0;y<out.height;++y)
          for (size_t x=0;x<out.width;++x)
            out.values[(o*out.height+y)*out.width+x]+=in.values[(c*in.height+y*side+dy)*in.width+x*side+dx]/float(group);
      }
  return out;
}

Image nearest_double(const Image& in) {
  Image out=blank(in.channels,in.height*2,in.width*2);
  for (size_t c=0;c<in.channels;++c)
    for (size_t y=0;y<out.height;++y)
      for (size_t x=0;x<out.width;++x)
        out.values[(c*out.height+y)*out.width+x]=in.values[(c*in.height+y/2)*in.width+x/2];
  return out;
}

// DupUp3D of one frame: channel k of the input repeats over a (channel, time, row, column) grid, and only the
// last time step of that grid is kept.
Image duplicate_up(const Image& in, uint32_t channels, uint32_t temporal) {
  Image out=blank(channels,in.height*2,in.width*2);
  const size_t repeats=size_t(channels)*temporal*4/in.channels;
  for (size_t o=0;o<channels;++o)
    for (size_t y=0;y<out.height;++y)
      for (size_t x=0;x<out.width;++x) {
        const size_t k=((o*temporal+temporal-1)*2+y%2)*2+x%2;
        out.values[(o*out.height+y)*out.width+x]=in.values[(k/repeats*in.height+y/2)*in.width+x/2];
      }
  return out;
}
}

Result<Image> convolve(const Conv& c, const Image& in) {
  const size_t k=c.kernel, pixels=size_t(in.height)*in.width;
  if (in.channels!=c.inputs || in.values.size()!=pixels*in.channels || !(k%2) ||
      c.weight.size()!=size_t(c.outputs)*c.inputs*k*k || c.bias.size()!=c.outputs)
    return failure("Qwen-Image VAE: convolution shapes differ");
  Image out=blank(c.outputs,in.height,in.width);
  const std::ptrdiff_t pad=static_cast<std::ptrdiff_t>(k/2), h=in.height, w=in.width;
  ZERO_CHECK(parallel_ranges(c.outputs,1,[&](size_t first,size_t last)->Status {
    for (size_t o=first;o<last;++o) {
      float* to=out.values.data()+o*pixels;
      std::fill(to,to+pixels,c.bias[o]);
      for (size_t i=0;i<c.inputs;++i)
        for (size_t ky=0;ky<k;++ky)
          for (size_t kx=0;kx<k;++kx) {
            const float weight=c.weight[((o*c.inputs+i)*k+ky)*k+kx];
            const std::ptrdiff_t dy=static_cast<std::ptrdiff_t>(ky)-pad, dx=static_cast<std::ptrdiff_t>(kx)-pad;
            for (std::ptrdiff_t y=std::max<std::ptrdiff_t>(0,-dy);y<std::min(h,h-dy);++y) {
              const float* from=in.values.data()+i*pixels+static_cast<size_t>((y+dy)*w);
              for (std::ptrdiff_t x=std::max<std::ptrdiff_t>(0,-dx);x<std::min(w,w-dx);++x)
                to[y*w+x]+=weight*from[x+dx];
            }
          }
    }
    return {};
  }));
  return out;
}

Result<Image> decode_latent(const VaeDecoder& v, const Image& latent) {
  if (latent.channels!=v.latent_channels || !latent.height || !latent.width ||
      latent.values.size()!=size_t(latent.channels)*latent.height*latent.width)
    return failure("Qwen-Image VAE: latent shape differs from the model");
  Image z=latent;
  const size_t pixels=size_t(z.height)*z.width;
  for (size_t c=0;c<z.channels;++c)
    for (size_t p=0;p<pixels;++p) z.values[c*pixels+p]=z.values[c*pixels+p]*v.deviation[c]+v.mean[c];
  ZERO_ASSIGN(quantized,convolve(v.post_quant,z));
  ZERO_ASSIGN(entry,convolve(v.input,quantized));
  ZERO_ASSIGN(before,residual(v.middle_first,entry));
  ZERO_ASSIGN(attended,attend(v,before));
  ZERO_ASSIGN(x,residual(v.middle_second,attended));
  for (const UpBlock& up:v.up) {
    const Image input=x;
    for (const ResidualBlock& block:up.residual) {
      ZERO_ASSIGN(next,residual(block,x));
      x=std::move(next);
    }
    if (!up.resample.outputs) continue;
    ZERO_ASSIGN(resampled,convolve(up.resample,nearest_double(x)));
    ZERO_CHECK(add(resampled,duplicate_up(input,resampled.channels,up.temporal)));
    x=std::move(resampled);
  }
  x=channel_norm(x,v.head_gamma);
  silu(x);
  return convolve(v.head,x);
}

Result<Image> encode_image(const VaeEncoder& v, const Image& image) {
  uint32_t reduction=1;
  for (const DownBlock& down:v.down) if (down.resample.outputs) reduction*=2;
  if (image.channels!=v.image_channels || !image.height || !image.width || image.height%reduction || image.width%reduction ||
      image.values.size()!=size_t(image.channels)*image.height*image.width)
    return failure("Qwen-Image VAE: image shape does not fit the encoder",ErrorCode::validation);
  ZERO_ASSIGN(x,convolve(v.input,image));
  for (const DownBlock& down:v.down) {
    const Image input=x;
    for (const ResidualBlock& block:down.residual) {
      ZERO_ASSIGN(next,residual(block,x));
      x=std::move(next);
    }
    if (down.resample.outputs) {
      ZERO_ASSIGN(full,convolve(down.resample,x));
      x=odd_pixels(full);
    }
    ZERO_CHECK(add(x,average_down(input,x.channels,down.temporal,down.resample.outputs?2:1)));
  }
  ZERO_ASSIGN(before,residual(v.middle_first,x));
  ZERO_ASSIGN(attended,attend(v,before));
  ZERO_ASSIGN(after,residual(v.middle_second,attended));
  x=channel_norm(after,v.head_gamma);
  silu(x);
  ZERO_ASSIGN(head,convolve(v.head,x));
  ZERO_ASSIGN(moments,convolve(v.quant,head));
  Image latent=blank(v.latent_channels,moments.height,moments.width);
  const size_t pixels=size_t(latent.height)*latent.width;
  for (size_t c=0;c<latent.channels;++c)
    for (size_t p=0;p<pixels;++p) latent.values[c*pixels+p]=(moments.values[c*pixels+p]-v.mean[c])/v.deviation[c];
  return latent;
}

std::vector<uint8_t> image_bytes(const Image& image) {
  const size_t pixels=size_t(image.height)*image.width;
  std::vector<uint8_t> out(pixels*image.channels);
  for (size_t p=0;p<pixels;++p)
    for (size_t c=0;c<image.channels;++c) {
      const float unit=std::clamp((image.values[c*pixels+p]+1.0f)*0.5f,0.0f,1.0f);
      out[p*image.channels+c]=static_cast<uint8_t>(unit*255.0f+0.5f);
    }
  return out;
}
}
