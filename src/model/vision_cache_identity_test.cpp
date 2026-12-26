#include "model/vision_cache_identity.hpp"
#include "core/test_support.hpp"
#include <array>
#include <limits>

namespace {
using namespace zero;
constexpr VisionTokens kMarkers{90, 91, 92};
constexpr uint32_t kHidden = 2, kContext = 25;
constexpr std::array<int32_t, 13> kRendered{42, 90, 91, 92, 53, 90, 91, 92, 64, 90, 91, 92, 75};
constexpr std::array<VisionGrid, 3> kGrids{{{2, 1}, {1, 2}, {2, 1}}};

auto scope() {
  return std::make_shared<const VisionCacheScope>(kMarkers,91u,kHidden,kContext);
}

std::vector<ImageBytes> images() { return {{10,11},{21,22},{10,11}}; }

VisionPrompt fixture(std::span<const VisionGrid> grids = kGrids) {
  auto prompt = test_value(vision_prompt(kRendered, kMarkers, grids, kContext));
  prompt.embeddings = {0, 1, 2, 3, 10, 11, 12, 13, 0, 1, 2, 3};
  return prompt;
}

void check_identity() {
  const auto current = scope();
  auto prompt = fixture();
  const auto entry = test_value(VisionCacheEntry::create(current, std::move(prompt),images()));
  const auto key=[&](std::vector<ImageBytes> data=images(),std::span<const VisionGrid> grids=kGrids) {
    auto plan=fixture(grids);
    plan.identity.scope=current;
    plan.identity.images=std::make_shared<const VisionKeys>(vision_keys(std::move(data)));
    return plan;
  };
  auto query = key();
  query.embeddings.clear();
  test_require(entry.acquire(current.get(), &query).has_value(), "prepared key matches without an encoded payload");

  query=key({{21,22},{10,11},{10,11}});
  test_require(!entry.acquire(current.get(), &query), "image order is part of the key");
  query=key({{10,11},{21,22},{10,10}});
  test_require(!entry.acquire(current.get(), &query), "altered same-size image bytes miss");
  query=key({{10,11},{21,22}});
  test_require(!entry.acquire(current.get(), &query), "duplicate occurrences are part of the key");

  constexpr std::array<VisionGrid, 3> other_grids{{{1, 2}, {1, 2}, {1, 2}}};
  query = key(images(),other_grids);
  test_require(!entry.acquire(current.get(), &query), "same-area transposed grids miss");
  query = key();
  query.positions[2].time += 1;
  test_require(!entry.acquire(current.get(), &query), "changed image position misses");
  query = key();
  query.positions.back().width += 1;
  test_require(!entry.acquire(current.get(), &query), "changed continuation position misses");
  query = key();
  ++query.tokens.back();
  test_require(!entry.acquire(current.get(), &query), "same images with different rendered tokens miss");

  query = key();
  const auto different_projector = scope();
  test_require(!entry.acquire(different_projector.get(), &query), "a different projector/config scope misses");
  test_require(!entry.acquire(nullptr, &query), "missing visual scope cannot reuse image state");
  test_require(!entry.acquire(current.get(), nullptr), "text-only request bypasses visual lookup");
  query.identity = {};
  test_require(!entry.acquire(current.get(), &query), "matching token IDs alone cannot reuse visual state");
}

void check_invalid() {
  const auto current = scope();
  auto reject = [&](VisionPrompt invalid,std::vector<ImageBytes> data=images()) {
    const auto* payload = invalid.embeddings.data();
    const auto result = VisionCacheEntry::create(current, std::move(invalid),std::move(data));
    test_require(!result && result.error().code == ErrorCode::validation && invalid.embeddings.data() == payload,
                 "invalid visual prompt fails before transferring backing buffers");
  };
  reject(fixture(),{{10,11},{21,22}});
  reject(fixture(),{{10,11},{},{10,11}});
  auto prompt = fixture();
  prompt.identity.spans[0].width = 0;
  reject(std::move(prompt));
  prompt = fixture();
  prompt.identity.spans[1].start = prompt.identity.spans[0].start + 1;
  reject(std::move(prompt));
  prompt = fixture();
  prompt.positions[3].row = 0;
  reject(std::move(prompt));
  prompt = fixture();
  prompt.positions.pop_back();
  reject(std::move(prompt));
  prompt = fixture();
  prompt.tokens[prompt.identity.spans[0].start] = 45;
  reject(std::move(prompt));
  prompt = fixture();
  prompt.embeddings.clear();
  reject(std::move(prompt));
  prompt = fixture();
  prompt.embeddings.pop_back();
  reject(std::move(prompt));
  prompt = fixture();
  prompt.embeddings.back() = std::numeric_limits<float>::quiet_NaN();
  reject(std::move(prompt));
  prompt = fixture();
  test_require(!VisionCacheEntry::create({}, std::move(prompt),images()), "missing projector/configuration scope");
  // A refusal takes neither the prompt's buffers nor the images.
  auto data=images();
  auto refused=fixture();
  refused.positions.pop_back();
  test_require(!VisionCacheEntry::create(current, std::move(refused),std::move(data)) && data==images(),
               "a refused prompt lost its images");

  const auto bad_ple = std::make_shared<const VisionCacheScope>(kMarkers,123u,kHidden,kContext);
  test_require(!VisionCacheEntry::create(bad_ple, std::move(prompt),images()), "PLE token must match the image pad ID");
  test_require(!current->retained,"failed preparations retain no bytes");
}

void check_leases() {
  const auto current = scope();
  auto query = fixture();
  query.identity.scope=current;
  query.identity.images=std::make_shared<const VisionKeys>(vision_keys(images()));
  for (const bool submit : {false, true}) {
    auto prompt = fixture();
    prompt.embeddings.reserve(64);
    const auto* rows = prompt.embeddings.data();
    auto data=images();
    const auto* bytes = data.front().data();
    const auto reserved_rows = prompt.embeddings.capacity() * sizeof(float);
    std::optional entry(test_value(VisionCacheEntry::create(current, std::move(prompt),std::move(data))));
    auto queued = entry->acquire(current.get(), &query);
    test_require(queued && queued->prompt->embeddings.data() == rows &&
                 queued->prompt->identity.images->front()->data() == bytes, "lease retains buffers without copying");
    test_require(current->retained==queued->retained_bytes,"one charge for multiple owners");
    test_require(queued->retained_bytes >= reserved_rows + sizeof(VisionPosition) * kContext,
                 "lease reports retained buffer capacity");
    const std::weak_ptr<const VisionPrompt> ownership = queued->prompt;

    entry.reset();
    test_require(!ownership.expired() && queued->prompt->embeddings.back() == 3,
                 "queued rows and identity survive entry eviction");
    auto submitted = submit ? std::exchange(queued, std::nullopt) : std::nullopt;
    queued.reset();
    test_require(ownership.expired() == !submit, "cancellation releases only the queued ownership");
    if (submitted) test_require(submitted->prompt->embeddings.data() == rows, "submitted work retains the same rows until completion");
    submitted.reset();
    test_require(ownership.expired() && !current->retained, "completion releases the last submitted ownership");
  }
}
}

int main() {
  check_identity();
  check_invalid();
  check_leases();
}
