#pragma once
#include "serve/answer_now.hpp"
#include "serve/cache_browser.hpp"
#include "runner/checkpoint_metrics.hpp"
#include "text/jinja.hpp"
#include "serve/generate.hpp"
#include "serve/audio.hpp"
#include "serve/constraints.hpp"
#include "serve/metrics.hpp"
#include "serve/reply.hpp"
#include "serve/sequences.hpp"

#include <array>
#include <atomic>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

namespace zero { class ExpertActivity; }
namespace zero::agent { class Replay; }
namespace zero::serve {
class SlotDirectory;
// Everything the API needs from a loaded model.
struct ServeEngine {
  std::string model_id, chat_template;
  std::optional<int32_t> reasoning_end;
  std::optional<std::array<int32_t,3>> fim_tokens;
  std::function<Result<std::vector<int32_t>>(std::string_view)> tokenize;
  std::function<Result<std::string>(std::span<const int32_t>)> detokenize;
  uint32_t context = 0, vocabulary = 0;
  bool fill_empty_assistant = true;
  bool named_effort = false;  // see RequestDefaults
  PromptCache cache;          // --prompt-cache, for a model that can save its state
  std::map<std::string, std::string> info;  // labels of zero_build_info
  std::unique_ptr<ServeModel> model;
  std::shared_ptr<Projector> projector;
  Transcribe transcribe{};
  bool asr_pairs = false;
  bool vision=false;  // Also advertised by the unloaded idle server.
  std::vector<std::unique_ptr<ServeModel>> sequences;  // additional independent sequences sharing the loaded weights
  std::function<Result<ChatRequest>(const std::string& json)> encode_chat;
  std::function<Result<std::vector<int32_t>>(std::string_view)> encode_text;
  std::function<Result<std::string>(int32_t)> piece;
  std::function<std::unique_ptr<ReplyParser>(const ChatRequest&, const ApiRequest&)> parser;
  std::function<bool(int32_t)> is_stop;
  MessageStarts message_starts;  // where a chat prompt's messages begin, see generate.hpp
  std::shared_ptr<const ExpertActivity> experts;
  std::shared_ptr<const ExpertLoadMetrics> expert_loads;
  std::string expert_cache_file;
  std::shared_ptr<const CheckpointMetrics> checkpoint_metrics;
  CacheBrowser cache_browser{};
};
struct HttpCall {
  std::string method, path, authorization, content_type, host, body;
};
// The transport behind a request. A false return means the client is gone.
class Responder {
 public:
  virtual ~Responder() = default;
  virtual bool asset(std::string_view) { return false; }
  virtual bool send(int status, std::string_view type, std::string_view body) = 0;
  virtual bool begin_stream() = 0;
  virtual bool event(std::string_view data) = 0;  // one server-sent event
  virtual bool named_event(std::string_view, std::string_view data) { return event(data); }
  virtual void failure_logged() {}  // the next refusal is already in the log
  virtual void prompt_tokens(uint32_t) {}
  virtual void stop_sequence(std::string_view) {}
  virtual void end_stream() = 0;
  // False once the client has left; must not block.
  virtual bool alive() { return true; }
};
// Receives one line at a time, without the newline; may be called from any request's thread.
using LogSink=std::function<void(std::string_view)>;
struct ApiOptions {
  std::string api_key;
  SamplingParams sampling;
  bool thinking = false;
  bool local_only = true;  // bound to loopback: refuse foreign Host names
  bool ignore_unsupported = false;  // --ignore-unsupported, see RequestDefaults
  bool constrain_tools = false;  // force GPU constraints for automatic tool calling
  ResumePolicy routing=ResumePolicy::token_match;
  std::optional<ResumeTiming> resume_timing{};
  uint32_t draft_budget = 0;     // experimental rows shared over ready decode turns; 0: configured draft widths
  std::vector<std::string> api_keys{};
  std::shared_ptr<SlotDirectory> slot_directory{};
  LogSink log{};
  bool image_page = false;  // pictures are served at /image; /props says so, for the web UI's link
};
// Independent sequence leases; GPU work interleaves at completed prefill/decode calls.
class ServeApi {
 public:
  ServeApi(ServeEngine engine, ApiOptions options);
  Overview overview();
  // The disk caches, for the terminal view; never over HTTP.
  CacheListing cache_listing() const;
  [[nodiscard]] Status cache_remove(const CachedConversation&);
  std::string cache_preview(const CachedConversation&) const;
  void handle(const HttpCall&, Responder&);
  void cancel() { cancelled_ = true; }  // ends replies in progress
  size_t sequence_count() const { return slots_.size(); }
  // Saves the sequence to the prompt cache file once no reply is running.
  [[nodiscard]] Status save_cache();
  // Whether the call carries a valid API key, or none is configured.
  bool authorized(const HttpCall&) const;
 private:
  friend class IdleServer;
  friend class zero::agent::Replay;
  bool handle_control(const HttpCall&, Responder&, AudioUpload&);
  void handle_model(const HttpCall&, Responder&, const AudioUpload&);
  bool transcriptions_ = false;
  std::mutex asr_mutex_, asr_peer_;
  [[nodiscard]] std::unique_lock<std::mutex> acquire_asr();
  void transcribe(const AudioUpload&, Responder&);
  bool insert_audio(ApiRequest&, Responder&);
  explicit ServeApi(const ServeApi&,size_t idle_slots);
  size_t idle_slots_=0;
  static void reject(Responder&, int status, std::string_view message, std::string_view code = {});
  void tokenize(const HttpCall&, Responder&);
  void metadata(bool props, Responder&) const;
  void experts(Responder&) const;
  void end_thinking(const HttpCall&, Responder&);
  void complete(const HttpCall&, Responder&, bool chat);
  ServeEngine engine_;
  ApiOptions options_;
  SequenceSlots slots_;
  Metrics metrics_;
  AnswerNow answer_now_;
  ToolConstraintCache tool_cache_;
  std::mutex generating_;
  std::atomic<bool> cancelled_{false};
  std::atomic<uint64_t> requests_{0};
  const std::string call_prefix_;
};
}
