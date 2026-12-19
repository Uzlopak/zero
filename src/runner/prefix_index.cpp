#include "runner/prefix_index.hpp"
#include <algorithm>

namespace zero {
namespace {
bool complete(const Checkpoint& entry) {
  size_t covered = 0;
  for (const auto& segment : entry.segments) {
    if (!segment || segment->rows.empty() || segment->from > covered ||
        segment->to <= covered || segment->to > entry.tokens.size())
      return false;
    covered = segment->to;
  }
  return covered && covered == entry.tokens.size();
}
}

CheckpointPrefixIndex::Entry CheckpointPrefixIndex::Node::representative() const {
  if (auto entry = backing.lock()) return entry;
  for (const auto& member : members) {
    if (auto entry = member.lock()) return entry;
  }
  // A descendant can supply the same edge span when its original owner expires.
  for (const auto& child : children) {
    if (auto entry = child.representative()) return entry;
  }
  return {};
}

Status CheckpointPrefixIndex::add(const Entry& entry) {
  if (!entry || !complete(*entry)) return failure("prefix index needs a complete checkpoint");

  const std::span<const uint32_t> tokens = entry->tokens;
  auto* node = &root_;
  while (node->end < tokens.size()) {
    const auto first = tokens[node->end];
    auto child = std::ranges::lower_bound(node->children, first, {}, &Node::first);
    if (child == node->children.end() || child->first != first) {
      node->children.insert(child, Node{.first = first, .end = tokens.size(), .backing = entry, .members = {entry}});
      return {};
    }

    const auto existing = child->representative();
    if (!existing) {
      *child = Node{.first = first, .end = tokens.size(), .backing = entry, .members = {entry}};
      return {};
    }
    const auto label = std::span(existing->tokens).subspan(node->end, child->end - node->end);
    const auto mismatch = std::ranges::mismatch(label, tokens.subspan(node->end));
    if (mismatch.in1 != label.end()) {
      const auto split = node->end + static_cast<size_t>(mismatch.in1 - label.begin());
      auto tail = std::move(*child);
      tail.first = existing->tokens[split];
      *child = Node{.first = first, .end = split, .backing = entry};
      child->children.push_back(std::move(tail));
    }
    node = &*child;
  }
  std::erase_if(node->members, [](const auto& weak) { return weak.expired(); });
  if (!std::ranges::any_of(node->members, [&](const auto& weak) { return weak.lock() == entry; }))
    node->members.push_back(entry);
  return {};
}

CheckpointPrefixIndex::Entry CheckpointPrefixIndex::find(std::span<const uint32_t> input, size_t usable_limit) const {
  if (input.empty()) return {};
  const auto limit = std::min(usable_limit, input.size() - 1);
  Entry best;
  const auto* node = &root_;
  while (node->end < limit) {
    const auto first = input[node->end];
    const auto child = std::ranges::lower_bound(node->children, first, {}, &Node::first);
    if (child == node->children.end() || child->first != first || child->end > limit) break;

    const auto entry = child->representative();
    if (!entry) break;
    const auto width = child->end - node->end;
    if (!std::ranges::equal(std::span(entry->tokens).subspan(node->end, width), input.subspan(node->end, width)))
      break;
    for (const auto& member : child->members) {
      if (auto exact = member.lock()) {
        best = std::move(exact);
        break;
      }
    }
    node = &*child;
  }
  return best;
}

bool CheckpointPrefixIndex::Node::compact() {
  if (!end) return false;
  if (members.empty()) {
    if (children.empty()) return true;
    if (children.size() == 1) {
      auto child = std::move(children.front());
      child.first = first;
      *this = std::move(child);
    }
  }
  backing.reset();
  backing = representative();
  return false;
}

bool CheckpointPrefixIndex::Node::erase(const Entry& entry) {
  if (end == entry->tokens.size()) {
    std::erase_if(members, [&](const auto& weak) { return weak.lock() == entry; });
  } else if (end < entry->tokens.size()) {
    const auto key = entry->tokens[end];
    const auto child = std::ranges::lower_bound(children, key, {}, &Node::first);
    if (child != children.end() && child->first == key && child->erase(entry)) children.erase(child);
  }
  std::erase_if(members, [](const auto& weak) { return weak.expired(); });
  return compact();
}

bool CheckpointPrefixIndex::Node::prune() {
  auto kept = children.begin();
  for (auto child = children.begin(); child != children.end(); ++child) {
    if (child->prune()) continue;
    if (kept != child) *kept = std::move(*child);
    ++kept;
  }
  children.erase(kept, children.end());
  std::erase_if(members, [](const auto& weak) { return weak.expired(); });
  return compact();
}

void CheckpointPrefixIndex::erase(const Entry& entry) {
  if (entry) root_.erase(entry);
}

void CheckpointPrefixIndex::prune() {
  root_.prune();
}
}
