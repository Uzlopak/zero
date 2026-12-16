#include "serve/metrics.hpp"
#include <chrono>

#include <algorithm>
#include <format>

namespace zero::serve {
void TokenTiming::observe(double elapsed_ms) {
  if (first_ms) {
    const double gap = elapsed_ms - last_ms;
    last_gap_ms = gap;
    max_gap_ms = std::max(max_gap_ms.value_or(0), gap);
    const auto bin = std::lower_bound(bounds_ms.begin(), bounds_ms.end(), gap);
    ++intervals[size_t(bin - bounds_ms.begin())];
  } else first_ms = elapsed_ms;
  last_ms = elapsed_ms;
}

void Metrics::Histogram::add(double value) {
  for (size_t i = 0; i < bounds.size(); ++i)
    if (value <= bounds[i]) ++below[i];
  ++count;
  sum += value;
}

void Metrics::queued() {
  const std::lock_guard lock(mutex_);
  ++waiting_;
}

void Metrics::started() {
  const std::lock_guard lock(mutex_);
  if (waiting_) --waiting_;
  ++running_;
}

void Metrics::left() {
  const std::lock_guard lock(mutex_);
  if (running_) --running_;
}

void Metrics::set_info(std::map<std::string, std::string> labels) {
  const std::lock_guard lock(mutex_);
  info_ = std::move(labels);
}

void Metrics::finished(std::string_view reason, const Generation& g, double wait, double total, const ReplyContents& extras) {
  const std::lock_guard lock(mutex_);
  ++starts_[size_t(g.start)];
  snapshots_taken_ += g.snapshot_taken;
  tool_calls_ += extras.tool_calls;
  reasoning_tokens_ += extras.reasoning_tokens;
  if (running_) --running_;
  (reason == "stop" ? stopped_ : reason == "length" ? length_ : reason == "abort" ? aborted_ : failed_)++;
  const uint32_t read = g.prompt_tokens - std::min(g.cached_tokens, g.prompt_tokens);
  prompt_tokens_ += read;
  cached_tokens_ += g.cached_tokens;
  query_tokens_ += g.prompt_tokens;
  generated_ += g.completion_tokens;
  drafted_ += g.drafts.proposed;
  accepted_ += g.drafts.accepted;
  for (size_t i = 0; i < Speculation::positions; ++i) {
    offered_at_[i] += g.drafts.proposed_at[i];
    accepted_at_[i] += g.drafts.accepted_at[i];
  }
  prompt_seconds_ += g.prompt_ms / 1000;
  decode_seconds_ += g.predicted_ms / 1000;
  prefill_rate_ = g.prompt_ms > 0 ? read * 1000.0 / g.prompt_ms : 0;
  // The first output is selected from the last prompt logits, before decode timing starts.
  const uint32_t steps = g.completion_tokens ? g.completion_tokens - 1 : 0;
  decode_rate_ = g.predicted_ms > 0 ? steps * 1000.0 / g.predicted_ms : 0;
  if (!extras.request_id.empty()) {
    const auto now = std::chrono::system_clock::now().time_since_epoch();
    recent_.push_front({std::string(extras.request_id), std::string(reason),
        std::chrono::duration_cast<std::chrono::milliseconds>(now).count(),
        g.prompt_tokens, g.cached_tokens, g.completion_tokens, prefill_rate_, decode_rate_, wait * 1000, total * 1000,
        extras.queue_ms, g.drafts.proposed, g.drafts.accepted, g.drafts.proposed_at[0],
        g.drafts.mtp_threshold, extras.timing});
    if (recent_.size() > 100) recent_.pop_back();
  }
  if (reason == "error") return;
  mtp_threshold_ = g.drafts.mtp_threshold;
  checkpoints_ = g.checkpoints;
  checkpoint_bytes_ = g.checkpoint_bytes;
  queue_wait_.add(extras.queue_ms / 1000);
  const auto& timing = extras.timing;
  if (timing.first_ms) {
    first_token_.add(*timing.first_ms / 1000);
    intervals_seconds_ += (timing.last_ms - *timing.first_ms) / 1000;
    uint64_t cumulative = 0;
    for (size_t i = 0; i < intervals_below_.size(); ++i) {
      cumulative += timing.intervals[i];
      intervals_below_[i] += cumulative;
    }
    intervals_count_ += cumulative + timing.intervals.back();
  } else if (g.completion_tokens) first_token_.add(wait + g.prompt_ms / 1000);
  duration_.add(total);
  // Time per output token over the whole reply, queue and prompt excluded.
  if (g.completion_tokens) per_token_.add(g.predicted_ms / 1000 / g.completion_tokens);
}

namespace {
// A label value as the text format quotes it.
std::string escaped(std::string_view value) {
  std::string out;
  for (const char c : value) {
    if (c == '\\' || c == '"') out += '\\';
    if (c == '\n') out += "\\n";
    else out += c;
  }
  return out;
}
void family(std::string& out, std::string_view name, std::string_view type, std::string_view help) {
  out += std::format("# HELP {} {}\n# TYPE {} {}\n", name, help, name, type);
}
void histogram(std::string& out, std::string_view name, std::string_view help, const auto& bounds, const auto& below,
               uint64_t count, double sum) {
  family(out, name, "histogram", help);
  for (size_t i = 0; i < bounds.size(); ++i) out += std::format("{}_bucket{{le=\"{}\"}} {}\n", name, bounds[i], below[i]);
  out += std::format("{0}_bucket{{le=\"+Inf\"}} {1}\n{0}_sum {2}\n{0}_count {1}\n", name, count, sum);
}
}

std::string Metrics::render(std::string_view model, uint32_t context, const DeviceStats& device,
                            const ExpertLoadMetrics* experts) const {
  const std::lock_guard lock(mutex_);
  std::string out;
  const auto gauge = [&](std::string_view name, std::string_view help, auto value, std::string_view labels = {}) {
    family(out, name, "gauge", help);
    out += std::format("{}{} {}\n", name, labels, value);
  };
  const auto counter = [&](std::string_view name, std::string_view help, auto value) {
    family(out, name, "counter", help);
    out += std::format("{} {}\n", name, value);
  };
  // The labels never change, so the value is 1: the series carries the build, the model and the speculation settings.
  {
    auto labels = info_;
    labels["model"] = std::string(model);
    std::string text;
    for (const auto& [key, value] : labels) text += std::format("{}{}=\"{}\"", text.empty() ? "" : ",", key, escaped(value));
    family(out, "zero_build_info", "gauge", "What this server runs: build, model and speculation settings.");
    out += std::format("zero_build_info{{{}}} 1\n", text);
  }
  gauge("zero_requests_running", "Requests being answered.", running_);
  gauge("zero_requests_waiting", "Requests waiting for the model.", waiting_);
  if (experts) {
    gauge("zero_experts_loaded", "Routed experts currently resident across all layers.",
          experts->loaded.load(std::memory_order_relaxed));
    counter("zero_expert_cache_loads_total", "Experts loaded on cache misses, including reloads and prompt overflow.",
            experts->cache_loads.load(std::memory_order_relaxed));
  }
  counter("zero_prompt_tokens_total", "Prompt tokens read (not those taken from the prefix cache).", prompt_tokens_);
  counter("zero_generation_tokens_total", "Tokens generated.", generated_);
  counter("zero_draft_tokens_total", "Draft tokens verified.", drafted_);
  counter("zero_draft_tokens_accepted_total", "Draft tokens accepted.", accepted_);
  if (mtp_threshold_)
    gauge("zero_mtp_threshold", "Adaptive MTP threshold at the end of the last non-error request.", *mtp_threshold_);
  // By draft position (1 is the first draft), up to the last one used: where along a draft the acceptance falls off.
  size_t used = 0;
  for (size_t i = 0; i < Speculation::positions; ++i)
    if (offered_at_[i]) used = i + 1;
  if (used) {
    family(out, "zero_draft_position_offered_total", "counter", "Draft tokens verified, by position in the draft.");
    for (size_t i = 0; i < used; ++i) out += std::format("zero_draft_position_offered_total{{position=\"{}\"}} {}\n", i + 1, offered_at_[i]);
    family(out, "zero_draft_position_accepted_total", "counter", "Draft tokens accepted, by position in the draft.");
    for (size_t i = 0; i < used; ++i) out += std::format("zero_draft_position_accepted_total{{position=\"{}\"}} {}\n", i + 1, accepted_at_[i]);
  }
  family(out, "zero_prefix_starts_total", "counter", "Requests by how they began: fresh, extended, snapshot, file, reset (read again from the start).");
  for (const auto& [name, count] : {std::pair{"fresh", starts_[0]}, {"extended", starts_[1]}, {"snapshot", starts_[2]}, {"file", starts_[3]}, {"reset", starts_[4]}})
    out += std::format("zero_prefix_starts_total{{start=\"{}\"}} {}\n", name, count);
  counter("zero_snapshots_taken_total", "Requests that left a state checkpoint.", snapshots_taken_);
  gauge("zero_checkpoints", "State checkpoints kept in host memory.", checkpoints_);
  gauge("zero_checkpoint_bytes", "Host memory the state checkpoints take.", checkpoint_bytes_);
  counter("zero_tool_calls_total", "Tool calls in replies.", tool_calls_);
  counter("zero_reasoning_tokens_total", "Generated tokens that were reasoning, not the answer.", reasoning_tokens_);
  counter("zero_prefix_cache_hit_tokens_total", "Prompt tokens found in the prefix cache.", cached_tokens_);
  counter("zero_prefix_cache_query_tokens_total", "Prompt tokens looked up in the prefix cache.", query_tokens_);
  counter("zero_prompt_seconds_total", "Time spent reading prompts.", prompt_seconds_);
  counter("zero_decode_seconds_total", "Time spent generating tokens.", decode_seconds_);
  family(out, "zero_requests_finished_total", "counter", "Requests finished, by reason.");
  for (const auto& [reason, count] : {std::pair{"stop", stopped_}, {"length", length_}, {"abort", aborted_}, {"error", failed_}})
    out += std::format("zero_requests_finished_total{{finish_reason=\"{}\"}} {}\n", reason, count);
  histogram(out, "zero_time_to_first_token_seconds", "Time from arrival to the first token.", Histogram::bounds,
            first_token_.below, first_token_.count, first_token_.sum);
  histogram(out, "zero_queue_wait_seconds", "Time queued for a free sequence slot.", Histogram::bounds,
            queue_wait_.below, queue_wait_.count, queue_wait_.sum);
  static constexpr auto seconds = [] {
    std::array<double, TokenTiming::bounds_ms.size()> values{};
    for (size_t i = 0; i < values.size(); ++i) values[i] = TokenTiming::bounds_ms[i] / 1000.0;
    return values;
  }();
  histogram(out, "zero_inter_token_latency_seconds", "Intervals between server token emissions.", seconds,
            intervals_below_, intervals_count_, intervals_seconds_);
  histogram(out, "zero_request_duration_seconds", "Time from arrival to the end of the reply.", Histogram::bounds,
            duration_.below, duration_.count, duration_.sum);
  histogram(out, "zero_time_per_output_token_seconds", "Time per generated token.", Histogram::bounds,
            per_token_.below, per_token_.count, per_token_.sum);
  gauge("zero_prefill_tokens_per_second", "Prompt reading speed of the last request.", prefill_rate_);
  gauge("zero_decode_tokens_per_second", "Decode speed of the last request, excluding its first output token.", decode_rate_);
  // A value the machine does not give is left out, never reported as zero.
  if (device.temperature_celsius) gauge("zero_gpu_temperature_celsius", "GPU sensor temperature.", *device.temperature_celsius);
  if (device.power_watts) gauge("zero_gpu_power_watts", "GPU power reported by the driver.", *device.power_watts);
  if (device.energy_joules) counter("zero_gpu_energy_joules_total", "GPU energy in joules. Use its rate for watts.", *device.energy_joules);
  if (device.power_limit_watts) gauge("zero_gpu_power_limit_watts", "GPU power limit.", *device.power_limit_watts);
  if (device.cpu_package_celsius) gauge("zero_cpu_package_temperature_celsius", "CPU package temperature.", *device.cpu_package_celsius);
  if (device.cpu_package_joules) counter("zero_cpu_package_energy_joules_total", "CPU package energy in joules, including shared components.", *device.cpu_package_joules);
  if (device.clock_mhz) gauge("zero_gpu_clock_mhz", "The GPU's current clock (xe act_freq).", *device.clock_mhz);
  if (device.max_clock_mhz) gauge("zero_gpu_max_clock_mhz", "The GPU's clock limit.", *device.max_clock_mhz);
  if (device.memory_total) gauge("zero_memory_total_bytes", "System memory, which the integrated GPU shares.", *device.memory_total);
  if (device.memory_available)
    gauge("zero_memory_available_bytes", "Memory the GPU can still take: MemAvailable plus the driver's GPUReclaim pool.", *device.memory_available);
  if (device.throttled) gauge("zero_gpu_throttled", "1 while the GPU is held below its clock limit.", int(*device.throttled));
  if (!device.throttle_reasons.empty()) {
    family(out, "zero_gpu_throttle_reason", "gauge", "1 for each reason that holds the GPU's clock down.");
    for (const auto& [reason, held] : device.throttle_reasons)
      out += std::format("zero_gpu_throttle_reason{{reason=\"{}\"}} {}\n", reason, int(held));
  }
  if (device.own_memory) gauge("zero_gpu_memory_resident_bytes", "Memory this server holds on the GPU (its DRM clients' resident system and GTT).", *device.own_memory);
  if (!device.engines.empty()) {
    family(out, "zero_gpu_busy_cycles_total", "counter", "Cycles this server kept a GPU engine busy.");
    for (const auto& [engine, cycles] : device.engines) out += std::format("zero_gpu_busy_cycles_total{{engine=\"{}\"}} {}\n", engine, cycles.busy);
    family(out, "zero_gpu_cycles_total", "counter", "Cycles of the GPU engine's clock; busy over total, by rate(), is the load.");
    for (const auto& [engine, cycles] : device.engines) out += std::format("zero_gpu_cycles_total{{engine=\"{}\"}} {}\n", engine, cycles.total);
  }
  gauge("zero_max_context_tokens", "Context length in tokens.", context, std::format("{{model=\"{}\"}}", escaped(model)));
  return out;
}
}
