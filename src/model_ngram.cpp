#include "model_ngram.hpp"

#include <algorithm>

namespace zero {

size_t NgramDraft::KeyHash::operator()(const Key& key) const noexcept {
  uint64_t hash = 14695981039346656037ull;
  for (uint32_t token : key) hash = (hash ^ token) * 1099511628211ull;
  return static_cast<size_t>(hash ^ (hash >> 32));
}

NgramDraft::Key NgramDraft::key_ending_at(size_t end, size_t length) const {
  Key key{};
  std::copy_n(history_.data() + (end - length), length, key.begin());
  return key;
}

void NgramDraft::append(uint32_t token) {
  const size_t continuation = history_.size();
  std::array<Index::iterator, kMaxSuffix - kMinSuffix + 1> entries{};
  size_t count = 0;
  // Stage entries before growing history. Zero marks a new entry during the
  // update because a known continuation follows at least two tokens.
  try {
    const size_t longest = std::min(kMaxSuffix, continuation);
    for (size_t length = kMinSuffix; length <= longest; ++length) {
      entries[count] = continuations_[count].try_emplace(key_ending_at(continuation, length), 0).first;
      ++count;
    }
    history_.push_back(token);
  } catch (...) {
    for (size_t i = 0; i < count; ++i)
      if (entries[i]->second == 0) continuations_[i].erase(entries[i]);
    throw;
  }
  // Publish only suffixes that now have a known continuation. A later
  // occurrence of the same key supersedes the previous one.
  for (size_t i = 0; i < count; ++i) entries[i]->second = continuation;
}

void NgramDraft::append(std::span<const uint32_t> tokens) {
  // Small spans can be proposals borrowed from this history. Preserve them
  // while appending, since growing history may invalidate their storage.
  std::array<uint32_t, kMaxProposal> local;
  if (tokens.size() <= local.size()) {
    std::ranges::copy(tokens, local.begin());
    tokens = std::span(local).first(tokens.size());
  }
  if (history_.empty()) history_.reserve(tokens.size());
  for (uint32_t token : tokens) append(token);
}

std::span<const uint32_t> NgramDraft::propose(size_t max_tokens) const {
  const size_t end = history_.size();
  if (max_tokens == 0 || end <= kMinSuffix) return {};
  const size_t max_count = std::min(max_tokens, kMaxProposal);
  for (size_t length = std::min(kMaxSuffix, end - 1); length >= kMinSuffix; --length) {
    const auto& index = continuations_[length - kMinSuffix];
    const auto found = index.find(key_ending_at(end, length));
    if (found != index.end()) {
      const size_t first = found->second;
      return std::span(history_).subspan(first, std::min(max_count, end - first));
    }
  }
  return {};
}

} // namespace zero
