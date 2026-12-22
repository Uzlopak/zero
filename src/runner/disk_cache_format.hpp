#pragma once
// The disk cache's two kinds of file. A segment holds the KV rows of positions [from, to). A state holds a
// checkpoint's tokens and whole buffers and names the segments that complete it, so checkpoints of one
// conversation store their shared rows once.
#include "runner/checkpoint_stream.hpp"
#include "runner/checkpoints.hpp"

#include <optional>

namespace zero {
// A segment as a state names it. The id is random: the same tokens read another way do not give the same rows.
struct SegmentRef {
  uint64_t id=0, checksum=0;
  uint32_t from=0, to=0;
};
struct StateIndex {
  std::vector<uint32_t> tokens;
  std::vector<SegmentRef> segments;
};
// The segment's checksum, for the states that will name it.
[[nodiscard]] Result<uint64_t> write_segment_file(const std::string& path, uint64_t identity, const StreamSegment&,
                                                  std::span<uint8_t> staging);
// `entry.segments` is not written: `segments` names their files.
[[nodiscard]] Status write_state_file(const std::string& path, uint64_t identity, const StreamCheckpoint& entry,
                                      std::span<const SegmentRef> segments, std::span<uint8_t> staging);
// Empty for a file that is not a complete state of this identity. Reads no buffer.
[[nodiscard]] Result<std::optional<StateIndex>> read_state_index(const std::string& path, uint64_t identity);
// Null for a damaged file. The state's segments are left empty.
[[nodiscard]] Result<std::shared_ptr<Checkpoint>> read_state_file(const std::string& path, uint64_t identity,
                                                                  const HostAlloc& memory);
[[nodiscard]] Result<std::shared_ptr<Segment>> read_segment_file(const std::string& path, uint64_t identity,
                                                                 const SegmentRef&, const HostAlloc& memory);
}
