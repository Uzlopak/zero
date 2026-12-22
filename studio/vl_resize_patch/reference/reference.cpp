// What `vl_resize_patch` computes: one separable pass of an interleaved 8-bit RGB(A) image, written as FP16 in the
// patch layout of `vl_patch_input`. Output sample (x, y, c) takes its axis coordinate from x (horizontal pass) or
// y (vertical pass). That coordinate selects a first source index and a tap count in `bounds`, both clamped to the
// axis, the count also to coefficient_stride. The taps weight source samples on the same row (horizontal) or column
// (vertical) with the integer coefficients of that coordinate, at scale 2^22 and rounded by adding 2^21. The sum is
// shifted right by 22 and saturated to a byte b, which becomes (b / 255 - 0.5) / 0.5 in float, rounded to FP16.
// The value of (x, y, c) lands in the patch layout: 32x32 tiles in raster order, each split into 16x16 patches
// ordered top-left, top-right, bottom-left, bottom-right; each patch holds its R, G and B planes of 256 values.
// Elements are out_w * out_h * 3 values; bytes past them stay zero.
#include "studio/reference.hpp"
#include <algorithm>
#include <cstring>
#include <stdfloat>

namespace zero {
Result<std::vector<char>> studio_reference_vl_resize_patch(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=12 || spec.outputs.size()!=1)
    return failure("studio: vl_resize_patch takes src, dst, bounds, weights, in_w, in_h, out_w, out_h, src_stride, channels, coefficient_stride, vertical and outputs dst");
  const auto src=inputs.find(args[0]), bounds=inputs.find(args[2]), weights=inputs.find(args[3]);
  if (src==inputs.end() || bounds==inputs.end() || weights==inputs.end())
    return failure("studio: vl_resize_patch needs src, bounds and weights as inputs");
  ZERO_ASSIGN(in_w,parse_number<uint32_t>(args[4],"in_w"));
  ZERO_ASSIGN(in_h,parse_number<uint32_t>(args[5],"in_h"));
  ZERO_ASSIGN(out_w,parse_number<uint32_t>(args[6],"out_w"));
  ZERO_ASSIGN(out_h,parse_number<uint32_t>(args[7],"out_h"));
  ZERO_ASSIGN(stride,parse_number<uint32_t>(args[8],"src_stride"));
  ZERO_ASSIGN(channels,parse_number<uint32_t>(args[9],"channels"));
  ZERO_ASSIGN(taps_max,parse_number<uint32_t>(args[10],"coefficient_stride"));
  ZERO_ASSIGN(vertical,parse_number<uint32_t>(args[11],"vertical"));
  const bool v=vertical!=0;
  if (in_w==0 || in_h==0 || out_w==0 || out_h==0 || out_w%32 || out_h%32 || taps_max==0 ||
      (channels!=3 && channels!=4) || vertical>1 || (v ? out_w!=in_w : out_h!=in_h) ||
      stride<uint64_t(in_w)*channels || spec.elements!=size_t(out_w)*out_h*3)
    return failure("studio: vl_resize_patch needs a 32-aligned output of the input size on the other axis, elements = out_w * out_h * 3");
  const size_t axis_count=v ? out_h : out_w;
  const size_t source_bytes=size_t(in_h-1)*stride+size_t(in_w)*channels;
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (src->second.size()<source_bytes || bounds->second.size()<axis_count*8 ||
      weights->second.size()<axis_count*taps_max*4 || size<size_t(spec.elements)*2)
    return failure("studio: vl_resize_patch: src, bounds, weights or dst is too small for the shape");
  const auto word=[](const std::vector<char>& buffer, size_t index) {
    int32_t value;
    std::memcpy(&value,buffer.data()+index*4,4);
    return int64_t(value);
  };
  std::vector<char> out(size,0);
  for (uint32_t y=0;y<out_h;++y)
    for (uint32_t x=0;x<out_w;++x)
      for (uint32_t c=0;c<3;++c) {
        const size_t axis=v ? y : x;
        const int64_t axis_size=v ? in_h : in_w;
        const int64_t first=std::clamp<int64_t>(word(bounds->second,2*axis),0,axis_size);
        const int64_t taps=std::clamp<int64_t>(word(bounds->second,2*axis+1),0,std::min<int64_t>(taps_max,axis_size-first));
        int64_t sum=int64_t(1)<<21;
        for (int64_t j=0;j<taps;++j) {
          const size_t at=v ? size_t(first+j)*stride+size_t(x)*channels+c
                            : size_t(y)*stride+size_t(first+j)*channels+c;
          sum+=int64_t(uint8_t(src->second[at]))*word(weights->second,axis*taps_max+size_t(j));
        }
        const float byte=float(std::clamp<int64_t>(sum>>22,0,255));
        const size_t cell=size_t(y/32)*(out_w/32)+x/32, quadrant=size_t((y%32)/16)*2+(x%32)/16;
        const size_t index=(cell*4+quadrant)*768+c*256+size_t(y%16)*16+x%16;
        const std::float16_t h=static_cast<std::float16_t>((byte/255.0f-0.5f)/0.5f);
        uint16_t bits;
        std::memcpy(&bits,&h,2);
        std::memcpy(out.data()+index*2,&bits,2);
      }
  return out;
}
}  // namespace zero
