#include "cli/connect.hpp"
#include "cli/connect_json.hpp"
#include "cli/connect_apps.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iostream>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>

namespace {
using namespace zero;
using namespace zero::cli;
namespace fs = std::filesystem;
using Args = std::initializer_list<std::string_view>;

Result<int> run(Args args) { return run_connect({args.begin(), args.size()}); }

struct Capture {
  int code = 0;
  std::string out, err;
};

Capture capture(const std::function<Result<int>(Args)>& operation, Args args) {
  int out_pipe[2]{}, err_pipe[2]{};
  test_require(pipe(out_pipe) == 0 && pipe(err_pipe) == 0, "capture pipes");
  std::cout.flush();
  std::cerr.flush();
  const int saved_out = dup(STDOUT_FILENO), saved_err = dup(STDERR_FILENO);
  test_require(saved_out >= 0 && saved_err >= 0, "duplicate standard streams");
  test_require(dup2(out_pipe[1], STDOUT_FILENO) >= 0 && dup2(err_pipe[1], STDERR_FILENO) >= 0, "redirect streams");
  close(out_pipe[1]);
  close(err_pipe[1]);
  Capture captured;
  const auto result = operation(args);
  captured.code = result ? *result : 2;
  if (!result) captured.err += "RESULT ERROR: " + result.error().message + "\n";
  std::cout.flush();
  std::cerr.flush();
  dup2(saved_out, STDOUT_FILENO);
  dup2(saved_err, STDERR_FILENO);
  close(saved_out);
  close(saved_err);
  char block[1024];
  for (ssize_t n; (n = read(out_pipe[0], block, sizeof block)) > 0;) captured.out.append(block, size_t(n));
  for (ssize_t n; (n = read(err_pipe[0], block, sizeof block)) > 0;) captured.err.append(block, size_t(n));
  close(out_pipe[0]);
  close(err_pipe[0]);
  return captured;
}

std::string read_file_text(const fs::path& path) {
  std::ifstream input(path, std::ios::binary);
  return {std::istreambuf_iterator<char>(input), std::istreambuf_iterator<char>()};
}

size_t count_backups(const fs::path& directory) {
  size_t count = 0;
  std::error_code ec;
  for (const auto& entry : fs::directory_iterator(directory, ec)) {
    if (entry.path().filename().string().find(".zero-bak-") != std::string::npos) ++count;
  }
  test_require(!ec, "list backup files");
  return count;
}

struct Fixture {
  fs::path root, home, bin, log;
  Fixture() {
    char name[] = "/tmp/zero-connect-test-XXXXXX";
    test_require(mkdtemp(name) != nullptr, "temporary fixture directory");
    root = name;
    home = root / "home";
    bin = root / "bin";
    log = root / "requests.log";
    std::error_code ec;
    fs::create_directories(home, ec);
    fs::create_directories(bin, ec);
    test_require(!ec, "fixture directories");
    const fs::path curl = bin / "curl";
    std::ofstream out(curl);
    out << R"CURL(#!/bin/sh
out= url= data=
while [ "$#" -gt 0 ]; do
  case "$1" in
    --output) out="$2"; shift 2;;
    --url) url="$2"; shift 2;;
    --data-binary) data="${2#@}"; shift 2;;
    --write-out|--proto|--noproxy|--connect-timeout|--max-time|--request|--header) shift 2;;
    *) shift;;
  esac
