#include "cli/model_chat.hpp"

#include <iomanip>
#include <istream>
#include <ostream>
#include <sstream>

namespace zero {
namespace {
std::string_view trimmed(std::string_view text) {
  constexpr std::string_view blank = " \t\r\n";
  const auto first = text.find_first_not_of(blank);
  if (first == text.npos) return {};
  return text.substr(first, text.find_last_not_of(blank) - first + 1);
}

// A single unknown /word is a typo; paths and sentences are ordinary messages.
bool looks_like_command(std::string_view text) {
  return text.size() > 1 && text.front() == '/' && text.find_first_of(" \t/", 1) == text.npos;
}
}

std::string chat_footer(const ChatReply& reply, bool dim) {
  const auto rate = [](size_t tokens, double seconds) { return seconds > 0 ? double(tokens) / seconds : 0.0; };
  std::ostringstream text;
  text << std::fixed << std::setprecision(1)
       << "[prefill: " << rate(reply.stats.prefill_tokens, reply.stats.prefill_seconds)
       << " tok/s | decode: " << rate(reply.stats.decode_tokens, reply.stats.decode_seconds)
       << " tok/s | ctx: " << reply.position << '/' << reply.context;
  if (reply.accepted_per_round)
    text << std::setprecision(2) << " | " << reply.drafter << ": " << *reply.accepted_per_round
         << " accepted/round";
  text << ']';
  return dim ? "\x1b[2m" + text.str() + "\x1b[0m" : text.str();
}

Status run_chat_loop(std::istream& in, std::ostream& out, std::ostream& info,
                     ChatTerminal terminal, const ChatBackend& backend) {
  std::string line;
  for (;;) {
    if (terminal.prompt) info << "> " << std::flush;
    if (!std::getline(in, line)) {
      if (!in.eof()) return failure("reading chat input failed", ErrorCode::io);
      if (terminal.prompt) info << '\n';
      return {};
    }
    const auto message = trimmed(line);
    if (message.empty()) continue;
    if (message == "/exit" || message == "/quit") return {};
    if (message == "/reset") {
      ZERO_CHECK(backend.reset());
      info << "[conversation reset]" << std::endl;
      continue;
    }
    if (message == "/context" && backend.context) {
      if (const auto usage = backend.context()) info << context_report(*usage, terminal.dim) << std::flush;
      else info << usage.error().message << std::endl;
      continue;
    }
    const auto word = message.substr(0, message.find_first_of(" \t"));
    if (word != message && (word == "/reset" || word == "/exit" || word == "/quit" ||
                            (word == "/context" && backend.context))) {
      info << word << " takes no arguments" << std::endl;
      continue;
    }
    if (looks_like_command(message)) {
      info << "unknown command " << message << "; use /context, /reset, /exit or /quit" << std::endl;
      continue;
    }
    bool streamed = false, open_line = false;
    const auto reply = backend.say(message, [&](std::string_view text) -> Status {
      if (text.empty()) return {};
      if (!(out << text << std::flush)) return failure("writing the reply failed", ErrorCode::io);
      streamed = true;
      open_line = text.back() != '\n';
      return {};
    });
    if (open_line && !(out << '\n' << std::flush))
      return failure("writing the reply failed", ErrorCode::io);
    if (!reply) {
      // Input is rejected before any of the reply: the conversation continues. invalid_argument is also the
      // default code of failure(), so after part of a reply it is an execution failure.
      if (streamed || reply.error().code != ErrorCode::invalid_argument) return std::unexpected(reply.error());
      info << reply.error().message << std::endl;
      continue;
    }
    info << chat_footer(*reply, terminal.dim) << '\n';
    if (reply->stats.finish == ChatFinish::limit)
      info << "[reply cut off at --predict]\n";
    else if (reply->stats.finish == ChatFinish::context)
      info << "[context full; /reset starts a new conversation]\n";
    info << std::flush;
  }
}
}
