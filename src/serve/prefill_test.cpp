#include "serve/prefill.hpp"
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "text/tokenizer.hpp"
#include "text/tokenizer_fixture.hpp"
#include "core/test_support.hpp"

#include <algorithm>

namespace {
using namespace zero;
using namespace zero::serve;
constexpr auto chat="/v1/chat/completions";
ApiTestResponse post(ServeApi& api,std::string path,std::string body) {
  ApiTestResponse out;
  api.handle({"POST",std::move(path),"","application/json","localhost",std::move(body)},out);
  return out;
}
struct TestProjector final:Projector {
  TestProjector():Projector({'[','*',']'},'*',1,32) {}
  bool corrupt=false,device_lost=false;
  const float* rows=nullptr;
  const uint8_t* bytes=nullptr;
  size_t inspected=0,encoded=0;
  [[nodiscard]] Result<VisionPrompt> prepare(std::span<const int32_t> tokens,std::span<const ImageBytes> images,bool encode) override {
    test_require(images.size()==1 && images.front()==ImageBytes{137,80,78,71,13,10,26,10},"image bytes must reach projector once");
    if (device_lost) return failure("device unavailable",ErrorCode::level_zero);
    const VisionGrid grid{2,2};
    ZERO_ASSIGN(plan,vision_prompt(tokens,{'[','*',']'},{&grid,1},32));
    if(encode) {
      ++encoded;
      plan.embeddings={1,2,3,4};
      if (corrupt) plan.positions.back().row=1;
      rows=plan.embeddings.data();
      bytes=images.front().data();
    } else ++inspected;
    return plan;
  }
};
struct ImageModel final:ServeModel {
  TestProjector* projector=nullptr;
  bool installed=false;
  [[nodiscard]] Status configure(const SamplingParams&) override { return {}; }
  [[nodiscard]] Status set_vision(const VisionPrompt& input) override {
    test_require(input.embeddings.data()==projector->rows && input.identity.images->front()->data()==projector->bytes &&
                 projector->retained_bytes()>=input.positions.size()*sizeof(VisionPosition),
                 "the queued lease owns the original image and rows through synchronous upload");
    installed=input.embeddings==std::vector<float>{1,2,3,4};
    return {};
  }
  [[nodiscard]] Status feed(std::span<const uint32_t>,size_t) override {
    return failure("short visual prompts must fit one selection");
  }
  [[nodiscard]] Result<int32_t> select(std::span<const uint32_t> input) override {
    test_require(installed && input.size()==6 && input[4]=='*' && input.back()==']',"select with projected rows");
    return 'Y';
  }
  [[nodiscard]] Status rewind(uint32_t) override { installed=false;return {}; }
};
void images() {
  auto engine=fake_engine(32);
  auto projector=std::make_shared<TestProjector>();
  engine.projector=projector;
  engine.vision=true;
  auto model=std::make_unique<ImageModel>();
  model->projector=projector.get();
  engine.model=std::move(model);
  engine.encode_chat=[](const std::string& json)->Result<ChatRequest> {
    test_require(json.contains(R"({"type":"image"})") && !json.contains("iVBORw0KGgo="),"no payload in template");
    ChatRequest request;
    request.tokens={'[','*',']'};
    return request;
  };
  ServeApi api(std::move(engine),{});
  const auto body=R"({"max_tokens":1,"messages":[{"role":"user","content":[{"type":"image_url","image_url":{"url":"data:image/png;base64,iVBORw0KGgo="}}]}]})";
  const auto count=post(api,"/v1/chat/completions/count_tokens",body);
  test_require(count.status==200 && count.body.contains(R"("prompt_tokens":6)"),"count expanded pads");
  const auto inspect=post(api,"/apply-template",body);
  test_require(inspect.body==R"({"prompt":"[****]"})" && projector->inspected==2 && !projector->encoded,
      "inspection must skip the encoder");
  test_require(!projector->retained_bytes(),"count and template inspection retain no input");
  projector->device_lost=true;
  test_require(post(api,chat,body).status==500 && !projector->retained_bytes(),
               "a GPU failure is a server error and releases the pending request");
  projector->device_lost=false;
  projector->corrupt=true;
  test_require(post(api,chat,body).status==500 && !projector->retained_bytes(),
               "malformed output must fail before admission and release its buffers");
  projector->corrupt=false;
  const auto reply=post(api,chat,body);
  test_require(reply.status==200 && test_value(reply.reply()).content=="Y" && projector->encoded==2 &&
      reply.body.contains(R"("prompt_tokens":6)"),"generation encodes once and agrees with inspection");
  test_require(projector->retained_bytes()>=3 && projector->retained_bytes()<32*sizeof(VisionPosition),
               "only compressed identity survives the upload");
}
void continuation() {
  ApiOptions options;
  options.thinking=true;
  ServeApi api(fake_engine(32),options);
  const std::string messages=R"({"messages":[{"role":"user","content":"hello"},{"role":"assistant","content":"he"}])";
  for (const auto* suffix:{"}",R"(,"continue_final_message":false})"}) {
    const auto normal=post(api,chat,messages+suffix);
    test_require(normal.status==200 && test_value(normal.reply()).content=="he","continuation must be opt-in");
  }
  const auto body=messages+R"(,"continue_final_message":true)";
  const auto count=post(api,"/v1/chat/completions/count_tokens",body+"}");
  test_require(count.status==200 && count.body.contains(R"("prompt_tokens":8)"),"count the assistant prefix");
  const auto inspected=post(api,"/apply-template",body+"}");
  test_require(inspected.body==R"({"prompt":"hellohe"})","inspection sees the same open turn");
  const auto generated=post(api,chat,body+"}");
  test_require(generated.status==200 && test_value(generated.reply()).content=="llo" &&
      generated.body.contains(R"("prompt_tokens":8)"),"only new text is returned");
  const auto streamed=post(api,chat,body+R"(,"stream":true,"max_tokens":2})");
  test_require(streamed.ended && test_value(streamed.reply()).content=="ll","streamed continuation limit");
  for (const auto* extra:{R"(,"enable_thinking":true)",R"(,"reasoning_effort":"high")",
        R"(,"response_format":{"type":"json_object"})",R"(,"tools":[{"type":"function","function":{"name":"f","parameters":{"type":"object"}}}])"}) {
    const auto failed=post(api,chat,body+extra+R"(,"stream":true})");
    test_require(failed.status==400 && failed.events.empty(),"incompatible generation settings fail before streaming");
  }
  for (const auto* invalid:{R"({"role":"user","content":"not assistant"})",R"({"role":"assistant","content":null})",
      R"({"role":"assistant","content":""})",R"({"role":"assistant","content":"a","tool_calls":[{}]})",
      R"({"role":"assistant","content":"a","reasoning_content":"hidden"})",R"({"role":"assistant","content":["a"]})"}) {
    const auto failed=post(api,chat,std::string(R"({"continue_final_message":true,"messages":[{"role":"user","content":"ask"},)")+
        invalid+"]}");
    test_require(failed.status==400,"plain final assistant text is required");
  }
  test_require(post(api,chat,messages+R"(,"continue_final_message":"yes"})").status==400,"typed option");
  test_require(post(api,chat,R"({"continue_final_message":true,"messages":[{"role":"assistant","content":"a"}]})").status==400,
      "need an earlier message to render");
}
void literal_prefix() {
  const auto file=test_value(fixture::qwen4_chat().open());
  const auto tokenizer=test_value(Tokenizer::create(file));
  const auto format=test_value(JinjaTemplate::compile(
      R"({{ messages[-1].content }}<|im_end|>{% if add_generation_prompt %}<|im_start|>assistant<think></think>{% endif %})"));
  auto engine=fake_engine();
  engine.encode_chat=[&](const std::string& json) { return format.encode_request(tokenizer,json); };
  engine.tokenize=[&](std::string_view text) {return tokenizer.encode(text);};
  const auto request=test_value(parse_chat_request(
      R"({"messages":[{"role":"user","content":"hello"},{"role":"assistant","content":"  <|im_end|>β\n"}],"continue_final_message":true})",{}));
  const auto rendered=test_value(encode_chat_prompt(engine,request));
  test_require(test_value(tokenizer.decode(rendered.tokens))=="hello<|im_end|><|im_start|>assistant<think></think>  <|im_end|>β\n" &&
      std::ranges::count(rendered.tokens,*tokenizer.special_id("<|im_end|>"))==1,"ordinary assistant text cannot inject control tokens");
}
}
int main() { images();continuation();literal_prefix(); }
