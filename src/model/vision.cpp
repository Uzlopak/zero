#include "model/vision.hpp"
#include <algorithm>

namespace zero {
Result<VisionPrompt> vision_prompt(std::span<const int32_t> input,VisionTokens ids,
                                   std::span<const VisionGrid> grids,uint32_t context) {
  if (input.size()>context) return failure("image prompt exceeds the context");
  VisionPrompt out;
  uint32_t next=0,row=0;
  size_t image=0;
  for(size_t i=0;i<input.size();++i) {
    if(input[i]!=ids.pad) {
      out.tokens.push_back(input[i]);
      out.positions.push_back({next,next,next,0});
      ++next;
      continue;
    }
    if(!i || i+1==input.size() || input[i-1]!=ids.start || input[i+1]!=ids.end || image>=grids.size())
      return failure("unexpected image placeholder in chat template");
    const auto [width,height]=grids[image++];
    if(!width || !height || uint64_t(width)*height>context-out.tokens.size()-(input.size()-i-1))
      return failure("invalid image grid or expanded prompt exceeds the context");
    out.identity.spans.push_back({out.tokens.size(),width,height});
    for(uint32_t y=0;y<height;++y) for(uint32_t x=0;x<width;++x) {
      out.tokens.push_back(ids.pad);
      out.positions.push_back({next,next+y,next+x,++row});
    }
    next+=std::max(width,height);
  }
  if(image!=grids.size()) return failure("chat template omitted an image placeholder");
  // Decoder positions continue on all three axes. Physical KV slots stay consecutive.
  while(out.positions.size()<context) {
    out.positions.push_back({next,next,next,0});
    ++next;
  }
  return out;
}
}
