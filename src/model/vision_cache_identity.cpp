#include "model/vision_cache_identity.hpp"
#include <algorithm>
#include <cmath>
#include <limits>

namespace zero {
namespace {
std::unexpected<Error> invalid(std::string message) {
  return failure(std::move(message), ErrorCode::validation);
}

[[nodiscard]] Status validate_layout(const VisionCacheScope& scope, const VisionPrompt& prompt) {
  const auto [start, pad, end] = scope.markers;
  if (start < 0 || pad < 0 || end < 0 || start == pad || start == end || pad == end ||
      uint32_t(pad) != scope.ple_image_id || !scope.hidden_size)
    return invalid("incompatible visual scope or PLE image marker");

  const auto& [spans, images] = prompt.identity;
  if (images.empty() || spans.size() != images.size() ||
      std::ranges::any_of(images, [](const auto& image) { return image.empty(); }))
    return invalid("visual prompt is missing compressed image bytes or spans");

  const auto& tokens = prompt.tokens;
  const auto& positions = prompt.positions;
  if (tokens.empty() || tokens.size() >= scope.context || positions.size() != scope.context)
    return invalid("visual prompt does not fit its context and position map");

  size_t at = 0;
  uint32_t next = 0, row = 0;
  const auto check_text = [&](size_t until) -> Status {
    for (; at < until; ++at, ++next) {
      if ((at < tokens.size() && (tokens[at] < 0 || tokens[at] == pad)) ||
          positions[at] != VisionPosition{next, next, next, 0})
        return invalid("invalid text or continuation position in visual prompt");
    }
    return {};
  };
  for (const auto& span : spans) {
    const auto [first, width, height] = span;
    const auto cells = uint64_t(width) * height;
    if (!cells || !first || first < at || first >= tokens.size() || cells >= tokens.size() - first ||
        tokens[first - 1] != start || tokens[first + static_cast<size_t>(cells)] != end)
      return invalid("invalid image grid span or template markers");

    ZERO_CHECK(check_text(first));
    // vision_prompt numbers patch rows globally in y-major order while text
    // positions advance by the longer grid axis after each image.
    for (uint32_t y = 0; y < height; ++y) {
      for (uint32_t x = 0; x < width; ++x, ++at) {
        if (tokens[at] != pad || positions[at] != VisionPosition{next, next + y, next + x, ++row})
          return invalid("image token or position does not match the grid span");
      }
    }
    next += std::max(width, height);
  }
  ZERO_CHECK(check_text(positions.size()));

  const auto& embeddings = prompt.embeddings;
  if (embeddings.size() / scope.hidden_size != row || embeddings.size() % scope.hidden_size ||
      !std::ranges::all_of(embeddings, [](float value) { return std::isfinite(value); }))
    return invalid("visual prompt has missing, partial or nonfinite embedding rows");
  return {};
}

template <class Element>
[[nodiscard]] Status charge(const std::vector<Element>& buffer, size_t& bytes) {
  if (buffer.capacity() > (std::numeric_limits<size_t>::max() - bytes) / sizeof(Element))
    return invalid("visual prompt retained storage overflows");
  bytes += buffer.capacity() * sizeof(Element);
  return {};
}

[[nodiscard]] Result<size_t> retained_bytes(const VisionPrompt& prompt) {
  size_t bytes = 0;
  ZERO_CHECK(charge(prompt.tokens, bytes));
  ZERO_CHECK(charge(prompt.positions, bytes));
  ZERO_CHECK(charge(prompt.embeddings, bytes));
  ZERO_CHECK(charge(prompt.identity.spans, bytes));
  ZERO_CHECK(charge(prompt.identity.images, bytes));
  for (const auto& image : prompt.identity.images) ZERO_CHECK(charge(image, bytes));
  return bytes;
}
}

Result<VisionCacheEntry> VisionCacheEntry::create(std::shared_ptr<const VisionCacheScope> scope, VisionPrompt&& prompt) {
  if (!scope) return invalid("missing visual projector configuration");
  ZERO_CHECK(validate_layout(*scope, prompt));
  ZERO_ASSIGN(bytes, retained_bytes(prompt));
  return VisionCacheEntry(std::move(scope), {std::make_shared<const VisionPrompt>(std::move(prompt)), bytes});
}

std::optional<VisionCacheLease> VisionCacheEntry::acquire(const VisionCacheScope* scope, const VisionPrompt* key) const {
  if (!key || !lease_.prompt || scope != scope_.get()) return {};
  const auto& saved = *lease_.prompt;
  if (key != &saved &&
      (key->tokens != saved.tokens || key->positions != saved.positions || key->identity != saved.identity)) return {};
  return lease_;
}
}
