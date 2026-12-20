#include "text/tokenizer_pretokenize.hpp"
#include "core/test_support.hpp"
#include <vector>

namespace {
void split(std::string_view text, std::vector<std::string_view> expected) {
  const auto pieces=zero::test_value(zero::tokenizer_pretokenize(text,"qwen4"));
  zero::test_require(pieces==expected,text);
}
}

int main() {
  split("Hello World's 123,  x\n\n  y",{"Hello"," World","'s"," ","1","2","3",","," "," x","\n\n"," "," y"});
  split("a!!\n b",{"a","!!\n"," b"});
  split("it'S (foo\tdef \n",{"it","'S"," (","foo","\tdef"," \n"});
  split("x = -1",{"x"," ="," -","1"});
  split("we'ſtart",{"we","'ſtart"});
  for (const auto retired : {"inkling2", "qwen35"})
    zero::test_require(!zero::tokenizer_pretokenize("a 12",retired),"accepted a retired pre-tokenizer");
  split("caf\xc3\xa9 \xd9\xa3",{"caf\xc3\xa9"," ","\xd9\xa3"});
  const auto qwen2=zero::test_value(zero::tokenizer_pretokenize("e\xcc\x81 x123 it's","qwen2"));
  zero::test_require(qwen2==std::vector<std::string_view>{"e","\xcc\x81"," x","1","2","3"," it","'s"},
                     "Qwen2 combining marks and digits match the reference regex");
  const auto long_s=zero::test_value(zero::tokenizer_pretokenize("we'ſtart","qwen2"));
  zero::test_require(long_s==std::vector<std::string_view>{"we","'ſ","tart"},
                     "Qwen2 contraction uses Unicode case folding");
  return 0;
}
