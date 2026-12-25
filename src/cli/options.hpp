#pragma once
#include "core/filters.hpp"
// The options of `zero --prompt` and `zero --conversation`, and of the flags `zero serve` forwards: the chat options
// (llama.cpp's names), --ple, and --draft with --spec-draft-n-max N: the
// MTP block chains N drafts (1 to 3, default 3) that the trunk verifies in one pass, greedy or sampled.
// --model-draft DIR drafts with a DFlash 2 checkpoint instead, the same N.
// -ctk/-ctv pick the KV cache type (kv_cache_type.hpp).
#include "core/kv_cache_type.hpp"
#include "core/experts.hpp"
#include "core/penalties.hpp"
#include "core/status.hpp"

#include <string>
#include <vector>

namespace zero {
// --trace LIST: what to report on stderr. startup: time and memory per loading phase; vision, prefill and decode: GPU time
// per kernel for each turn's prompt and reply (the timestamps cost some speed).
struct TracePhases {
  bool startup=false, prefill=false, decode=false, vision=false;
  std::string graph_dir;  // --trace-graph DIR: a Mermaid flowchart per traced phase, the last turn's
};
struct CliOptions {
  std::string gguf;
  std::string prompt;          // empty with chat
  bool chat=false;
  uint32_t max_tokens=256;
  uint32_t context=8192;       // chat only
  double temperature=0, top_p=0.9;  // chat defaults to temperature 0.7
  uint64_t seed=0;
  PenaltyParams penalties{};
  SamplingFilters filters{};
  std::string engram;
  std::string mmproj;
  std::vector<std::string> images;
  std::string expert_cache_unpacked_path;
  uint32_t max_expert_cache=0;    // maximum disk-backed expert slots per layer, 0 keeps all experts resident
  bool fit=false, fit_dry_run=false, expert_slots_explicit=false;
  uint32_t fit_target_mib=2048;
  std::optional<uint32_t> explicit_reserve_mib;
  uint32_t eviction_idle_seconds=default_eviction_idle_seconds;
  uint32_t idle_core_slots=0;
  uint32_t core_idle_seconds=default_expert_cache_core_idle_seconds;
  uint32_t expert_cache_memory_reserve_mib=default_expert_cache_memory_reserve_mib;
  uint32_t expert_cache_read_threads=default_expert_cache_read_threads;
  bool draft=false;
  std::string drafter;       // --model-draft DIR: a DFlash 2 drafter (dflash2_model.hpp) drafts instead of the MTP block
  uint32_t drafts=3;
  uint32_t ngram=0;          // --spec-ngram-size-n N: with a drafter, drafts from an earlier repeat of the last N tokens when there is one (0: off)
  KvCacheType kv=KvCacheType::f32;
  std::string prompt_cache;  // --prompt-cache FILE: the sequence state and its checkpoints, saved and restored
  std::string cache_disk, json_schema_file, grammar_file;
  uint32_t grammar_depth=0;
  uint32_t cache_disk_mib=8192;
  uint32_t cache_disk_min_tokens=1000;  // shorter conversations are not written
  uint32_t cache_disk_days=30;  // unused this long, a stored checkpoint is deleted; 0: never
  uint32_t cache_ram_mib=2048;  // --cache-ram N: the most host memory checkpoints take, MiB (0: none)
  uint32_t checkpoints=32;      // --ctx-checkpoints N: the most kept (0: none)
  bool prompt_cache_ro=false, prompt_cache_all=false;  // llama.cpp's --prompt-cache-ro and --prompt-cache-all
  // --start-prompt-cache keeps the checkpoint where the conversation starts (after the system prompt and tools);
  // --start-cache-dir DIR also stores those on disk, at most --start-cache-max-size MiB.
  bool start_prompt_cache=false;
  std::string start_cache_dir;
  uint32_t start_cache_mib=2048;
  uint32_t start_cache_days=30;
  TracePhases trace;
};
// The most drafts one speculative step returns (0: no speculation). ngram-mod follows a repeat past the model
// drafter's --spec-draft-n-max, up to the widest verify pass: the pending token and max_step_drafts drafts.
inline constexpr uint32_t max_step_drafts=7;
inline uint32_t step_drafts(const CliOptions& o) {
  if (o.ngram) return max_step_drafts;
  return o.draft || !o.drafter.empty() ? o.drafts : 0;
}
[[nodiscard]] Result<CliOptions> parse_cli(int argc, const char* const* argv);
}
