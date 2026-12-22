// What `attn_g8` computes: for each token (grid y), KV head (grid x) and run (grid z), the unnormalised attention of its
// 8 query heads over the run's contiguous 64-key chunks, up to the token's visible keys (step[4t] + 1 of them). Per head
// the run keeps a running peak and softmax total, and 256 value sums; the peak and total fill the last two slots of a
// 258-float partial. Runs are a contiguous share of the chunks, and a run past them writes only its peak (-inf) and
// total (0). Dot products sum per lane from the last element of each float4 to the first with fused multiply-adds,
// lanes are summed by halving, chunks rescale online, and e^x is exp2 of x times log2 e, as the kernel forms it.
#include "studio/reference.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>

namespace zero {
namespace {
constexpr uint32_t heads=8, chunk=64, dim=256, partial=258;

float float_at(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}
uint32_t word_at(const std::vector<char>& bytes, size_t index) {
  uint32_t value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}
void set_float(std::vector<char>& bytes, size_t index, float value) { std::memcpy(bytes.data()+index*4,&value,4); }

// sub_group_reduce_add over 8 lanes: lane i + lane i+4, then (0 + 2) + (1 + 3).
float halved(const float* l) { return ((l[0]+l[4])+(l[2]+l[6]))+((l[1]+l[5])+(l[3]+l[7])); }
}

Result<std::vector<char>> studio_reference_attn_g8(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1 || spec.outputs[0]!=args[1])
    return failure("studio: attn_g8 takes q, partials, keys, values, step, kv_heads and outputs partials");
  const auto q=inputs.find(args[0]), keys=inputs.find(args[2]), values=inputs.find(args[3]), step=inputs.find(args[4]);
  if (q==inputs.end() || keys==inputs.end() || values==inputs.end() || step==inputs.end())
    return failure("studio: attn_g8 needs q, keys, values and step as inputs");
  ZERO_ASSIGN(kv,parse_number<uint32_t>(args[5],"kv_heads"));
  const auto& grid=spec.stages.front().launch.grid;
  const uint32_t tokens=grid[1], runs=grid[2];
  if (grid[0]!=kv || spec.elements!=tokens || runs==0 || kv==0)
    return failure("studio: attn_g8 needs grid x = kv_heads, elements = grid y, grid z runs");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t positions=keys->second.size()/(size_t(kv)*dim*4);
  if (size<size_t(tokens)*kv*heads*runs*partial*4 || q->second.size()<size_t(tokens)*kv*heads*dim*4 ||
      step->second.size()<size_t(tokens)*16 || values->second.size()!=keys->second.size())
    return failure("studio: attn_g8 buffers are too small for its grid");
  const float minus_inf=-std::numeric_limits<float>::infinity();
  std::vector<char> out(size,0);
  for (uint32_t t=0;t<tokens;++t) {
    const uint32_t count=word_at(step->second,size_t(t)*4)+1;
    if (count>positions) return failure("studio: attn_g8 step is past the keys");
    const uint32_t chunks=(count+chunk-1)/chunk, per=(chunks+runs-1)/runs;
    for (uint32_t k=0;k<kv;++k) {
      for (uint32_t s=0;s<runs;++s) {
        const uint32_t begin=s*per, end=std::min(chunks,begin+per);
        const auto base=[&](uint32_t h) { return ((size_t(t)*kv+k)*heads+h)*runs*partial+size_t(s)*partial; };
        if (begin>=end) {
          for (uint32_t h=0;h<heads;++h) { set_float(out,base(h)+256,minus_inf); set_float(out,base(h)+257,0.f); }
          continue;
        }
        std::vector<float> acc(heads*dim,0.f), peak(heads,minus_inf), total(heads,0.f), keep(heads,0.f);
        std::vector<float> coeff(chunk*heads);
        for (uint32_t chunk_index=begin;chunk_index<end;++chunk_index) {
          const uint32_t from=chunk_index*chunk, here=std::min<uint32_t>(chunk,count-from);
          for (uint32_t i=0;i<here;++i) {
            const size_t key=(size_t(from+i)*kv+k)*dim;
            for (uint32_t h=0;h<heads;++h) {
              const size_t query=((size_t(t)*kv+k)*heads+h)*dim;
              float lanes[8];
              for (uint32_t lane=0;lane<8;++lane) {
                float sum=0.f;
                for (uint32_t part=0;part<8;++part) {
                  const size_t d=size_t(part*8+lane)*4;
                  float dot=float_at(keys->second,key+d+3)*float_at(q->second,query+d+3);
                  for (size_t at=3;at-->0;) dot=std::fma(float_at(keys->second,key+d+at),float_at(q->second,query+d+at),dot);
                  sum+=dot;
                }
                lanes[lane]=sum;
              }
              coeff[i*heads+h]=halved(lanes)*0.0625f;  // 1 / sqrt(256)
            }
          }
          for (uint32_t h=0;h<heads;++h) {
            float local=minus_inf;
            for (uint32_t i=0;i<here;++i) local=std::max(local,coeff[i*heads+h]);
            const float next=std::max(peak[h],local);
            float lanes[8]={0,0,0,0,0,0,0,0};
            for (uint32_t i=0;i<here;++i) {
              const float weight=std::exp2((coeff[i*heads+h]-next)*1.442695f);
              coeff[i*heads+h]=weight;
              lanes[i%8]+=weight;
            }
            const float sum=halved(lanes);
            const float decay=std::exp2((peak[h]-next)*1.442695f);
            keep[h]=decay;
            total[h]=std::fma(total[h],decay,sum);
            peak[h]=next;
          }
          for (uint32_t h=0;h<heads;++h) {
            for (uint32_t c=0;c<dim;++c) acc[h*dim+c]*=keep[h];
            for (uint32_t i=0;i<here;++i) {
              const size_t value=(size_t(from+i)*kv+k)*dim;
              for (uint32_t c=0;c<dim;++c)
                acc[h*dim+c]=std::fma(float_at(values->second,value+c),coeff[i*heads+h],acc[h*dim+c]);
            }
          }
        }
        for (uint32_t h=0;h<heads;++h) {
          for (uint32_t c=0;c<dim;++c) set_float(out,base(h)+c,acc[h*dim+c]);
          set_float(out,base(h)+256,peak[h]);
          set_float(out,base(h)+257,total[h]);
        }
      }
    }
  }
  return out;
}
}
