#include "serve/infill.hpp"
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "text/tokenizer.hpp"
#include "text/tokenizer_fixture.hpp"
#include "core/test_support.hpp"

#include <algorithm>

namespace {
using namespace zero;
using namespace zero::serve;
ApiTestResponse post(ServeApi& api,std::string body,std::string key="Bearer key") {
  ApiTestResponse out;
  api.handle({"POST","/infill",std::move(key),"application/json","localhost",std::move(body)},out);
  return out;
}
void endpoint() {
  ApiOptions options;
  options.api_key="key";
  ServeApi api(fake_engine(32),options);
  const std::string body=R"({"input_prefix":"hello","input_suffix":"!","prompt":"he")";
  test_require(post(api,body+"}","").status==401,"infill requires authentication");
  const auto reply=post(api,body+"}");
  test_require(reply.status==200 && test_value(reply.reply()).content=="llo" &&
      reply.body.contains(R"("content":"llo")") && reply.body.contains(R"("stop":true)") &&
      reply.body.contains(R"("prompt_tokens":11)"),"include prefix, suffix, three FIM markers and optional prompt");
  const auto stream=post(api,body+R"(,"stream":true,"n_predict":2})");
  test_require(stream.status==200 && stream.ended && test_value(stream.reply()).content=="ll" &&
      test_value(stream.reply()).finish=="length","infill streams only the inserted text");
  const auto blank=post(api,R"({"input_prefix":"a","input_suffix":""})");
  test_require(blank.status==200 && test_value(blank.reply()).content=="a","empty suffix");
  for (const auto* invalid:{"{}",R"({"input_prefix":"hello"})",R"({"input_prefix":false,"input_suffix":"ok"})",
      R"({"input_prefix":"hello","input_suffix":[]})",R"({"input_prefix":"hello","input_suffix":"a","prompt":32})",
      R"({"input_prefix":"hello","input_suffix":"a","input_extra":[{"filename":"ignored","text":"ignored"}]})",
      R"({"input_prefix":"a","input_suffix":"b","n_predict":0})",R"({"input_prefix":"a","input_suffix":"b","n_predict":2,"max_tokens":3})"}) {
    const auto error=post(api,invalid);
    test_require(error.status==400 && error.events.empty(),"invalid infill request");
  }
  const auto overflow=post(api,R"({"input_prefix":"abcdefghijklmnopqrstuvwxyz","input_suffix":"123456"})");
  test_require(overflow.status==400 && overflow.body.contains("context_length_exceeded"),"account for FIM markers at context limit");
  auto missing=fake_engine();
  missing.fim_tokens.reset();
  ServeApi unsupported(std::move(missing),options);
  const auto error=post(unsupported,body+R"(,"stream":true})");
  test_require(error.status==400 && error.body.contains("FIM") && error.events.empty(),"unsupported model fails before SSE");
}
void markers() {
  const auto plain_file=test_value(fixture::qwen4_chat().open());
  const auto plain=test_value(Tokenizer::create(plain_file));
  test_require(!find_fim_tokens(plain),"ChatML alone does not provide FIM");
  fixture::Fixture f;
  f.text("model","gpt2");
  f.text("pre","qwen4");
  auto vocab=fixture::byte_vocabulary();
  vocab.insert(vocab.end(),{"<|fim_middle|>","<|fim_suffix|>","<|fim_prefix|>"});
  f.strings("tokens",vocab);
  std::vector<int32_t> types(256,1);
  types.resize(vocab.size(),3);
  f.numbers("token_type",fixture::kInt32,types);
  f.strings("merges",{});
  const auto file=test_value(f.open());
  const auto tokenizer=test_value(Tokenizer::create(file));
  auto engine=fake_engine();
  engine.fim_tokens=find_fim_tokens(tokenizer);
  engine.tokenize=[&](std::string_view text) {return tokenizer.encode(text);};
  const auto request=test_value(parse_infill_request(
      R"({"input_prefix":"x<|fim_suffix|>","input_suffix":" β","prompt":"y"})",{}));
  const auto tokens=test_value(encode_infill_prompt(engine,request));
  test_require(test_value(tokenizer.decode(tokens))=="<|fim_prefix|>x<|fim_suffix|><|fim_suffix|> β<|fim_middle|>y" &&
      std::ranges::count(tokens,257)==1,"each special marker appears only once and literals stay ordinary");
}
}
int main() { endpoint();markers(); }
