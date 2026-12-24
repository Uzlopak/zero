#include "core/parallel.hpp"
#include "qwen-image/dit_tiles.hpp"
#include <cstring>

namespace zero::qwen_image {
Result<TiledWeight> tile_weight(const Matrix& w) {
  if (w.type!=GgufType::Q4_K && w.type!=GgufType::Q5_K)
    return failure("Qwen-Image: the DiT kernels take Q4_K and Q5_K weights",ErrorCode::unsupported);
  const bool five=w.type==GgufType::Q5_K;
  const size_t block=five?176:144, blocks=w.columns/256;
  if (!w.rows || w.rows%8 || !blocks || w.columns%256 || w.raw.size()!=size_t(w.rows)*blocks*block)
    return failure("Qwen-Image: bad weight shape for tiling",ErrorCode::validation);
  TiledWeight out{w.rows,w.columns,five,std::vector<uint32_t>(w.raw.size()/4)};
  const size_t dwords=block/4;
  ZERO_CHECK(parallel_ranges(w.rows/8,4,[&](size_t first,size_t last)->Status {
    for (size_t tile=first;tile<last;++tile)
      for (size_t b=0;b<blocks;++b) {
        uint32_t* to=out.words.data()+(tile*blocks+b)*dwords*8;
        for (size_t lane=0;lane<8;++lane) {
          const uint8_t* from=w.raw.data()+((tile*8+lane)*blocks+b)*block;
          for (size_t d=0;d<dwords;++d) std::memcpy(to+d*8+lane,from+d*4,4);
        }
      }
    return {};
  }));
  return out;
}
}
