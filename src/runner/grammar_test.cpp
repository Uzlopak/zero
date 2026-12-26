#include "runner/grammar.hpp"
#include "runner/model_sampler.hpp"
#include "serve/grammar.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <bit>
#include <cstring>

using namespace zero;
namespace {
constexpr uint32_t done = UINT32_MAX;
uint32_t advance(const ByteGrammar& program, uint32_t state, const GrammarToken& token) {
  if (!state || token.kind == 2 || token.bytes.empty() && token.kind != 1) return 0;
  if (state == done) return token.kind == 1 ? done : 0;
  if (token.kind == 1) return program.words[4 + state] ? done : 0;
  for (const unsigned char byte : token.bytes) {
    state = program.words[4 + program.words[0] + size_t(state) * 256 + byte];
    if (!state) break;
  }
  return state;
}
}
int main(int argc, char** argv) {
  test_require(argc == 2, "usage: qwen4_grammar_test KERNEL_DIR");
  auto context = test_value(ZeContext::create());
  std::vector<GrammarToken> vocabulary{{"["},{"0"},{"1"},{","},{"]"},{"junk"},{"[0"},{"1]"},
      {"",2},{"<EOS>",1},{"0",2},{std::string(1,char(0xff))}};
  // Cross workgroup boundaries and leave a partial SIMD8 tail. Consecutive
  // metadata records and token bytes must stay independent across lanes.
  while (vocabulary.size() < 129) {
    const size_t i = vocabulary.size();
    vocabulary.push_back({i % 3 == 0 ? "[0,1]" : i % 3 == 1 ? "0]" : std::string(i, 'x'),
        i % 11 == 0 ? 2u : 0u});
  }
  auto grammar = test_value(Qwen4ZeGrammar::create(*context, argv[1], vocabulary));
  const auto program = test_value(serve::compile_grammar(R"({"type":"array","items":{"enum":[0,1]},"minItems":1,"maxItems":2})"));
  const auto upload = [&](const auto& values, ZeMemory memory = ZeMemory::device) {
    auto buffer = test_value(ZeBuffer::create(*context, values.size() * sizeof(values[0]), memory));
    test_ok(context->copy(buffer.mapped(), values.data(), buffer.size())); return buffer;
  };
  const auto read = [&](const ZeBuffer& buffer) {
    std::vector<uint32_t> words(buffer.size() / 4);
    test_ok(context->copy(words.data(), buffer.mapped(), buffer.size())); return words;
  };
  const auto vocab = uint32_t(vocabulary.size());
  for (const bool sampling : {false,true}) for (const uint32_t rows : {1u,4u,8u}) {
    test_ok(grammar->configure(&program));
    std::vector<uint32_t> proposals(rows, 5); proposals[0] = 9;
    if (rows > 1) proposals[1] = 0;
    if (rows > 2) proposals[2] = 1;
    auto ids = upload(proposals);
    auto logits = upload(std::vector<float>(rows * vocab, 0.f));
    auto partials = upload(std::vector<uint32_t>(rows * 2));
    auto picks = upload(std::vector<uint32_t>(rows * 16));
    auto masses = upload(std::vector<float>(rows * kSampleBins));
    auto sampled = upload(std::vector<uint32_t>(rows * 4));
    auto params = upload(std::vector<SampleParams>(rows, test_value(sample_params(0.7,0.9,0.5))));
    auto gate = test_value(ZeGate::create(*context));
    auto batch = test_value(ZeBatch::create(*context,24));
    test_ok(grammar->record(batch,{logits,partials,picks,masses,params,sampled,ids},rows,gate));
    test_ok(batch.prepare());
    if (sampling) test_ok(gate.open()); else test_ok(gate.close());
    if (rows==1) {
      test_require(!grammar->force(vocab),"reject forced ID outside vocabulary");
      test_ok(grammar->force(0));
      test_ok(batch.run());
      const auto restricted=read(logits);
      test_require(restricted[0]==0 && restricted[6]==0xff800000u,"force one valid token over another legal prefix");
      test_ok(grammar->force({}));
      test_ok(grammar->configure(&program));
    }
    uint32_t state = program.words[1];
    const std::vector<uint32_t> scalar_path{6,3,7,9,9};
    for (uint32_t step = 0; step < (rows == 1 ? scalar_path.size() : 1); ++step) {
      std::vector<float> scores(rows * vocab, -10.f);
      for (uint32_t row = 0; row < rows; ++row) {
        const uint32_t best = rows == 1 ? scalar_path[step] : row == 0 ? 0 : row == 1 ? 2 : 4;
        scores[row * vocab + best] = 100.f;
      }
      test_ok(context->copy(logits.mapped(), scores.data(), logits.size()));
      test_ok(batch.run());
      const auto masked = read(logits), chosen = read(sampling ? sampled : picks);
      uint32_t prefix = state;
      for (uint32_t row = 0; row < rows; ++row) {
        if (row) prefix = advance(program,prefix,vocabulary[proposals[row]]);
        for (uint32_t token = 0; token < vocab; ++token) {
          const uint32_t expected = advance(program,prefix,vocabulary[token]) ? std::bit_cast<uint32_t>(scores[row*vocab+token]) : 0xff800000u;
          if (masked[row*vocab+token] != expected)
            std::cerr << "mask mismatch rows=" << rows << " step=" << step << " row=" << row << " token=" << token
                      << " bytes=" << vocabulary[token].bytes << " expected=" << expected << " got=" << masked[row*vocab+token] << '\n';
          test_require(masked[row*vocab+token] == expected, "GPU grammar mask differs from independent byte transitions");
        }
      }
      const uint32_t stride = sampling ? 4 : 16;
      uint32_t accepted = 0;
      while (accepted + 1 < rows && int32_t(chosen[accepted*stride]) >= 0 && chosen[accepted*stride] == proposals[accepted+1]) {
        state = advance(program,state,vocabulary[proposals[++accepted]]);
      }
      const int32_t pick = int32_t(chosen[accepted*stride]);
      test_require(read(picks)[9] == accepted, "GPU acceptance metadata differs from the accepted draft prefix");
      test_require(pick >= 0 && uint32_t(pick) < vocab, "a reachable verify row must have a valid selection");
      state = advance(program,state,vocabulary[uint32_t(pick)]);
      test_require(state && read(grammar->state_buffer())[0] == state, "GPU grammar committed rejected drafts or the wrong selection");
      if (rows == 1) test_require(uint32_t(pick) == scalar_path[step], "constrained scalar selection differs");
      if (rows > 1) test_require(accepted == 1 && uint32_t(pick) == 2, "verify must stop before an invalid proposed prefix");
    }
  }
}
