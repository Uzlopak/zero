#pragma once
#include "core/status.hpp"

#include <cstdint>
#include <functional>
#include <memory>
#include <span>
#include <string>
#include <vector>

namespace zero {
// One buffer of a checkpoint file: its bytes on the host, or `fill`, which copies the bytes at `offset` into
// `chunk` (at most the staging size). Device rows are written this way without a host copy of the whole.
struct StreamBuffer {
  size_t size=0;
  std::span<const uint8_t> host;
  std::function<Status(size_t offset,std::span<uint8_t> chunk)> fill;
};
struct Segment;
struct StreamSegment {
  uint32_t from=0, to=0;
  std::vector<StreamBuffer> rows;
  std::shared_ptr<const Segment> origin{};  // the segment in memory, when the rows are one's
};
// A single checkpoint as write_checkpoints() would store it, buffer by buffer.
struct StreamCheckpoint {
  std::vector<uint32_t> tokens;
  uint32_t draft_position=0;
  bool end=false;
  std::vector<StreamSegment> segments;  // ascending, each used once
  std::vector<StreamBuffer> whole;
  std::shared_ptr<const void> keep{};  // whatever the spans point into
  [[nodiscard]] uint64_t bytes() const;
};

// The same file write_checkpoints() makes for one checkpoint, moving at most staging.size() bytes per copy.
// A failed fill or write leaves no file at `path`.
[[nodiscard]] Status write_checkpoint_stream(const std::string& path, uint64_t identity,
                                             const StreamCheckpoint& entry, std::span<uint8_t> staging);
}
