#include "mtp_gpu.hpp"
#include "mtp_test_support.hpp"

namespace zero {
namespace {
using namespace mtp_test;

// A whole seven-step rollout against a direct evaluation of the recurrence.
void check_rollout(VkDeviceContext& ctx, uint32_t rank, uint32_t vocab, uint32_t visible) {
  constexpr uint32_t block = 8, anchor = 5;
  const auto context = normal_values(size_t(block) * 3 * rank, 0.5f, 90);
  const auto sparse = normal_values(size_t(3) * rank * 2 * rank, 0.2f, 91);
  const auto bias = normal_values(size_t(3) * rank, 0.3f, 92);
  const auto embedding = normal_values(size_t(vocab) * rank, 0.5f, 93);
  const auto folded = normal_values(size_t(vocab) * rank, 0.3f, 94);
  auto base = normal_values(size_t(block) * vocab, 1.0f, 95);
  // Hidden tokens beyond the visible vocabulary always score higher.
  for (uint32_t row = 0; row < block; ++row)
    for (uint32_t token = visible; token < vocab; ++token) base[size_t(row) * vocab + token] = 500.0f;
  // Step 3 ties two tokens exactly: equal rows of F and equal base logits.
  std::vector<uint16_t> e16, f16;
  for (const float v : embedding) e16.push_back(half_bits(v * INKLING_MTP_WEIGHT_SCALE));
  for (const float v : folded) f16.push_back(half_bits(v));
  const uint32_t low = visible / 3, high = visible - 2;
  std::copy_n(f16.begin() + ptrdiff_t(size_t(low) * rank), rank, f16.begin() + ptrdiff_t(size_t(high) * rank));
  base[size_t(3) * vocab + low] = base[size_t(3) * vocab + high] = 100.0f;

  const auto cb = upload(ctx, context), sb = upload(ctx, sparse), bb = upload(ctx, bias),
             logits = upload(ctx, base);
  const auto eb = upload(ctx, e16), fb = upload(ctx, f16);
  const auto drafts = upload(ctx, std::vector<int32_t>(block, -9));
  const auto params = upload(ctx, std::vector<uint32_t>{10, block, 0, anchor});
  const auto partials = filled(ctx, size_t((visible + 1023) / 1024) * 2);
  std::vector<Buffer> states, latents;
  for (uint32_t step = 0; step < block; ++step) {
    states.push_back(filled(ctx, rank));  // garbage: step 1 must start from zero
    latents.push_back(filled(ctx, rank));
  }
  auto batch = make_batch(ctx, 32);
  for (uint32_t step = 1; step < block; ++step)
    test_ok(mtp_markov(batch, {cb, sb, bb, eb, states[step - 1], states[step], latents[step], drafts,
        logits, fb, params, partials}, {rank, vocab, visible}, step));
  run(batch);

  std::vector<float> state(rank, 0.0f);
  uint32_t previous = anchor;
  for (uint32_t step = 1; step < block; ++step) {
    std::vector<float> raw(size_t(3) * rank), latent(rank);
    for (size_t row = 0; row < raw.size(); ++row) {
      double sum = context[step * size_t(3) * rank + row] + double(bias[row]);
      for (uint32_t i = 0; i < rank; ++i)
        sum += double(sparse[row * 2 * rank + i]) * state[i] +
               double(sparse[row * 2 * rank + rank + i]) * half_value(e16[size_t(previous) * rank + i]) /
                   INKLING_MTP_WEIGHT_SCALE;
      raw[row] = float(sum);
    }
    for (uint32_t r = 0; r < rank; ++r) {
      const float gate = 1.0f / (1.0f + std::exp(-raw[r]));
      state[r] = gate * state[r] + (1.0f - gate) * std::tanh(raw[rank + r]);
      latent[r] = std::tanh(raw[2 * rank + r]);
    }
    uint32_t best = 0;
    double peak = -INFINITY;
    for (uint32_t token = 0; token < visible; ++token) {
      float score = base[size_t(step) * vocab + token];
      for (uint32_t r = 0; r < rank; ++r) score += half_value(f16[size_t(token) * rank + r]) * latent[r];
      if (score > peak) {
        peak = score;
        best = token;
      }
    }
    require_near("state " + std::to_string(step), read(states[step], rank), state, 2e-5f);
    require_near("latent " + std::to_string(step), read(latents[step], rank), latent, 2e-5f);
    test_require(drafts.data<int32_t>()[step - 1] == int32_t(best),
                 "draft step " + std::to_string(step) + " chose " +
                 std::to_string(drafts.data<int32_t>()[step - 1]) + ", expected " + std::to_string(best));
    if (step == 3) test_require(best == low, "the tie fixture must resolve to the lower token");
    previous = best;
  }
  test_require(drafts.data<int32_t>()[block - 1] == -9, "wrote past the drafted tokens");
  auto rejected = make_batch(ctx);
  const MtpMarkovStep step{cb, sb, bb, eb, states[0], states[1], latents[1], drafts, logits, fb, params, partials};
  test_require(!mtp_markov(rejected, step, {rank, vocab, visible}, 0) &&
               !mtp_markov(rejected, step, {rank, vocab, visible}, block) &&
               !mtp_markov(rejected, step, {rank, vocab, vocab + 1}, 1) &&
               !mtp_markov(rejected, step, {rank, vocab * 2, visible}, 1), "invalid Markov step accepted");
}
}

bool run_mtp_markov_tests() {
  auto ctx = test_value(VkDeviceContext::create(false));
  check_rollout(ctx, 16, 3000, 2500);  // three vocabulary chunks, the last partial
  check_rollout(ctx, 256, 1500, 1500); // the released rank
  std::cout << "PASS mtp_markov\n";
  return true;
}
}
