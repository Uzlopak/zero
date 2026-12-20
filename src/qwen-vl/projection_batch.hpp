#pragma once
#include "qwen-vl/projection_cache.hpp"
#include <functional>
namespace zero::vl {
struct ProjectionRange { uint32_t first_row=0,rows=0; ProjectionLease lease; };
struct ProjectionBatch {
  VisionPrompt prompt;
  std::vector<ProjectionRange> ranges;
  // Packed per-occurrence overlay positions, with row IDs relative to each lease.
  std::vector<VisionPosition> overlay_positions;
};
using ProjectionDecode=std::function<Result<VisionGrid>(size_t)>;
using ProjectionEncode=std::function<Result<ProjectionLease>(size_t,VisionGrid)>;
struct ProjectionMiss { size_t index; VisionGrid grid; ProjectionLease lease; };
[[nodiscard]] size_t projection_group_size(std::span<const ProjectionMiss> misses);
using ProjectionGroup=std::function<Status(std::span<ProjectionMiss>)>;
// The producer fills only the leases. Validate every result before publishing any.
[[nodiscard]] Result<ProjectionBatch> project_image_groups(ProjectionCache&,std::span<const int32_t>,VisionTokens,
    std::span<const ProjectionKey> images,uint32_t context,bool encode,const ProjectionDecode&,const ProjectionGroup&,
    bool build_overlay=true);
// Ranges follow occurrences, while duplicate images share the same immutable lease.
// A count-only plan has empty leases and never publishes to the cache.
[[nodiscard]] Result<ProjectionBatch> project_image_ranges(ProjectionCache&,std::span<const int32_t>,VisionTokens,
    std::span<const ProjectionKey> images,uint32_t context,bool encode,const ProjectionDecode&,const ProjectionEncode&,
    bool build_overlay=true);
}
