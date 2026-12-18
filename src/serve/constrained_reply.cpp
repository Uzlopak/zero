#include "serve/reply.hpp"
#include "serve/json.hpp"
#include "serve/json_document.hpp"

#include <algorithm>
#include <simdjson.h>

namespace zero::serve {
namespace {
class ConstrainedParser final : public ReplyParser {
 public:
  explicit ConstrainedParser(const ApiRequest& request)
      : schema_(*request.response_schema),tools_(request.constraint_reply==ApiRequest::ConstraintReply::tool),
        content_json_(request.constraint_content_json),reasoning_(request.thinking) {}
  bool in_reasoning() const override { return reasoning_; }
  Result<ReplyDelta> push(int32_t,std::string_view piece) override {
    ReplyDelta delta;
    if (!reasoning_) { append(piece,delta); return delta; }
    held_+=piece;
    constexpr std::string_view close="</think>";
    const auto at=held_.find(close);
    if (at!=std::string::npos) {
      delta.reasoning=held_.substr(0,at); reasoning_=false;
      const auto rest=held_.substr(at+close.size()); held_.clear(); append(rest,delta);
    } else {
      size_t keep=0;
      for(size_t n=std::min(close.size()-1,held_.size());n;--n)
        if(held_.ends_with(close.substr(0,n))){keep=n;break;}
      const size_t count=utf8_complete(std::string_view(held_).substr(0,held_.size()-keep));
      delta.reasoning=held_.substr(0,count); held_.erase(0,count);
    }
    return delta;
  }
  Result<ReplyDelta> finish(bool truncated) override {
    ReplyDelta delta;
    if (reasoning_) {
      if (!truncated) return failure("the model ended an incomplete reasoning prefix",ErrorCode::validation);
      delta.reasoning=held_.substr(0,utf8_complete(held_)); held_.clear(); return delta;
    }
    if (!tools_) {
      if (!truncated) ZERO_CHECK(schema_.validate(body_));
      delta.content=utf8_.substr(0,utf8_complete(utf8_)); utf8_.clear(); return delta;
    }
    if (const auto status=schema_.validate(body_);!status) {
      if (truncated) return delta;
      return std::unexpected(status.error());
    }
    simdjson::dom::parser parser;
    simdjson::dom::object object;
    if (parser.parse(body_).get(object)) return failure("invalid constrained tool envelope",ErrorCode::validation);
    simdjson::dom::element content;
    if (!object[content_json_ ? "content" : "final_answer"].get(content)) {
      if (content_json_) {
        ZERO_ASSIGN(document,JsonDocument::parse(body_)); ZERO_ASSIGN(text,document.member("/content"));
        if (!text) return failure("missing structured answer",ErrorCode::validation);
        delta.content=std::move(*text);
      } else {
        std::string_view text;
        if (content.get(text)) return failure("a final answer must be a string",ErrorCode::validation);
        delta.content=text;
      }
    } else {
      std::string_view name;
      if (object["name"].get(name)) return failure("a constrained call needs a function name",ErrorCode::validation);
      ZERO_ASSIGN(document,JsonDocument::parse(body_)); ZERO_ASSIGN(arguments,document.member("/parameters"));
      if (!arguments) return failure("a constrained call needs parameters",ErrorCode::validation);
      delta.calls.push_back({std::string(name),std::move(*arguments)});
    }
    return delta;
  }
 private:
  void append(std::string_view bytes,ReplyDelta& delta) {
    body_+=bytes;
    if (!tools_) {
      utf8_+=bytes; const auto count=utf8_complete(utf8_);
      delta.content+=utf8_.substr(0,count); utf8_.erase(0,count);
    }
  }
  JsonSchema schema_;
  bool tools_,content_json_,reasoning_;
  std::string held_,body_,utf8_;
};
}
Result<std::unique_ptr<ReplyParser>> constrained_parser(const ApiRequest& request) {
  if (!request.response_schema || request.constraint_reply==ApiRequest::ConstraintReply::native)
    return failure("missing constrained reply configuration",ErrorCode::internal);
  return std::unique_ptr<ReplyParser>(new ConstrainedParser(request));
}
}
