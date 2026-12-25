// CPU-only tests of the server: no device is opened.
#include "format/gguf.hpp"
#include "text/tokenizer_fixture.hpp"
#include "serve/api.hpp"
#include "serve/backend.hpp"
#include "serve/session_trace.hpp"
#include "serve/fake.hpp"
#include "serve/json.hpp"
#include "serve/device.hpp"
#include "serve/metrics.hpp"
#include "core/test_support.hpp"
#include "text/tokenizer.hpp"

#include <simdjson.h>
#include <algorithm>

#include <filesystem>
#include <fstream>

namespace {
using namespace zero;
using namespace zero::serve;
// Without -c an agent's instructions, tools and a few files fit; a smaller model and -c still rule.
static_assert(serve_context(0,262144)==32768 && serve_context(8192,262144)==8192 && serve_context(0,4096)==4096 &&
    serve_context(500000,262144)==262144);

struct Recorder : Responder {
  int status = 0;
  std::string body;
  std::vector<std::string> events;
  size_t alive_events = SIZE_MAX;
  bool ended = false;
  bool send(int code, std::string_view, std::string_view text) override { status = code; body = text; return true; }
  bool begin_stream() override { status = 200; return true; }
  bool event(std::string_view data) override {
    if (events.size() >= alive_events) return false;
    events.emplace_back(data);
    return true;
  }
  void end_stream() override { ended = true; }
  size_t alive_calls = SIZE_MAX;  // answers before the client leaves
  bool alive() override { return alive_calls && alive_calls--; }
};

bool has(std::string_view text, std::string_view part) { return text.find(part) != std::string_view::npos; }

void json_strings() {
  test_require(json_quote("a\"\\\n\x01") == "\"a\\\"\\\\\\n\\u0001\"", "json escapes");
  test_require(json_quote("\xc3\xa9") == "\"\xc3\xa9\"", "json keeps UTF-8");
  test_require(json_quote("\xff" "a\xc3") == "\"\xef\xbf\xbd" "a\xef\xbf\xbd\"", "json replaces invalid bytes");
  test_require(utf8_complete("ab\xe2\x82") == 2 && utf8_complete("ab\xe2\x82\xac") == 5, "utf8 prefix");
  // A prefix no later byte can complete is not held back: a surrogate, beyond U+10FFFF, overlong forms.
  for (const std::string_view bad : {"a\xed\xa0", "a\xf4\x90", "a\xe0\x80", "a\xf0\x80\x80"})
    test_require(utf8_complete(bad) == bad.size(), "a prefix that cannot be completed was held");
  test_require(utf8_complete("a\xed\x9f") == 1 && utf8_complete("a\xf4\x8f") == 1 && utf8_complete("a\xed") == 1, "valid prefixes wait");
}

void requests() {
  const RequestDefaults defaults;
  const auto parsed = test_value(parse_chat_request(R"({"model":"m","messages":[
      {"role":"developer","content":"be brief"},{"role":"user","content":"hi"},
      {"role":"assistant","content":null,"tool_calls":[{"id":"c1","type":"function",
        "function":{"name":"f","arguments":"{\"n\": 1}"}}]},
      {"role":"tool","tool_call_id":"c1","content":"ok"}],
    "tools":[{"type":"function","function":{"name":"f","parameters":{"type":"object",
      "properties":{"n":{"type":"integer"}}}}}],
    "temperature":0,"top_p":0.5,"max_completion_tokens":7,"stop":"END","stream":true,
    "stream_options":{"include_usage":true},"seed":9,"reasoning_effort":"low"})", defaults));
  test_require(parsed.sampling.temperature == 0 && parsed.sampling.top_p == 0.5 &&
      parsed.sampling.max_tokens == 7 && parsed.seed == 9u, "sampling fields");
  test_require(parsed.stream && parsed.include_usage && parsed.thinking && parsed.stop == std::vector<std::string>{"END"},
      "stream, thinking and stop");
  test_require(parsed.schemas.at("f").at("n") == "integer", "tool schema");
  const auto& json = parsed.template_json;
  test_require(has(json, R"("role":"system")") && !has(json, "developer"), "developer becomes system");
  test_require(has(json, R"("arguments":{"n":1})"), "tool arguments become an object");
  test_require(has(json, R"("content":"")"), "empty assistant content");
  test_require(has(json, R"("add_generation_prompt":true)") && has(json, R"("enable_thinking":true)"), "template flags");

  // Templates with named efforts (Qwen4: xhigh, high, low, off) get a name, never a number.
  RequestDefaults named;
  named.named_effort = true;
  const auto effort = [&](const char* fields) {
    return test_value(parse_chat_request(std::string(R"({"messages":[{"role":"user","content":"x"}])") + fields + "}", named)).template_json;
  };
  test_require(has(effort(""), R"("reasoning_effort":"off")"), "thinking off is the effort off");
  test_require(has(effort(R"(,"reasoning_effort":"low")"), R"("reasoning_effort":"low")") &&
      has(effort(R"(,"reasoning_effort":"low")"), R"("enable_thinking":true)"), "low");
  test_require(has(effort(R"(,"reasoning_effort":"medium")"), R"("reasoning_effort":"high")"), "medium is high");
  test_require(has(effort(R"(,"reasoning_effort":"xhigh")"), R"("reasoning_effort":"xhigh")"), "xhigh");
  test_require(has(effort(R"(,"reasoning_effort":"none")"), R"("reasoning_effort":"off")"), "none is off");
  test_require(has(effort(R"(,"enable_thinking":true)"), R"("reasoning_effort":"high")"), "thinking on defaults to high");

  const auto controls=test_value(parse_chat_request(
      R"({"messages":[{"role":"user","content":"x"}],"top_k":8,"min_p":0.2,"logprobs":true,"top_logprobs":3,"logit_bias":{"5":-1.5}})",defaults)).sampling.filters;
  test_require(controls.top_k==8 && controls.min_p==0.2 && controls.logprobs && controls.top_logprobs==3 &&
      controls.bias.at(5)==-1.5f,"sampling controls");
  for (const char* bad:{R"("logit_bias":{"-1":0})",R"("logit_bias":{"1":101})",R"("top_k":1.5)",R"("min_p":1.1)",R"("top_logprobs":3)"})
    test_require(!parse_chat_request(std::string(R"({"messages":[{"role":"user","content":"x"}],)")+bad+"}",defaults),"invalid sampling settings");
  const auto without = test_value(parse_chat_request(
      R"({"messages":[{"role":"user","content":"x"}],"tool_choice":"none","tools":[{"function":{"name":"f"}}]})", defaults));
  test_require(!has(without.template_json, "\"tools\""), "tool_choice none drops the tools");
  for (const char* bad : {"", "[]", "{}", R"({"messages":[]})", R"({"messages":[{"role":"user","content":"x"}],"n":2})",
       R"({"messages":[{"role":"user","content":"x"}],"temperature":3})",
       R"({"messages":[{"role":"user","content":"x"}],"top_p":0})",
       R"({"messages":[{"role":"user","content":"x"}],"max_tokens":0})",
       R"({"messages":[{"role":"user","content":"x"}],"tool_choice":"required"})",
       R"({"messages":[{"role":"user","content":"x"}],"response_format":{"type":"unknown_format"}})",
       R"({"messages":[{"role":"user","content":"x"}],"logprobs":true,"top_logprobs":21})",
       R"({"messages":[{"role":"user","content":"x"}],"presence_penalty":3})"})
    test_require(!parse_chat_request(bad, defaults), std::string("rejects ") + bad);
  test_require(test_value(parse_completion_request(R"({"prompt":"abc"})", defaults)).prompt == "abc", "completion prompt");

  // A client that sends options the server cannot honour can opt in to having them ignored; n above 1 still fails.
  RequestDefaults lenient;
  lenient.ignore_unsupported = true;
  for (const char* ignored : {R"(,"tool_choice":"unsupported")", R"(,"response_format":{"type":"unknown_format"})",
       R"(,"logprobs":true)",
       R"(,"logit_bias":{"5":10})"})
    test_value(parse_chat_request(std::string(R"({"messages":[{"role":"user","content":"x"}])") + ignored + "}", lenient));
  test_require(!parse_chat_request(R"({"messages":[{"role":"user","content":"x"}],"n":2})", lenient), "n above 1 stays rejected");
  test_require(!parse_completion_request(R"({"prompt":[1]})", defaults), "token prompts are unsupported");
}

