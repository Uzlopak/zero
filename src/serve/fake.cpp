#include "serve/fake.hpp"

#include <algorithm>
#include <simdjson.h>

namespace zero::serve {
namespace {
constexpr uint32_t end_token = 256, answer_token = 257;

// The reply is a function of the consumed tokens, so any rewind works.
class EchoModel : public ServeModel {
 public:
  Status configure(const SamplingParams&) override { return {}; }
  Status feed(std::span<const uint32_t> tokens, size_t) override {
    state_.insert(state_.end(), tokens.begin(), tokens.end());
    return {};
  }
  Result<int32_t> select(std::span<const uint32_t> tokens) override {
    ZERO_CHECK(feed(tokens, 0));
    return int32_t(next());
  }
  Status rewind(uint32_t position) override {
    if (position > state_.size()) return failure("cannot rewind forward");
    state_.resize(position);
    return {};
  }

 private:
  uint32_t next() const {
    // Echo what precedes the last answer marker, back to the previous message.
    const auto marker = std::ranges::find_last(state_, answer_token).begin();
    if (marker == state_.end()) return end_token;
    auto begin = marker;
    while (begin != state_.begin() && *(begin - 1) != end_token) --begin;
    const auto done = size_t(state_.end() - marker) - 1;
    return done < size_t(marker - begin) ? *(begin + ptrdiff_t(done)) : end_token;
  }
  std::vector<uint32_t> state_;
};

std::vector<int32_t> bytes(std::string_view text) {
  std::vector<int32_t> out;
  for (const char c : text) out.push_back(static_cast<unsigned char>(c));
  return out;
}

// The prompt: each message's text and an end marker, then the answer marker.
Result<ChatRequest> encode_chat(const std::string& json) {
  simdjson::dom::parser parser;
  simdjson::dom::array messages;
  if (parser.parse(json)["messages"].get(messages)) return failure("invalid template request");
  ChatRequest request;
  for (auto message : messages) {
    simdjson::dom::array calls;
    if (!message["tool_calls"].get(calls)) {
      for (auto call : calls) {
        std::string_view id;
        if (!call["id"].get(id)) request.call_ids.emplace(id);
      }
    }
    std::string_view content;
    simdjson::dom::array parts;
    std::string text;
    if (!message["content"].get(content)) text = content;
    else if (!message["content"].get(parts))
      for (auto part : parts)
        if (!part.get(content) || !part["text"].get(content)) text += content;
    const auto encoded = bytes(text);
    request.tokens.insert(request.tokens.end(), encoded.begin(), encoded.end());
    request.tokens.push_back(int32_t(end_token));
  }
  if (request.tokens.empty()) return failure("invalid template request");
  request.tokens.back() = int32_t(answer_token);
  return request;
}
}

ServeEngine fake_engine(uint32_t context,uint32_t sequences) {
  ServeEngine engine;
  engine.model_id = "zero-fake";
  engine.context = context;
  engine.model = std::make_unique<EchoModel>();
  for (uint32_t i=1;i<sequences;++i) engine.sequences.push_back(std::make_unique<EchoModel>());
  engine.encode_chat = encode_chat;
  engine.tokenize = bytes;
  engine.chat_template = "{% if enable_thinking %}<think>{% endif %}{{ messages[-1].content }}";
  engine.encode_text = [](std::string_view text) -> Result<std::vector<int32_t>> {
    auto tokens = bytes(text);
    tokens.push_back(int32_t(answer_token));
    return tokens;
  };
  engine.piece = [](int32_t token) -> Result<std::string> {
    if (token < 0 || token > 255) return std::string{};
    return std::string(1, char(token));
  };
  engine.parser = [](const ChatRequest&, const ApiRequest& request) {
    return tagged_parser(request.schemas, false, request.parallel_tool_calls);
  };
  engine.is_stop = [](int32_t token) { return token == int32_t(end_token); };
  // Messages begin at the start and after each end marker; the answer marker opens the reply.
  engine.message_starts = [](std::span<const uint32_t> prompt) {
    std::vector<size_t> starts{0};
    for (size_t at = 0; at < prompt.size(); ++at)
      if (prompt[at] == end_token) starts.push_back(at + 1);
    if (!prompt.empty() && prompt.back() == answer_token) starts.push_back(prompt.size() - 1);
    return starts;
  };
  return engine;
}
}
