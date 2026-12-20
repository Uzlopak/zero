// Diagnostic capture: profiling and host readbacks are excluded from throughput claims.
#include "bench/prefill_overlap.hpp"
#include "core/file_read.hpp"
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"
#include <algorithm>
#include <fstream>
#include <format>
#include <iostream>
#include <numeric>
#include <vector>

namespace {
using namespace zero;
constexpr uint32_t full_chunk = Qwen4Ze::prefill_piece;
struct Layer {
  std::vector<uint32_t> previous;
  uint32_t position = 0;
  PrefillOverlap qsa;
};

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 5) return failure("usage: prefill_overlap_bench MODEL.gguf ENGRAM KERNEL_DIR PROMPT.txt");
  ZERO_ASSIGN(file, GgufFile::open(argv[1]));
  ZERO_ASSIGN(config, Qwen4Config::create(file));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(file));
  std::ifstream input(argv[4], std::ios::binary);
  if (!input) return failure("cannot open prompt", ErrorCode::io);
  ZERO_ASSIGN(text, read_text(input, argv[4]));
  ZERO_ASSIGN(encoded, tokenizer.encode(text));
  if (encoded.size() < 8 || encoded.size() > config.context || encoded.size() > UINT32_MAX)
    return failure("prompt must contain at least 8 tokens and fit model context");
  if (!config.pool || config.indexer_top_k % config.pool) return failure("invalid QSA shape");
  const uint32_t blocks = config.indexer_top_k / config.pool;
  std::vector<uint32_t> tokens;
  tokens.reserve(encoded.size());
  for (const auto id : encoded) {
    if (id < 0) return failure("invalid prompt token", ErrorCode::validation);
    tokens.push_back(uint32_t(id));
  }
  ZERO_ASSIGN(engram, Qwen4Engram::open(argv[2], config));
  Qwen4ZeOptions options;
  options.positions = uint32_t(tokens.size());
  options.nvfp4_kv = true;
  options.max_expert_cache = 0;
  options.model_path = argv[1];
  ZERO_ASSIGN(gpu, Qwen4Ze::create(file, engram, argv[3], options));
  const uint64_t expected_experts = uint64_t(config.layers) * config.experts;
  const auto metrics = gpu->expert_load_metrics();
  if (!metrics || metrics->cache_loads) return failure("missing resident expert metrics");
  const uint64_t loaded = metrics->loaded;
  if (!gpu->expert_cache_file().empty() || gpu->expert_cache_bytes() || loaded != expected_experts ||
      gpu->expert_activity())
    return failure("expected all experts resident without activity capture", ErrorCode::validation);
  std::vector<Layer> layers(config.layers);
  std::cerr << std::format("diagnostic profile: tokens={} layers={} experts={} used={} resident={}/{} "
                           "expert_cache_slots=0 expert_cache_file=null KV=NVFP4\n",
                           tokens.size(), config.layers, config.experts, config.experts_used, loaded, expected_experts);
  std::cout << "expert,position,layer,previous_active,current_active,intersection,union,joint_tile,"
               "joint_before,joint_merged,down_before,down_merged\n";
  gpu->observe_prefill([&](uint32_t position, uint32_t layer, uint32_t rows, std::span<const uint32_t> counts,
                           std::span<const uint32_t> cells) -> Status {
    if (layer >= layers.size() || counts.size() != config.experts || !rows ||
        std::accumulate(counts.begin(), counts.end(), uint64_t{0}) != uint64_t(rows) * config.experts_used ||
        std::ranges::any_of(counts, [rows](uint32_t count) { return count > rows; }))
      return failure("invalid observed expert counts", ErrorCode::validation);
    auto& state = layers[layer];
    if (!cells.empty()) ZERO_CHECK(state.qsa.add(position, rows, blocks, cells));
    if (rows == full_chunk && !state.previous.empty() && uint64_t(state.position) + full_chunk == position) {
      uint64_t old_active = 0, new_active = 0, common = 0, joint_before = 0, joint_merged = 0;
      uint64_t down_before = 0, down_merged = 0;
      const uint32_t tile = layer == 0 ? 32 : 64;
      for (size_t i = 0; i < counts.size(); ++i) {
        const uint64_t a = state.previous[i], b = counts[i];
        old_active += a != 0; new_active += b != 0; common += a && b;
        joint_before += (a + tile - 1) / tile + (b + tile - 1) / tile;
        joint_merged += (a + b + tile - 1) / tile;
        down_before += (a + 31) / 32 + (b + 31) / 32;
        down_merged += (a + b + 31) / 32;
      }
      std::cout << std::format("expert,{},{},{},{},{},{},{},{},{},{},{}\n", position, layer, old_active,
                               new_active, common, old_active + new_active - common, tile, joint_before, joint_merged,
                               down_before, down_merged);
    }
    if (rows == full_chunk) {
      state.previous.assign(counts.begin(), counts.end());
      state.position = position;
    } else state.previous.clear();
    if (!std::cout) return failure("cannot write overlap result", ErrorCode::io);
    return {};
  });
  gpu->enable_profile(true);
  ZERO_CHECK(gpu->prefill(tokens));
  gpu->observe_prefill({});
  std::cout << "qsa,layer,pairs,common_blocks,same_index_blocks,same_64_key_chunk_blocks,"
               "identical_64_key_chunks,segment_partition_changes\n";
  for (size_t i = 0; i < layers.size(); ++i) {
    const auto& q = layers[i].qsa;
    if (q.pairs)
      std::cout << std::format("qsa,{},{},{},{},{},{},{}\n", i, q.pairs, q.common, q.same, q.in_chunk, q.tiles, q.changed);
  }
  if (!std::cout) return failure("cannot write overlap result", ErrorCode::io);
  return {};
}
} // namespace
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << "prefill_overlap_bench: " << status.error().message << '\n';
  return status ? 0 : 1;
}
