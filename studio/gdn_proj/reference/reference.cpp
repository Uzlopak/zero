// What `gdn_proj` computes: for each of the first `elements` rows R of the 2048-row Q8_0 projection, y[R] is the
// dot product of the row's int8 weights with the 4096 activations x, each weight scaled by its block's FP16 scale.
// Each residual stream s then gets residual[s * 2048 + R] = y[R] * 2 / (1 + exp(-inject[s])) + residual[...].
// The rows come in tiles of eight (studio/q8_rows.hpp). Other residual entries keep their input values (the buffer is in-place).
// The sums follow the kernel's order: a 16-weight panel is a product then fused multiply-adds, scaled with one
// fused multiply-add into a per-lane accumulator over the 16 tiles, and the eight lanes fold as a pairwise tree.
#include "studio/q8_rows.hpp"
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kStreams=4, kRows=2048, kPanels=256, kTiles=16;
// Within a panel: the first product is weight 7, then fused multiply-adds in this order.
constexpr int kOrder[16]={7,6,5,4,3,2,1,0,11,10,9,8,15,14,13,12};

template <typename T> T load(const std::vector<char>& bytes, size_t index) {
  T value;
  std::memcpy(&value,bytes.data()+index*sizeof(T),sizeof(T));
  return value;
}

float fold8(const float (&s)[8]) { return ((s[0]+s[1])+(s[2]+s[3]))+((s[4]+s[5])+(s[6]+s[7])); }

// One row's sum: panel p = tile * 16 + half * 8 + lane is accumulated by (half, lane) across the tiles.
float project_row(const std::vector<char>& x, const std::vector<char>& words, const std::vector<char>& scales,
                  size_t row) {
  float sums[2][8]={};
  for (size_t tile=0;tile<kTiles;++tile)
    for (size_t half=0;half<2;++half)
      for (size_t lane=0;lane<8;++lane) {
        const size_t panel=tile*16+half*8+lane, block=row*kPanels+panel;
        float a[16];
        signed char b[16];
        for (size_t j=0;j<16;++j) a[j]=load<float>(x,panel*16+j);
        std::memcpy(b,words.data()+block*16,16);
        const float scale=static_cast<float>(load<std::float16_t>(scales,block/2));
        float dot=static_cast<float>(b[7])*a[7];
        for (size_t k=1;k<16;++k) dot=std::fma(static_cast<float>(b[kOrder[k]]),a[kOrder[k]],dot);
        sums[half][lane]=std::fma(dot,scale,sums[half][lane]);
      }
  return fold8(sums[0])+fold8(sums[1]);
}
}

Result<std::vector<char>> studio_reference_gdn_proj(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1 || args[3]!=spec.outputs[0])
    return failure("studio: gdn_proj takes x, words, scales, residual, inject and outputs residual");
  const auto x=inputs.find(args[0]), words=inputs.find(args[1]), scales=inputs.find(args[2]),
             residual=inputs.find(args[3]), inject=inputs.find(args[4]);
  if (x==inputs.end() || words==inputs.end() || scales==inputs.end() || residual==inputs.end() || inject==inputs.end())
    return failure("studio: gdn_proj needs x, words, scales, residual and inject as inputs");
  const size_t rows=spec.elements;
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t last=(kStreams-1)*kRows+rows;
  if (rows==0 || rows%32 || rows>kRows || size<last*4 || residual->second.size()<size ||
      x->second.size()<4096*4 || words->second.size()<rows*kPanels*16 || scales->second.size()<rows*kPanels ||
      inject->second.size()<kStreams*4)
    return failure("studio: gdn_proj needs elements = a multiple of 32 up to 2048, within its buffers");
  const auto weights=studio_q8_rows(words->second,rows,kPanels*16);
  const auto halves=studio_q8_row_scales(scales->second,rows,kPanels*16);
  std::vector<char> out(residual->second.begin(),residual->second.begin()+size);
  for (size_t row=0;row<rows;++row) {
    const float y=project_row(x->second,weights,halves,row);
    for (size_t s=0;s<kStreams;++s) {
      const float gate=2.f/(1.f+std::exp(-load<float>(inject->second,s)));
      const size_t at=s*kRows+row;
      const float value=std::fma(y,gate,load<float>(residual->second,at));
      std::memcpy(out.data()+at*4,&value,4);
    }
  }
  return out;
}
}
