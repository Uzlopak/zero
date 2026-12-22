// The server's side of the disk cache: the write after a reply, and listing, previewing and deleting.
#include "serve/dashboard.hpp"
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"

#include <sstream>

using namespace zero;
using namespace zero::serve;
namespace {
// Answers nothing: the reply ends at once.
struct Writing : ServeModel {
  unsigned& writes;
  explicit Writing(unsigned& count) : writes(count) {}
  Status configure(const SamplingParams&) override { return {}; }
  Status feed(std::span<const uint32_t>, size_t) override { return {}; }
  Result<int32_t> select(std::span<const uint32_t>) override { return 256; }
  Status rewind(uint32_t) override { return {}; }
  Status write_through() override { ++writes; return {}; }
};

CacheListing listing() {
  CacheListing out{3u << 20, 8u << 20, 0, 0, {}};
  CachedConversation row{false, 7, 2u << 20, 1700000000, {'o', 'l', 'd', 256, 'n', 'e', 'w', ' ', 'q', 'u', 'e', 's', 't', 'i', 'o', 'n', 257}};
  out.rows.push_back(row);
  row.tokens = {'x', 'y'};
  row.bytes = 1u << 20;
  out.rows.push_back(row);
  return out;
}

void server() {
  unsigned writes = 0;
  std::vector<uint64_t> removed;
  auto engine = fake_engine(512);
  engine.model = std::make_unique<Writing>(writes);
  engine.cache_browser = {listing, [&](const CachedConversation& row) -> Status {
    removed.push_back(row.key());
    return {};
  }};
  ServeApi api(std::move(engine), {});
  for (const bool stream : {false, true}) {
    ApiTestResponse response;
    api.handle({"POST", "/v1/chat/completions", "", "application/json", "localhost",
                std::string(R"({"messages":[{"role":"user","content":"hi"}],"stream":)") + (stream ? "true}" : "false}")},
               response);
  }
  test_require(writes == 2, "each delivered reply is written through, without a session ID");

  const auto listed = api.cache_listing();
  test_require(listed.rows.size() == 2 && listed.rows[0].key() != listed.rows[1].key(), "rows have their own names");
  const auto preview = api.cache_preview(listed.rows[0]);
  test_require(preview.contains("new question") && !preview.contains("old"), "the last message: " + preview);
  test_ok(api.cache_remove(listed.rows[1]));
  test_require(removed == std::vector{listed.rows[1].key()}, "removed by the server");
}

void view() {
  std::ostringstream log;
  Dashboard dashboard(log, [] { View view; view.width = 100, view.height = 30; return view; });
  Overview now;
  now.cache = listing();
  dashboard.show(now);
  dashboard.input("8");
  test_require(dashboard.tab() == Tab::cache && !dashboard.take_action(), "the eighth tab");
  auto from = log.str().size();
  dashboard.input("\x1b[B");
  const auto frame = log.str().substr(from);
  for (const auto* text : {"Cache", "conversation", "2.0 MiB", "3.0 MiB of 8.0 MiB", "Enter", "d delete"})
    test_require(frame.contains(text), std::string("shows ") + text + ": " + frame);
  test_require(!frame.contains("question"), "no prompt text in the list");

  dashboard.input("\r");
  auto action = dashboard.take_action();
  test_require(action && action->kind == CacheAction::Kind::preview && action->row == now.cache.rows[1].key(),
               "Enter asks for the selected row's text");
  dashboard.preview("SECRETPROMPT");
  test_require(log.str().contains("SECRETPROMPT"), "shown in the tab");
  from = log.str().size();
  dashboard.input("7");
  dashboard.input("8");
  test_require(!log.str().substr(from).contains("SECRETPROMPT"), "leaving the tab drops it");

  dashboard.input("d");
  test_require(!dashboard.take_action() && log.str().contains("y to delete"), "asks first");
  dashboard.input("n");
  dashboard.input("y");
  test_require(!dashboard.take_action(), "any other key cancels");
  dashboard.input("dy");
  action = dashboard.take_action();
  test_require(action && action->kind == CacheAction::Kind::remove && action->row == now.cache.rows[1].key(), "confirmed");
  dashboard.input("Dy");
  action = dashboard.take_action();
  test_require(action && action->kind == CacheAction::Kind::remove_all, "every row");
}
}

int main() {
  server();
  view();
}
