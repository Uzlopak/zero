// What `attn_qsa` computes: for each token (grid y) and KV head (grid x), and each run (grid z) of the token's
// selected list, the unnormalised attention of its 8 query heads over the run's 64-key chunks. Per head the run
// keeps a running peak and softmax total, and 256 value sums; the peak and total fill the last two slots of a
// 258-float partial. A run past the list's chunks writes only its peak (-inf) and total (0). The list is cells[t]:
// a count, then that many positions, at width dwords a token. Query, keys and values are float: dot products sum
// per lane from the last element of each float4 to the first with fused multiply-adds, lanes are summed by halving, and
// chunks rescale online as the kernel does (e^x as exp2 of x times log2 e).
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
}

// sub_group_reduce_add as the assembler has it: lane i + lane i+4, then (0 + 2) + (1 + 3).
static float halved(const float* l) { return ((l[0]+l[4])+(l[2]+l[6]))+((l[1]+l[5])+(l[3]+l[7])); }

Result<std::vector<char>> studio_reference_attn_qsa(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1 || spec.outputs[0]!=args[1])
    return failure("studio: attn_qsa takes q, partials, keys, values, cells, width, kv_heads and outputs partials");
  const auto q=inputs.find(args[0]), keys=inputs.find(args[2]), values=inputs.find(args[3]), cells=inputs.find(args[4]);
  if (q==inputs.end() || keys==inputs.end() || values==inputs.end() || cells==inputs.end())
    return failure("studio: attn_qsa needs q, keys, values and cells as inputs");
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[5],"width"));
  ZERO_ASSIGN(kv,parse_number<uint32_t>(args[6],"kv_heads"));
  const auto& grid=spec.stages.front().launch.grid;
  const uint32_t tokens=grid[1], runs=grid[2];
  if (grid[0]!=kv || spec.elements!=tokens || runs==0 || width<2 || kv==0)
    return failure("studio: attn_qsa needs grid x = kv_heads, elements = grid y, grid z runs, width >= 2");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t positions=keys->second.size()/(size_t(kv)*dim*4);
  if (size<size_t(tokens)*kv*heads*runs*partial*4 || q->second.size()<size_t(tokens)*kv*heads*64*16 ||
      cells->second.size()<size_t(tokens)*width*4 || values->second.size()<positions*size_t(kv)*dim*4 ||
      keys->second.size()!=values->second.size())
    return failure("studio: attn_qsa buffers are too small for its grid");
  const float minus_inf=-std::numeric_limits<float>::infinity();
  std::vector<char> out(size,0);
  for (uint32_t t=0;t<tokens;++t) {
    const size_t row=size_t(t)*width;
    const uint32_t count=word_at(cells->second,row);
    if (count>width-1) return failure("studio: attn_qsa cell count exceeds its width");
    for (uint32_t k=0;k<kv;++k) {
      for (uint32_t s=0;s<runs;++s) {
        const uint32_t chunks=(count+chunk-1)/chunk, per=(chunks+runs-1)/runs;
        const uint32_t begin=s*per, end=std::min(chunks,begin+per);
        const auto base=[&](uint32_t h) { return ((size_t(t)*kv+k)*heads+h)*runs*partial+size_t(s)*partial; };
        if (begin>=end) {
          for (uint32_t h=0;h<heads;++h) { set_float(out,base(h)+256,minus_inf); set_float(out,base(h)+257,0.f); }
          continue;
        }
        // Query of head h: dimension d at ((t*kv+k)*heads+h)*dim + d; key of a position: (p*kv+k)*dim + d.
        std::vector<float> acc(heads*dim,0.f), peak(heads,minus_inf), total(heads,0.f), keep(heads,0.f);
        std::vector<float> coeff(chunk*heads);
        for (uint32_t chunk_index=begin;chunk_index<end;++chunk_index) {
          const uint32_t from=chunk_index*chunk, here=std::min<uint32_t>(chunk,count-from);
          std::vector<uint32_t> at(here);
          for (uint32_t i=0;i<here;++i) {
            at[i]=word_at(cells->second,row+1+from+i);
            if (at[i]>=positions) return failure("studio: attn_qsa cell position is past the keys");
          }
          for (uint32_t i=0;i<here;++i) {
            for (uint32_t h=0;h<heads;++h) {
              const size_t query=(size_t(t)*kv+k)*heads*dim+size_t(h)*dim;
              const size_t key=(size_t(at[i])*kv+k)*dim;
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
              const float score=halved(lanes);
              coeff[i*heads+h]=score*0.0625f;  // 1 / sqrt(256)
            }
          }
          for (uint32_t h=0;h<heads;++h) {
            float local=minus_inf;
            for (uint32_t i=0;i<here;++i) local=std::max(local,coeff[i*heads+h]);
            const float next=std::max(peak[h],local);
            float lanes[8]={0,0,0,0,0,0,0,0};
            for (uint32_t i=0;i<here;++i) {
              const float weight=std::exp2((coeff[i*heads+h]-next)*1.442695f);  // e^x, as the kernel forms it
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
              for (uint32_t c=0;c<dim;++c)
                acc[h*dim+c]=std::fma(float_at(values->second,(size_t(at[i])*kv+k)*dim+c),coeff[i*heads+h],acc[h*dim+c]);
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