done
if [ -n "$ZERO_TEST_CURL_DOWN" ]; then exit 7; fi
if [ -n "$ZERO_TEST_CURL_LOG" ]; then printf '%s\n' "$url" >> "$ZERO_TEST_CURL_LOG"; fi
status=200
case "$url" in
  */v1/v1/*) status=404; body='{}';;
  */v1/models)
    body='{"object":"list","data":[{"id":"zero-agent","context_length":262144,"architecture":{"input_modalities":["text","image"]}}]}';;
  */v1/chat/completions)
    if grep -q '"tools"' "$data"; then
      if [ "$ZERO_TEST_CURL_FAIL" = tool ]; then
        body='{"choices":[{"message":{"content":"no tool"}}]}'
      else
        body='{"choices":[{"message":{"tool_calls":[{"type":"function","function":{"name":"echo","arguments":"{\"word\":\"hello\"}"}}]}}]}'
      fi
    else
      if [ "$ZERO_TEST_CURL_FAIL" = prompt ]; then
        body='{"choices":[{"message":{"content":"nope"}}]}'
      else
        body='{"choices":[{"message":{"content":"ok"}}]}'
      fi
    fi;;
  */v1/responses)
    if grep -q '"tools"' "$data"; then
      if [ "$ZERO_TEST_CURL_FAIL" = tool ]; then
        body='{"output":[{"type":"message","content":[{"type":"output_text","text":"no tool"}]}]}'
      else
        body='{"output":[{"type":"function_call","name":"echo","arguments":"{\"word\":\"hello\"}"}]}'
      fi
    else
      if [ "$ZERO_TEST_CURL_FAIL" = prompt ]; then
        body='{"output":[{"type":"message","content":[{"type":"output_text","text":"nope"}]}]}'
      else
        body='{"output":[{"type":"message","content":[{"type":"output_text","text":"ok"}]}]}'
      fi
    fi;;
  */v1/messages)
    if grep -q '"tools"' "$data"; then
      if [ "$ZERO_TEST_CURL_FAIL" = tool ]; then
        body='{"content":[{"type":"text","text":"no tool"}]}'
      else
        body='{"content":[{"type":"tool_use","name":"echo","input":{"word":"hello"}}]}'
      fi
    else
      if [ "$ZERO_TEST_CURL_FAIL" = prompt ]; then
        body='{"content":[{"type":"text","text":"nope"}]}'
      else
        body='{"content":[{"type":"text","text":"ok"}]}'
      fi
    fi;;
  *) status=404; body='{}';;
esac
printf '%s' "$body" > "$out"
printf '%s' "$status"
)CURL";
    out.close();
    test_require(!chmod(curl.c_str(), 0700), "executable curl fixture");
    const auto home_string = home.string();
    const auto path = (bin / ":").string() + "/usr/bin:/bin";
    test_require(!setenv("HOME", home_string.c_str(), 1) && !setenv("PATH", path.c_str(), 1), "fixture environment");
    unsetenv("ZERO_TEST_CURL_DOWN");
    unsetenv("ZERO_TEST_CURL_FAIL");
    unsetenv("ZERO_TEST_CURL_LOG");
  }
  ~Fixture() {
    std::error_code ec;
    fs::remove_all(root, ec);
  }
  fs::path config() const { return home / ".config/opencode/opencode.json"; }
  fs::path claude_config() const { return home / ".claude/settings.json"; }
};