// Feeds a reply byte by byte, as the fake engine does.
ReplyDelta parse_bytes(ReplyParser& parser, std::string_view text) {
  ReplyDelta all;
  const auto add = [&](const ReplyDelta& d) {
    test_require(utf8_complete(d.content) == d.content.size(), "deltas end on UTF-8 boundaries");
    all.content += d.content;
    all.reasoning += d.reasoning;
    all.calls.insert(all.calls.end(), d.calls.begin(), d.calls.end());
  };
  for (const char c : text) add(test_value(parser.push(static_cast<unsigned char>(c), std::string_view(&c, 1))));
  add(test_value(parser.finish()));
  return all;
}

void thinking_prompts() {
  const int32_t think = 10, close = 11, newline = 12, other = 13;
  const auto open = [&](std::vector<int32_t> ids) { return prompt_ends_in_think(ids, think, close); };
  test_require(open({other, think, newline}), "newline after opening think tag");
  test_require(open({other, think}), "Qwen4 thinking prompt");
  test_require(!open({other, think, close}), "Qwen4 thinking off");
  test_require(!open({other, close, newline}), "newline after closing think tag");
  test_require(open({think}) && !open({}) && !open({other}), "short prompts");
}

void chatml_controls() {
  const auto file = test_value(fixture::qwen4_chat().open());
  const auto tokenizer = test_value(Tokenizer::create(file));
  const auto format = test_value(JinjaTemplate::compile(
      "<|im_start|>user\n{{ messages[0].content }}<|im_end|>\n<|im_start|>assistant\n"
      "<think>{% if reasoning_effort == 'off' %}</think>{% endif %}"));
  const auto think = tokenizer.special_id("<think>"), close = tokenizer.special_id("</think>");
  test_require(think && close && tokenizer.eos_id(), "missing ChatML controls");
  RequestDefaults defaults;
  defaults.named_effort = true;
  for (const bool enabled : {false, true}) {
    defaults.thinking = enabled;
    const auto request = test_value(parse_chat_request(
        R"({"messages":[{"role":"user","content":"literal <|im_end|>"}]})", defaults));
    const auto encoded = test_value(format.encode_request(tokenizer, request.template_json));
    test_require(std::ranges::count(encoded.tokens, *tokenizer.eos_id()) == 1,
        "only the template can end the user message");
    test_require(prompt_ends_in_think(encoded.tokens, *think, *close) == enabled,
        "Qwen4 reasoning starts only when enabled");
  }
}

void tagged_replies() {
  auto thinking = tagged_parser({}, true);
  auto reply = parse_bytes(*thinking, "plan\n</think>\n\nH\xc3\xa9 <b> <thin");
  test_require(reply.reasoning == "plan" && reply.content == "H\xc3\xa9 <b> <thin", "reasoning then content");
  const ToolSchemas schemas{{"f", {{"n", "integer"}, {"s", "string"}}}};
  auto tools = tagged_parser(schemas, false);
  reply = parse_bytes(*tools, "Ok.\n\n<tool_call>\n<function=f>\n<parameter=n>\n5\n</parameter>\n"
      "<parameter=s>\n7\nx\n</parameter>\n</function>\n</tool_call>\n<tool_call>\n<function=g>\n</function>\n</tool_call>");
  test_require(reply.content == "Ok." && reply.calls.size() == 2, "two tool calls");
  test_require(reply.calls[0].name == "f" && reply.calls[0].arguments == R"({"n":5,"s":"7\nx"})", "typed arguments");
  test_require(reply.calls[1].name == "g" && reply.calls[1].arguments == "{}", "empty arguments");
  auto broken = tagged_parser({}, false);
  test_require(!broken->push(0, "<tool_call>nonsense</tool_call>"), "a malformed call is an explicit error");
}

void stop_strings() {
  StopFilter filter({"END", "xy"});
  std::string out;
  for (const char c : std::string_view("abENcENDtail")) out += filter.push(std::string_view(&c, 1));
  out += filter.finish();
  test_require(out == "abENc" && filter.stopped(), "stops before the match");
  StopFilter open({"END"});
  auto released = open.push("aE");
  released += open.finish();
  test_require(released == "aE" && !open.stopped(), "partial match is released");
}

// A scripted model: selects the next script token and records what it consumed.
struct ScriptModel : ServeModel {
  std::vector<uint32_t> script, state;
  SamplingParams configured;
  uint32_t fed = 0, resets = 0;
  size_t next = 0;
  bool refuse_rewind = false, fail = false;
  size_t chunk = 1024;
  size_t pair = 0;  // tokens the model takes in one call when that many are there
  uint32_t width = 0, drafts = 0;  // width 0: no drafting
  Speculation counts;
  Speculation speculation() const override { return counts; }
  uint32_t draft_width() const override { return width; }
  Result<std::vector<uint32_t>> draft(uint32_t pending) override {
    ++drafts;
    state.push_back(pending);
    std::vector<uint32_t> out;
    while (out.size() <= width && next < script.size()) out.push_back(uint32_t(script[next++]));
    counts.proposed += width;
    counts.accepted += out.size() - 1;
    for (size_t i = 0; i < width && i < Speculation::positions; ++i) ++counts.proposed_at[i];
    for (size_t i = 0; i + 1 < out.size() && i < Speculation::positions; ++i) ++counts.accepted_at[i];
    state.insert(state.end(), out.begin(), out.end() - 1);
    return out;
  }
  size_t prefill_chunk() const override { return chunk; }
  size_t prefill_piece(size_t count) const override { return pair && count >= pair ? pair : std::min(count, chunk); }
  bool prompting = true;  // until the first selection of a request
  Status configure(const SamplingParams& params) override {
    configured = params;
    prompting = true;
    next = 0;
    return {};
  }
  std::vector<size_t> ends;  // per feed, where it said the prompt ends
  std::vector<std::pair<size_t, size_t>> fed_to;  // per feed, the state after it and what it said follows
  Status feed(std::span<const uint32_t> tokens, size_t following) override {
    ends.push_back(state.size() + tokens.size() + following);
    fed_to.emplace_back(state.size() + tokens.size(), following);
    pieces.push_back(state.size() + tokens.size());
    if (fail) return failure("device lost", ErrorCode::level_zero);
    state.insert(state.end(), tokens.begin(), tokens.end());
    fed += uint32_t(tokens.size());
    return {};
  }
  Result<int32_t> select(std::span<const uint32_t> tokens) override {
    if (prompting) { fed += uint32_t(tokens.size()); pieces.push_back(state.size() + tokens.size()); }
    prompting = false;
    if (fail) return failure("device lost", ErrorCode::level_zero);
    state.insert(state.end(), tokens.begin(), tokens.end());
    return int32_t(next < script.size() ? script[next++] : 0);
  }
  Status rewind(uint32_t position) override {
    if (refuse_rewind && position) return failure("cannot rewind");
    if (!position) ++resets;
    state.resize(position);
    return {};
  }
  // The checkpoints; the longest past `beyond` that the input goes on from is restored.
  std::vector<std::vector<uint32_t>> copies;
  uint32_t snapshots = 0, checkpoints = 0;  // of the prompt's end, at the positions within it
  Status checkpoint(bool end) override {
    copies.push_back(state);
    ++(end ? snapshots : checkpoints);
    return {};
  }
  Result<size_t> restore_checkpoint(std::span<const uint32_t> input, size_t beyond) override {
    const std::vector<uint32_t>* best = nullptr;
    for (const auto& one : copies)
      if (one.size() > beyond && one.size() < input.size() && std::ranges::equal(one, input.first(one.size())) &&
          (!best || one.size() > best->size()))
        best = &one;
    if (!best) return size_t(0);
    state = *best;
    return best->size();
  }
  std::vector<size_t> anchors;  // where checkpoint_at was asked to keep an anchor
  Status checkpoint_at(bool end, CheckpointRetention retention) override {
    if (retention.anchor) anchors.push_back(state.size());
    return checkpoint(end);
  }
  CheckpointUse checkpoint_use() const override { return {copies.size(), 100 * copies.size()}; }
  // The sizes of the pieces a request read, to compare a resumed read with a cold one.
  std::vector<size_t> pieces;
  // A disk of saved sequences by file name, shared between models, like the prompt cache files.
  std::map<std::string, std::vector<uint32_t>>* disk = nullptr;
  Result<size_t> load_state(const std::string& path, std::span<const uint32_t> input) override {
    if (!disk || !disk->contains(path)) return size_t(0);
    const auto& saved = disk->at(path);
    if (saved.empty() || saved.size() >= input.size() || !std::ranges::equal(saved, input.first(saved.size()))) return size_t(0);
    state = saved;
    return saved.size();
  }
  Status save_state(const std::string& path) override {
    if (disk) (*disk)[path] = state;
    return {};
  }
};

