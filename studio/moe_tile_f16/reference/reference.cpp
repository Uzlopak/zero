// What `moe_tile_f16` computes: the FP16 tiles of the expert lists. For expert e with count c, tile t (t * 8 < c)
// holds eight entries at tile-entry row starts[e] + t * 8 + i, i < 8. Entry i reads list position
// min(t * 8 + i, c - 1) (the last live entry repeats), id = order[e * capacity + position]. Its row of x is
// id / divisor (id when divisor <= 1), of up is id; with swiglu the value is x * (1 / (1 + exp(-x))) * up, else x.
// Each value v of row (x) is rounded to FP16 (nearest even) and stored at fp16 element 2 * word + half, where
// word = (starts[e] + t * 8) * (k / 2) + (v / 32) * 128 + ((v % 32) / 16) * 64 + i * 8 + (v % 16) / 2 and the half is v % 2.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
template <class T>
bool word_at(const std::vector<char>& bytes, size_t index, T& out) {
  if ((index + 1) * sizeof(T) > bytes.size()) return false;
  std::memcpy(&out, bytes.data() + index * sizeof(T), sizeof(T));
  return true;
}
}

Result<std::vector<char>> studio_reference_moe_tile_f16(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=10 || spec.outputs.size()!=1) return failure("studio: moe_tile_f16 takes x, up, counts, order, starts, tiles and k, capacity, divisor, swiglu");
  const auto x=inputs.find(args[0]), up=inputs.find(args[1]), counts=inputs.find(args[2]), order=inputs.find(args[3]),
      starts=inputs.find(args[4]);
  if (x==inputs.end() || up==inputs.end() || counts==inputs.end() || order==inputs.end() || starts==inputs.end())
    return failure("studio: moe_tile_f16 needs x, up, counts, order and starts as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[6],"k"));
  ZERO_ASSIGN(capacity,parse_number<uint32_t>(args[7],"capacity"));
  ZERO_ASSIGN(divisor,parse_number<uint32_t>(args[8],"divisor"));
  ZERO_ASSIGN(swiglu,parse_number<uint32_t>(args[9],"swiglu"));
  if (k==0 || k%32) return failure("studio: moe_tile_f16 needs k a multiple of 32");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  std::vector<char> out(size,0);
  const size_t experts=std::min(counts->second.size(),starts->second.size())/4;
  for (size_t e=0;e<experts;++e) {
    uint32_t count, start;
    if (!word_at(counts->second,e,count) || !word_at(starts->second,e,start)) return failure("studio: moe_tile_f16 counts and starts");
    for (uint32_t tile=0;uint64_t(tile)*8<count;++tile) {
      const uint32_t live=std::min<uint32_t>(count-tile*8,8);
      for (uint32_t i=0;i<8;++i) {
        uint32_t id;
        const size_t position=size_t(e)*capacity+size_t(tile)*8+std::min(i,live-1);
        if (!word_at(order->second,position,id)) return failure("studio: moe_tile_f16 order is shorter than its lists");
        const size_t xrow=size_t(divisor>1?id/divisor:id)*k, urow=size_t(id)*k;
        for (uint32_t v=0;v<k;++v) {
          float a;
          if (!word_at(x->second,xrow+v,a)) return failure("studio: moe_tile_f16 x is shorter than its rows");
          if (swiglu) {
            float u;
            if (!word_at(up->second,urow+v,u)) return failure("studio: moe_tile_f16 up is shorter than its rows");
            a=a*(1.f/(1.f+std::exp(-a)))*u;
          }
          const auto h=static_cast<std::float16_t>(a);
          const size_t word=(size_t(start)+size_t(tile)*8)*(k/2)+(v/32)*128+((v%32)/16)*64+i*8+(v%16)/2;
          const size_t byte=word*4+(v%2)*2;
          if (byte+2>size) return failure("studio: moe_tile_f16 tiles are shorter than the lists");
          std::memcpy(out.data()+byte,&h,2);
        }
      }
    }
  }
  return out;
}
}
