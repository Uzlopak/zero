// The rules of the prompt cache and the snapshot that need no model. The round trip itself runs on the real
// model: qwen4_ze_check --state.
#include "runner/state_rows.hpp"
#include "core/test_support.hpp"

#include <array>
#include <vector>

int main() {
  using namespace zero;
  // 4096 positions of 16 bytes, 1024 blocks of 4 positions, 8 bytes each.
  const auto used=[](const char* name, size_t size, size_t count) {
    return qwen4_state_bytes(name,size,count,4096,1024,4);
  };
  for (const char* name:{"blk.0.keys","blk.0.values","blk.0.index_keys","taps"}) {
    test_require(used(name,65536,0)==0 && used(name,65536,3)==48,"a per-position buffer keeps a row per token");
    test_require(used(name,65536,4096)==65536 && used(name,65536,9000)==65536,"more tokens than positions");
  }
  test_require(used("blk.0.index_pooled",8192,0)==0,"no tokens fill no block");
  test_require(used("blk.0.index_pooled",8192,1)==8 && used("blk.0.index_pooled",8192,4)==8 &&
               used("blk.0.index_pooled",8192,5)==16,"a block counts as soon as it has a token");
  test_require(used("blk.0.index_pooled",8192,9000)==8192,"more tokens than blocks hold");
  for (const char* name:{"blk.0.gdn_state","blk.0.conv_history"})
    test_require(used(name,100,3)==100,"a recurrent buffer is kept whole");

  const std::vector<uint32_t> held{1,2,3}, longer{1,2,3,4}, same{1,2,3}, other{1,2,9,4}, shorter{1,2};
  test_require(qwen4_state_resumes(held,longer),"a prompt that goes on was refused");
  test_require(!qwen4_state_resumes(held,same),"a prompt with nothing left to process was accepted");
  test_require(!qwen4_state_resumes(held,shorter),"a shorter prompt was accepted");
  test_require(!qwen4_state_resumes(held,other),"another prefix was accepted");
  test_require(!qwen4_state_resumes({},longer),"an empty sequence was accepted");
  // Of several snapshots, the longest the prompt goes on from.
  const std::vector<uint32_t> first{1,2}, second{1,2,3}, apart{1,9}, none;
  using Held=std::array<std::span<const uint32_t>,3>;
  test_require(qwen4_state_longest(Held{first,second,apart},longer)==1,"the longest snapshot was passed over");
  test_require(qwen4_state_longest(Held{second,first,none},std::vector<uint32_t>{1,2,4})==1,"a snapshot that fits was refused");
  test_require(qwen4_state_longest(Held{apart,none,second},same)==3,"a snapshot with nothing left to read was taken");
  return 0;
}