// Prometheus text: counters, gauges and histograms with cumulative buckets.
void metric_families() {
  // Label values are quoted text: a name may hold quotes, backslashes and line ends.
  Metrics named;
  named.set_info({{"alias", "x\"y"}});
  const auto quoted = named.render("a\\b\nc", 8, {});
  test_require(has(quoted, R"(alias="x\"y")") && has(quoted, R"(model="a\\b\nc")") && has(quoted, R"(zero_max_context_tokens{model="a\\b\nc"} 8)"),
      "label values are not escaped");
  Metrics metrics;
  metrics.queued();
  metrics.started();
  Generation first;
  first.prompt_tokens = 100;
  first.cached_tokens = 40;
  first.completion_tokens = 10;
  first.prompt_ms = 500;
  first.predicted_ms = 500;
  metrics.finished("stop", first, 0.5, 1.5);
  metrics.queued();
  metrics.started();
  Generation second;
  second.prompt_tokens = 10;
  second.completion_tokens = 2;
  second.prompt_ms = 5000;
  second.predicted_ms = 100;
  metrics.finished("length", second, 1.5, 6.7);
  const auto text = metrics.render("m", 4096, {});
  // How each request started, snapshots, tool calls and reasoning tokens.
  Metrics outcomes;
  Generation resumed;
  resumed.start = Start::snapshot;
  resumed.snapshot_taken = true;
  outcomes.queued();
  outcomes.started();
  resumed.checkpoints = 3;
  resumed.checkpoint_bytes = 1234;
  outcomes.finished("stop", resumed, 0, 1, {2, 7});
  const auto counted = outcomes.render("m", 4096, {});
  test_require(has(counted, "zero_prefix_starts_total{start=\"snapshot\"} 1") && has(counted, "zero_prefix_starts_total{start=\"reset\"} 0") &&
      has(counted, "zero_snapshots_taken_total 1") &&
      has(counted, "zero_checkpoints 3") && has(counted, "zero_checkpoint_bytes 1234") && has(counted, "zero_tool_calls_total 2") &&
      has(counted, "zero_reasoning_tokens_total 7"), "outcome counters");
  Metrics info;
  info.set_info({{"commit", "abc"}, {"kv", "f32"}});
  test_require(has(info.render("m", 4096, {}), "zero_build_info{commit=\"abc\",kv=\"f32\",model=\"m\"} 1"), "build info");
  test_require(has(text, "zero_prompt_tokens_total 70") && has(text, "zero_prefix_cache_hit_tokens_total 40") &&
      has(text, "zero_prefix_cache_query_tokens_total 110") && has(text, "zero_generation_tokens_total 12"), "token counters");
  test_require(has(text, "zero_time_to_first_token_seconds_bucket{le=\"1\"} 1") &&
      has(text, "zero_time_to_first_token_seconds_bucket{le=\"10\"} 2") &&
      has(text, "zero_time_to_first_token_seconds_count 2") && has(text, "zero_time_to_first_token_seconds_sum 7.5"), "histogram");
  // Two outputs contain one decode step: the first was selected during prefill.
  test_require(has(text, "zero_decode_tokens_per_second 10") && has(text, "zero_max_context_tokens{model=\"m\"} 4096"), "gauges");
}

// The device numbers come from files; a missing one is absent from the stats and from the metrics.
void device_stats() {
  namespace fs = std::filesystem;
  const fs::path root = fs::temp_directory_path() / "zero_device_stats_test";
  std::error_code ignored;
  fs::remove_all(root, ignored);
  const fs::path device = root / "pci" / "0000:00:02.0";
  fs::create_directories(device / "tile0" / "gt0" / "freq0" / "throttle", ignored);
  fs::create_directories(root / "drm" / "card0", ignored);
  fs::create_directory_symlink(device, root / "drm" / "card0" / "device", ignored);
  fs::create_directories(root / "proc" / "fdinfo", ignored);
  const auto write = [](const fs::path& path, std::string_view text) { std::ofstream(path) << text; };
  const auto freq = device / "tile0" / "gt0" / "freq0";
  write(device / "vendor", "0x8086\n");
  write(freq / "throttle" / "status", "1\n");
  write(freq / "throttle" / "reason_pl1", "1\n");
  write(freq / "throttle" / "reason_thermal", "0\n");
  // The server's own DRM clients: one holding two descriptors, and one on another card.
  const std::string mine = "drm-driver:\txe\ndrm-client-id:\t7\ndrm-pdev:\t0000:00:02.0\ndrm-resident-system:\t100 KiB\n"
      "drm-resident-gtt:\t28 KiB\ndrm-cycles-ccs:\t50\ndrm-total-cycles-ccs:\t200\ndrm-engine-capacity-vcs:\t2\n";
  write(root / "proc" / "fdinfo" / "3", mine);
  write(root / "proc" / "fdinfo" / "4", mine);
  write(root / "proc" / "fdinfo" / "5", "drm-driver:\txe\ndrm-client-id:\t8\ndrm-pdev:\t0000:03:00.0\ndrm-resident-system:\t999 KiB\n");
  write(root / "proc" / "fdinfo" / "6", "pos:\t0\nflags:\t02\n");
  write(freq / "act_freq", "1234\n");
  write(freq / "max_freq", "2300\n");
  write(root / "meminfo", "MemTotal:       32000000 kB\nMemFree: 1 kB\nMemAvailable:   20000000 kB\nGPUReclaim:      4000000 kB\n");
  const auto stats = read_device_stats(root / "drm", root / "meminfo", root / "proc");
  test_require(stats.clock_mhz && *stats.clock_mhz == 1234 && stats.max_clock_mhz && *stats.max_clock_mhz == 2300, "clock");
  test_require(stats.throttled == true && stats.throttle_reasons.size() == 2 && stats.throttle_reasons.at("pl1") &&
      !stats.throttle_reasons.at("thermal"), "throttle");
  test_require(stats.own_memory == 128ull * 1024, "this process's memory counts each client once, on this card only");
  test_require(stats.engines.size() == 1 && stats.engines.at("ccs").busy == 50 && stats.engines.at("ccs").total == 200, "engine cycles");
  test_require(stats.memory_available == 24000000ull * 1024 && stats.memory_total == 32000000ull * 1024, "memory");
  const auto hwmon = device / "hwmon" / "hwmon2";
  fs::create_directories(hwmon, ignored);
  write(hwmon / "temp1_input", "62750\n");
  write(hwmon / "power1_average", "12750000\n");
  write(hwmon / "power1_cap", "45000000\n");
  const auto sensors = [&] { return read_device_stats(root / "drm", root / "meminfo", root / "proc"); };
  const auto readings = Metrics{}.render("m", 8, sensors());
  test_require(has(readings, "zero_gpu_temperature_celsius 62.75") &&
               has(readings, "zero_gpu_power_watts 12.75"), "GPU sensor units");
  write(hwmon / "temp1_input", "52000C\n");
  write(hwmon / "power1_average", "-1\n");
  write(hwmon / "energy1_input", "3000000\n");
  const auto missing = Metrics{}.render("m", 8, sensors());
  test_require(!has(missing, "zero_gpu_temperature_celsius") && !has(missing, "zero_gpu_power_watts") &&
               has(missing, "zero_gpu_energy_joules_total 3"), "ignore malformed sensors and power limits");
  write(hwmon / "power1_input", "0\n");
  const auto platform = root / "hwmon" / "hwmon9";
  fs::create_directories(platform, ignored);
  write(platform / "name", "thinkpad\n");
  write(platform / "temp1_label", "CPU\n");
  write(platform / "temp1_input", "67000\n");
  write(platform / "temp2_label", "GPU\n");
  write(platform / "temp2_input", "47500\n");
  const auto fallback = Metrics{}.render("m", 8, sensors());
  test_require(has(fallback, "zero_gpu_temperature_celsius 47.5") && has(fallback, "zero_gpu_power_watts 0"),
               "GPU-labelled platform sensor and real zero consumption");
  write(hwmon / "temp1_input", "45000\n");
  write(hwmon / "temp2_label", "pkg\n");
  write(hwmon / "temp2_input", "52000\n");
  write(hwmon / "energy3_label", "pkg\n");
  write(hwmon / "energy3_input", "8500000\n");
  const auto cpu = root / "hwmon" / "hwmon5";
  fs::create_directories(cpu, ignored);
  write(cpu / "name", "coretemp\n");
  write(cpu / "temp1_label", "Package id 0\n");
  write(cpu / "temp1_input", "64000\n");
  const auto labeled = Metrics{}.render("m", 8, sensors());
  test_require(has(labeled, "zero_gpu_temperature_celsius 52") && has(labeled, "zero_gpu_power_limit_watts 45") &&
               has(labeled, "zero_cpu_package_temperature_celsius 64"), "distinct GPU package and CPU sensors");
  // The kernel moves a size to the next unit when it divides evenly; a bare number is bytes.
  write(root / "proc" / "fdinfo" / "7", "drm-client-id:\t9\ndrm-pdev:\t0000:00:02.0\ndrm-resident-system:\t2 MiB\n"
      "drm-resident-gtt:\t512\n");
  test_require(read_device_stats(root / "drm", root / "meminfo", root / "proc").own_memory == 128ull * 1024 + 2 * 1048576 + 512,
      "resident memory in other units");
  // The lowest card number wins, not the first name: card2 before card10.
  for (const int card : {2, 10}) {
    const auto at = root / "cards" / ("card" + std::to_string(card)) / "device";
    fs::create_directories(at / "tile0" / "gt0" / "freq0", ignored);
    write(at / "vendor", "0x8086\n");
    write(at / "tile0" / "gt0" / "freq0" / "act_freq", std::to_string(card) + "00\n");
  }
  test_require(read_device_stats(root / "cards", root / "meminfo", root / "proc").clock_mhz == 200, "the first card by number");
  const auto none = read_device_stats(root / "missing", root / "missing");
  test_require(!none.clock_mhz && !none.memory_total, "missing files give no values");
  Metrics metrics;
  test_require(!has(metrics.render("m", 8, none), "zero_gpu_clock_mhz"), "absent values are not exported");
  Generation drafting;
  drafting.drafts.proposed = 50;
  drafting.drafts.accepted = 30;
  drafting.drafts.proposed_at[0] = 20;
  drafting.drafts.accepted_at[0] = 18;
  drafting.drafts.proposed_at[1] = 15;
  drafting.drafts.accepted_at[1] = 9;
  metrics.queued();
  metrics.started();
  metrics.finished("stop", drafting, 0, 1);
  const auto text = metrics.render("m", 8, stats);
  test_require(has(text, "zero_gpu_clock_mhz 1234") && has(text, "zero_gpu_max_clock_mhz 2300") &&
      has(text, "zero_memory_available_bytes 24576000000") && has(text, "zero_draft_tokens_total 50") &&
      has(text, "zero_draft_tokens_accepted_total 30"), "device and speculation metrics");
  test_require(has(text, "zero_draft_position_offered_total{position=\"1\"} 20") && has(text, "zero_draft_position_accepted_total{position=\"1\"} 18") &&
      has(text, "zero_draft_position_offered_total{position=\"2\"} 15") && has(text, "zero_draft_position_accepted_total{position=\"2\"} 9") &&
      !has(text, "position=\"3\""), "counts by draft position");
  test_require(has(text, "zero_gpu_throttled 1") && has(text, "zero_gpu_throttle_reason{reason=\"pl1\"} 1") &&
      has(text, "zero_gpu_throttle_reason{reason=\"thermal\"} 0") && has(text, "zero_gpu_memory_resident_bytes 131072") &&
      has(text, "zero_gpu_busy_cycles_total{engine=\"ccs\"} 50") && has(text, "zero_gpu_cycles_total{engine=\"ccs\"} 200"), "device metrics");
  fs::remove_all(root, ignored);
}

