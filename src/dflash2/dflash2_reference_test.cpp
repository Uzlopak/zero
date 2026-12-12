#include "dflash2/dflash2_reference.hpp"
#include "dflash2/dflash2_test_support.hpp"
#include "core/test_support.hpp"

#include <cmath>
#include <cstdlib>
#include <filesystem>

namespace zero {
namespace {
std::vector<float> taps(const Dflash2Config& c, uint32_t rows, uint64_t seed) {
  return Dflash2Rng(seed).values(size_t(rows) * c.targets.size() * c.hidden, 1.f);
}
Dflash2Reference make(Dflash2Config c) {
  return test_value(Dflash2Reference::create(tiny_dflash2_weights(c)));
}
std::vector<float> block(const Dflash2Config& c, uint32_t rows) { return Dflash2Rng(99).values(size_t(rows) * c.hidden, 1.f); }

void deterministic_and_finite() {
  const auto c = tiny_dflash2_config();
  auto a = make(c), b = make(c);
  test_ok(a.ingest(taps(c, 6, 1), 6, 0));
  test_ok(b.ingest(taps(c, 6, 1), 6, 0));
  const auto x = test_value(a.forward(block(c, 4), 4, 6)), y = test_value(b.forward(block(c, 4), 4, 6));
  test_require(x.size() == 4 * c.hidden && x == y, "same weights and inputs, same hidden rows");
  for (const float v : x) test_require(std::isfinite(v), "finite output");
  const auto g = test_value(a.gates(x, 4));
  test_require(g.size() == 4 * c.rank, "gate size");
}

// With causal attention and a one-row-back convolution, row i never reads a later row: a shorter block has
// the first rows of the longer one, bit for bit. A bidirectional block does not.
void causal_prefix() {
  auto c = tiny_dflash2_config();
  auto ref = make(c);
  test_ok(ref.ingest(taps(c, 5, 2), 5, 0));
  const auto full = test_value(ref.forward(block(c, 4), 4, 5));
  const auto prefix = test_value(ref.forward(block(c, 2), 2, 5));
  for (size_t i = 0; i < 2 * c.hidden; ++i) test_require(full[i] == prefix[i], "prefix row " + std::to_string(i));
  test_require(full[2 * c.hidden] != 0.f || full[2 * c.hidden + 1] != 0.f, "later rows exist");
  c.causal = false;
  auto open = make(c);
  test_ok(open.ingest(taps(c, 5, 2), 5, 0));
  const auto wide = test_value(open.forward(block(c, 4), 4, 5));
  const auto narrow = test_value(open.forward(block(c, 2), 2, 5));
  bool differs = false;
  for (size_t i = 0; i < c.hidden; ++i) differs |= wide[i] != narrow[i];
  test_require(differs, "a bidirectional block reads its later rows");
}

// Window 4: a query at position p reads context positions p-3 and later.
void window() {
  const auto c = tiny_dflash2_config();
  auto base = make(c), old = make(c), recent = make(c);
  auto t = taps(c, 8, 3);
  test_ok(base.ingest(t, 8, 0));
  auto changed = t;
  for (size_t i = 0; i < c.targets.size() * c.hidden; ++i) changed[2 * c.targets.size() * c.hidden + i] += 5.f;  // position 2
  test_ok(old.ingest(changed, 8, 0));
  const auto b = test_value(base.forward(block(c, 2), 2, 8)), o = test_value(old.forward(block(c, 2), 2, 8));
  test_require(b == o, "a position outside the window changes nothing");
  changed = t;
  for (size_t i = 0; i < c.targets.size() * c.hidden; ++i) changed[7 * c.targets.size() * c.hidden + i] += 5.f;  // position 7
  test_ok(recent.ingest(changed, 8, 0));
  test_require(test_value(recent.forward(block(c, 2), 2, 8)) != b, "a position inside the window changes the rows");
}

void ingest_rules() {
  const auto c = tiny_dflash2_config();
  auto ref = make(c);
  test_require(!ref.ingest(taps(c, 2, 4), 2, 1), "a gap before the first position");
  test_ok(ref.ingest(taps(c, 3, 4), 3, 0));
  test_require(ref.positions() == 3, "positions held");
  test_ok(ref.ingest(taps(c, 2, 5), 2, 2));
  test_require(ref.positions() == 4, "re-ingest extends");
  test_require(!ref.ingest(std::vector<float>(3, 0.f), 1, 4), "taps of the wrong size");
  test_require(!ref.forward(block(c, 5), 5, 4), "a block past the configured width");
  test_require(!ref.forward(block(c, 2), 2, 9), "a block that leaves a gap after the context");
}

// The released weights run: finite rows, and the first row of a short block is the first row of the full one.
void released(const std::string& directory) {
  auto model = test_value(Dflash2Model::open(directory));
  auto ref = test_value(Dflash2Reference::create(test_value(model.weights())));
  const auto& c = ref.config();
  test_ok(ref.ingest(taps(c, 3, 8), 3, 0));
  const auto full = test_value(ref.forward(Dflash2Rng(5).values(size_t(c.block) * c.hidden, 1.f), c.block, 3));
  for (const float v : full) test_require(std::isfinite(v), "finite released output");
  const auto first = test_value(ref.forward(Dflash2Rng(5).values(size_t(2) * c.hidden, 1.f), 2, 3));
  for (size_t i = 0; i < 2 * c.hidden; ++i) test_require(full[i] == first[i], "released prefix");
}
}
}
int main() {
  zero::deterministic_and_finite();
  zero::causal_prefix();
  zero::window();
  zero::ingest_rules();
  const char* overridden = std::getenv("ZERO_DFLASH2_DIR");
  const std::string directory = overridden ? overridden : "/home/aras/models/Qwen4-35B-A3B-DFlash2";
  if (std::filesystem::exists(directory + "/model.safetensors")) zero::released(directory);
  else std::cerr << "SKIP released weights: no checkpoint in " << directory << '\n';
}
