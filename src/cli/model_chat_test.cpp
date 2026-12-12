#include "cli/model_chat.hpp"
#include "core/test_support.hpp"

#include <array>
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
  ChatBackend backend() {
    return {[this](std::string_view line, const ChatStream& stream) -> Result<ChatReply> {
              said.emplace_back(line);
              if (line == "lang") return failure("message does not fit");
              if (line == "defekt") return failure("device lost", ErrorCode::level_zero);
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
  check(!failed && failed.error().code == ErrorCode::level_zero && fake.said.back() == "defekt",
        "an execution failure ends the chat");
  std::ostringstream closed;
  closed.setstate(std::ios::badbit);
  std::istringstream line("Hallo\n");
  const auto unwritable = run_chat_loop(line, closed, info, {}, fake.backend());
  check(!unwritable && unwritable.error().code == ErrorCode::io, "output failure is reported");
}
}

bool run_model_chat_tests() {
  test_footer();
  test_loop();
  std::cout << "PASS model_chat footer and command loop\n";
  return true;
}
}