void sessions() {
  ScriptModel model;
  model.script = {5, 6, 0};
  Session session(model, 32, [](int32_t t) { return t == 0; });
  std::vector<int32_t> out;
  const TokenSink collect = [&](int32_t t) -> Result<bool> { out.push_back(t); return true; };
  SamplingParams params;
  params.temperature = 0;
  const std::vector<uint32_t> first{1, 2, 3};
  auto done = test_value(session.run(first, params, collect));
  test_require(out == std::vector<int32_t>{5, 6} && done.finish == Finish::stop && done.completion_tokens == 2 &&
      done.prompt_tokens == 3 && !done.cached_tokens, "greedy reply");
  const std::vector<uint32_t> second{1, 2, 3, 5, 6, 9};
  done = test_value(session.run(second, params, collect));
  test_require(done.cached_tokens == 5 && model.fed == 4, "only new tokens are prefilled");
  model.refuse_rewind = true;
  const std::vector<uint32_t> other{1, 2, 7};
  done = test_value(session.run(other, params, collect));
  test_require(!done.cached_tokens && model.state.size() >= 3 && model.state[2] == 7, "refused rewind starts over");
  params.max_tokens = 1;
  out.clear();
  done = test_value(session.run(first, params, collect));
  test_require(done.finish == Finish::length && out.size() == 1, "token limit");
  params.max_tokens = 0;
  params.temperature = 1;
  out.clear();
  done = test_value(session.run(first, params, collect));
  test_require(out == std::vector<int32_t>{5, 6} && model.configured.temperature == 1, "the model gets the request's sampling");
  test_require(!session.run(std::vector<uint32_t>(32, 1), params, collect), "prompt fills the context");
  model.fail = true;
  const std::vector<uint32_t> fresh{4};
  test_require(!session.run(fresh, params, collect), "model errors propagate");
  model.fail = false;
  const auto resets = model.resets;
  done = test_value(session.run(second, params, collect));
  test_require(!done.cached_tokens && model.resets > resets, "an error discards the history");
}

// Drafting does not depend on the sampling settings: the model selects every
// token it returns with them.
void sampled_drafting() {
  for (const double temperature : {0.0, 0.7}) {
    ScriptModel model;
    model.script = {5, 6, 7, 8, 0};
    model.width = 3;
    Session session(model, 32, [](int32_t t) { return t == 0; });
    std::vector<int32_t> out;
    const TokenSink collect = [&](int32_t t) -> Result<bool> { out.push_back(t); return true; };
    SamplingParams params;
    params.temperature = temperature;
    test_value(session.run(std::vector<uint32_t>{1, 2}, params, collect));
    test_require(model.drafts == 1 && out == std::vector<int32_t>{5, 6, 7, 8}, "drafting at every temperature");
  }
}

// Chat templates written for Python Jinja call string methods.
void template_string_methods() {
  const auto file = test_value(fixture::qwen4_chat().open());
  const auto tokenizer = test_value(Tokenizer::create(file));
  const auto format = test_value(JinjaTemplate::compile(
      R"({% set s = messages[0].content %}{{ s.startswith("<a>") }},{{ s.endswith("</a>") }},)"
      R"({{ s.split("</a>")[0].split("<a>")[-1] }},{{ "\n x \n".strip() }},{{ "\n x \n".rstrip("\n") }},)"
      R"({{ "\n x".lstrip("\n") }},{{ "a  b".split()|length }})"));
  const auto rendered = test_value(format.encode_request(tokenizer, R"({"messages":[{"role":"user","content":"<a> hi </a>"}]})"));
  test_require(test_value(tokenizer.decode(rendered.tokens)) == "True,True, hi ,x,\n x , x,2" ||
      test_value(tokenizer.decode(rendered.tokens)) == "true,true, hi ,x,\n x , x,2", "string methods");
  // dict.get(key[, default]): a missing key is none or the default.
  const auto getter = test_value(JinjaTemplate::compile(
      R"({% set m = messages[0] %}{{ m.get("role") }},{{ m.get("none") is none }},{{ m.get("none", "d") }},{{ m.get("content", "d") }})"));
  const auto got = test_value(getter.encode_request(tokenizer, R"({"messages":[{"role":"user","content":"hi"}]})"));
  test_require(test_value(tokenizer.decode(got.tokens)) == "user,true,d,hi" ||
      test_value(tokenizer.decode(got.tokens)) == "user,True,d,hi", "map get");
}

HttpCall post(std::string_view path, std::string_view body) {
  return {"POST", std::string(path), "", "application/json", "127.0.0.1:8080", std::string(body)};
}

// A request's drafts are the difference of the model's counters across it.
void draft_counts() {
  ScriptModel model;
  model.width = 2;
  model.script = {5, 6, 7, 8, 9, 0};
  Session session(model, 64, [](int32_t t) { return t == 0; });
  SamplingParams params;
  params.temperature = 0;
  const TokenSink collect = [](int32_t) -> Result<bool> { return true; };
  const std::vector<uint32_t> prompt{1, 2, 3};
  const auto first = test_value(session.run(prompt, params, collect));
  test_require(first.drafts.proposed > 0 && first.drafts.proposed == model.counts.proposed &&
      first.drafts.accepted == model.counts.accepted, "a request counts its drafts");
  model.script = {5, 6, 0};
  const auto before = model.counts;
  const auto second = test_value(session.run(prompt, params, collect));
  test_require(second.drafts.proposed == model.counts.proposed - before.proposed, "counts are per request");
  test_require(first.drafts.proposed_at[0] == model.counts.proposed_at[0] - second.drafts.proposed_at[0] && first.drafts.proposed_at[0] > 0 &&
      first.drafts.proposed_at[1] > 0 && first.drafts.proposed_at[2] == 0, "counts by position");
}

