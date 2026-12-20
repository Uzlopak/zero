#include "core/status.hpp"
#include "core/file_read.hpp"
#include "bench/asr_segment_sweep_align.hpp"
#include <algorithm>
#include <cmath>
#include <format>
#include <fstream>
#include <iostream>
#include <map>
#include <simdjson.h>
#include <vector>

namespace {
using namespace zero;
struct Event {
  std::string mode, text, language, clip;
  std::vector<int64_t> ids;
  uint64_t run = 0, window = 0, frames = 0, reused = 0, pcm = 0, kv = 0, revised = 0;
  uint64_t committed = 0, bytes = 0;
  bool final = false, exhausted = false;
  double ms = 0;
};
[[nodiscard]] Result<std::vector<Event>> read(const std::string &path, bool ref, std::string_view clip = {}) {
  std::ifstream in(path);
  if (!in)
    return failure("cannot open " + path, ErrorCode::io);
  std::vector<Event> out;
  std::string line;
  while (std::getline(in, line)) {
    simdjson::dom::parser p;
    simdjson::dom::element d;
    Event e;
    std::string_view text, language, mode, which;
    if (p.parse(line).get(d))
      return failure("invalid update_ms or JSON");
    if (ref) {
      if (d["clip"].get(which))
        return failure("invalid reference clip");
      if (which != clip)
        continue;
      e.clip = which;
    }
    if (d["final"].get(e.final) || (!ref && d["exhausted"].get(e.exhausted)))
      return failure("invalid event flag");
    if (d["frames"].get(e.frames) || e.frames > 1200u * 16000u)
      return failure("invalid event frame count");
    if (d["text"].get(text) || d["language"].get(language))
      return failure("invalid event text");
    e.text = text;
    e.language = language;
    simdjson::dom::array ids;
    if (d["ids"].get(ids))
      return failure("invalid event IDs");
    for (auto id : ids) {
      int64_t n;
      if (id.get(n))
        return failure("invalid event IDs");
      e.ids.push_back(n);
    }
    if (!ref) {
      if (d["update_ms"].get(e.ms) || !std::isfinite(e.ms) || e.ms < 0)
        return failure("invalid update_ms");
      if (d["mode"].get(mode) || (mode != "replay" && mode != "reuse") || d["run"].get(e.run))
        return failure("invalid event mode or run");
      if (d["window"].error() != simdjson::NO_SUCH_FIELD && d["window"].get(e.window))
        return failure("invalid stream window");
      if (d["committed_frames"].error() != simdjson::NO_SUCH_FIELD ||
          d["committed_bytes"].error() != simdjson::NO_SUCH_FIELD) {
        if (d["committed_frames"].get(e.committed) || d["committed_bytes"].get(e.bytes) ||
            e.committed > e.frames || e.bytes > text.size() ||
            (e.bytes < text.size() && (uint8_t(text[e.bytes]) & 0xc0) == 0x80))
          return failure("invalid committed prefix");
      }
      if (d["reused_rows"].get(e.reused) || d["retained_pcm_bytes"].get(e.pcm) ||
          d["retained_kv_bytes"].get(e.kv) || d["revised_bytes"].get(e.revised))
        return failure("invalid resource data");
      e.mode = mode;
    }
    out.push_back(std::move(e));
  }
  if (!in.eof())
    return failure("cannot read " + path, ErrorCode::io);
  return out;
}
double med(std::vector<double> v) {
  std::ranges::sort(v);
  const auto n = v.size();
  return n % 2 ? v[n / 2] : (v[n / 2 - 1] + v[n / 2]) / 2;
}
std::string number(double v) {
  auto s = std::format("{}", v);
  if (!s.contains('.') && !s.contains('e'))
    s += ".0";
  return s;
}
std::string rounded(double v) {
  auto s = std::format("{:.3f}", v);
  while (s.size() > 2 && s.back() == '0' && s[s.size() - 2] != '.')
    s.pop_back();
  return s;
}
void summary(std::string_view mode, const std::vector<std::vector<Event>> &runs) {
  std::vector<double> times, totals, first, last;
  uint64_t reused = 0, revised = 0, kv = 0, pcm = 0;
  double maxq = 0, maxpartial = 0, maxfinal = 0;
  size_t late = 0, longest = 0, slow_reused = 0, rebuilt = 0, slow_rebuilt = 0;
  uint64_t first_late = 0;
  for (const auto &run : runs) {
    double total = 0, finish = 0;
    size_t streak = 0;
    bool had_cache = false;
    first.push_back(run.front().ms);
    last.push_back(run.back().ms);
    for (const auto &e : run) {
      total += e.ms;
      revised = std::max(revised, e.revised);
      kv = std::max(kv, e.kv);
      pcm = std::max(pcm, e.pcm);
      const double arrival = double(e.frames) / 16.0, start = std::max(arrival, finish);
      maxq = std::max(maxq, start - arrival);
      finish = start + e.ms;
      const double lag = finish - arrival;
      if (e.final)
        maxfinal = std::max(maxfinal, lag);
      else {
        times.push_back(e.ms);
        reused += e.reused > 0;
        if (e.reused) {
          slow_reused += e.ms > 2000;
        } else if (had_cache && e.kv) {
          ++rebuilt;
          slow_rebuilt += e.ms > 2000;
        }
        had_cache = e.kv > 0;
        maxpartial = std::max(maxpartial, lag);
        if (lag > 2000) {
          if (!first_late || e.frames < first_late) first_late = e.frames;
          longest = std::max(longest, ++streak);
          ++late;
        } else {
          streak = 0;
        }
      }
    }
    totals.push_back(total);
  }
  std::ranges::sort(times);
  const double t = med(totals);
  std::cout << std::format(
      "{{\"mode\": \"{}\", \"runs\": {}, \"median_total_ms\": {}, \"real_time_factor\": {:.4f}, ", mode,
      runs.size(), rounded(t), t / (double(runs[0].back().frames) / 16));
  const auto optional = [](double n, bool has) { return has ? number(n) : std::string("null"); };
  std::cout << std::format(
      "\"first_partial_ms\": {}, \"final_ms\": {}, \"partial_p50_ms\": {}, \"partial_p95_ms\": {}, "
      "\"partial_max_ms\": {}, \"partial_over_2s_count\": {}, ",
      optional(med(first), !times.empty()), number(med(last)),
      optional(times.empty() ? 0 : med(times), !times.empty()),
      optional(times.empty() ? 0 : times[size_t(std::ceil(.95 * double(times.size()))) - 1], !times.empty()),
      optional(times.empty() ? 0 : times.back(), !times.empty()),
      std::ranges::count_if(times, [](double n) { return n > 2000; }));
  std::cout << std::format(
      "\"reused_over_2s_count\": {}, \"rebuilt_updates\": {}, \"rebuilt_over_2s_count\": {}, "
      "\"first_late_audio_s\": {}, \"longest_late_streak\": {}, ",
      slow_reused, rebuilt, slow_rebuilt, optional(double(first_late) / 16000, first_late != 0), longest);
  std::cout << std::format(
      "\"reused_updates\": {}, \"max_revised_bytes\": {}, \"peak_retained_kv_bytes\": {}, "
      "\"peak_retained_pcm_bytes\": {}, \"simulated_max_queue_ms\": {}, \"simulated_max_partial_lag_ms\": "
      "{}, \"simulated_late_partials\": {}, \"simulated_max_final_lag_ms\": {}}}\n",
      reused, revised, kv, pcm, rounded(maxq), times.empty() ? "null" : rounded(maxpartial), late,
      rounded(maxfinal));
}
[[nodiscard]] Result<size_t> compare(const std::vector<Event> &a, const std::vector<Event> &b,
                                     std::string_view name, bool reference) {
  if (a.size() != b.size())
    return failure(std::format("{} has {} events, expected {}", name, a.size(), b.size()));
  size_t errors = 0;
  for (size_t i = 0; i < a.size(); ++i) {
    const auto &x = a[i];
    const auto &y = b[i];
    std::vector<std::string_view> changed;
    if (x.frames != y.frames)
      changed.push_back("frames");
    if (!reference && (x.committed != y.committed || x.bytes != y.bytes))
      changed.push_back("committed prefix");
    if (x.final != y.final)
      changed.push_back("final");
    if (x.text != y.text)
      changed.push_back("text");
    if (x.ids != y.ids)
      changed.push_back("ids");
    if (x.language != y.language)
      changed.push_back("language");
    if (!reference && x.exhausted != y.exhausted)
      changed.push_back("exhausted");
    if (!changed.empty()) {
      std::cout << name << " event " << i << " at " << x.frames << " frames differs in [";
      for (size_t j = 0; j < changed.size(); ++j)
        std::cout << (j ? ", '" : "'") << changed[j] << "'";
      std::cout << "]\n  got '" << x.text << "', expected '" << y.text << "'\n";
      ++errors;
    }
  }
  return errors;
}
using Groups = std::map<std::pair<std::string, uint64_t>, std::vector<Event>>;
[[nodiscard]] Status verify(const Groups& groups, const std::string& ref, const std::string& clip) {
  if (!groups.contains({"replay", 0}))
    return failure("missing replay data, run asr_stream_bench with both");
  for (auto &[key, events] : groups)
    if (!events.back().final)
      return failure("incomplete final event in replay/reuse pair");
  auto &baseline = groups.find({"replay", 0})->second;
  const auto frames = baseline.back().frames;
  if (frames < 201)
    return failure("incorrect hop sequence or finalization");
  size_t index = 0;
  for (uint64_t f = 32000; f <= frames; f += 32000) {
    if (index >= baseline.size() || baseline[index].frames != f || baseline[index].final)
      return failure("incorrect hop sequence or finalization");
    ++index;
  }
  if (index + 1 != baseline.size() || baseline[index].frames != frames || !baseline[index].final)
    return failure("incorrect hop sequence or finalization");
  uint64_t count = 0;
  for (auto &[key, events] : groups)
    count = std::max(count, key.second + 1);
  if (count > groups.size() / 2 || groups.size() != count * 2)
    return failure("expected a replay/reuse pair for every run");
  size_t errors = 0;
  for (std::string mode : {"replay", "reuse"}) {
    for (uint64_t i = 0; i < count; ++i) {
      auto it = groups.find({mode, i});
      if (it == groups.end())
        return failure("expected a replay/reuse pair for every run");
      ZERO_ASSIGN(n, compare(it->second, baseline, std::format("{} {}", mode, i), false));
      errors += n;
      if (it->second.back().pcm || it->second.back().kv)
        return failure("retained storage on close");
      double total = 0;
      for (const auto &e : it->second)
        total += e.ms;
      if (!std::isfinite(total))
        return failure("invalid update_ms: total duration overflow");
    }
  }
  if (!ref.empty()) {
    if (clip.empty())
      return failure("--reference requires --clip");
    ZERO_ASSIGN(reference, read(ref, true, clip));
    ZERO_ASSIGN(n, compare(baseline, reference, clip, true));
    errors += n;
  }
  if (errors)
    return failure(std::format("{} differing events", errors));
  return {};
}

[[nodiscard]] Status collect_pieces(const std::vector<Event>& events, std::vector<std::string>& pieces) {
  const auto& text = events.back().text;
  uint64_t committed = 0, bytes = 0;
  for (const auto& event : events) {
    if (event.committed < committed || event.bytes < bytes || event.bytes > text.size() ||
        (event.committed == committed && event.bytes != bytes) ||
        event.text.compare(0, event.bytes, text, 0, event.bytes) != 0)
      return failure("changed committed prefix");
    if (event.committed != committed) {
      pieces.push_back(text.substr(bytes, event.bytes - bytes));
      committed = event.committed;
      bytes = event.bytes;
    }
  }
  if (committed != events.back().frames) pieces.push_back(text.substr(bytes));
  return {};
}

[[nodiscard]] Status run(int argc, char **argv) {
  std::string ref, clip, words;
  std::vector<std::string> paths;
  for (int i = 1; i < argc; ++i) {
    std::string_view x = argv[i];
    if (x == "--help" || x == "-h") {
      std::cout << "usage: asr_stream_compare DATA [--reference FILE --clip NAME]\n"
                   "       asr_stream_compare --windows WORDS.txt DATA [MORE_DATA ...]\n";
      return {};
    }
    if (x == "--reference" || x == "--clip" || x == "--windows") {
      if (++i == argc) return failure("missing option value");
      (x == "--reference" ? ref : x == "--clip" ? clip : words) = argv[i];
    } else if (!x.starts_with("--")) paths.emplace_back(x);
    else return failure("unknown option");
  }
  if (paths.empty()) return failure("missing data");
  if ((words.empty() && paths.size() != 1) || (!words.empty() && (!ref.empty() || !clip.empty())))
    return failure("use --windows with a text reference and ordered window data");
  Groups combined;
  std::vector<std::string> pieces;
  uint64_t offset = 0;
  for (const auto& path : paths) {
    ZERO_ASSIGN(data, read(path, false));
    std::map<uint64_t, Groups> windows;
    for (auto& e : data) windows[e.window][{e.mode, e.run}].push_back(std::move(e));
    if (windows.empty()) return failure("missing replay data");
    if (words.empty() && windows.size() > 1) return failure("multiple windows require --windows");
    uint64_t expected = 0;
    for (auto& [index, groups] : windows) {
      if (index != expected++) return failure("missing stream window");
      ZERO_CHECK(verify(groups, ref, clip));
      const auto& last = groups.find({"replay", 0})->second.back();
      if (!words.empty() && last.exhausted) return failure("truncated stream window");
      if (!combined.empty() && combined.size() != groups.size()) return failure("window run count changed");
      const auto frames = last.frames;
      ZERO_CHECK(collect_pieces(groups.find({"replay", 0})->second, pieces));
      // Preserve close events in the serial timeline, including the final one-second tail of a 5 s window.
      for (auto& [key, events] : groups) {
        auto& dst = combined[key];
        for (auto& event : events) {
          event.frames += offset;
          dst.push_back(std::move(event));
        }
      }
      offset += frames;
    }
  }
  for (std::string mode : {"replay", "reuse"}) {
    std::vector<std::vector<Event>> selected;
    for (auto& [key, events] : combined)
      if (key.first == mode) selected.push_back(std::move(events));
    summary(mode, selected);
    if (mode == "reuse") std::cout << "Matched " << selected.front().size() << " events per run\n";
  }
  if (!words.empty()) {
    std::ifstream input(words);
    ZERO_ASSIGN(text, read_text(input, words));
    if (text.empty()) return failure("empty word reference");
    ZERO_ASSIGN(score, asr_sweep::compare(text, pieces));
    std::cout << score << '\n';
  }
  return {};
}
} // namespace
int main(int argc, char **argv) {
  auto r = run(argc, argv);
  if (!r) {
    std::cerr << r.error().message << '\n';
    return 1;
  }
  return 0;
}
