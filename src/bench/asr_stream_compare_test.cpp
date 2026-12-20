#include "bench/media_test.hpp"
#include "core/test_support.hpp"
#include <array>
#include <cmath>
#include <format>
#include <string>
#include <vector>

namespace {
using namespace zero;
using namespace zero::media_test;
struct Event {
  std::string mode, text, ids = "[0,42]", language = "English";
  int run = 0, frames = 32000, time = 10, reused = 0, pcm = 64000, kv = 0, revised = 0;
  bool final = false, exhausted = false;
  std::string json() const {
    return std::format(
        R"({{"mode":"{}","run":{},"frames":{},"final":{},"text":"{}","ids":{},"language":"{}","exhausted":{},"update_ms":{},"reused_rows":{},"retained_pcm_bytes":{},"retained_kv_bytes":{},"revised_bytes":{}}})",
        mode, run, frames, final, text, ids, language, exhausted, time, reused, pcm, kv, revised);
  }
  std::string reference(std::string_view clip) const {
    return std::format(R"({{"clip":"{}","frames":{},"final":{},"text":"{}","ids":{},"language":"{}"}})", clip,
                       frames, final, text, ids, language);
  }
};
std::vector<Event> paired() {
  std::vector<Event> result;
  for (int run = 0; run < 2; ++run)
    for (const std::string mode : {"replay", "reuse"})
      for (int i = 0; i < 3; ++i) {
        const int frames = std::array{32000, 64000, 64337}[size_t(i)];
        result.push_back({.mode = mode,
                          .text = std::array{"first", "second", "last"}[size_t(i)],
                          .ids = std::format("[{},42]", i),
                          .run = run,
                          .frames = frames,
                          .time = (i + 1) * 10 + run,
                          .reused = mode == "reuse" && i == 1 ? 12 : 0,
                          .pcm = i == 2 ? 0 : frames * 2,
                          .kv = mode == "reuse" && i != 2 ? 900 : 0,
                          .revised = i,
                          .final = i == 2});
      }
  return result;
}
Output check(const TempDir& dir, const std::vector<Event>& events, std::vector<std::string> extra = {}) {
  std::string jsonl;
  for (const auto& event : events) jsonl += event.json() + "\n";
  const auto path = dir.path + "/bench.jsonl";
  write(path, jsonl);
  std::vector<std::string> args{MEDIA_TOOL_PATH, path};
  args.insert(args.end(), extra.begin(), extra.end());
  return run(args);
}
Output check_raw(const TempDir& dir, const std::vector<Event>& events, std::string_view from, std::string_view to) {
  std::string jsonl;
  for (const auto& event : events) jsonl += event.json() + "\n";
  const auto pos = jsonl.find(from);
  test_require(pos != std::string::npos, "fixture substitution");
  jsonl.replace(pos, from.size(), to);
  const auto path = dir.path + "/bench.jsonl";
  write(path, jsonl);
  return run({MEDIA_TOOL_PATH, path});
}
void rejected(const Output& o, std::string_view reason, bool stdout_text = false) {
  test_require(o.code != 0, "comparison must fail");
  test_require((stdout_text ? o.out : o.err).contains(reason), reason);
}
} // namespace
int main() {
  TempDir dir;
  auto all = paired();
  auto ok = check(dir, all);
  test_require(ok.code == 0 && ok.out.contains("Matched 3 events per run"), "valid pairs");
  const auto words = dir.path + "/words.txt", part = dir.path + "/bench.jsonl";
  write(words, "last last");
  auto joined = run({MEDIA_TOOL_PATH, "--windows", words, part, part});
  test_require(joined.code == 0 && joined.out.contains(R"("distance":0)") &&
               joined.out.contains(R"("repeated_words":["last"])"), "score one final transcript per window");
  auto cut = all;
  for (auto& e : cut) {
    if (e.frames == 64000) e.text = "last";
    if (e.final) e.text = "last last";
  }
  auto committed = [&](bool change) {
    std::string log;
    for (auto e : cut) {
      if (change && e.final) e.text = "lost last";
      const auto prefix = e.frames >= 64000 ? "\"committed_frames\":63000,\"committed_bytes\":4," :
                                             "\"committed_frames\":0,\"committed_bytes\":0,";
      log += "{" + std::string(prefix) + e.json().substr(1) + "\n";
    }
    write(part, log);
    return run({MEDIA_TOOL_PATH, "--windows", words, part});
  };
  auto scored = committed(false);
  test_require(scored.code == 0 && scored.out.contains(R"("repeated_words":["last"])"),
               "score the actual internal join once");
  rejected(committed(true), "committed prefix");
  std::string sequence;
  for (auto window : {0, 1})
    for (const auto& event : all)
      sequence += "{\"window\":" + std::to_string(window) + "," + event.json().substr(1) + "\n";
  write(part, sequence);
  auto combined = run({MEDIA_TOOL_PATH, "--windows", words, part});
  test_require(combined.code == 0 && combined.out == joined.out &&
               combined.out.contains(R"("median_total_ms": 123.0)"), "combine consecutive independent streams");
  test_require(run({MEDIA_TOOL_PATH, part}).code != 0, "multiple windows require a join comparison");
  write(part, "{\"window\":1," + all.front().json().substr(1));
  rejected(run({MEDIA_TOOL_PATH, "--windows", words, part}), "missing stream window");
  auto different = all;
  different.back().text = "drift";
  rejected(check(dir, different), "differs", true);
  test_require(run({MEDIA_TOOL_PATH, "--windows", words, part}).code != 0, "reject unverified window");
  for (auto s : {R"("runs": 2)", R"("reused_updates": 2)", R"("peak_retained_kv_bytes": 900)",
                 R"("peak_retained_pcm_bytes": 128000)", R"("max_revised_bytes": 2)", R"("median_total_ms": 61.5)",
                 R"("real_time_factor": 0.0153)", R"("partial_max_ms": 21)", R"("partial_over_2s_count": 0)"})
    test_require(ok.out.contains(s), s);
  auto slow = all;
  slow[3].time = 2000;
  slow[4].time = 2001;
  auto deadlines = check(dir, slow);
  test_require(deadlines.code == 0 && deadlines.out.contains(R"("partial_max_ms": 2001)") &&
               deadlines.out.contains(R"("partial_over_2s_count": 1)"), "partial deadline summary");
  auto misses = paired();
  for (auto& e : misses) {
    if (e.mode != "reuse") continue;
    if (e.final) e.time = 3100;
    else if (e.frames == 64000) {
      e.time = 2100;
      if (e.run == 1) e.reused = 0;
    }
  }
  auto breakdown = check(dir, misses);
  test_require(breakdown.code == 0 && breakdown.out.contains(R"("reused_over_2s_count": 1)") &&
               breakdown.out.contains(R"("rebuilt_updates": 1, "rebuilt_over_2s_count": 1)") &&
               breakdown.out.contains(R"("first_late_audio_s": 4.0)") &&
               breakdown.out.contains(R"("longest_late_streak": 1)"),
               "distinguish slow cached hops and rebuilds, excluding initial cache creation and final events");
  for (const auto* duration : {"-1", "NaN", "Infinity", "-Infinity", "1e9999", "true", "null"})
    rejected(check_raw(dir, all, R"("update_ms":10)", std::string("\"update_ms\":") + duration), "invalid update_ms");
  auto late = all;
  late.back().time = -1;
  rejected(check(dir, late), "invalid update_ms");
  for (const auto* field : {"final", "exhausted"}) {
    const auto from = std::string("\"") + field + "\":false";
    const auto to = std::string("\"") + field + "\":0";
    rejected(check_raw(dir, all, from, to), "invalid event flag");
  }
  auto truncated = all;
  std::erase_if(truncated, [](const auto& e) { return e.run == 1 && e.final; });
  rejected(check(dir, truncated), "incomplete final");
  auto short_audio = all;
  std::erase_if(short_audio, [](const auto& e) { return !e.final; });
  for (auto& e : short_audio) e.frames = 201;
  auto short_result = check(dir, short_audio);
  test_require(short_result.code == 0 && short_result.out.contains(R"("partial_max_ms": null)") &&
               short_result.out.contains(R"("partial_over_2s_count": 0)"), "no partial deadline samples");
  auto backlog = all;
  for (auto& e : backlog) {
    if (e.final) e.frames = 64000;
    if (e.mode == "replay" && e.run == 0 && e.frames == 32000) e.time = 3900;
    if (e.mode == "replay" && e.run == 0 && e.frames == 64000 && !e.final) e.time = 1500;
  }
  auto queued = check(dir, backlog);
  test_require(queued.code == 0 && queued.out.contains(R"("simulated_max_queue_ms": 3400.0)") &&
               queued.out.contains(R"("first_late_audio_s": 2.0)") &&
               queued.out.contains(R"("longest_late_streak": 2)") &&
               queued.out.contains(R"("simulated_max_partial_lag_ms": 3900.0)") &&
               queued.out.contains(R"("simulated_late_partials": 2)") &&
               queued.out.contains(R"("simulated_max_final_lag_ms": 3430.0)"), "simulated exact-hop backlog");
  auto recovered = backlog;
  for (auto& e : recovered) {
    if (e.mode == "replay" && e.run == 0 && e.frames == 32000) e.time = 2500;
    if (e.mode == "replay" && e.run == 0 && e.frames == 64000 && !e.final) e.time = 100;
  }
  for (size_t i = recovered.size(); i-- > 0;) if (recovered[i].final) {
    recovered[i].frames = 96337;
    auto next = recovered[i];
    next.frames = 96000; next.final = false; next.time = 100; next.pcm = 192000;
    recovered.insert(recovered.begin() + static_cast<std::ptrdiff_t>(i), next);
  }
  auto recovered_result = check(dir, recovered);
  test_require(recovered_result.code == 0 &&
               recovered_result.out.contains(R"("simulated_max_queue_ms": 500.0)") &&
               recovered_result.out.contains(R"("simulated_max_final_lag_ms": 109.938)"),
               "simulated backlog recovers and resets between runs");
  auto bad = all;
  std::erase_if(bad, [](const auto& e) { return e.mode == "reuse"; });
  rejected(check(dir, bad), "expected a replay/reuse pair");
  bad = all;
  std::erase_if(bad, [](const auto& e) { return e.mode == "reuse" && e.run == 1 && e.frames == 64000; });
  rejected(check(dir, bad), "reuse 1 has 2 events, expected 3");
  bad = all;
  std::erase_if(bad, [](const auto& e) { return e.mode == "replay" && e.run == 0; });
  rejected(check(dir, bad), "missing replay data");
  bad = all;
  bad[1].frames = 63000;
  rejected(check(dir, bad), "incorrect hop sequence");
  for (int i = 0; i < 4; ++i) {
    bad = all;
    auto& e = bad.back();
    if (i == 0) e.ids = "[999]";
    if (i == 1) e.exhausted = true;
    if (i == 2) e.language = "German";
    if (i == 3) e.text = "different";
    auto result = check(dir, bad);
    rejected(result, "reuse 1 event 2 at 64337 frames", true);
    test_require(result.out.contains(std::array{"ids", "exhausted", "language", "text"}[size_t(i)]),
                 "difference field");
    test_require(result.err.contains("1 differing events"), "difference count");
  }
  for (bool kv : {false, true}) {
    bad = all;
    auto& e = bad[5];
    if (kv)
      e.kv = 1;
    else
      e.pcm = 1;
    rejected(check(dir, bad), "retained storage on close");
  }
  const auto ref = dir.path + "/ref.jsonl";
  std::string entries;
  for (size_t i = 0; i < 3; ++i) {
    auto e = all[i];
    e.text = "wrong";
    entries += e.reference("other.wav") + "\n";
  }
  for (size_t i = 0; i < 3; ++i) entries += all[i].reference("jfk.wav") + "\n";
  write(ref, entries);
  test_require(check(dir, all, {"--reference", ref, "--clip", "jfk.wav"}).code == 0, "clip reference");
  auto malformed = entries;
  const auto flag = malformed.find("\"final\":false");
  test_require(flag != std::string::npos, "reference flag fixture");
  malformed.replace(flag, std::string("\"final\":false").size(), "\"final\":0");
  write(ref, malformed);
  rejected(check(dir, all, {"--reference", ref, "--clip", "other.wav"}), "invalid event flag");
  write(ref, entries);
  auto altered = all[2];
  altered.ids = "[99]";
  entries.clear();
  for (size_t i = 0; i < 2; ++i) entries += all[i].reference("jfk.wav") + "\n";
  entries += altered.reference("jfk.wav") + "\n";
  write(ref, entries);
  rejected(check(dir, all, {"--reference", ref, "--clip", "jfk.wav"}),
           "jfk.wav event 2 at 64337 frames differs in ['ids']", true);
  rejected(check(dir, all, {"--reference", ref, "--clip", "absent.wav"}), "absent.wav has 3 events, expected 0");
  rejected(check(dir, all, {"--reference", ref}), "--reference requires --clip");
}
