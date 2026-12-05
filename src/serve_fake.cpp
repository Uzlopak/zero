#include "serve_fake.hpp"

#include <algorithm>
#include <simdjson.h>

namespace zero::serve {
namespace {
constexpr uint32_t end_token = 256, answer_token = 257, fake_vocab = 258;

// The reply is a function of the consumed tokens, so any rewind works.
class EchoModel : public ServeModel {
 public:
  Result<std::span<const float>> prefill(std::span<const uint32_t> tokens) override {
    state_.insert(state_.end(), tokens.begin(), tokens.end());
    return next();
  }
  Result<std::span<const float>> forward(uint32_t token) override { return prefill({&token, 1}); }
  Status rewind(uint32_t position) override {
    if (position > state_.size()) return failure("cannot rewind forward");
    state_.resize(position);
    return {};
  }
  size_t vocab() const override { return fake_vocab; }

 private:
  std::span<const float> next() {
    // Echo what precedes the last answer marker, back to the previous message.
    const auto marker = std::ranges::find_last(state_, answer_token).begin();
    uint32_t token = end_token;
    if (marker != state_.end()) {
      auto begin = marker;
      while (begin != state_.begin() && *(begin - 1) != end_token) --begin;
      const auto done = size_t(state_.end() - marker) - 1;
      if (done < size_t(marker - begin)) token = *(begin + ptrdiff_t(done));
    }
    logits_.assign(fake_vocab, 0.f);
    logits_[token] = 100.f;
    return logits_;
  }
  std::vector<uint32_t> state_;
  std::vector<float> logits_;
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
    std::string_view content;
    simdjson::dom::array parts;
    std::string text;
    if (!message["content"].get(content)) text = content;
    else if (!message["content"].get(parts))
      for (auto part : parts)
        if (!part["text"].get(content)) text += content;
    const auto encoded = bytes(text);
    request.tokens.insert(request.tokens.end(), encoded.begin(), encoded.end());
    request.tokens.push_back(int32_t(end_token));
  }
  request.tokens.back() = int32_t(answer_token);
  return request;
}
}

ServeEngine fake_engine(uint32_t context) {
  ServeEngine engine;
  engine.model_id = "zero-fake";
  engine.context = context;
  engine.model = std::make_unique<EchoModel>();
  engine.encode_chat = encode_chat;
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
    return tagged_parser(request.schemas, false);
  };
  engine.is_stop = [](int32_t token) { return token == int32_t(end_token); };
  return engine;
}
}