void test_roots_and_config() {
  test_require(test_value(server_root("http://127.0.0.1:8080/v1")) == "http://127.0.0.1:8080", "root strips /v1");
  test_require(test_value(server_root("https://example.test/")) == "https://example.test", "root strips slash");
  for (const auto* bad : {"ftp://host", "http://", "http://host/path", "http://host/a b", "http://host\r\n"})
    test_require(!server_root(bad), "invalid server URL rejected");

  test_require(harnesses().size() == 8, "eight apps offered");
  test_require(find_harness("claude") == find_harness("claude-code") && find_harness("claude") != nullptr,
               "claude alias resolves to claude-code");
  test_require(find_harness("oh-my-pi") != nullptr && find_harness("hermes-agent") != nullptr, "other aliases resolve");

  ConnectTarget target;
  target.url = "http://127.0.0.1:8080";
  target.key = "sk-test-secret";
  target.model = "zero-agent";
  target.context = 32768;
  target.vision = true;
  const auto& opencode = *find_harness("opencode");
  const auto opencode_files = render_files(opencode, target);
  test_require(opencode_files.size() == 1 && opencode_files[0].merge, "opencode config merges");
  const auto text = opencode_files[0].text;
  test_require(bool(parse_json(text)), "generated OpenCode config is valid JSON");
  test_require(text.contains("\"baseURL\": \"http://127.0.0.1:8080/v1\"") &&
               text.contains("\"apiKey\": \"sk-test-secret\"") &&
               text.contains("\"modelID\": \"zero-agent\"") &&
               text.contains("\"context\": 32768") &&
               text.contains("\"input\": [\"text\",\"image\"]") &&
               text.contains("\"background\": false"),
               "OpenCode config fields");
  target.key.clear();
  target.vision = false;
  const auto plain = render_files(opencode, target)[0].text;
  test_require(!plain.contains("apiKey") && plain.contains("\"input\": [\"text\"]"), "key omitted and text-only capabilities");
  test_require(mask_key("key=sk-test-secret!", "sk-test-secret").find("sk-test-secret") == std::string::npos,
               "mask hides the key");
  test_require(mask_key("no key here", "sk-test-secret") == "no key here", "mask leaves text without the key alone");

  target.key = "sk-test-secret";
  target.vision = true;
  target.context = 8192;
  for (const auto& app : harnesses()) {
    const auto files = render_files(app, target);
    test_require(!files.empty(), "every app renders at least one file");
    bool mentions_address = false;
    for (const auto& file : files) {
      if (file.kind == "json") test_require(bool(parse_json(file.text)), "JSON harness config is valid JSON");
      if (file.text.contains("/v1") || file.text.contains("ANTHROPIC_BASE_URL") ||
          app.kind == AppKind::omp || app.kind == AppKind::hermes)
        mentions_address = true;
    }
    if (app.kind != AppKind::opencode) test_require(mentions_address, "config mentions server address");
  }
  const auto& codex = *find_harness("codex");
  test_require(render_files(codex, target)[0].text.contains("wire_api = \"responses\"") &&
               render_env(codex, target)[0].first == "ZERO_API_KEY", "Codex uses the responses API");
  // Zero takes function tools only: Codex 0.179 also sends namespace and hosted tools unless these are off.
  const auto toml = render_files(codex, target)[0].text;
  test_require(toml.contains("web_search = \"disabled\"") &&
               toml.contains("goals = false") &&
               toml.contains("[tools.experimental_request_user_input]\nenabled = false"),
               "Codex sends function tools only");
  test_require(toml.contains("remote_compaction = \"v2\"") && toml.contains("[agents]\nenabled = false") &&
               !toml.contains("multi_agent"), "Codex compacts on the server, without the deprecated agent flag");
  const auto& claude = *find_harness("claude-code");
  const auto claude_files = render_files(claude, target);
  // The attribution line starts the system prompt and changes after compaction, which would void the whole cache.
  test_require(claude_files[0].text.contains("\"CLAUDE_CODE_ATTRIBUTION_HEADER\": \"0\""), "Claude Code keeps its prompt cacheable");
  test_require(claude_files.size() == 1 && claude_files[0].text.contains("\"ANTHROPIC_BASE_URL\": \"http://127.0.0.1:8080\""),
               "Claude Code config points at the server root without /v1");
  bool simple = false;
  for (const auto& [name, value] : render_env(claude, target)) {
    if (name == "ANTHROPIC_BASE_URL") test_require(value == "http://127.0.0.1:8080", "Claude base URL omits /v1");
    if (name == "CLAUDE_CODE_MAX_CONTEXT_TOKENS") test_require(value == "8192", "Claude context variable");
    if (name == "CLAUDE_CODE_SIMPLE") simple = true;
  }
  test_require(simple, "Claude Code uses its simple prompt for small windows");
}

