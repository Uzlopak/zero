#include "model_chat.hpp"
#include "test_support.hpp"

#include <array>
#include <iostream>
#include <sstream>
#include <vector>

namespace zero {
namespace {
void check(bool passed, std::string_view description) { test_require(passed, description); }

Result<ChatOptions> parse(std::vector<const char*> arguments) {
  arguments.insert(arguments.begin(), "zero");
  return parse_chat_options(int(arguments.size()), arguments.data());
}

void test_options() {
  const auto json = test_value(parse({"--conversation", "--model", "model", "--chat-request", "-"}));
  check(json.request == "-", "read a structured chat request from stdin");
  auto render = test_value(parse({"--conversation", "--model", "model", "--chat-request", "-",
                                  "--apply-chat-template", "--jinja-dir", "templates"}));
  check(render.apply_template && render.jinja_dir == "templates", "render tokens with an explicit template search directory");
  check(!parse({"--conversation", "--model", "model", "--apply-chat-template"}), "applying a template needs a structured request");
  check(!parse({"--conversation", "--model", "model", "--chat-request", "", "--system-prompt", "s"}) &&
        !parse({"--conversation", "--model", "model", "--chat-request", "r", "--system-prompt", "s"}),
        "system messages belong in the structured history");
  const auto defaults = test_value(parse({"--conversation", "--model", "m.gguf"}));
  check(defaults.gguf == "m.gguf" && !defaults.system && defaults.temperature == 0.7 &&
        defaults.top_p == 0.9 && defaults.seed == 0 && defaults.max_tokens == 256 &&
        defaults.prefill_batch==INKLING_DEFAULT_PREFILL_BATCH, "chat defaults");
  for (const auto* width:{"64","128","256","512","768","1024"}) {
    const auto selected=test_value(parse({"--conversation","--model","m","--prefill-batch",width}));
    check(selected.prefill_batch==test_value(parse_number<uint32_t>(width,"width")),"chat ignored prefill capacity");
  }
  const auto all = test_value(parse({"--model", "m.gguf", "--system-prompt", "Antworte kurz.", "--temp", "0",
      "--top-p", "1", "--seed", "4294967295", "--predict", "12", "--conversation"}));
  check(all.system == "Antworte kurz." && all.temperature == 0 && all.top_p == 1 &&
        all.seed == 4294967295u && all.max_tokens == 12, "chat flags");
  check(!defaults.mtp && !all.mtp && !defaults.ngram && !all.ngram, "chat decodes one token by default");
  check(defaults.prefill_fallback &&
      !test_value(parse({"--conversation","--model","m","--no-prefill-fallback"})).prefill_fallback,
      "chat does not expose strict prefill selection");
  check(!test_value(parse({"--conversation", "--model", "m", "--no-speculative"})).ngram, "explicit plain chat");
  check(test_value(parse({"--conversation", "--model", "m", "--ngram-draft"})).ngram, "opt-in n-gram chat");
  const auto drafted = test_value(parse({"--conversation", "--model", "m", "--mtp", "w", "--mtp-drafts", "3"}));
  check(drafted.mtp == "w" && drafted.mtp_drafts == 3, "speculator draft count");
  check(test_value(parse({"--conversation","--model","m","--mtp","w","--spec-draft-n-max","3"})).mtp_drafts==3,
      "llama.cpp draft count name");
  const auto compact = test_value(parse({"--conversation", "--model", "m", "--mtp", "w",
      "--mtp-drafts", "3", "--mtp-verify-width", "4"}));
  check(compact.mtp_verify_width==4, "compact MTP verifier selection");
  const auto mtp_defaults=test_value(parse({"--conversation", "--model", "m", "--mtp", "w"}));
  check(mtp_defaults.mtp_drafts==2 && mtp_defaults.mtp_verify_width==4,"default MTP must use two drafts and M4");
  check(test_value(parse({"--conversation","--model","m","--mtp","w","--mtp-drafts","7"})).mtp_verify_width==8,
      "seven explicit drafts must select M8");
  check(test_value(parse({"--conversation","--model","m","--mtp","w","--mtp-verify-width","8"})).mtp_verify_width==8,
      "explicit verifier override ignored");
  check(test_value(parse({"--conversation", "--model", "m", "--mtp", "w.safetensors"})).mtp == "w.safetensors",
        "chat speculator path");
  const std::vector<std::vector<const char*>> invalid{
      {"--conversation","--model","m","--no-prefill-fallback","--no-prefill-fallback"},
      {"--conversation","--model","m","--prefill-batch"},
      {"--conversation","--model","m","--prefill-batch","0"},
      {"--conversation","--model","m","--prefill-batch","127"},
      {"--conversation","--model","m","--prefill-batch","2048"},
      {"--conversation","--model","m","--prefill-batch","NaN"},
      {"--conversation","--model","m","--prefill-batch","256","--prefill-batch","512"},
      {"--conversation","--model","m","--mtp","w","--prefill-batch","256"},
      {"--conversation", "--model", "m", "--mtp"}, {"--conversation", "--model", "m", "--mtp", ""},
      {"--conversation", "--model", "m", "--mtp", "a", "--mtp", "b"},
      {"--conversation", "--model", "m", "--mtp-drafts", "3"},
      {"--conversation", "--model", "m", "--mtp-verify-width", "4"},
      {"--conversation", "--model", "m", "--mtp", "w", "--mtp-drafts", "7", "--mtp-verify-width", "4"},
      {"--conversation", "--model", "m", "--mtp", "w", "--mtp-drafts", "3", "--mtp-verify-width", "2"},
      {"--conversation", "--model", "m", "--mtp", "w", "--mtp-drafts", "0"},
      {"--conversation", "--model", "m", "--mtp", "w", "--mtp-drafts", "8"},
      {"--conversation", "--model", "m", "--mtp", "w", "--no-speculative"},
      {"--conversation", "--model", "m", "--no-speculative", "--no-speculative"},
      {"--conversation", "--model", "m", "--ngram-draft", "--ngram-draft"},
      {"--conversation", "--model", "m", "--ngram-draft", "--no-speculative"},
      {"--conversation", "--model", "m", "--ngram-draft", "--mtp", "w"},
      {"--conversation"}, {"--model", "m"}, {"--conversation", "--model", ""}, {"--conversation", "--conversation", "--model", "m"},
      {"--conversation", "--model", "m", "--temp"}, {"--conversation", "--model", "m", "--temp", "-0.1"},
      {"--conversation", "--model", "m", "--temp", "nan"}, {"--conversation", "--model", "m", "--temp", "inf"},
      {"--conversation", "--model", "m", "--temp", "warm"}, {"--conversation", "--model", "m", "--top-p", "0"},
      {"--conversation", "--model", "m", "--top-p", "1.5"}, {"--conversation", "--model", "m", "--seed", "4294967296"},
      {"--conversation", "--model", "m", "--seed", "-1"}, {"--conversation", "--model", "m", "--predict", "0"},
      {"--conversation", "--model", "m", "--predict", "2", "--predict", "3"},
      {"--conversation", "--model", "m", "--prompt", "x"}};
  for (const auto& arguments : invalid) {
    const auto result = parse(arguments);
    check(!result && result.error().code == ErrorCode::invalid_argument, "invalid chat flags accepted");
  }
}

void test_footer() {
  const ChatReply reply{{25, 6, 7, 2.0, 2.0, ChatFinish::stop}, 40, 1024};
  const std::string plain = "[prefill: 12.5 tok/s | decode: 3.0 tok/s | ctx: 40/1024]";
  check(chat_footer(reply, false) == plain, "chat footer format");
  check(chat_footer(reply, true) == "\x1b[2m" + plain + "\x1b[0m", "dim chat footer");
  check(chat_footer({{}, 0, 8}, false) == "[prefill: 0.0 tok/s | decode: 0.0 tok/s | ctx: 0/8]",
        "footer without timed work");
  auto drafted = reply;
  drafted.accepted_per_round = 2.25;
  check(chat_footer(drafted, false) ==
        "[prefill: 12.5 tok/s | decode: 3.0 tok/s | ctx: 40/1024 | mtp: 2.25 accepted/round]",
        "speculative chat footer");
  drafted.drafter = "ngram";
  check(chat_footer(drafted, false).ends_with("| ngram: 2.25 accepted/round]"), "n-gram footer");
}

struct Fake {
  std::vector<std::string> said;
  int resets = 0;
  ChatBackend backend() {
    return {[this](std::string_view line, const ChatStream& stream) -> Result<ChatReply> {
              said.emplace_back(line);
              if (line == "lang") return failure("message does not fit");
              if (line == "defekt") return failure("device lost", ErrorCode::vulkan);
              ZERO_CHECK(stream("Gr\xc3\xbc"));
              ZERO_CHECK(stream("\xc3\x9f" "e"));
              return ChatReply{{4, 2, 3, 1.0, 1.0,
                  line == "kurz" ? ChatFinish::limit : ChatFinish::stop}, 9, 1024};
            },
            [this]() -> Status { ++resets; return {}; }};
  }
};

void test_loop() {
  for (const std::string leave : {"/exit", "/quit"}) {
    Fake fake;
    std::istringstream in("Hallo\r\n\n   \n /reset \n/rest\n/etc/hosts lesen\nkurz\n" + leave + "\nnie\n");
    std::ostringstream out, info;
    test_ok(run_chat_loop(in, out, info, {}, fake.backend()));
    check(fake.said == std::vector<std::string>{"Hallo", "/etc/hosts lesen", "kurz"} && fake.resets == 1,
          "chat commands, blank lines and exit");
    check(out.str() == "Gr\xc3\xbc\xc3\x9f" "e\nGr\xc3\xbc\xc3\x9f" "e\nGr\xc3\xbc\xc3\x9f" "e\n",
          "replies stream to the output only");
    check(info.str().find("ctx: 9/1024]") != std::string::npos &&
          info.str().find("unknown command /rest") != std::string::npos &&
          info.str().find("conversation reset") != std::string::npos &&
          info.str().find("--predict") != std::string::npos, "chat notices and footer");
  }
  Fake fake;
  std::istringstream end_of_input("lang\nHallo");
  std::ostringstream out, info;
  test_ok(run_chat_loop(end_of_input, out, info, {true, false}, fake.backend()));
  check(fake.said == std::vector<std::string>{"lang", "Hallo"} &&
        info.str().find("message does not fit") != std::string::npos && info.str().starts_with("> "),
        "a rejected message keeps the chat open until end of input");
  std::istringstream broken("defekt\nHallo\n");
  const auto failed = run_chat_loop(broken, out, info, {}, fake.backend());
  check(!failed && failed.error().code == ErrorCode::vulkan && fake.said.back() == "defekt",
        "an execution failure ends the chat");
  std::ostringstream closed;
  closed.setstate(std::ios::badbit);
  std::istringstream line("Hallo\n");
  const auto unwritable = run_chat_loop(line, closed, info, {}, fake.backend());
  check(!unwritable && unwritable.error().code == ErrorCode::io, "output failure is reported");
}
}

bool run_model_chat_tests() {
  test_options();
  test_footer();
  test_loop();
  std::cout << "PASS model_chat options, footer and command loop\n";
  return true;
}
}
