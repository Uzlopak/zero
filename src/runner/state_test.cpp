// The rules of which state bytes a range of positions covers. The round trip itself runs on the real model:
// qwen4_ze_check --state.
#include "runner/state_rows.hpp"
#include "core/test_support.hpp"

int main() {
  using namespace zero;
  // 4096 positions of 16 bytes, 1024 blocks of 4 positions, 8 bytes each.
  const auto range=[](const char* name, size_t size, size_t from, size_t to) {
    return qwen4_state_range(qwen4_state_rows(name,size,4096,1024,4),from,to,size);
  };
  for (const char* name:{"blk.0.keys","blk.0.values","blk.0.index_keys"}) {
    test_require(range(name,65536,0,0).bytes==0 && range(name,65536,0,3).bytes==48,"a per-position buffer has a row per token");
    test_require(range(name,65536,3,5).offset==48 && range(name,65536,3,5).bytes==32,"a range from the middle");
    test_require(range(name,65536,0,4096).bytes==65536 && range(name,65536,0,9000).bytes==65536,"more tokens than positions");
    test_require(range(name,65536,5000,9000).bytes==0,"wholly past the buffer");
  }
  test_require(range("blk.0.index_pooled",8192,0,0).bytes==0,"no tokens fill no block");
  test_require(range("blk.0.index_pooled",8192,0,1).bytes==8 && range("blk.0.index_pooled",8192,0,5).bytes==16,
               "a block counts as soon as it has a token");
  test_require(range("blk.0.index_pooled",8192,6,9).offset==8 && range("blk.0.index_pooled",8192,6,9).bytes==16,
               "the block holding the first position is included");
  test_require(range("blk.0.index_pooled",8192,0,9000).bytes==8192,"more tokens than blocks hold");
  for (const char* name:{"blk.0.gdn_state","blk.0.conv_history","taps"})
    test_require(qwen4_state_rows(name,100,4096,1024,4).row==0,"recurrent buffers and the taps ring are kept whole");
  // The drafter reads at most its window behind the position, so the ring does not grow with the context.
  test_require(qwen4_tap_rows(512)==512,"a short context needs a row per position");
  test_require(qwen4_tap_rows(131072)==2112 && qwen4_tap_rows(1048576)==2112,"the ring stops growing past the window");
  return 0;
}
