// What a drafter and a target must agree on for the draft kernels. No checkpoint or GPU needed.
#include "dflash2/ze_draft.hpp"
#include "core/test_support.hpp"

int main() {
  using namespace zero;
  Qwen4Config target{};
  target.hidden=2048;
  target.vocab=248320;
  const auto accepted=[&](const Dflash2Config& c, uint32_t slots=5, uint32_t width=2048) {
    return bool(Dflash2ZeDraft::check(c,target,slots,width));
  };
  const Dflash2Config released;
  test_require(accepted(released),"the released drafter was refused");
  test_require(!accepted(released,4) && !accepted(released,5,1024),"taps that are not the drafter's were accepted");
  // The head's kernels hold 16 candidates and a selector of rank 256, and the mask row is read from the target's table.
  const std::pair<uint32_t Dflash2Config::*,uint32_t> bad[]{{&Dflash2Config::hidden,1024},{&Dflash2Config::vocab,1000},
      {&Dflash2Config::top_k,8},{&Dflash2Config::rank,128},{&Dflash2Config::mask_id,248320}};
  for (const auto& [field,value]:bad) {
    Dflash2Config c=released;
    c.*field=value;
    test_require(!accepted(c),"an unsupported drafter was accepted");
  }
  return 0;
}
