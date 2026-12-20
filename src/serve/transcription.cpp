#include "serve/api.hpp"
#include "serve/constrained_history.hpp"
#include "serve/json.hpp"

namespace zero::serve {
std::unique_lock<std::mutex> ServeApi::acquire_asr() {
  std::unique_lock lock(asr_mutex_, std::try_to_lock);
  if (!lock && engine_.asr_pairs) return std::unique_lock(asr_peer_, std::try_to_lock);
  return lock;
}

void ServeApi::transcribe(const AudioUpload& input, Responder& out) {
  if (cancelled_ || !engine_.transcribe) return reject(out, 503, "transcription unavailable");
  if (!out.alive()) return;
  auto lock = acquire_asr();
  if (!lock) return reject(out, 429, "transcriber busy");
  auto result = engine_.transcribe(input, [&] { return cancelled_ || !out.alive(); });
  lock.unlock();
  if (!out.alive()) return;
  if (cancelled_) return reject(out, 503, "the server is shutting down");
  if (!result) return reject(out, 500, "transcription failed");
  if (input.plain) {
    if (result->exhausted) return reject(out, 422, "transcription reached the token limit");
    out.send(200, "text/plain; charset=utf-8", result->text);
    return;
  }
  out.send(200, "application/json",
           "{\"text\":" + json_quote(result->text) + ",\"language\":" + json_quote(result->language) +
               ",\"exhausted\":" + (result->exhausted ? "true}" : "false}"));
}

bool ServeApi::insert_audio(ApiRequest& request, Responder& out) {
  const auto refuse = [&](int status, std::string_view message) {
    reject(out, status, message);
    return false;
  };
  if (!engine_.transcribe) return refuse(503, "transcription unavailable");
  auto lock = acquire_asr();
  if (!lock) return refuse(429, "transcriber busy");
  const std::string_view source = request.template_json;
  std::string json;
  size_t cursor = 0;
  // Offsets point only to placeholders created by the parser, never to user text.
  for (const auto& part : request.audio) {
    if (cancelled_ || !out.alive()) return false;
    if (part.offset < cursor || part.offset > source.size() || source.substr(part.offset, 2) != "\"\"")
      return refuse(500, "invalid audio position");
    auto pcm = audio_input(part.wav);
    if (!pcm) return refuse(400, pcm.error().message);
    AudioUpload input;
    input.pcm = *pcm;
    auto result = engine_.transcribe(input, [&] { return cancelled_ || !out.alive(); });
    if (cancelled_ || !out.alive()) return false;
    if (!result) return refuse(500, "transcription failed");
    if (result->exhausted) return refuse(422, "transcription reached the token limit");
    json += source.substr(cursor, part.offset - cursor);
    json += json_quote(result->text);
    cursor = part.offset + 2;
  }
  lock.unlock();
  request.audio.clear();
  json += source.substr(cursor);
  if (request.constraint_reply == ApiRequest::ConstraintReply::tool) {
    auto history = constrained_tool_history(json, !request.constraint_content_json);
    if (!history) return refuse(400, history.error().message);
    json = std::move(*history);
  }
  request.template_json = std::move(json);
  return true;
}
} // namespace zero::serve