void test_json_merge() {
  const auto merged = test_value(merge_json_text(
      R"({"theme":"dark","providers":{"other":{"name":"Other"},"zero":{"name":"Old","settings":{"extra":true}}}})",
      R"({"providers":{"zero":{"name":"Zero","settings":{"baseURL":"http://x/v1"}}}})"));
  test_require(bool(parse_json(merged)), "merged config is valid JSON");
  test_require(merged.contains("\"theme\": \"dark\"") && merged.contains("\"other\"") &&
               merged.contains("\"extra\": true") && merged.contains("\"name\": \"Zero\"") &&
               merged.contains("\"baseURL\": \"http://x/v1\""),
               "merge keeps old keys and applies new values");
  test_require(!merge_json_text("{broken", "{}"), "invalid old JSON is rejected by the merge helper");
}

void test_cli_and_detection() {
  Fixture fixture;
  const auto list = capture([](Args args) { return run(args); }, {});
  test_require(list.code == 0 && list.out.contains("opencode") && list.out.contains("claude-code") &&
               list.out.contains("openclaw") && list.out.contains("Vendor tested"), "app listing");
  const auto json_list = capture([](Args args) { return run(args); }, {"--output", "json"});
  test_require(json_list.code == 0 && json_list.out.contains("\"harnesses\"") &&
               json_list.out.contains("\"claude-code\"") && bool(parse_json(json_list.out)), "JSON app listing");
  const auto unknown = capture([](Args args) { return run(args); }, {"opencode", "--url", "http://127.0.0.1:1", "--bogus"});
  test_require(unknown.code == 2, "unknown option rejected");
  const auto bad_ctx = capture([](Args args) { return run(args); }, {"opencode", "--context", "0"});
  test_require(bad_ctx.code == 2, "zero context rejected");
  const auto bad_app = capture([](Args args) { return run(args); }, {"claud"});
  test_require(bad_app.code == 2 && bad_app.err.contains("Did you mean 'claude'?"), "misspelled app suggests the nearest name");

  setenv("ZERO_TEST_CURL_LOG", fixture.log.string().c_str(), 1);
  const auto detected = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--output", "json"});
  test_require(detected.code == 0 && bool(parse_json(detected.out)), "detected JSON output is valid");
  test_require(detected.out.contains("\"detected\":true") && detected.out.contains("\"context\":262144") &&
               detected.out.contains("\"vision\":true") && detected.out.contains("http://example.test:1234/v1") &&
               detected.out.contains("zero-agent"), "metadata from the running server fills the config");
  const auto requests = read_file_text(fixture.log);
  test_require(requests == "http://example.test:1234/v1/models\n", "detection requests /v1/models once without a doubled /v1");

  const auto claude = capture([](Args args) { return run(args); },
      {"claude", "--url", "http://example.test:1234", "--output", "json"});
  test_require(claude.code == 0 && claude.out.contains("\"harness\":\"claude-code\"") &&
               claude.out.contains("\"ANTHROPIC_BASE_URL\"") && claude.out.contains("\"CLAUDE_CODE_MAX_OUTPUT_TOKENS\""),
               "claude alias renders Claude Code");
  const auto codex = capture([](Args args) { return run(args); },
      {"codex", "--url", "http://example.test:1234", "--output", "json"});
  test_require(codex.code == 0 && codex.out.contains("\"harness\":\"codex\"") &&
               codex.out.contains("config.toml") && codex.out.contains("ZERO_API_KEY"), "Codex renders a TOML config");

  const auto masked = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--key", "secret-key-123456", "--output", "json"});
  test_require(masked.code == 0 && masked.out.find("secret-key-123456") == std::string::npos &&
               masked.out.find("\xe2\x80\xa2") != std::string::npos, "JSON masks the API key");
  const auto revealed = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--key", "secret-key-123456", "--show-key", "--output", "json"});
  test_require(revealed.code == 0 && revealed.out.find("secret-key-123456") != std::string::npos, "show-key reveals it");
  const auto masked_claude = capture([](Args args) { return run(args); },
      {"claude", "--url", "http://example.test:1234", "--key", "secret-key-123456", "--output", "json"});
  test_require(masked_claude.code == 0 && masked_claude.out.find("secret-key-123456") == std::string::npos &&
               masked_claude.out.find("sk-test") == std::string::npos, "JSON masks the key in env and file");
  test_require(masked_claude.out.find("\xe2\x80\xa2") != std::string::npos, "masked Claude key uses bullets");

  setenv("ZERO_TEST_CURL_DOWN", "1", 1);
  const auto down = capture([](Args args) { return run(args); }, {"opencode"});
  test_require(down.code == 0 && down.out.contains("No running Zero server was found") &&
               down.out.contains("\"context\": 32768"), "no server falls back to defaults with a warning");
  unsetenv("ZERO_TEST_CURL_DOWN");
  unsetenv("ZERO_TEST_CURL_LOG");
}

void test_write_contract() {
  Fixture fixture;
  const auto blocked = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--write"});
  test_require(blocked.code == 2 && blocked.err.contains("--write asks first") && !fs::exists(fixture.config()),
               "pipe without --yes refuses to write");

  const auto dry = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--write", "--dry-run", "--yes", "--output", "json"});
  test_require(dry.code == 0 && dry.out.contains("would_create") && dry.out.contains("\"dry_run\":true") &&
               !fs::exists(fixture.config()), "dry run previews without writing");

  std::error_code ec;
  fs::create_directories(fixture.config().parent_path(), ec);
  test_require(!ec, "create opencode config directory");
  {
    std::ofstream existing(fixture.config());
    existing << R"({"theme":"dark","providers":{"other":{"name":"Other"}}})";
  }
  const auto write = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--write", "--yes", "--output", "json"});
  test_require(write.code == 0 && write.out.contains("\"action\":\"merged\"") && write.out.contains("\"backup\":"),
               "write merges and backs up");
  const auto written = read_file_text(fixture.config());
  test_require(written.contains("\"theme\": \"dark\"") && written.contains("\"other\"") &&
               written.contains("\"modelID\": \"zero-agent\"") && written.contains("\"context\": 262144"),
               "merged file keeps old settings and adds zero");
  test_require(count_backups(fixture.config().parent_path()) == 1, "one backup made");

  const auto unchanged = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--write", "--yes", "--if-unchanged", "--output", "json"});
  test_require(unchanged.code == 0 && unchanged.out.contains("\"action\":\"unchanged\"") &&
               count_backups(fixture.config().parent_path()) == 1, "if-unchanged leaves identical file and no backup");

  const auto replaced = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--key", "new-key-123456", "--write", "--yes",
       "--if-unchanged", "--output", "json"});
  test_require(replaced.code == 0 && replaced.out.contains("\"action\":\"merged\"") &&
               count_backups(fixture.config().parent_path()) == 2 &&
               read_file_text(fixture.config()).contains("new-key-123456"), "changed content merges with backup");

  fs::create_directories(fixture.claude_config().parent_path(), ec);
  test_require(!ec, "create Claude config directory");
  {
    std::ofstream existing(fixture.claude_config());
    existing << R"({"theme":"dark","env":{"KEEP_ME":"1"}})";
  }
  const auto claude_write = capture([](Args args) { return run(args); },
      {"claude-code", "--url", "http://example.test:1234", "--write", "--yes", "--output", "json"});
  test_require(claude_write.code == 0 && bool(parse_json(claude_write.out)) &&
               claude_write.out.contains("\"action\":\"merged\"") && fs::exists(fixture.claude_config()),
               "Claude Code write succeeds and reports JSON");
  const auto claude_text = read_file_text(fixture.claude_config());
  test_require(claude_text.contains("\"KEEP_ME\": \"1\"") && claude_text.contains("\"ANTHROPIC_MODEL\": \"zero-agent\"") &&
               claude_text.contains("\"theme\": \"dark\""), "Claude settings merge keeps old env and keys");
  test_require(count_backups(fixture.claude_config().parent_path()) == 1, "Claude write keeps a backup");
}

