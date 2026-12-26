// ByteGrammar's validators guard what the GPU follows: each rule, broken alone, must be refused. Built with
// _GLIBCXX_ASSERTIONS, so that a validator that indexes past a program fails as well.
#include "core/grammar.hpp"
#include "core/test_support.hpp"

#include <utility>

namespace {
using namespace zero;
using Words=std::vector<uint32_t>;

ByteGrammar of(Words words) { ByteGrammar grammar; grammar.words=std::move(words); return grammar; }
bool refused(Words words) { return !of(std::move(words)).valid(); }
bool refused(Words words,size_t at,uint32_t value) { words[at]=value; return refused(std::move(words)); }

// A stack program with one instruction of each kind, at 4 (split), 7 (call), 10 (token ranges) and 16 (byte class),
// ending at 274, then one excluded id range.
Words program() {
  Words words{0,4,2,274, 1,7,10, 2,10,16, 4,16,0,1,3,5, 3,UINT32_MAX};
  words.resize(274,16);  // the byte table: every byte leads back to the class
  words.insert(words.end(),{1,7,9});
  return words;
}

void stack_programs() {
  const auto good=of(program());
  test_require(good.stack() && good.valid() && good.valid_stack(10),"a program with every instruction");
  test_require(!good.valid_stack(9),"an excluded id past the vocabulary");
  test_require(refused(program(),275,10),"an excluded range in the wrong order");
  test_require(refused(program(),274,2),"more excluded ranges than there are words");
  test_require(refused(program(),3,3) && refused(program(),3,277),"an end outside the program");
  test_require(refused(program(),4,5),"an unknown instruction");
  test_require(refused(program(),1,5) && refused(program(),1,274),"a root that starts no instruction");
  test_require(refused(program(),5,5) && refused(program(),11,5) && refused(program(),17,5),"a next that starts none");
  test_require(refused(program(),6,5) && refused(program(),9,5),"a second target that starts none");
  test_require(refused(program(),118,5),"a byte's target that starts none");
  test_require(refused(program(),12,2),"a negation flag that is neither 0 nor 1");
  test_require(refused({0,4,2,8, 4,4,0,0, 0}),"token ranges with none");
  test_require(refused({0,4,2,6, 4,4, 0}),"token ranges cut off before their count");
  test_require(refused({0,4,2,8, 4,4,0,1000, 0}),"more token ranges than there is room for");
  test_require(refused({0,4,2,6, 1,4, 0}),"an instruction that runs past the end");
  auto truncated=program();
  truncated.pop_back();
  test_require(refused(std::move(truncated)),"a truncated program");
  // 4,194,304 words is the largest program.
  for (const uint32_t ranges:{2097148u,2097149u}) {
    Words large{0,4,2,7, 1,4,4, ranges};
    large.resize(large.size()+2*size_t(ranges));
    test_require(of(std::move(large)).valid()==(ranges==2097148u),"the size limit");
  }
}

// {states, start, counted, reserved}, accepting[states], next[states][256]. State 2 accepts; 'a' leads 1 to 2.
Words table(uint32_t states,uint32_t counted) {
  Words words(4+size_t(states)*257,0);
  words[0]=states; words[1]=1; words[2]=counted;
  words[4+2]=1;
  words[4+states+256+'a']=2;
  return words;
}

void tables() {
  constexpr size_t edge=4+3+256+'a';
  test_require(of(table(3,0)).valid() && of(table(3,1)).valid() && of(table(8193,0)).valid(),"flat tables");
  test_require(refused(table(8194,0)),"too many states");
  test_require(refused(table(3,0),1,0) && refused(table(3,0),1,3),"a start that is dead or out of range");
  test_require(refused(table(3,0),2,3) && refused(table(3,0),3,1),"unknown header fields");
  test_require(refused(table(3,0),4,1),"an accepting dead state");
  test_require(refused(table(3,0),5,2),"an accepting flag that is neither 0 nor 1");
  test_require(refused(table(3,0),edge,3),"an edge past the states");
  const uint32_t counted=2u|(1u<<14)|(5u<<16);
  test_require(!refused(table(3,1),edge,counted),"a counted edge");
  test_require(refused(table(3,0),edge,counted),"a counted edge without the flag");
  test_require(refused(table(3,1),edge,5u<<16) && refused(table(3,1),edge,3u|(5u<<16)),"a counted edge to no state");
  auto truncated=table(3,0);
  truncated.pop_back();
  test_require(refused(std::move(truncated)) && refused(Words{3,1,0}),"a truncated table");
}
}

int main() {
  stack_programs();
  tables();
}
