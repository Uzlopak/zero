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
  std::vector<uint16_t> e16;
  for (const float v : embedding) e16.push_back(bf16_bits(v));
  // Script previous predictions independently of the recurrence. Head scores,
  // greedy ties and the complete seven-step feedback are tested separately.
  std::vector<int32_t> predictions(block, -9);
  for (uint32_t i = 0; i + 1 < block; ++i) predictions[i] = int32_t((anchor + (i + 1) * 13) % visible);
  const auto cb = upload(ctx, context), sb = upload(ctx, sparse), bb = upload(ctx, bias);
  const auto eb = upload(ctx, e16);
  const auto drafts = upload(ctx, predictions);
  const auto params = upload(ctx, std::vector<uint32_t>{10, block, 0, anchor});
  std::vector<Buffer> states, latents;
  for (uint32_t step = 0; step < block; ++step) {
    states.push_back(filled(ctx, rank));  // garbage: step 1 must start from zero
    latents.push_back(filled(ctx, rank));
  }
  auto batch = make_batch(ctx, 32);
  for (uint32_t step = 1; step < block; ++step)
    test_ok(mtp_markov_state(batch, {cb, sb, bb, eb, states[step - 1], states[step], latents[step], drafts,
        params}, {rank, vocab, visible}, step));
  run(batch);

  std::vector<float> state(rank, 0.0f);
  uint32_t previous = anchor;
  for (uint32_t step = 1; step < block; ++step) {
    std::vector<float> raw(size_t(3) * rank), latent(rank);
    for (size_t row = 0; row < raw.size(); ++row) {
      double sum = context[step * size_t(3) * rank + row] + double(bias[row]);
      for (uint32_t i = 0; i < rank; ++i)
        sum += double(sparse[row * 2 * rank + i]) * state[i] +
               double(sparse[row * 2 * rank + rank + i]) * bf16_value(e16[size_t(previous) * rank + i]);
      raw[row] = float(sum);
    }
    for (uint32_t r = 0; r < rank; ++r) {
      const float gate = 1.0f / (1.0f + std::exp(-raw[r]));
      state[r] = gate * state[r] + (1.0f - gate) * std::tanh(raw[rank + r]);
      latent[r] = std::tanh(raw[2 * rank + r]);
    }
    require_near("state " + std::to_string(step), read(states[step], rank), state, 2e-5f);
    require_near("latent " + std::to_string(step), read(latents[step], rank), latent, 2e-5f);
    test_require(drafts.data<int32_t>()[step - 1] == predictions[step - 1], "recurrence changed predictions");
    previous = uint32_t(predictions[step - 1]);
  }
  test_require(drafts.data<int32_t>()[block - 1] == -9, "wrote past the drafted tokens");
  auto rejected = make_batch(ctx);
  const MtpMarkovState step{cb, sb, bb, eb, states[0], states[1], latents[1], drafts, params};
  test_require(!mtp_markov_state(rejected, step, {rank, vocab, visible}, 0) &&
               !mtp_markov_state(rejected, step, {rank, vocab, visible}, block) &&
               !mtp_markov_state(rejected, step, {rank, vocab, vocab + 1}, 1) &&
               !mtp_markov_state(rejected, step, {rank, vocab * 2, visible}, 1), "invalid Markov step accepted");
}
}

bool run_mtp_markov_tests() {
  auto ctx = test_value(VkDeviceContext::create(false));
  check_rollout(ctx, 16, 3000, 2500);  // vocabulary exceeds the visible token range
  check_rollout(ctx, 256, 1500, 1500); // the released rank
  std::cout << "PASS mtp_markov\n";
  return true;
}
}
