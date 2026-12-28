#include "cli/model_chat.hpp"
#include "core/test_support.hpp"

#include <iostream>
#include <sstream>
#include <vector>

namespace zero {
namespace {
void check(bool passed, std::string_view description) { test_require(passed, description); }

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
  bool reset_fails = false;
  ChatBackend backend() {
    return {[this](std::string_view line, const ChatStream& stream) -> Result<ChatReply> {
              said.emplace_back(line);
              if (line == "lang") return failure("message does not fit");
              if (line == "defekt") return failure("device lost", ErrorCode::level_zero);
              if (line == "halb") {
                ZERO_CHECK(stream("Gr"));
                return failure("bad token");
              }
              if (line == "zeile") {
                ZERO_CHECK(stream("ok\n"));
                return ChatReply{{1, 1, 1, 1.0, 1.0, ChatFinish::context}, 8, 8};
              }
              ZERO_CHECK(stream("Gr\xc3\xbc"));
              ZERO_CHECK(stream("\xc3\x9f" "e"));
              return ChatReply{{4, 2, 3, 1.0, 1.0,
                  line == "kurz" ? ChatFinish::limit : ChatFinish::stop}, 9, 1024};
            },
            [this]() -> Status {
              ++resets;
              if (reset_fails) return failure("reset lost", ErrorCode::level_zero);
              return {};
            }};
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
  check(info.str().ends_with("> \n"), "end of input closes the prompt line");
  Fake extra;
  std::istringstream arguments("/reset now\n/exit please\nHallo\n");
  std::ostringstream extra_info;
  test_ok(run_chat_loop(arguments, out, extra_info, {}, extra.backend()));
  check(extra.said == std::vector<std::string>{"Hallo"} && !extra.resets &&
        extra_info.str().find("/reset takes no arguments") != std::string::npos &&
        extra_info.str().find("/exit takes no arguments") != std::string::npos,
        "a command with arguments is not sent to the model");
  std::istringstream full("zeile\n");
  std::ostringstream full_out, full_info;
  test_ok(run_chat_loop(full, full_out, full_info, {}, fake.backend()));
  check(full_out.str() == "ok\n", "a reply ending its line gets no second newline");
  check(full_info.str().ends_with("[context full; /reset starts a new conversation]\n"), "full context notice");
  Fake stuck;
  stuck.reset_fails = true;
  std::istringstream reset("/reset\nHallo\n");
  const auto unreset = run_chat_loop(reset, out, info, {}, stuck.backend());
  check(!unreset && unreset.error().code == ErrorCode::level_zero && stuck.said.empty(), "a failed reset ends the chat");
  std::istringstream broken("defekt\nHallo\n");
  const auto failed = run_chat_loop(broken, out, info, {}, fake.backend());
  check(!failed && failed.error().code == ErrorCode::level_zero && fake.said.back() == "defekt",
        "an execution failure ends the chat");
  std::istringstream half("halb\nHallo\n");
  const auto cut = run_chat_loop(half, out, info, {}, fake.backend());
  check(!cut && cut.error().message == "bad token" && fake.said.back() == "halb",
        "a failure after part of a reply ends the chat");
  std::ostringstream closed;
  closed.setstate(std::ios::badbit);
  std::istringstream line("Hallo\n");
  const auto unwritable = run_chat_loop(line, closed, info, {}, fake.backend());
  check(!unwritable && unwritable.error().code == ErrorCode::io, "output failure is reported");
}

void test_context_command() {
  Fake fake;
  auto backend = fake.backend();
  backend.context = []() -> Result<ContextUsage> {
    return ContextUsage{.system = 10, .user = 20, .replies = 30, .context = 1000, .model = "qwen4"};
  };
  std::istringstream in("/context\n/context now\n");
  std::ostringstream out, info;
  test_ok(run_chat_loop(in, out, info, {}, backend));
  check(fake.said.empty() && out.str().empty() && info.str().find("60 / 1.0k tokens (6.0%)") != std::string::npos &&
        info.str().find("/context takes no arguments") != std::string::npos, "/context reports to the info stream");
  backend.context = []() -> Result<ContextUsage> { return failure("tokenizer lacks <|im_start|>"); };
  std::istringstream refused("/context\nHallo\n");
  test_ok(run_chat_loop(refused, out, info, {}, backend));
  check(info.str().find("tokenizer lacks") != std::string::npos && fake.said.size() == 1,
        "a model without the chat frame keeps the chat open");
  Fake plain;
  std::istringstream without("/context\n");
  std::ostringstream plain_info;
  test_ok(run_chat_loop(without, out, plain_info, {}, plain.backend()));
  check(plain.said.empty() && plain_info.str().find("unknown command /context") != std::string::npos,
        "a backend without counts has no /context");
}
}

bool run_model_chat_tests() {
  test_footer();
  test_loop();
  test_context_command();
  std::cout << "PASS model_chat footer and command loop\n";
  return true;
}
}
