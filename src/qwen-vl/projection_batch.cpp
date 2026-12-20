#include "qwen-vl/projection_batch.hpp"
#include "model/projector.hpp"
#include <algorithm>
#include <array>
namespace zero::vl {
size_t projection_group_size(std::span<const ProjectionMiss> misses) {
  // Above this size weight reuse saved little time relative to the extra scratch.
  uint32_t remaining=192;
  size_t count=0;
  for(const auto& miss:misses) {
    const uint64_t cells=uint64_t(miss.grid.width)*miss.grid.height;
    if(cells<8 || cells>remaining) break;
    remaining-=uint32_t(cells);
    ++count;
  }
  return count || misses.empty()?count:1;
}
Result<ProjectionBatch> project_image_ranges(ProjectionCache& cache,std::span<const int32_t> input,VisionTokens markers,
    std::span<const ProjectionKey> images,uint32_t context,bool encode,const ProjectionDecode& decode,const ProjectionEncode& project,
    bool build_overlay) {
  if(encode && !project) return failure("missing image encoder");
  return project_image_groups(cache,input,markers,images,context,encode,decode,[&](std::span<ProjectionMiss> misses)->Status {
    for(auto& miss:misses) {
      ZERO_ASSIGN(lease,project(miss.index,miss.grid));
      miss.lease=std::move(lease);
    }
    return {};
  },build_overlay);
}
Result<ProjectionBatch> project_image_groups(ProjectionCache& cache,std::span<const int32_t> input,VisionTokens markers,
    std::span<const ProjectionKey> images,uint32_t context,bool encode,const ProjectionDecode& decode,
    const ProjectionGroup& project,bool build_overlay) {
  if(images.empty() || images.size()>max_images || !decode || (encode && !project)) return failure("invalid image batch");
  struct Item { size_t first=0; VisionGrid grid{}; ProjectionLease lease; };
  std::array<Item,max_images> items{}; std::array<VisionGrid,max_images> grids{};
  uint64_t total=0;
  for(size_t i=0;i<images.size();++i) {
    if(!images[i] || images[i]->empty() || images[i]->size()>max_image_bytes) return failure("invalid compressed image");
    size_t first=i;
    for(size_t j=0;j<i;++j) if(*images[i]==*images[j]) { first=j; break; }
    auto& item=items[i]; item.first=first;
    if(first!=i) item.grid=items[first].grid;
    else {
      item.lease=cache.lookup(*images[i]);
      if(item.lease) item.grid=item.lease.grid();
      else { ZERO_ASSIGN(grid,decode(i)); item.grid=grid; }
    }
    const uint64_t count=uint64_t(item.grid.width)*item.grid.height;
    if(!count || count>1024 || total+count>context) return failure("image grid exceeds context",ErrorCode::validation);
    total+=count; grids[i]=item.grid;
  }
  ZERO_ASSIGN(prompt,vision_prompt(input,markers,std::span(grids).first(images.size()),context));
  if(encode && prompt.tokens.size()>=context) return failure("image prompt leaves no room for generation");
  if(encode) {
    std::array<ProjectionMiss,max_images> misses{};
    size_t n=0;
    for(size_t i=0;i<images.size();++i)
      if(items[i].first==i && !items[i].lease) misses[n++]={i,items[i].grid,{}};
    if(n) ZERO_CHECK(project(std::span(misses).first(n)));
    size_t next=0;
    for(size_t i=0;i<images.size();++i) {
      auto& item=items[i];
      if(item.first!=i || item.lease) continue;
      auto& lease=misses[next++].lease;
      auto key=lease.key(); const auto grid=lease.grid();
      if(!lease || !key || *key!=*images[i] || grid.width!=item.grid.width || grid.height!=item.grid.height ||
         (lease.host_rows().empty() && !lease.device_rows())) return failure("invalid projected image",ErrorCode::validation);
      item.lease=std::move(lease);
    }
  }
  ProjectionBatch result; result.prompt=std::move(prompt); result.ranges.reserve(images.size());
  if(encode && build_overlay) result.overlay_positions.reserve(size_t(total));
  uint32_t first_row=1;
  for(size_t i=0;i<images.size();++i) {
    const auto& item=items[i]; const uint32_t count=item.grid.width*item.grid.height;
    result.ranges.push_back({first_row,count,encode?items[item.first].lease:ProjectionLease{}}); first_row+=count;
    if(encode && build_overlay) {
      const size_t token_start=result.prompt.identity.spans[i].start;
      for(uint32_t row=0;row<count;++row) {
        auto position=result.prompt.positions[token_start+row]; position.row=row+1;
        result.overlay_positions.push_back(position);
      }
    }
  }
  if(encode) {
    std::array<ProjectionLease,max_images> unique{}; size_t count=0;
    for(size_t i=0;i<images.size();++i) if(items[i].first==i) unique[count++]=items[i].lease;
    ZERO_CHECK(cache.publish(std::span(unique).first(count)));
  }
  return result;
}
}