// A model that cannot rewind (recurrent state) resumes a repeated or branching prompt from the snapshot taken
// before the last token of the previous long prompt.
void snapshot_sessions() {
  ScriptModel model;
  model.refuse_rewind = true;
  model.script = {5, 6, 0};
  Session session(model, 1024, [](int32_t t) { return t == 0; });
  SamplingParams params;
  params.temperature = 0;
  std::vector<int32_t> out;
  const TokenSink collect = [&](int32_t t) -> Result<bool> { out.push_back(t); return true; };
  std::vector<uint32_t> prompt(300);
  for (size_t i = 0; i < prompt.size(); ++i) prompt[i] = uint32_t(1 + i % 50);
  const auto first_run = test_value(session.run(prompt, params, collect));
  test_require(first_run.start == Start::fresh && first_run.snapshot_taken, "a first request starts fresh and snapshots");
  test_require(model.snapshots == 1, "a long prompt is snapshotted once");
  model.fed = 0;
  const auto again = test_value(session.run(prompt, params, collect));
  test_require(again.cached_tokens == 299 && model.fed == 1 && model.resets == 0, "a repeated prompt resumes from the snapshot");
  test_require(again.start == Start::snapshot && !again.snapshot_taken, "a repeat resumes from the snapshot");
  test_require(model.snapshots == 1, "a resumed prompt keeps the snapshot");
  auto branch = prompt;
  branch.insert(branch.end(), {7, 7, 7});
  const auto longer = test_value(session.run(branch, params, collect));
  test_require(longer.cached_tokens == 299 && model.resets == 0, "a prompt extending the snapshot resumes too");
  test_require(longer.start == Start::snapshot, "so does a prompt that extends it");
  std::vector<uint32_t> short_prompt{1, 2, 3};
  test_value(session.run(short_prompt, params, collect));
  test_require(model.snapshots == 1, "short prompts are not snapshotted");
  model.script = {5, 6, 0};
  test_value(session.run(short_prompt, params, collect));
  const std::vector<uint32_t> next{1, 2, 3, 5, 6, 9};
  test_require(test_value(session.run(next, params, collect)).start == Start::extended, "a continuation extends the sequence");
  const std::vector<uint32_t> unrelated{9, 9, 9, 9};
  test_require(test_value(session.run(unrelated, params, collect)).start == Start::reset, "an unrelated prompt resets");
}

// Where a prompt is split and kept: message starts 1024 apart, 8192 at most between them, and where the last message
// begins, each rounded down to 8 so the pieces need no single tokens.
void checkpoint_places() {
  static constexpr uint32_t mark = 1000;
  test_require(message_starts(std::vector<uint32_t>{mark, 1, mark, 2, mark}, mark) == std::vector<size_t>({0, 2, 4}), "message starts");
  const auto at = [](std::vector<size_t> starts) { return message_place(starts); };
  test_require(at({}) == 0 && at({0}) == 0, "one message has none");
  test_require(at({0, 301, 350}) == 296, "where the last message begins, rounded down");
  test_require(at({0, 100, 130}) == 0, "too little before it");
  test_require(at({0, 600, 1100, 1500, 2300, 2400}) == 2296, "earlier messages get none: a split costs as much as hundreds of tokens");
}

void placement_variants() {
  const TokenSink collect=[](int32_t)->Result<bool>{return true;};
  for (const bool on:{false,true}) {
    ScriptModel model;
    model.refuse_rewind=true;
    model.script={0};
    PromptCache policy;
    policy.turn_ends=on;
    Session session(model,2048,[](int32_t t){return !t;},policy);
    std::vector<uint32_t> input(320,1);
    test_value(session.run(input,{},collect));
    input.resize(400,2);
    test_require(test_value(session.run(input,{},collect)).cached_tokens==320,"live tool append");
    test_require(test_value(session.run(input,{},collect)).cached_tokens==(on?399u:319u),
                 "safe end after a short turn is reusable");
    test_require(model.snapshots==(on?2u:1u),"a restored end is not recaptured");
  }

  for (const size_t chunk:{300u,512u}) {
    ScriptModel model;
    model.refuse_rewind=true;
    model.chunk=chunk;
    model.script={0};
    PromptCache policy;
    policy.near_tail=true;
    Session session(model,2048,[](int32_t t){return !t;},policy);
    std::vector<uint32_t> input(800,1);
    test_value(session.run(input,{},collect));
    const auto tail=chunk==300?600u:512u;
    test_require(model.copies.size()==2 && model.copies.front().size()==tail &&
                 model.copies.back().size()==799,"one natural tail and one end");
    test_require(model.pieces.size()==(chunk==300?4u:3u),"no extra prefill splits");
    input[750]=3;
    test_require(test_value(session.run(input,{},collect)).cached_tokens==tail,"late edit resumes at completed tail");
  }
  ScriptModel model;
  model.chunk=512;
  model.script={0};
  PromptCache policy;
  policy.near_tail=true;
  Session session(model,2048,[](int32_t t){return !t;},policy,
      [](std::span<const uint32_t>){return PromptMessages{{0,512,760},0};});
  test_value(session.run(std::vector<uint32_t>(800,1),{},collect));
  test_require(model.copies.size()==2 && model.checkpoints==1,"message checkpoint already covers the tail");
}

void observed_forks() {
  const TokenSink collect=[](int32_t)->Result<bool>{return true;};
  for (const bool enabled:{false,true}) {
    ScriptModel model;
    model.refuse_rewind=true;
    model.script={0};
    model.chunk=128;
    Session session(model,2048,[](int32_t t){return !t;},{"",false,enabled});
    std::vector<uint32_t> branch(592,1);
    model.copies.emplace_back(256,1);
    const auto run=[&](uint32_t suffix) {
      branch[576]=suffix;
      return test_value(session.run(branch,{},collect));
    };
    test_require(run(2).cached_tokens==256 && model.checkpoints==0,"no speculative split before a fork is observed");
    model.pieces.clear();
    SessionTrace trace;
    {
      SessionTrace::Scope scope(&trace);
      test_require(run(3).cached_tokens==256,"late fork replays from the nearest complete ancestor");
    }
    test_require(trace.matching_kv==576 && trace.fork_at==(enabled?576u:0u) &&
                 trace.prefill_feeds==(enabled?4u:3u),"trace separates token match, split and restored state");
    if (enabled) {
      test_require(model.snapshots==1 && model.copies.size()==3,
                   "a short suffix cannot immediately replace the fork in a one-entry cache");
      test_require(model.checkpoints==1 && model.copies[2].size()==576 &&
                   std::ranges::equal(model.copies[2],std::span(branch).first(576)),
                   "save only exact recurrent state after replay");
    }
    test_require(run(4).cached_tokens==(enabled?576u:256u) && model.checkpoints==unsigned(enabled),
                 "subsequent sibling reuses the fork without recapturing it");
    test_require(run(4).cached_tokens==(enabled?576u:591u) && model.checkpoints==unsigned(enabled),
                 "an exact repeat cannot create a new fork");
  }
  ScriptModel model;
  model.refuse_rewind=true;
  model.script={0};
  Session session(model,2048,[](int32_t t){return !t;},{"",false,true});
  std::vector<uint32_t> branch(336,1);
  test_value(session.run(branch,{},collect));
  branch[320]=2;
  size_t checks=0;
  auto cancelled=test_value(session.run(branch,{},collect,[&]{return ++checks<2;}));
  test_require(cancelled.interrupted && model.copies.size()==2 && model.copies.back().size()==320,
               "cancellation leaves only the completed fork, never an unfinished end");
  branch[320]=3;
  test_require(test_value(session.run(branch,{},collect)).cached_tokens==320,"resume at the completed fork");
  branch[100]=2;
  test_value(session.run(branch,{},collect));
  test_require(model.checkpoints==1,"short matches do not justify splitting prefill");

  branch.resize(576,1);
  branch[320]=4;
  const auto ends=model.snapshots;
  test_value(session.run(branch,{},collect));
  test_require(model.checkpoints==2 && model.snapshots==ends+1 &&
               model.copies.back().size()==575,"a full 256-token suffix still earns an end snapshot");
}

