#include "serve/dashboard.hpp"
#include "serve/overview_keys.hpp"
#include "serve/fake.hpp"
#include "serve/idle.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <format>
#include <sstream>

using namespace zero;
using namespace zero::serve;
using namespace std::chrono_literals;
namespace {
std::string joined(const std::vector<std::string>& lines) {
  std::string text;
  for (const auto& line : lines) text += line + '\n';
  return text;
}
// Columns on screen: escape sequences take none, a UTF-8 character one.
size_t columns(std::string_view line) {
  size_t n = 0;
  for (size_t i = 0; i < line.size(); ++i) {
    if (line[i] == '\x1b') { i = line.find('m', i); continue; }
    n += (static_cast<unsigned char>(line[i]) & 0xc0) != 0x80;
  }
  return n;
}
RequestRow request(std::string id) {
  RequestRow row{std::move(id), "stop"};
  row.prompt = 2000, row.cached = 500, row.generated = 40, row.prefill = 400, row.decode = 18.5;
  row.duration_ms = 2500, row.wait_ms = 20, row.queue_ms = 10, row.drafts = 10, row.accepted = 5, row.rounds = 4;
  for (const double at : {120., 130., 400.}) row.timing.observe(at);
  return row;
}
Overview server() {
  Overview now;
  now.model = "test-model";
  now.info = {{"kv", "f32"}, {"commit", "0123456789ab"}, {"draft", "mtp"}};
  now.context = 4096;
  now.running = 1, now.waiting = 1, now.stopped = 3;
  now.prompt_tokens = 1500, now.cached_tokens = 500, now.query_tokens = 2000, now.drafted = 10, now.accepted = 5;
  now.offered_at = {4, 2}, now.accepted_at = {3, 2};
  now.first_token_ms = 150;
  now.slots = {{0, true, "live-1", "answering", 4096, 1000, 600, 100, 30, Start::fresh}};
  now.queue = {{"wait-1", 1, 50}};
  for (int i = 0; i < 40; ++i) now.recent.push_back(request(std::format("req-{}", i)));
  now.experts_loaded = 12, now.expert_loads = 34;
  ExpertActivity::Phase phase{100, 10, std::vector<uint64_t>(3 * 8), std::vector<uint32_t>(3 * 8)};
  phase.counts[8 + 5] = 50;
  now.experts = ExpertActivity::Snapshot{3, 8, 2, phase, phase};
  now.device.clock_mhz = 1200;
  now.device.memory_total = 8ULL << 30, now.device.memory_available = 2ULL << 30;
  return now;
}
History history() {
  History out;
  for (int i = 0; i < 20; ++i) {
    Sample sample;
    sample.time = i, sample.prefill = i, sample.decode = i, sample.clock = 1200, sample.load = 90, sample.gpu_power = 15;
    sample.active = {"req-0"};
    out.samples.push_back(sample);
  }
  for (int i = 0; i < 60; ++i) out.log.push_back(std::format("log line {}.\twith a tab", i));
  out.log.push_back(std::string(300, 'x') + "-end");
  return out;
}
std::string show(const View& view) { return joined(overview_lines(server(), history(), 3725, view)); }
View tab(Tab which) {
  View view;
  view.width = 120, view.height = 60, view.tab = which;
  return view;
}
void frames() {
  for (size_t at = 0; at < tab_count; ++at)
    for (const size_t width : {24U, 80U, 200U})
      for (const size_t height : {5U, 14U, 70U})
        for (const bool color : {false, true}) {
          View view = tab(Tab(at));
          view.width = width, view.height = height, view.color = color;
          for (const bool inspecting : {false, true}) {
            view.inspecting = inspecting;
            const auto lines = overview_lines(server(), history(), 1, view);
            test_require(lines.size() == height && lines.back().contains("╯"), "every tab fills the screen");
            for (const auto& line : lines)
              test_require(columns(line) == width && !line.contains('\t'), "whole rows: " + line);
          }
        }
}
void expect(Tab which, std::initializer_list<const char*> parts, View view) {
  view.tab = which;
  const auto all = show(view);
  for (const auto* part : parts) test_require(all.contains(part), std::string("shows ") + part + "\n" + all);
}
void contents() {
  const auto view = tab(Tab::overview);
  expect(Tab::overview, {"test-model · f32 KV · build 01234567", "up 1:02:05", "1 running", "25% hit", "answering", "queue #1",
                         "average first token 150 ms", "p50", "req-0", "15.0 W"}, view);
  expect(Tab::requests, {"since start", "live-1", "wait-1", "queued", "req-0", "▶"}, view);
  expect(Tab::timing, {"inter-token latency", "decode stalls over 160 ms", "40 of 80 gaps", "average first token"}, view);
  expect(Tab::speculation, {"speculation · mtp", "2.25 tokens per verification pass", "accepted drafts per pass",
                            "position 2", "acceptance of the last 100"}, view);
  expect(Tab::hardware, {"power limit", "GPU clock", "compute load", "GPU power", "unavailable:"}, view);
  expect(Tab::experts, {"loaded experts 12", "cache loads since start 34", "L2", "layer 0"}, view);
  expect(Tab::log, {"-end"}, view);
  auto inspector = view;
  inspector.inspecting = true, inspector.selected = "req-0";
  inspector.height = 80;
  expect(Tab::requests, {"execution timeline", "preparation", "speculation", "20 samples", "1200 MHz", "stalls over"}, inspector);
  auto honeycomb = view;
  honeycomb.color = true;
  expect(Tab::experts, {"⬢"}, honeycomb);
  auto idle = server();
  idle.experts->prefill = idle.experts->decode = {0, 0, std::vector<uint64_t>(3 * 8), std::vector<uint32_t>(3 * 8)};
  auto unrouted = view;
  unrouted.tab = Tab::experts, unrouted.color = true, unrouted.cell = 2;
  const auto empty = joined(overview_lines(idle, history(), 1, unrouted));
  test_require(empty.contains("⬢") && empty.contains("L2") && empty.contains("0 of 0 rows (0.0%)") && !empty.contains("nan"),
               "the map is there before the first prompt: " + empty);
  // Live, queued and finished rows share their columns, so the IDs line up.
  auto list = view;
  list.tab = Tab::requests;
  const auto frame = overview_lines(server(), history(), 1, list);
  const auto starts = [&](std::string_view id) {
    for (const auto& line : frame)
      if (const auto at = line.find(std::string(id) + " "); at != std::string::npos) return columns(line.substr(0, at));
    return size_t(0);
  };
  test_require(starts("req-0") > 0 && starts("live-1") == starts("req-0") && starts("wait-1") == starts("req-0"),
               "request IDs in one column: " + joined(frame));
  auto linked = view;
  linked.links = "chat http://127.0.0.1:8080/";
  for (size_t at = 0; at < tab_count; ++at) {
    linked.tab = Tab(at);
    test_require(overview_lines(server(), history(), 1, linked).size() == linked.height, "links take a row, not the frame");
    expect(Tab(at), {"chat http://127.0.0.1:8080/"}, linked);
  }
  auto layer = view;
  layer.layer = 1;
  expect(Tab::experts, {"expert #5", "50.0%", "1 of 8 experts active", "2.00x"}, layer);
}
void keys() {
  View view = tab(Tab::overview);
  const auto now = server();
  const auto past = history();
  const auto press = [&](std::string_view typed) {
    std::string bytes(typed);
    return apply_keys(view, bytes, now, past);
  };
  test_require(press("8") && view.tab == Tab::cache && press("\t") && view.tab == Tab::overview && press("\x1b[D") && view.tab == Tab::cache && press("7") && view.tab == Tab::log &&
               press("\t") && view.tab == Tab::cache && press("1") &&
               press("7") && view.tab == Tab::log && !press("z"), "tabs");
  test_require(press("\x1b[A") && view.scroll == 1, "the log scrolls up");
  test_require(press("2") && press("\x1b[B\x1b[B") && view.selected == "req-0" && press("\r") && view.inspecting &&
               press("\x1b") && !view.inspecting, "cursor and inspector: " + view.selected);
  test_require(press("f") && view.outcome == "live", "outcome filter");
  test_require(press("/req-7\r") && view.search == "req-7" && view.tab == Tab::requests && !view.typing, "digits go to the search");
  test_require(press("t") && view.stall_ms == 320 && press("n") && view.range == 20 && press("r") && view.minutes == 15,
               "limits cycle");
  test_require(press("6\x1b[B") && view.layer == 1 && press("p") && !view.decode_phase && press("w") && view.latest_pass,
               "expert choices");
}
void pointing() {
  const auto now = server();
  const auto past = history();
  View view = tab(Tab::hardware);
  std::vector<Spot> spots;
  const auto frame = [&] { return overview_lines(now, past, 1, view, &spots); };
  const auto send = [&](std::string typed) { return apply_keys(view, typed, now, past, spots); };
  const auto click = [&](Spot::Kind kind, size_t offset, int button) {
    const auto spot = std::ranges::find(spots, kind, &Spot::kind);
    test_require(spot != spots.end(), "something to point at");
    return send(std::format("\x1b[<{};{};{}M", button, spot->x + offset + 1, spot->y + 1));
  };
  (void)frame();
  // 20 samples in a 102-column graph sit at its right end.
  test_require(click(Spot::Kind::moment, 101, 35) && view.moment == 101, "hover picks a column");
  test_require(joined(frame()).contains("pointing at 0 s ago") && joined(frame()).contains("1200 MHz 0 s ago"), joined(frame()));
  test_require(send("hh") && view.moment == 99 && joined(frame()).contains("2 s ago"), "keys move it");
  for (const auto& line : frame()) test_require(columns(line) == 120, "the mark keeps the width: " + line);
  test_require(send("\x1b") && !view.moment, "Esc lets go");
  view.tab = Tab::experts;
  view.color = false;
  const auto before = frame();
  const auto second = std::ranges::find_if(spots, [](const Spot& s) { return s.kind == Spot::Kind::expert && s.index == 1; });
  test_require(second != spots.end(), "a layer to point at");
  test_require(send(std::format("\x1b[<0;{};{}M", second->x + 5 * second->step + 1, second->y + 1)) && view.layer == 1 && view.cell == 5,
               "click picks a cell");
  const auto after = frame();
  const auto divider = [](const std::vector<std::string>& lines) {
    return std::ranges::find_if(lines, [](const auto& line) { return line.contains("─ layer "); }) - lines.begin();
  };
  test_require(divider(before) == divider(after), "pointing moves nothing");
  test_require(after[second->y].contains("L1   ") && after[second->y - 1].contains("L0  "), "one line per layer");
  test_require(joined(frame()).contains("pointing at #5: 50 of 100 rows (50.0%)") && joined(frame()).contains("@"), joined(frame()));
  test_require(click(Spot::Kind::tab, 1, 0) && view.tab == Tab::overview && !view.cell, "tabs click");
  std::string split = "\x1b[<35;4";
  test_require(!apply_keys(view, split, now, past, spots) && split == "\x1b[<35;4" && view.tab == Tab::overview,
               "a half report waits instead of typing its digits");
  test_require(send("m") && !view.mouse, "mouse off");
}
void panel() {
  std::ostringstream log;
  auto* original = log.rdbuf();
  {
    Dashboard dashboard(log, [] { View view; view.width = 100, view.height = 30; return view; });
    test_require(log.str().starts_with("\x1b[?1049h"), "takes the alternate screen");
    dashboard.show(server());
    const auto first = log.str();
    test_require(first.contains("test-model"), "drawn: " + first);
    log << "a " << "warning";
    test_require(log.str() == first, "a partial line waits");
    log << '\n';
    const auto after = log.str().substr(first.size());
    test_require(after.starts_with("\x1b[?2026h\x1b[H") && after.contains("test-model"), "redrawn with the line: " + after);
    const auto size = log.str().size();
    dashboard.input("7");
    test_require(log.str().substr(size).contains("a warning"), "a key redraws");
    log << "tail";
  }
  test_require(log.rdbuf() == original && log.str().ends_with("\x1b[?1003l\x1b[?1006l\x1b[?1049la warning\ntail"),
               "ordinary screen restored with the log");
}
void unfinished_lines() {
  std::ostringstream log;
  Dashboard dashboard(log, [] { View view; view.width = 100, view.height = 30; return view; });
  dashboard.show(server());
  log << "loading 10%\rloading 20%\rloading 30%";
  auto size = log.str().size();
  dashboard.show(server());
  const auto frame = log.str().substr(size);
  test_require(frame.contains("loading 30%") && !frame.contains("loading 10%"), "a progress line shows as it stands: " + frame);
  log << "\r\n";
  log << "next\n";
  size = log.str().size();
  dashboard.input("7");
  const auto kept = log.str().substr(size);
  test_require(kept.contains("loading 30%") && !kept.contains("loading 20%") && kept.contains("next"), kept);
}
void without_keys() {
  std::ostringstream log;
  Dashboard dashboard(log, [] { View view; view.width = 100, view.height = 30, view.keys = false; return view; });
  dashboard.show(server());
  test_require(!log.str().contains("\x1b[?1003h") && log.str().contains("keys unavailable") && !log.str().contains("m mouse"),
               "no mouse reports into a terminal that would echo them: " + log.str());
}
void server_sample() {
  auto engine = fake_engine(512, 2);
  engine.model_id = "fake-model";
  auto api = std::make_unique<ServeApi>(std::move(engine), ApiOptions{});
  ApiTestResponse response;
  api->handle({"POST", "/v1/chat/completions", "", "application/json", "localhost",
               R"({"messages":[{"role":"user","content":"hello"}]})"}, response);
  test_require(response.status == 200, "completion");
  const auto sample = api->overview();
  test_require(sample.model == "fake-model" && sample.context == 512 && sample.slots.size() == 2 && !sample.sleeping &&
               sample.stopped + sample.length == 1 && sample.generated > 0 && sample.recent.size() == 1 &&
               sample.first_token_ms && sample.queue.empty(), "sample of a served request");
  IdleServer idle(std::move(api), []() -> Result<std::unique_ptr<ServeApi>> { return failure("unused"); }, 1h);
  test_require(idle.overview().recent.size() == 1 && !idle.overview().sleeping, "live model's sample");
}
}
int main() {
  frames();
  contents();
  keys();
  pointing();
  panel();
  unfinished_lines();
  without_keys();
  server_sample();
}
