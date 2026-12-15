#pragma once
#include "text/jinja.hpp"
#include "serve/generate.hpp"
#include "serve/metrics.hpp"
#include "serve/reply.hpp"

#include <atomic>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

namespace zero::serve {
// Everything the API needs from a loaded model.
struct ServeEngine {
  std::string model_id;
  uint32_t context = 0;
  bool fill_empty_assistant = true;
  bool named_effort = false;  // see RequestDefaults
  PromptCache cache;          // --prompt-cache, for a model that can save its state
  std::map<std::string, std::string> info;  // labels of zero_build_info
  std::unique_ptr<ServeModel> model;
  std::function<Result<ChatRequest>(const std::string& json)> encode_chat;
  std::function<Result<std::vector<int32_t>>(std::string_view)> encode_text;
  std::function<Result<std::string>(int32_t)> piece;
  std::function<std::unique_ptr<ReplyParser>(const ChatRequest&, const ApiRequest&)> parser;
  std::function<bool(int32_t)> is_stop;
  MessageStarts message_starts;  // where a chat prompt's messages begin, see generate.hpp
};
struct HttpCall {
  std::string method, path, authorization, content_type, host, body;
};
// The transport behind a request. A false return means the client is gone.
class Responder {
 public:
  virtual ~Responder() = default;
  virtual bool send(int status, std::string_view type, std::string_view body) = 0;
  virtual bool begin_stream() = 0;
  virtual bool event(std::string_view data) = 0;  // one server-sent event
  virtual void end_stream() = 0;
  // False once the client has left; must not block.
  virtual bool alive() { return true; }
};
struct ApiOptions {
  std::string api_key;
  SamplingParams sampling;
  bool thinking = false;
  bool local_only = true;  // bound to loopback: refuse foreign Host names
  bool ignore_unsupported = false;  // --ignore-unsupported, see RequestDefaults
  bool constrain_tools = false;  // force GPU constraints for automatic tool calling
};
// The OpenAI-compatible routes. Thread-safe; replies are generated one at a time.
class ServeApi {
 public:
  ServeApi(ServeEngine engine, ApiOptions options);
  void handle(const HttpCall&, Responder&);
  void cancel() { cancelled_ = true; }  // ends replies in progress
  // Saves the sequence to the prompt cache file once no reply is running.
  [[nodiscard]] Status save_cache();
 private:
  void complete(const HttpCall&, Responder&, bool chat);
  ServeEngine engine_;
  ApiOptions options_;
  Session session_;
  Metrics metrics_;
  std::mutex generating_;
  std::atomic<bool> cancelled_{false};
  std::atomic<uint64_t> requests_{0};
};
}