// A long read keeps its state after the piece that passes 8192 tokens.
void long_reads() {
  for (const auto& [chunk, first] : {std::pair<uint32_t, size_t>{1024, 8192}, {1000, 9000}}) {
    ScriptModel model;
    model.chunk = chunk;
    model.script = {0};
    Session session(model, 32768, [](int32_t t) { return t == 0; });
    SamplingParams params;
    params.temperature = 0;
    test_value(session.run(std::vector<uint32_t>(20000, 1), params, [](int32_t) -> Result<bool> { return true; }));
    test_require(model.checkpoints == 2 && model.snapshots == 1 && model.copies.size() == 3 && model.copies[0].size() == first &&
        model.copies[1].size() == 2 * first && model.copies[2].size() == 19999, "kept every 8192 or so, and at the end");
    size_t before = 0, short_pieces = 0;  // pieces holds where each one ends
    for (const size_t at : model.pieces) short_pieces += at - std::exchange(before, at) != chunk;
    test_require(short_pieces == 2, "only the last two pieces are short");
  }
}

// Two pieces at once save reads; where a prompt is split otherwise, and what is kept, stays the same.
void paired_reads() {
  std::vector<std::vector<uint32_t>> copies[2];
  std::vector<size_t> pieces[2];
  for (const bool paired : {false, true}) {
    ScriptModel model;
    model.pair = paired ? 2048 : 0;
    model.script = {0};
    SequenceScheduler scheduler;
    ScheduledModel scheduled(model, scheduler);
    Session session(scheduled, 32768, [](int32_t t) { return t == 0; });
    SamplingParams params;
    params.temperature = 0;
    test_value(session.run(std::vector<uint32_t>(20000, 1), params, [](int32_t) -> Result<bool> { return true; }));
    copies[paired] = model.copies;
    pieces[paired] = model.pieces;
  }
  test_require(copies[0] == copies[1], "the same checkpoints");
  test_require(pieces[1].size() == 12 && pieces[1][0] == 2048 && pieces[1][8] == 18432 && pieces[1][9] == 19456,
      "a single full piece follows the last pair");
  for (const size_t at : pieces[1]) test_require(std::ranges::contains(pieces[0], at), "no new split");
}

// The first message after the leading system blocks: the anchor position for a conversation's shared start.
void conversation_starts() {
  static constexpr uint32_t mark = 1000, system = 7, user = 8, reply = 9, newline = 10;
  const std::vector<std::vector<uint32_t>> roles{{system, newline}};
  const auto place = [&](std::vector<std::vector<uint32_t>> messages) {
    std::vector<uint32_t> prompt;
    for (const auto& message : messages) {
      prompt.push_back(mark);
      prompt.insert(prompt.end(), message.begin(), message.end());
    }
    prompt.push_back(mark);  // the reply's opening
    prompt.push_back(reply);
    return conversation_start(prompt, message_starts(prompt, mark), roles);
  };
  const std::vector<uint32_t> sys{system, newline, 1, 1}, usr{user, newline, 2};
  test_require(place({sys}) == 0, "only a system message");
  test_require(place({sys, usr}) == 5, "system then user");
  test_require(place({sys, sys, usr}) == 10, "two leading system blocks");
  test_require(place({usr, sys}) == 0, "no leading system message");
  test_require(place({usr}) == 0 && place({}) == 0, "no system message");
  test_require(place({{system, 1, 2}, usr}) == 0, "a message starting with the role word is not a role");
  test_require(place({{system}, usr}) == 0, "the role needs its newline");
  test_require(place({sys, usr, sys, usr}) == 5, "later system messages do not extend the lead");

  const std::vector<uint32_t> prompt{mark, system, newline, 1, mark, user, mark, reply};
  test_require(conversation_start({}, {}, roles) == 0, "empty prompt");
  test_require(conversation_start(prompt, {}, roles) == 0, "no starts");
  test_require(conversation_start(prompt, std::vector<size_t>{0, 4, 6}, {}) == 0, "no roles");
  test_require(conversation_start(prompt, std::vector<size_t>{0, 40, 50}, roles) == 0, "starts out of range");
  test_require(conversation_start(prompt, std::vector<size_t>{7, 12}, roles) == 0, "a role cut off by the prompt end");
  test_require(conversation_start(prompt, std::vector<size_t>{0, 4, 6}, roles) == 4, "valid starts");

  const auto engine = fake_engine();
  const auto starts = [&](std::string_view json) {
    const auto request = test_value(engine.encode_chat(std::string(json)));
    const std::vector<uint32_t> tokens(request.tokens.begin(), request.tokens.end());
    return engine.message_starts(tokens).conversation_start;
  };
  test_require(starts(R"({"messages":[{"role":"system","content":"abc"},{"role":"user","content":"hi"}]})") == 5,
               "the fake engine skips a system message");
  test_require(starts(R"({"messages":[{"role":"developer","content":"a"},{"role":"system","content":"b"},{"role":"user","content":"hi"}]})") == 6,
               "and a developer message");
  test_require(starts(R"({"messages":[{"role":"user","content":"hi"}]})") == 0, "a user message leads nothing");
  test_require(starts(R"({"messages":[{"role":"system","content":"abc"}]})") == 0, "a system message alone");
}

// The conversation start (after the system prompt) is kept as an anchor, reusing the message split when it lands there.
void anchor_checkpoints() {
  static constexpr uint32_t mark = 1000;
  const MessageStarts starts = [](std::span<const uint32_t> prompt) {
    auto at = message_starts(prompt, mark);
    return PromptMessages{at, at.size() > 2 ? at[1] : 0};
  };
  const auto message = [](std::vector<uint32_t>& prompt, size_t length, uint32_t word) {
    prompt.push_back(mark);
    prompt.insert(prompt.end(), length - 1, word);
  };
  const auto build = [&](std::vector<size_t> lengths) {
    std::vector<uint32_t> prompt;
    for (size_t i = 0; i < lengths.size(); ++i) message(prompt, lengths[i], uint32_t(i + 1));
    message(prompt, 3, 9);  // the reply's opening
    return prompt;
  };
  const TokenSink collect = [](int32_t) -> Result<bool> { return true; };
  struct Read { std::vector<size_t> pieces, anchors; size_t copies; };
  const auto read = [&](const std::vector<uint32_t>& prompt, bool on, uint32_t width = 0) {
    ScriptModel model;
    model.refuse_rewind = true;
    model.width = width;
    model.script = {5, 6, 0};
    PromptCache cache;
    cache.start_prompt = on;
    Session session(model, 4096, [](int32_t t) { return t == 0; }, cache, starts);
    test_value(session.run(prompt, {}, collect));
    return Read{model.pieces, model.anchors, model.copies.size()};
  };

  const auto first = build({300, 100});  // conversation and last message both begin at 296 after rounding
  const auto same_on = read(first, true), same_off = read(first, false);
  test_require(same_on.anchors == std::vector<size_t>{296} && same_on.pieces == same_off.pieces &&
               same_on.copies == same_off.copies && same_off.anchors.empty(),
               "an anchor on the message split adds a flag, not a split or a capture");

  const auto cold = build({300, 500, 100});  // the last message begins at 800
  const auto on = read(cold, true), off = read(cold, false);
  test_require(on.anchors == std::vector<size_t>{296} && on.pieces.size() == off.pieces.size() + 1 &&
               on.copies == off.copies + 1 && off.anchors.empty(), "an earlier conversation start adds one split");
  auto without_anchor = on.pieces;
  std::erase(without_anchor, 296u);
  test_require(without_anchor == off.pieces, "the other pieces are unchanged");
  const auto drafted = read(cold, true, 2);
  test_require(drafted.anchors == std::vector<size_t>{296}, "a draft width still keeps the anchor");

  // A read resumed at the message start, past the anchor, keeps none.
  ScriptModel model;
  model.refuse_rewind = true;
  model.script = {5, 6, 0};
  PromptCache cache;
  cache.start_prompt = true;
  Session session(model, 4096, [](int32_t t) { return t == 0; }, cache, starts);
  test_value(session.run(cold, {}, collect));
  auto edited = cold;
  edited[850] = 7;
  model.anchors.clear();
  const auto resumed = test_value(session.run(edited, {}, collect));
  test_require(resumed.start == Start::snapshot && resumed.cached_tokens >= 296 && model.anchors.empty(),
               "a resumed read past the anchor takes none");

  test_require(read(build({100, 100, 100}), true).anchors.empty(), "no anchor below 256 tokens");
  const auto lone = build({400});
  test_require(read(lone, true).anchors.empty(), "no conversation start, no anchor");
}

