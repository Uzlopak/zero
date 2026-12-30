// dflash2_select_ze (the selector's parallel walk) against dflash2_path_chase and dflash2_path. Values sit on a coarse
// grid, so every product and sum is exact in FP32: picks, ties included, must match exactly.
#include "reference/dflash2/selector.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <bit>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: dflash2_ze_select_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto select=test_value(Qwen4ZeKernel::load(*context,argv[1],"dflash2_select_ze"));
  constexpr uint32_t top=16, rank=256, vocab=2000;
  std::mt19937 rng(55);
  const auto grid=[&](int scale) { return float(int(rng()%9)-4)/float(scale); };
  for (int trial=0;trial<20;++trial) {
    const uint32_t rows=1+uint32_t(trial/2)%8;   // every row count, greedy and sampled; one row has its own path
    std::vector<uint16_t> pred(size_t(vocab)*rank), succ(size_t(vocab)*rank);
    for (auto& v:pred) v=uint16_t(std::bit_cast<uint32_t>(grid(4))>>16);
    for (auto& v:succ) v=uint16_t(std::bit_cast<uint32_t>(grid(4))>>16);
    std::vector<Dflash2Candidate> candidates;
    std::vector<uint32_t> ids;
    std::vector<float> scores, gates(size_t(rows)*rank), draws(rows);
    for (uint32_t i=0;i<rows*top;++i) {
      const Dflash2Candidate c{uint32_t(rng()%vocab),float(int(rng()%33)-16)/8.f};
      candidates.push_back(c);
      ids.push_back(c.id);
      scores.push_back(c.score);
    }
    for (float& g:gates) g=grid(4);
    for (float& u:draws) u=trial%2?float(rng()%1000)/1000.f:-1.f;   // odd trials sample, even ones are greedy
    const uint32_t anchor=uint32_t(rng()%vocab);
    const Dflash2Codebooks books{pred,succ,rank};
    const auto want=test_value(dflash2_path_chase(candidates,rows,top,gates,books,anchor,draws));
    const auto serial=test_value(dflash2_path(candidates,rows,top,gates,books,anchor,draws));
    test_require(want.ids==serial.ids,"the oracles agree");
    const auto ids_b=qwen4_test_upload(*context,ids), scores_b=qwen4_test_upload(*context,scores), gates_b=qwen4_test_upload(*context,gates), draws_b=qwen4_test_upload(*context,draws);
    const auto pred_b=qwen4_test_upload(*context,pred), succ_b=qwen4_test_upload(*context,succ);
    auto anchor_b=test_value(ZeBuffer::create(*context,16));
    anchor_b.data<uint32_t>()[0]=anchor;
    auto out_ids=test_value(ZeBuffer::create(*context,rows*4)), out_conf=test_value(ZeBuffer::create(*context,rows*4));
    auto batch=test_value(ZeBatch::create(*context,1));
    test_ok(batch.add("dflash2_select_ze",select.kernel,{1,1,1},{256,1,1},
        {ids_b,scores_b,gates_b,pred_b,succ_b,anchor_b,out_ids,out_conf,ZeArg::u32(rows),draws_b}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    for (uint32_t r=0;r<rows;++r) {
      test_require(out_ids.data<uint32_t>()[r]==want.ids[r],"trial "+std::to_string(trial)+" row "+std::to_string(r)+" id");
      test_require(std::abs(out_conf.data<float>()[r]-want.confidence[r])<=1e-5f*want.confidence[r]+1e-7f,
                   "trial "+std::to_string(trial)+" row "+std::to_string(r)+" confidence");
    }
  }
}
