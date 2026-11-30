#pragma once

#include <cstdint>
#include <span>
#include <unordered_map>
#include <vector>

namespace zero {
struct AliasUse {
  uint32_t buffer;
  bool writes;
};

// Plans memory sharing between buffers that live inside one submission.
// `dispatches` lists each dispatch's buffer uses in registration order and
// `candidates` the byte size of every shareable buffer. A candidate must be
// written by the first dispatch that uses it; it may then take the memory of an
// earlier candidate whose users all come before that dispatch, both in
// registration order and in dependency depth (the order KernelBatch runs work
// in), so sharing adds no serialization. The result maps every shareable
// candidate to the candidate whose memory it uses, itself if it keeps its own.
std::unordered_map<uint32_t, uint32_t> plan_aliases(
    std::span<const std::vector<AliasUse>> dispatches,
    const std::unordered_map<uint32_t, uint64_t>& candidates);

bool run_kernel_alias_tests();
}