// A checkpoint where the last message begins: editing that message need not read what came before it again.
void message_checkpoints() {
  static constexpr uint32_t mark = 1000;  // begins each message and the reply's opening
  const auto message = [](std::vector<uint32_t>& prompt, size_t length, uint32_t word) {
    prompt.push_back(mark);
    prompt.insert(prompt.end(), length - 1, word);
  };
  const MessageStarts starts = [](std::span<const uint32_t> prompt) { return PromptMessages{message_starts(prompt, mark), 0}; };
  ScriptModel model;
  model.refuse_rewind = true;
  model.chunk = 64;  // the checkpoint falls inside a chunk
  model.script = {5, 6, 0};
  Session session(model, 4096, [](int32_t t) { return t == 0; }, {}, starts);
  SamplingParams params;
  params.temperature = 0;
  const TokenSink collect = [](int32_t) -> Result<bool> { return true; };
  std::vector<uint32_t> history;
  message(history, 323, 1);  // not a multiple of 8
  auto prompt = history;
  message(prompt, 40, 2);
  message(prompt, 3, 3);  // the reply's opening
  const auto first = test_value(session.run(prompt, params, collect));
  test_require(first.snapshot_taken && model.checkpoints == 1 && model.snapshots == 1, "both are taken");
  test_require(model.copies[0].size() == 320 && model.copies[1].size() == prompt.size() - 1,
      "one where the last message begins, one before the last token");
  test_require(first.checkpoints == 2 && first.checkpoint_bytes == 200, "what the model keeps is reported");
  // Only the last message can be the prompt's tail: what ends before it starts says so, so that a checkpoint there
  // holds what a cold read computes, wherever a longer or shorter last message ends.
  test_require(model.fed_to.size() > 2 && std::ranges::all_of(model.fed_to, [&](const auto& feed) {
    return feed.second == (feed.first <= 320 ? SIZE_MAX : prompt.size() - feed.first);
  }), "every piece says how much of the prompt's tail follows it");

  auto edited = history;
  message(edited, 40, 4);
  message(edited, 3, 3);
  model.fed = 0;
  model.pieces.clear();
  const auto after_edit = test_value(session.run(edited, params, collect));
  test_require(after_edit.start == Start::snapshot && after_edit.cached_tokens == 320 && model.fed == 46 && model.resets == 0,
      "an edited last message resumes from where it begins");
  test_require(model.checkpoints == 1, "a checkpoint that was restored is kept");
  // A cold read of the same prompt is split at the same places past the resume point.
  ScriptModel cold;
  cold.chunk = 64;
  cold.script = {0};
  Session fresh(cold, 4096, [](int32_t t) { return t == 0; }, {}, starts);
  test_value(fresh.run(edited, params, collect));
  test_require(std::ranges::equal(model.pieces, std::span(cold.pieces).last(model.pieces.size())) && cold.pieces.size() > model.pieces.size(),
      "a resumed read is split as a cold one");

  // Turns keep a checkpoint each, so an earlier message can be edited too.
  auto second = prompt;
  second.insert(second.end(), {5, 6});
  message(second, 30, 7);
  const size_t second_start = second.size() - 30;
  message(second, 3, 3);
  test_value(session.run(second, params, collect));
  auto third = second;
  third.insert(third.end(), {5, 6});
  message(third, 30, 8);
  message(third, 3, 3);
  test_value(session.run(third, params, collect));
  auto older = std::vector<uint32_t>(second.begin(), second.begin() + std::ptrdiff_t(second_start));
  message(older, 20, 9);
  message(older, 3, 3);
  const auto edited_older = test_value(session.run(older, params, collect));
  // The conversation went on past the rounded place, so the checkpoint is where that message began exactly.
  test_require(edited_older.start == Start::snapshot && edited_older.cached_tokens == second_start,
      "an edit of an earlier message resumes where that message began");

  // Another conversation in between does not lose this one's checkpoints.
  std::vector<uint32_t> other;
  message(other, 300, 11);
  test_value(session.run(other, params, collect));
  test_require(test_value(session.run(edited, params, collect)).cached_tokens == 320, "a conversation is taken up again");

  // A short history is cheap to read again.
  ScriptModel small;
  small.script = {0};
  Session brief(small, 4096, [](int32_t t) { return t == 0; }, {}, starts);
  std::vector<uint32_t> chat;
  message(chat, 100, 1);
  message(chat, 300, 2);
  message(chat, 3, 3);
  test_value(brief.run(chat, params, collect));
  test_require(small.checkpoints == 0 && small.snapshots == 1, "no checkpoint after a short history");
}

// --prompt-cache: a new process restores the saved sequence when the first request extends it.
void cached_sessions() {
  std::map<std::string, std::vector<uint32_t>> disk;
  SamplingParams params;
  params.temperature = 0;
  std::vector<int32_t> out;
  const TokenSink collect = [&](int32_t t) -> Result<bool> { out.push_back(t); return true; };
  const std::vector<uint32_t> first{1, 2, 3};
  {
    ScriptModel model;
    model.disk = &disk;
    model.script = {5, 6, 0};
    Session session(model, 32, [](int32_t t) { return t == 0; }, {"cache", false});
    test_value(session.run(first, params, collect));
    test_require(disk.empty(), "nothing is saved until asked");
    test_ok(session.save());
    test_require(disk.at("cache").size() >= 3 && disk.at("cache")[0] == 1, "the sequence is saved");
  }
  const auto saved = disk.at("cache");
  ScriptModel model;
  model.disk = &disk;
  model.script = {7, 0};
  Session session(model, 32, [](int32_t t) { return t == 0; }, {"cache", false});
  std::vector<uint32_t> second = saved;
  second.push_back(9);
  const auto done = test_value(session.run(second, params, collect));
  test_require(done.cached_tokens == saved.size() && model.fed == 1, "the first request restores the file");
  std::vector<uint32_t> other{4, 4, 4, 4};
  const auto missed = test_value(session.run(other, params, collect));
  test_require(!missed.cached_tokens, "later requests do not read the file again");

  // Saving after every reply, for a model whose state follows the conversation.
  std::map<std::string, std::vector<uint32_t>> every;
  ScriptModel kept;
  kept.disk = &every;
  kept.script = {5, 0};
  Session eager(kept, 32, [](int32_t t) { return t == 0; }, {"cache", true});
  test_value(eager.run(first, params, collect));
  test_require(every.contains("cache"), "--prompt-cache-all saves after the reply");
}

void interrupted_sessions() {
  ScriptModel model;
  model.script = {5, 6, 0};
  model.chunk = 4;
  Session session(model, 64, [](int32_t t) { return t == 0; });
  const std::vector<uint32_t> prompt(10, 1);
  std::vector<int32_t> out;
  const TokenSink collect = [&](int32_t t) -> Result<bool> { out.push_back(t); return true; };
  SamplingParams params;
  params.temperature = 0;
  int checks = 2;
  auto done = test_value(session.run(prompt, params, collect, [&] { return checks-- > 0; }));
  test_require(done.interrupted && out.empty() && model.fed == 8, "prefill stops between chunks");
  done = test_value(session.run(prompt, params, collect));
  test_require(!done.interrupted && done.cached_tokens == 8 && model.fed == 10, "fed chunks are reused");
}

void truncated_tool_replies() {
  const std::string complete = "<tool_call>\n<function=f>\n</function>\n</tool_call>";
  const std::string partial = "<tool_call>\n<function=g>\n<parameter=command>\necho unfinished";
  for (const bool stream : {false, true}) {
    for (const bool first_complete : {false, true}) {
      ServeApi server(fake_engine(), {});
      const std::string prefix = first_complete ? complete : "";
      const auto limit = prefix.size() + partial.size();
      const std::string reply = prefix + partial + "\n</parameter>\n</function>\n</tool_call>";
      Recorder out;
      server.handle(post("/v1/chat/completions", "{\"messages\":[{\"role\":\"user\",\"content\":" +
          json_quote(reply) + "}],\"max_tokens\":" + std::to_string(limit) +
          ",\"tools\":[{\"function\":{\"name\":\"f\"}},{\"function\":{\"name\":\"g\"}}],\"stream\":" +
          (stream ? "true" : "false") + "}"), out);
      std::string response = out.body;
      for (const auto& event : out.events) response += event;
      test_require(out.status == 200 && has(response, R"("finish_reason":"length")"),
          "a completed call must not hide a later truncated call");
      test_require(has(response, R"("name":"f")") == first_complete && !has(response, R"("name":"g")") &&
          !has(response, "unfinished"), "only complete calls are delivered at the token limit");
      if (stream) test_require(out.ended && out.events.back() == "[DONE]", "a truncated stream still ends");
    }
  }
}

