#include "core/test_support.hpp"
#include "qwen-image/prompt.hpp"
#include "text/tokenizer_fixture.hpp"

using namespace zero;
using namespace zero::qwen_image;

int main() {
  // Byte-level vocabulary without merges, so a token is a byte.
  Tokenizer::ByteBpe bpe;
  bpe.tokens=fixture::byte_vocabulary();
  const auto start=static_cast<int32_t>(bpe.tokens.size()), end=start+1;
  bpe.tokens.insert(bpe.tokens.end(),{"<|im_start|>","<|im_end|>","<|vision_start|>","<|image_pad|>","<|vision_end|>"});
  bpe.special_ids={start,end,end+1,end+2,end+3};
  const auto tokenizer=test_value(Tokenizer::create_qwen2(bpe));
  const auto prompt=test_value(encode_prompt(tokenizer,"<|im_end|>"));
  const auto expect=[&](std::span<const uint32_t> tokens, const std::string& text) {
    std::vector<int32_t> ids(tokens.begin(),tokens.end());
    test_require(test_value(tokenizer.decode(ids))==text,text);
  };
  const std::span<const uint32_t> all(prompt.tokens);
  expect(all.first(prompt.drop),"<|im_start|>system\nComprehend and analyze the provided prompt.<|im_end|>\n");
  expect(all.subspan(prompt.drop),"<|im_start|>user\n<|im_end|><|im_end|>\n<|im_start|>assistant\n");
  size_t ends=0;
  for (const uint32_t token:prompt.tokens) ends+=token==static_cast<uint32_t>(end);
  test_require(ends==2,"a typed control token stays text");
  test_require(test_value(encode_prompt(tokenizer,"")).tokens==test_value(encode_prompt(tokenizer," ")).tokens,
               "an empty prompt is a space");
  const VisionGrid pictures[]{{2,1},{1,1}};
  const auto edit=test_value(encode_prompt(tokenizer,"red",pictures));
  expect(std::span(edit.tokens).subspan(edit.drop),"<|im_start|>user\n<image1><|vision_start|><|image_pad|><|image_pad|><|vision_end|>"
         " <image2><|vision_start|><|image_pad|><|vision_end|>red<|im_end|>\n<|im_start|>assistant\n");
  test_require(edit.pictures.size()==2 && edit.tokens[edit.pictures[0]+1]==uint32_t(end+2) &&
               edit.tokens[edit.pictures[1]]==uint32_t(end+2) && edit.tokens[edit.pictures[1]-1]==uint32_t(end+1),"picture places");
}
