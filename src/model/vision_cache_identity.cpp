#include "model/vision_cache_identity.hpp"
#include "model/projector.hpp"
#include "ze/buffer.hpp"
#include <algorithm>
#include <cmath>
#include <limits>
#include <string>

namespace zero {
namespace {
std::unexpected<Error> invalid(std::string message) {
  return failure(std::move(message), ErrorCode::validation);
}

[[nodiscard]] Status validate_layout(const VisionCacheScope& scope, const VisionPrompt& prompt,
                                     size_t images, bool empty_image) {
  const auto [start, pad, end] = scope.markers;
  if (start < 0 || pad < 0 || end < 0 || start == pad || start == end || pad == end ||
      uint32_t(pad) != scope.ple_image_id || !scope.hidden_size)
    return invalid("incompatible visual scope or PLE image marker");

  const auto& spans=prompt.identity.spans;
  if (prompt.identity.scope || prompt.identity.images || !images || images>max_images || spans.size() != images ||
      empty_image)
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

  if (prompt.device) {
    if (!prompt.embeddings.empty() || !prompt.device->context || scope.hidden_size!=vision_device_width ||
        prompt.device->buffers.size()!=spans.size())
      return invalid("missing or invalid device image ranges");
    for (size_t i=0;i<spans.size();++i) {
      const auto& buffer=prompt.device->buffers[i];
      const uint64_t cells=uint64_t(spans[i].width)*spans[i].height;
      if (!buffer || buffer->size()!=cells*vision_device_width*sizeof(float))
        return invalid("a device image buffer does not match its grid");
    }
    return {};
  }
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

// The session can retain the compressed key after the last upload. Separate
// owners let the prompt's much larger row and position buffers go immediately.
template<class T>
std::shared_ptr<const T> retain(const std::shared_ptr<const VisionCacheScope>& scope,size_t bytes,T&& value) {
  struct Owner {
    std::shared_ptr<const VisionCacheScope> scope;
    size_t bytes;
    T value;
    ~Owner() { scope->retained.fetch_sub(bytes,std::memory_order_relaxed); }
  };
  auto owner=std::make_shared<Owner>(scope,bytes,std::move(value));
  scope->retained.fetch_add(bytes,std::memory_order_relaxed);
  return {owner,&owner->value};
}
}

Result<VisionCacheEntry> VisionCacheEntry::create(std::shared_ptr<const VisionCacheScope> scope, VisionPrompt&& prompt,
                                                   std::vector<ImageBytes>&& images) {
  if (!scope) return invalid("missing visual projector configuration");
  ZERO_CHECK(validate_layout(*scope,prompt,images.size(),
      std::ranges::any_of(images,[](const auto& image) { return image.empty(); })));
  return retain_valid(std::move(scope),std::move(prompt),vision_keys(std::move(images)));
}

Result<VisionCacheEntry> VisionCacheEntry::create_shared(std::shared_ptr<const VisionCacheScope> scope,
                                                         VisionPrompt&& prompt,VisionKeys images) {
  if (!scope) return invalid("missing visual projector configuration");
  ZERO_CHECK(validate_layout(*scope,prompt,images.size(),
      std::ranges::any_of(images,[](const auto& image) { return !image || image->empty(); })));
  return retain_valid(std::move(scope),std::move(prompt),std::move(images));
}

Result<VisionCacheEntry> VisionCacheEntry::retain_valid(std::shared_ptr<const VisionCacheScope> scope,
                                                        VisionPrompt&& prompt,VisionKeys images) {
  size_t bytes=0;
  ZERO_CHECK(charge(images,bytes));
  for (auto i=images.begin();i!=images.end();++i)
    if (std::find(images.begin(),i,*i)==i) ZERO_CHECK(charge(**i,bytes));
  const auto key_bytes=bytes;
  ZERO_CHECK(charge(prompt.tokens,bytes));
  ZERO_CHECK(charge(prompt.positions,bytes));
  ZERO_CHECK(charge(prompt.embeddings,bytes));
  // The projection cache charges shared device allocations through their last lease.
  if (prompt.device) ZERO_CHECK(charge(prompt.device->buffers,bytes));
  ZERO_CHECK(charge(prompt.identity.spans,bytes));
  prompt.identity.scope=scope;
  prompt.identity.images=retain(scope,key_bytes,std::move(images));
  auto held=retain(scope,bytes-key_bytes,std::move(prompt));
  return VisionCacheEntry(std::move(scope), {std::move(held),bytes});
}

std::optional<VisionCacheLease> VisionCacheEntry::acquire(const VisionCacheScope* scope, const VisionPrompt* key) const {
  if (!key || !lease_.prompt || scope != scope_.get()) return {};
  const auto& saved = *lease_.prompt;
  if (key != &saved &&
      (key->tokens != saved.tokens || key->positions != saved.positions || key->identity != saved.identity)) return {};
  return lease_;
}
}
