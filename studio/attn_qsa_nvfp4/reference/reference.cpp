// What `attn_qsa_nvfp4` computes: for each token (grid y) and KV head (grid x), and each run (grid z) of the token's
// selected list, the unnormalised attention of its 8 query heads over the run's 64-key chunks, with the keys and values
// stored as NVFP4: per position and KV head 144 bytes, 128 bytes of E2M1 codes (value 2b in the low nibble of byte b, 2b + 1
// in the high) then one E4M3 scale per 16 values. A value is its E2M1 code times its group's scale. Per head the run keeps
// a running peak and softmax total, and 256 value sums; the peak and total fill the last two slots of a 258-float partial.
// A run past the list's chunks writes only its peak (-inf) and total (0). The list is cells[t]: a count, then that many
// positions, at width dwords a token. Query is float: lane L of a subgroup of 8 sums the products of its float4s 8L..8L+7 in
// order, each product a fused multiply-add chain from the last component to the first; the lanes are summed by halving; and
// chunks rescale online (e^x as exp2 of x times log2 e).
#include "studio/reference.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>

namespace zero {
namespace {
constexpr uint32_t heads=8, chunk=64, dim=256, partial=258, row_bytes=144;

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

// E2M1: bit 3 is the sign, bits 0-2 index 0, 0.5, 1, 1.5, 2, 3, 4, 6.
float e2m1(uint32_t code) {
  static constexpr float magnitude[8]={0.f,0.5f,1.f,1.5f,2.f,3.f,4.f,6.f};
  const float value=magnitude[code&7];
  return code&8 ? -value : value;
}
// E4M3 (1 sign, 4 exponent with bias 7, 3 mantissa bits): exponent 0 is subnormal, 0x7F and 0xFF are NaN.
float e4m3(uint32_t byte) {
  const uint32_t exponent=(byte>>3)&15, mantissa=byte&7;
  float value;
  if ((byte&0x7f)==0x7f) value=std::numeric_limits<float>::quiet_NaN();
  else if (exponent==0) value=std::ldexp(float(mantissa),-9);
  else value=std::ldexp(1.f+float(mantissa)/8.f,int(exponent)-7);
  return byte&0x80 ? -value : value;
}
// Value `v` (0..255) of the row that starts at `base`: its code nibble times the scale of its 16-value group.
float value_at(const std::vector<char>& bytes, size_t base, uint32_t v) {
  const uint32_t packed=uint8_t(bytes[base+v/2]);
  const uint32_t code=(v&1)?packed>>4:packed&15;
  return e2m1(code)*e4m3(uint8_t(bytes[base+128+v/16]));
}
// Dot product of a key row with a query (dimensions from the query's float4 at `query`): float4s in order, per float4 the
// product of component 3 then fused multiply-adds of components 2, 1, 0.
float dot4(const std::vector<char>& keys, size_t base, const std::vector<char>& q, size_t query, uint32_t float4_index) {
  const uint32_t d=4*float4_index;
  float sum=value_at(keys,base,d+3)*float_at(q,query+d+3);
  for (uint32_t c=3;c-->0;) sum=std::fma(value_at(keys,base,d+c),float_at(q,query+d+c),sum);
  return sum;
}
}

namespace {
// sub_group_reduce_add as the assembler has it: lane i + lane i+4, then (0 + 2) + (1 + 3).
float halved(const float* l) { return ((l[0]+l[4])+(l[2]+l[6]))+((l[1]+l[5])+(l[3]+l[7])); }
}

Result<std::vector<char>> studio_reference_attn_qsa_nvfp4(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1 || spec.outputs[0]!=args[1])
    return failure("studio: attn_qsa_nvfp4 takes q, partials, keys, values, cells, width, kv_heads and outputs partials");
  const auto q=inputs.find(args[0]), keys=inputs.find(args[2]), values=inputs.find(args[3]), cells=inputs.find(args[4]);
  if (q==inputs.end() || keys==inputs.end() || values==inputs.end() || cells==inputs.end())
    return failure("studio: attn_qsa_nvfp4 needs q, keys, values and cells as inputs");
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[5],"width"));
  ZERO_ASSIGN(kv,parse_number<uint32_t>(args[6],"kv_heads"));
  const auto& grid=spec.stages.front().launch.grid;
  const uint32_t tokens=grid[1], runs=grid[2];
  if (grid[0]!=kv || spec.elements!=tokens || runs==0 || width<2 || kv==0)
    return failure("studio: attn_qsa_nvfp4 needs grid x = kv_heads, elements = grid y, grid z runs, width >= 2");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t positions=keys->second.size()/(size_t(kv)*row_bytes);
  if (size<size_t(tokens)*kv*heads*runs*partial*4 || q->second.size()<size_t(tokens)*kv*heads*dim*4 ||
      cells->second.size()<size_t(tokens)*width*4 || values->second.size()!=keys->second.size() ||
      keys->second.size()%(size_t(kv)*row_bytes))
    return failure("studio: attn_qsa_nvfp4 buffers are too small for its grid");
  const float minus_inf=-std::numeric_limits<float>::infinity();
  std::vector<char> out(size,0);
  for (uint32_t t=0;t<tokens;++t) {
    const size_t row=size_t(t)*width;
    const uint32_t count=word_at(cells->second,row);
    if (count>width-1) return failure("studio: attn_qsa_nvfp4 cell count exceeds its width");
    for (uint32_t k=0;k<kv;++k) {
      for (uint32_t s=0;s<runs;++s) {
        const uint32_t chunks=(count+chunk-1)/chunk, per=(chunks+runs-1)/runs;
        const uint32_t begin=s*per, end=std::min(chunks,begin+per);
        const auto base=[&](uint32_t h) { return ((size_t(t)*kv+k)*heads+h)*runs*partial+size_t(s)*partial; };
        if (begin>=end) {
          for (uint32_t h=0;h<heads;++h) { set_float(out,base(h)+256,minus_inf); set_float(out,base(h)+257,0.f); }
          continue;
        }
        // Query of head h: dimension d at ((t*kv+k)*heads+h)*dim + d; the row of a position: (p*kv+k)*144 bytes.
        std::vector<float> acc(heads*dim,0.f), peak(heads,minus_inf), total(heads,0.f), keep(heads,0.f);
        std::vector<float> coeff(chunk*heads);
        for (uint32_t chunk_index=begin;chunk_index<end;++chunk_index) {
          const uint32_t from=chunk_index*chunk, here=std::min<uint32_t>(chunk,count-from);
          std::vector<size_t> at(here);
          for (uint32_t i=0;i<here;++i) {
            const uint32_t position=word_at(cells->second,row+1+from+i);
            if (position>=positions) return failure("studio: attn_qsa_nvfp4 cell position is past the keys");
            at[i]=(size_t(position)*kv+k)*row_bytes;
          }
          for (uint32_t i=0;i<here;++i) {
            for (uint32_t h=0;h<heads;++h) {
              const size_t query=(size_t(t)*kv+k)*heads*dim+size_t(h)*dim;
              // Lane L owns float4s 8L..8L+7; its sum runs over them in order.
              float lanes[8];
              for (uint32_t lane=0;lane<8;++lane) {
                float sum=0.f;
                for (uint32_t j=0;j<8;++j) sum+=dot4(keys->second,at[i],q->second,query,8*lane+j);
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
                acc[h*dim+c]=std::fma(value_at(values->second,at[i],c),coeff[i*heads+h],acc[h*dim+c]);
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
