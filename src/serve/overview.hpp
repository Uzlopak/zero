#pragma once
// What `zero serve` shows in its terminal: one sample of the server, what the view has sampled before,
// what the viewer has chosen, and the text drawn from them.
#include "runner/expert_activity.hpp"
#include "serve/cache_browser.hpp"
#include "serve/panel_text.hpp"
#include "serve/device.hpp"
#include "serve/request_row.hpp"
#include "serve/slot_state.hpp"

#include <algorithm>
#include <cmath>
#include <deque>
#include <map>
#include <optional>
#include <string>
#include <vector>

namespace zero::serve {
struct QueueEntry {
  std::string id;
  size_t position = 0;
  double queue_ms = 0;
};
struct Overview {
  std::string model;
  std::map<std::string, std::string> info;  // build and speculation labels, as in zero_build_info
  uint32_t context = 0;
  bool sleeping = false;
  uint64_t running = 0, waiting = 0, stopped = 0, length = 0, aborted = 0, failed = 0;
  uint64_t prompt_tokens = 0, cached_tokens = 0, query_tokens = 0, generated = 0;
  uint64_t drafted = 0, accepted = 0, tool_calls = 0, reasoning_tokens = 0;
  std::array<uint64_t, 5> starts{};  // fresh, extended, snapshot, file, reset
  std::vector<uint64_t> offered_at{}, accepted_at{};  // by draft position
  double prefill_rate = 0, decode_rate = 0;           // the last request's
  std::optional<double> first_token_ms{};             // average over the server's lifetime
  std::optional<float> mtp_threshold{};
  uint64_t snapshots = 0, checkpoints = 0, checkpoint_bytes = 0;
  uint64_t joint_batches = 0, joint_sequences = 0, paired_batches = 0, paired_rows = 0;
  std::optional<uint64_t> experts_loaded{}, expert_loads{};
  std::optional<ExpertActivity::Snapshot> experts{};
  std::vector<SlotState> slots{};
  std::vector<QueueEntry> queue{};
  std::vector<RequestRow> recent{};  // newest first, at most 100
  DeviceStats device{};
  CacheListing cache{};  // read only while its tab is shown
};
// What the view reads once a second. NaN where a value is not there.
struct Sample {
  double time = 0;                 // seconds since the view opened
  double prefill = 0, decode = 0;  // tokens per second in progress
  double clock = NAN, load = NAN, resident = NAN, available = NAN;  // MHz, percent, GiB, GiB
  double gpu_power = NAN, gpu_temperature = NAN, package_power = NAN, package_temperature = NAN;
  double experts = NAN, expert_loads = NAN;
  bool throttled = false;
  std::vector<std::string> active{};  // requests holding a slot
  std::map<std::string, double> engines{};     // load in percent by engine
  std::map<size_t, double> slot_rates{};      // tokens per second by slot id
};
struct History {
  std::deque<Sample> samples{};   // oldest first
  std::deque<std::string> log{};  // lines written to the terminal
};
enum class Tab { overview, requests, timing, speculation, hardware, experts, log, cache };
constexpr size_t tab_count = 8;
// What the cache tab asks of the server.
struct CacheAction {
  enum class Kind { none, preview, remove, remove_all };
  Kind kind = Kind::none;
  uint64_t row = 0;  // CachedConversation::key()
};
struct View {
  size_t width = 80, height = 24;
  bool color = false;
  Tab tab = Tab::overview;
  size_t scroll = 0;        // log rows up from the end, or hardware graphs passed over
  std::string selected{};   // request ID under the cursor; empty: the first
  bool inspecting = false;  // the selected request's details
  std::string outcome{}, search{};  // request filters
  bool typing = false;      // keys go to the search
  size_t point = 0;         // requests back from the newest, on the timing and speculation graphs
  size_t range = 100;       // requests the statistics cover: 20, 50 or 100
  size_t stall_ms = 160;
  size_t minutes = 5;       // span of the hardware graphs: 1, 5 or 15
  size_t layer = 0;
  std::optional<size_t> moment{};  // graph column under the pointer, on the hardware tab
  std::optional<size_t> cell{};    // map column under the pointer, on the expert tab
  bool mouse = true;               // off, the terminal selects text as usual
  bool keys = true;                // false: stdin cannot deliver single keys or mouse reports
  std::string links{};             // where the server's pages are, shown under the tabs
  bool decode_phase = true, latest_pass = false;  // which expert counts
  uint64_t cached = 0;                            // the selected row of the cache tab
  CacheAction::Kind confirm = CacheAction::Kind::none;  // a deletion waiting for y
  CacheAction action{};                           // for the server, taken once
  std::string preview{}, message{};               // the selected row's text; the last failure
};
// The expert map draws each cell two columns wide, with every other layer shifted by one.
constexpr size_t expert_margin = 7;
struct ExpertColumns {
  size_t group = 1, count = 0;  // experts per cell, and cells per layer
};
inline ExpertColumns expert_columns(size_t experts, size_t inner) {
  const size_t cells = inner > expert_margin + 2 ? (inner - expert_margin - 1) / 2 : 1;
  const size_t group = std::max<size_t>(1, (experts + cells - 1) / cells);
  return {group, (experts + group - 1) / group};
}
// The framed full-screen panel: `view.height` lines of `view.width` columns. `spots` receives what
// the mouse can point at, in screen coordinates.
[[nodiscard]] std::vector<std::string> overview_lines(const Overview&, const History&, double uptime_seconds, const View&,
                                                      std::vector<Spot>* spots = nullptr);
}
