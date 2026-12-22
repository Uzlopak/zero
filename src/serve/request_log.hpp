#pragma once
// The server's log lines: request metadata only, never prompt or reply text.
#include "serve/api.hpp"

#include <string>
#include <string_view>

namespace zero::serve {
[[nodiscard]] std::string finished_line(std::string_view id, std::string_view reason, const Generation&, double first_ms,
                                        double total_seconds);
// Passes a reply through and logs the ones that refuse the request, unless whoever refused already has.
class LoggedResponder : public Responder {
 public:
  LoggedResponder(Responder& out, const HttpCall& call, const LogSink& log) : out_(out), call_(call), log_(log) {}
  bool asset(std::string_view path) override { return out_.asset(path); }
  bool send(int status, std::string_view type, std::string_view body) override;
  void failure_logged() override { logged_ = true; }
  bool begin_stream() override { return out_.begin_stream(); }
  bool event(std::string_view data) override { return out_.event(data); }
  bool named_event(std::string_view name, std::string_view data) override { return out_.named_event(name, data); }
  void prompt_tokens(uint32_t count) override { out_.prompt_tokens(count); }
  void stop_sequence(std::string_view value) override { out_.stop_sequence(value); }
  void end_stream() override { out_.end_stream(); }
  bool alive() override { return out_.alive(); }

 private:
  Responder& out_;
  const HttpCall& call_;
  const LogSink& log_;
  bool logged_ = false;
};
}