void test_check_contract() {
  Fixture fixture;
  setenv("ZERO_TEST_CURL_LOG", fixture.log.string().c_str(), 1);
  const auto passed = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--check", "--output", "json"});
  test_require(passed.code == 0 && passed.out.contains("\"checked_server\"") &&
               passed.out.contains("\"ok\":true") && passed.out.contains("the server returned the echo tool call"),
               "check passes on prompt and tool call");

  const auto claude = capture([](Args args) { return run(args); },
      {"claude-code", "--url", "http://example.test:1234", "--check", "--output", "json"});
  test_require(claude.code == 0 && claude.out.contains("\"harness\":\"claude-code\"") &&
               claude.out.contains("\"checks\":[{\"name\":\"prompt\",\"ok\":true") &&
               claude.out.contains("the server returned the echo tool call"),
               "Claude check uses the messages wire format");
  const auto codex = capture([](Args args) { return run(args); },
      {"codex", "--url", "http://example.test:1234", "--check", "--output", "json"});
  test_require(codex.code == 0 && codex.out.contains("\"harness\":\"codex\"") &&
               codex.out.contains("\"checks\":[{\"name\":\"prompt\",\"ok\":true"),
               "Codex check uses the responses wire format");
  const auto requests = read_file_text(fixture.log);
  test_require(requests.find("/v1/messages\n") != std::string::npos &&
               requests.find("/v1/responses\n") != std::string::npos &&
               requests.find("/v1/chat/completions\n") != std::string::npos &&
               requests.find("/v1/v1/") == std::string::npos, "checks hit each app's endpoint without doubled /v1");

  setenv("ZERO_TEST_CURL_FAIL", "tool", 1);
  const auto failed = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--check", "--write", "--yes", "--output", "json"});
  test_require(failed.code == 1 && failed.out.contains("\"ok\":false") &&
               failed.out.contains("\"written\":[]") && !fs::exists(fixture.config()),
               "failed check writes nothing");
  const auto human_failed = capture([](Args args) { return run(args); },
      {"opencode", "--url", "http://example.test:1234", "--check"});
  test_require(human_failed.code == 1 && human_failed.out.contains("FAIL tool call") &&
               human_failed.out.find("zero: The server answered") == std::string::npos,
               "human failed check reports FAIL and exits 1");
  unsetenv("ZERO_TEST_CURL_FAIL");
  unsetenv("ZERO_TEST_CURL_LOG");
}

// Every app re-sends the same system prompt and tools; the start cache resumes after them.
void test_start_cache_note() {
  const ConnectTarget target{"http://127.0.0.1:8080", "", "qwen4", 65536, false};
  for (const auto& app : harnesses()) {
    const auto notes = render_limits(app, target);
    test_require(std::ranges::any_of(notes, [](const std::string& note) {
                   return note.find("--start-prompt-cache --start-cache-dir") != std::string::npos;
                 }),
                 "recommend the start cache for " + std::string(app.id));
  }
}
}

int main() {
  test_roots_and_config();
  test_json_merge();
  test_cli_and_detection();
  test_write_contract();
  test_check_contract();
  test_start_cache_note();
  std::cout << "connect tests passed\n";
}
