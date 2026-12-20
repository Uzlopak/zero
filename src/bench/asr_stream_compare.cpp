#include "core/status.hpp"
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
  uint64_t run = 0, frames = 0, reused = 0, pcm = 0, kv = 0, revised = 0;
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
  size_t late = 0;
  for (const auto &run : runs) {
    double total = 0, finish = 0;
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
        maxpartial = std::max(maxpartial, lag);
        late += lag > 2000;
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
[[nodiscard]] Status run(int argc, char **argv) {
  std::string path, ref, clip;
  for (int i = 1; i < argc; ++i) {
    std::string_view x = argv[i];
    if (x == "--help" || x == "-h") {
      std::cout << "usage: asr_stream_compare DATA [--reference FILE --clip NAME]\n";
      return {};
    }
    if (x == "--reference" || x == "--clip") {
      if (++i == argc)
        return failure("missing option value");
      (x == "--reference" ? ref : clip) = argv[i];
    } else if (path.empty())
      path = x;
    else
      return failure("unknown option");
  }
  if (path.empty())
    return failure("missing data");
  ZERO_ASSIGN(data, read(path, false));
  std::map<std::pair<std::string, uint64_t>, std::vector<Event>> groups;
  for (auto &e : data)
    groups[{e.mode, e.run}].push_back(std::move(e));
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
    std::vector<std::vector<Event>> selected;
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
      selected.push_back(it->second);
    }
    summary(mode, selected);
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
  std::cout << "Matched " << baseline.size() << " events per run\n";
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
