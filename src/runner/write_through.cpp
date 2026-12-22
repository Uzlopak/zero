#include "runner/write_through.hpp"

#include <algorithm>

namespace zero {
namespace {
bool begins(std::span<const uint32_t> prefix, std::span<const uint32_t> whole) {
  return prefix.size()<=whole.size() && std::ranges::equal(prefix,whole.first(prefix.size()));
}
}

WriteThrough::Choice WriteThrough::choose(std::span<const std::shared_ptr<const Checkpoint>> entries,
                                          std::span<const uint32_t> sequence) const {
  Choice out;
  for (const auto& entry:entries)
    if (begins(entry->tokens,sequence) && (!out.entry || entry->tokens.size()>out.entry->tokens.size())) out.entry=entry;
  if (!out.entry) return out;
  const auto& tokens=out.entry->tokens;
  if (!last_.empty() && begins(last_,tokens) && tokens.size()-last_.size()<every) return {};
  if (!before_.empty() && before_.size()<tokens.size() && begins(before_,tokens)) out.replaces=before_;
  return out;
}

void WriteThrough::wrote(const std::vector<uint32_t>& tokens) {
  before_=std::move(last_);
  last_=tokens;
}
}
