// What `greedy` computes over `rows` rows (grid Y) of `vocab` logits, in its two passes. partials[row*tiles+t] is
// (id, bits) of the row's best logit in tile t of 1024; result[row*16] is the row's greedy choice, -1 when none.
// The choice is the largest finite logit, -inf masks a logit, +0 and -0 are equal, and ties go to the lowest id.
// A NaN or +inf anywhere in a row poisons it: its tile is (-1, +inf bits) and its choice -1. A tile with no
// selectable logit is (-1, -inf bits). Bytes the kernel does not write stay zero.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <limits>

namespace zero {
namespace {
constexpr uint32_t kNoToken=0xffffffffu, kTile=1024;
constexpr float kInf=std::numeric_limits<float>::infinity();

struct Pick { uint32_t id=kNoToken; uint32_t bits=std::bit_cast<uint32_t>(-kInf); };

// Best logit of one tile of one row, read from the row's logits at `base`.
Pick tile_best(const std::vector<char>& logits, size_t base, uint32_t first, uint32_t end) {
  Pick best;
  bool found=false;
  float best_value=0.f;
  for (uint32_t id=first;id<end;++id) {
    uint32_t bits;
    std::memcpy(&bits,logits.data()+(base+id)*4,4);
    const float value=std::bit_cast<float>(bits);
    if (std::isnan(value) || value==kInf) return {kNoToken,std::bit_cast<uint32_t>(kInf)};
    if (value==-kInf) continue;
    if (!found || value>best_value) { best={id,bits}; best_value=value; found=true; }
  }
  return best;
}
}

Result<std::vector<char>> studio_reference_greedy(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=2 || spec.stages.size()!=2)
    return failure("studio: greedy takes logits, partials, result, vocab, mode, tiles in two stages and outputs partials and result");
  ZERO_ASSIGN(vocab,parse_number<uint32_t>(args[3],"vocab"));
  ZERO_ASSIGN(tiles,parse_number<uint32_t>(args[5],"tiles"));
  const uint32_t rows=spec.stages.front().launch.grid[1];
  if (vocab==0 || tiles!=(vocab+kTile-1)/kTile || spec.elements!=size_t(vocab)*rows)
    return failure("studio: greedy needs elements = vocab * rows and tiles = ceil(vocab / 1024)");
  const auto logits=inputs.find(args[0]);
  if (logits==inputs.end() || logits->second.size()<size_t(vocab)*rows*4)
    return failure("studio: greedy needs logits for every row");
  size_t partial_bytes=0, result_bytes=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) partial_bytes=buffer.bytes;
    if (buffer.name==spec.outputs[1]) result_bytes=buffer.bytes;
  }
  if (partial_bytes<size_t(rows)*tiles*8 || result_bytes<size_t(rows)*64)
    return failure("studio: greedy partials and result are too short for the rows");
  std::vector<char> out(partial_bytes+result_bytes,0);
  for (uint32_t row=0;row<rows;++row) {
    const size_t base=size_t(row)*vocab;
    bool poisoned=false, found=false;
    uint32_t choice=kNoToken;
    float choice_value=0.f;
    for (uint32_t t=0;t<tiles;++t) {
      const Pick pick=tile_best(logits->second,base,t*kTile,std::min(t*kTile+kTile,vocab));
      const size_t at=(size_t(row)*tiles+t)*8;
      std::memcpy(out.data()+at,&pick.id,4);
      std::memcpy(out.data()+at+4,&pick.bits,4);
      if (pick.bits==std::bit_cast<uint32_t>(kInf)) { poisoned=true; continue; }
      if (pick.id==kNoToken) continue;
      const float value=std::bit_cast<float>(pick.bits);
      if (!found || value>choice_value) { choice=pick.id; choice_value=value; found=true; }
    }
    const int32_t answer=(poisoned || !found) ? -1 : int32_t(choice);
    std::memcpy(out.data()+partial_bytes+size_t(row)*64,&answer,4);
  }
  return out;
}
}
