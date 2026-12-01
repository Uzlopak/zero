#include "model_prefill.hpp"
#include "test_support.hpp"
#include <vector>

int main() {
  using namespace zero;
  const auto chunks=[](size_t remaining,bool packed) {
    std::vector<size_t> counts;
    while (remaining) {
      const auto chunk=test_value(next_prefill_chunk(remaining,packed));
      test_require(chunk.count<=remaining && chunk.count<=chunk.width,"prefill chunk escaped graph bounds");
      counts.push_back(chunk.count); remaining-=chunk.count;
    }
    return counts;
  };
  test_require(chunks(200,true)==std::vector<size_t>({64,64,64,8}),"QA200 must use three full graphs and one tail");
  test_require(chunks(128,true)==std::vector<size_t>({64,64}),"exact chunks introduced an empty tail");
  test_require(chunks(65,true)==std::vector<size_t>({64,1}),"one-token tail must use decode");
  test_require(chunks(63,true)==std::vector<size_t>({8,8,8,8,8,8,8,7}),"short prompt must use bounded tails");
  test_require(chunks(200,false)==std::vector<size_t>(25,8),"legacy schedule changed");
  test_require(test_value(next_prefill_chunk(8,true)).width==8,"eight tokens used the wide graph");
  test_require(test_value(next_prefill_chunk(1,true)).width==1,"one token used a batched graph");
  test_require(test_value(next_prefill_chunk(SIZE_MAX,true)).count==64,"large token count overflowed");
  test_require(!next_prefill_chunk(0,true),"empty chunk accepted");
  test_require(test_value(next_prefill_chunk(200,true,128)).count==128,"M128 full chunk missing");
  test_require(test_value(next_prefill_chunk(72,true,128)).count==72,"M128 remainder split into tiny graphs");
  test_require(test_value(next_prefill_chunk(200,true,256)).count==200,"M256 must process QA200 in one chunk");
  test_require(test_value(next_prefill_chunk(58,true,256)).width==256,"wide remainder must reuse the wide graph");
  test_require(test_value(next_prefill_chunk(570,true,512)).count==512,"M512 full chunk missing");
  test_require(test_value(next_prefill_chunk(570,true,768)).count==570,"M768 active-prefix missing");
  test_require(test_value(next_prefill_chunk(570,true,1024)).count==570,"M1024 active-prefix missing");
  test_require(!next_prefill_chunk(200,true,2048),"oversized graph accepted");
}
