#pragma once
#include "serve/api.hpp"

namespace zero::serve {
struct ApiTestCall { std::string id,name,arguments; };
struct ApiTestReply {
  std::string content,reasoning,finish;
  std::vector<ApiTestCall> calls;
  bool error=false,done=false;
};
struct ApiTestResponse : Responder {
  int status=0;
  bool ended=false;
  std::string body;
  std::vector<std::string> events;
  bool send(int code,std::string_view,std::string_view text) override {status=code;body=text;return true;}
  bool begin_stream() override {status=200;return true;}
  bool event(std::string_view text) override {events.emplace_back(text);return true;}
  void end_stream() override {ended=true;}
  [[nodiscard]] Result<ApiTestReply> reply() const;
};
}
