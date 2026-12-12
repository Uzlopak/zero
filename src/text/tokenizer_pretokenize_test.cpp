// The qwen35 split regex, as listed in llama.cpp's llama-vocab.cpp.
#include "text/tokenizer_pretokenize.hpp"
#include "core/test_support.hpp"
#include <vector>

namespace {
void split(std::string_view text, std::vector<std::string_view> expected) {
  const auto pieces=zero::test_value(zero::tokenizer_pretokenize(text,"qwen35"));
  zero::test_require(pieces==expected,text);
}
}

int main() {
  split("Hello World's 123,  x\n\n  y",{"Hello"," World","'s"," ","1","2","3",","," "," x","\n\n"," "," y"});
  split("a!!\n b",{"a","!!\n"," b"});
  split("it'S (foo\tdef \n",{"it","'S"," (","foo","\tdef"," \n"});
  split("x = -1",{"x"," ="," -","1"});
  zero::test_require(zero::test_value(zero::tokenizer_pretokenize("a 12","qwen4"))==
      zero::test_value(zero::tokenizer_pretokenize("a 12","qwen35")),"qwen4 must split as qwen35");
  split("caf\xc3\xa9 \xd9\xa3",{"caf\xc3\xa9"," ","\xd9\xa3"});
  return 0;
}
