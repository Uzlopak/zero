#pragma once
#include <cstddef>

namespace zero {
// Hints for RAM membership only. Disk and named snapshots keep their existing format.
struct CheckpointRetention {
  bool fork=false, optional=false;
  // Where the conversation starts (after the system prompt and tools): reused by later conversations, kept longest.
  bool anchor=false;
  size_t interval=0, cap=0;
};
}
