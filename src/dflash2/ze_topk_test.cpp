// dflash2_topk_ze (each row split over groups, each keeping its range's 16 best) and dflash2_topk_merge_ze (the 16 best of
// the groups' lists) against dflash2_top_k on 7 rows of the released vocabulary: the same 16 ids and scores in the same order,
// equal scores (the logits sit on a coarse grid, so there are many) by lower id first.
#include "reference/dflash2/selector.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cmath>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: dflash2_ze_topk_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto split=test_value(Qwen4ZeKernel::load(*context,argv[1],"dflash2_topk_ze"));
  const auto merge=test_value(Qwen4ZeKernel::load(*context,argv[1],"dflash2_topk_merge_ze"));
  constexpr uint32_t rows=7, top=16;
  std::mt19937 rng(66);
  // The released vocabulary, and one that no group count divides, with fewer entries than groups * 16 in some ranges.
  for (const uint32_t vocab:{248320u,100003u,700u}) {
    for (const uint32_t groups:{32u,5u}) {
      for (const int levels:{4000,12,1,0}) {   // distinct-ish values, heavy ties, all equal, holes
        std::vector<float> logits(size_t(rows)*vocab);
        // Holes: nine entries in ten are -inf or NaN, so some groups' ranges hold fewer than 16; neither is ever taken.
        for (float& v:logits)
          v=levels ? float(int(rng()%uint32_t(levels))-levels/2)/16.f : rng()%10 ? (rng()&1 ? -INFINITY : NAN) : float(rng()%64)/16.f;
        const auto logits_b=qwen4_test_upload(*context,logits);
        // The reference cannot order a NaN; -inf stands for it, as both lose to every finite entry.
        std::vector<float> ordered=logits;
        for (float& v:ordered) if (std::isnan(v)) v=-INFINITY;
        auto cand_ids=test_value(ZeBuffer::create(*context,size_t(rows)*groups*top*4));
        auto cand_scores=test_value(ZeBuffer::create(*context,size_t(rows)*groups*top*4));
        auto ids=test_value(ZeBuffer::create(*context,rows*top*4)), scores=test_value(ZeBuffer::create(*context,rows*top*4));
        auto batch=test_value(ZeBatch::create(*context,2));
        test_ok(batch.add("split",split.kernel,{groups,rows,1},{16,1,1},
            {logits_b,cand_ids,cand_scores,ZeArg::u32(vocab),ZeArg::u32(groups)}));
        test_ok(batch.add("merge",merge.kernel,{rows,1,1},{8,1,1},{cand_ids,cand_scores,ids,scores,ZeArg::u32(groups)}));
        test_ok(batch.prepare());
        test_ok(batch.run());
        for (uint32_t r=0;r<rows;++r) {
          const auto want=test_value(dflash2_top_k(std::span(ordered).subspan(size_t(r)*vocab,vocab),top));
          for (uint32_t i=0;i<top;++i)
            test_require(ids.data<uint32_t>()[r*top+i]==want[i].id && scores.data<float>()[r*top+i]==want[i].score,
                         "vocab "+std::to_string(vocab)+" groups "+std::to_string(groups)+" levels "+std::to_string(levels)+
                         " row "+std::to_string(r)+" entry "+std::to_string(i));
        }
      }
    }
  }
}