void api() {
  test_require(!fake_engine().encode_chat(R"({"messages":[]})"), "the fake engine refuses a chat of no messages");
  ServeApi server(fake_engine(256), {});
  Recorder health;
  server.handle({"GET", "/health", "", "", "localhost", ""}, health);
  test_require(health.status == 200, "health");
  Recorder models;
  server.handle({"GET", "/v1/models", "", "", "[::1]:1", ""}, models);
  test_require(models.status == 200 && has(models.body, "\"zero-fake\""), "models");

  Recorder whole;
  server.handle(post("/v1/chat/completions", R"({"messages":[{"role":"user","content":"hi there"}]})"), whole);
  simdjson::dom::parser parser;
  simdjson::dom::element root;
  test_require(whole.status == 200 && !parser.parse(whole.body).get(root), "chat reply is JSON");
  std::string_view content, finish;
  test_require(!root["choices"].at(0)["message"]["content"].get(content) && content == "hi there", "echo");
  test_require(!root["choices"].at(0)["finish_reason"].get(finish) && finish == "stop", "finish");
  uint64_t total = 0;
  test_require(!root["usage"]["total_tokens"].get(total) && total > 16, "usage");
  // llama.cpp's timings object: tokens, milliseconds and tokens per second of the prompt and of the reply.
  uint64_t predicted = 0, prompt_n = 0, cache_n = 9;
  double prompt_ms = -1, per_second = -1;
  test_require(!root["timings"]["predicted_n"].get(predicted) && predicted > 0 && !root["timings"]["prompt_n"].get(prompt_n) &&
      prompt_n > 0 && !root["timings"]["cache_n"].get(cache_n) && cache_n == 0 && !root["timings"]["prompt_ms"].get(prompt_ms) &&
      prompt_ms >= 0 && !root["timings"]["predicted_per_second"].get(per_second) && per_second >= 0, "timings");

  Recorder props;
  server.handle({"GET", "/props", "", "", "localhost", ""}, props);
  simdjson::dom::parser props_parser;
  simdjson::dom::element props_root;
  uint64_t n_ctx = 0;
  std::string_view alias;
  test_require(props.status == 200 && !props_parser.parse(props.body).get(props_root) &&
      !props_root["default_generation_settings"]["n_ctx"].get(n_ctx) && n_ctx > 0 && !props_root["model_alias"].get(alias) &&
      alias == "zero-fake", "props");

  Recorder stream;
  server.handle(post("/v1/chat/completions", R"({"messages":[{"role":"user",
      "content":"<think>a</think>b<tool_call>\n<function=f>\n</function>\n</tool_call>"}],
      "tools":[{"function":{"name":"f"}}],"stream":true,"stream_options":{"include_usage":true}})"), stream);
  test_require(stream.ended && stream.events.size() > 4 && stream.events.back() == "[DONE]", "stream ends");
  std::string all;
  for (const auto& e : stream.events) all += e;
  test_require(has(all, R"("role":"assistant")") && has(all, R"("reasoning_content":"a")") &&
      has(all, R"("content":"b")") && has(all, R"("name":"f","arguments":"{}")") &&
      has(all, R"("finish_reason":"tool_calls")") && has(all, R"("completion_tokens")"), "stream parts");

  Recorder stopped;
  server.handle(post("/v1/chat/completions", R"({"messages":[{"role":"user","content":"one two"}],"stop":" t"})"), stopped);
  test_require(has(stopped.body, R"("content":"one")") && has(stopped.body, R"("finish_reason":"stop")"), "stop string");
  Recorder raw;
  server.handle(post("/v1/completions", R"({"prompt":"abc","max_tokens":2})"), raw);
  test_require(has(raw.body, R"("text":"ab")") && has(raw.body, R"("finish_reason":"length")"), "completions");

  Recorder metrics;
  server.handle({"GET", "/metrics", "", "", "localhost", ""}, metrics);
  test_require(metrics.status == 200 && has(metrics.body, "# TYPE zero_requests_finished_total counter") &&
      has(metrics.body, "zero_requests_finished_total{finish_reason=\"stop\"} 3") &&
      has(metrics.body, "zero_requests_finished_total{finish_reason=\"length\"} 1") &&
      has(metrics.body, "zero_time_to_first_token_seconds_bucket{le=\"+Inf\"} 4") &&
      has(metrics.body, "zero_requests_running 0") && has(metrics.body, "zero_requests_waiting 0") &&
      has(metrics.body, "zero_max_context_tokens") && has(metrics.body, "zero_generation_tokens_total"), "metrics");

  // A client that left while queued or during the prompt costs no generation.
  Recorder left;
  left.alive_calls = 0;
  server.handle(post("/v1/chat/completions", R"({"messages":[{"role":"user","content":"abc"}]})"), left);
  test_require(left.status == 0 && left.body.empty(), "nothing is sent to a gone client");
  Recorder leaving;
  leaving.alive_calls = 3;
  server.handle(post("/v1/chat/completions", R"({"messages":[{"role":"user","content":"abcdefgh"}]})"), leaving);
  test_require(leaving.status == 0, "a reply is abandoned midway");
  Recorder gone;
  gone.alive_events = 2;
  server.handle(post("/v1/chat/completions", R"({"messages":[{"role":"user","content":"abcdef"}],"stream":true})"), gone);
  test_require(gone.events.size() == 2, "a closed client ends the reply");

  const auto status = [&](const HttpCall& call) {
    Recorder r;
    server.handle(call, r);
    test_require(r.status == 200 || has(r.body, "\"error\""), "errors have a body");
    return r.status;
  };
  test_require(status(post("/nowhere", "{}")) == 404, "unknown route");
  test_require(status({"GET", "/v1/chat/completions", "", "", "localhost", ""}) == 405, "method");
  test_require(status(post("/v1/chat/completions", "{")) == 400, "bad JSON");
  auto call = post("/v1/chat/completions", R"({"messages":[{"role":"user","content":"x"}]})");
  call.content_type = "text/plain";
  test_require(status(call) == 415, "a cross-site form post is refused");
  call.content_type = "application/json; charset=utf-8";
  call.host = "attacker.example";
  test_require(status(call) == 403, "a rebound host name is refused");
  for (const char* host : {"[::1]evil.example", "[::1].example:80"}) {
    call.host = host;
    test_require(status(call) == 403, std::string("accepted Host ") + host);
  }
  call.host = "[::1]:8080";
  call.content_type = "application/jsonfoo";
  test_require(status(call) == 415, "a content type that only starts like JSON is refused");
  // A stop string that completes after a tool call cuts the call too; one that does not leaves it.
  const auto around_call = [&](std::string_view after) {
    Recorder r;
    server.handle(post("/v1/chat/completions", "{\"messages\":[{\"role\":\"user\",\"content\":"
        "\"x ST<tool_call>\\n<function=f>\\n</function>\\n</tool_call>" + std::string(after) +
        "\"}],\"tools\":[{\"function\":{\"name\":\"f\"}}],\"stop\":\"STOP\"}"), r);
    return r.body;
  };
  const auto cut = around_call("OP");
  test_require(has(cut, R"("content":"x ")") && !has(cut, "tool_calls"), "a call past the stop string was kept");
  const auto kept = around_call("AY");
  test_require(has(kept, R"("content":"x STAY")") && has(kept, R"("name":"f")"), "a call was lost");
  Recorder overflow;
  server.handle(post("/v1/completions", "{\"prompt\":\"" + std::string(300, 'a') + "\"}"), overflow);
  test_require(overflow.status == 400 && has(overflow.body, "context_length_exceeded"), "context overflow");

  ServeApi locked(fake_engine(), {"secret", {}, false, false});
  Recorder denied, allowed;
  locked.handle({"GET", "/v1/models", "Bearer nope", "", "box", ""}, denied);
  locked.handle({"GET", "/v1/models", "Bearer secret", "", "box", ""}, allowed);
  test_require(denied.status == 401 && allowed.status == 200, "API key");
}
}

int main() {
  json_strings();
  requests();
  thinking_prompts();
  chatml_controls();
  tagged_replies();
  stop_strings();
  device_stats();
  metric_families();
  sessions();
  sampled_drafting();
  draft_counts();
  snapshot_sessions();
  checkpoint_places();
  long_reads();
  paired_reads();
  observed_forks();
  placement_variants();
  conversation_starts();
  anchor_checkpoints();
  message_checkpoints();
  cached_sessions();
  interrupted_sessions();
  api();
  truncated_tool_replies();
  template_string_methods();
  std::cout << "serve tests passed\n";
}
