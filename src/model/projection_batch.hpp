#pragma once
#include "model/projection_cache.hpp"
#include "model/projector.hpp"
#include <algorithm>
#include <array>

namespace zero {
// The caller owns the decoder outputs and holds the projector lock. A single
// encoder output arena is valid only until the next call to project().
template<class Decode,class Project>
[[nodiscard]] Result<VisionPrompt> project_images(ProjectionCache& cache,std::span<const int32_t> input,
    VisionTokens markers,std::span<const ImageBytes> images,uint32_t context,uint32_t hidden,
    bool encode,Decode decode,Project project) {
  if (images.empty() || images.size()>max_images) return failure("expected one to eight images");
  struct Item {
    size_t first=0,offset=0,length=0;
    std::span<const float> hit;
  };
  std::array<Item,max_images> items{};
  std::array<VisionGrid,max_images> grids{};
  size_t total=0;
  for (size_t i=0;i<images.size();++i) {
    auto& item=items[i];
    const auto prior=images.first(i);
    item.first=size_t(std::ranges::find(prior,images[i])-prior.begin());
    if (item.first!=i) grids[i]=grids[item.first];
    else if (const auto hit=cache.get(images[i]); !hit.rows.empty()) {
      grids[i]=hit.grid;
      item.hit=hit.rows;
    } else {
      ZERO_ASSIGN(grid,decode(i));
      grids[i]=grid;
    }
    const uint64_t count=uint64_t(grids[i].width)*grids[i].height;
    if (!count || count>context-total) return failure("image does not fit the context");
    item.offset=total*hidden;
    item.length=count*hidden;
    total+=count;
  }
  ZERO_ASSIGN(plan,vision_prompt(input,markers,std::span(grids).first(images.size()),context));
  if (!encode) return plan;
  if (plan.tokens.size()>=context) return failure("image prompt leaves no room for generation");
  plan.embeddings.reserve(total*hidden);
  for (size_t i=0;i<images.size();++i) {
    const auto& item=items[i];
    if (item.first!=i) {
      plan.embeddings.resize(item.offset+item.length);
      std::copy_n(plan.embeddings.data()+items[item.first].offset,item.length,plan.embeddings.data()+item.offset);
      continue;
    }
    auto rows=item.hit;
    if (rows.empty()) {
      ZERO_ASSIGN(encoded,project(i));
      rows=encoded;
    }
    if (rows.size()!=item.length) return failure("unexpected projector output size",ErrorCode::internal);
    plan.embeddings.insert(plan.embeddings.end(),rows.begin(),rows.end());
  }
  // An insertion can evict several hits still needed by this batch. Publish
  // unique misses only after every borrowed row has reached the prompt.
  for (size_t i=0;i<images.size();++i) {
    const auto& item=items[i];
    if (item.first==i && item.hit.empty())
      cache.put(images[i],grids[i],std::span(plan.embeddings).subspan(item.offset,item.length));
  }
  return plan;
}
}
