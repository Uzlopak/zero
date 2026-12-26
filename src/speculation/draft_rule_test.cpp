// The Qwen4 draft-length rule (granit's): the acceptance table, the cumulative keep rule and the per-request
// threshold.
#include "speculation/draft_rule.hpp"
#include "core/test_support.hpp"

#include <array>
#include <cmath>
#include <vector>

namespace {
using namespace zero;
void table() {
  // Each bin's rate from its lower edge on; NaN is no probability.
  const std::array<std::pair<float,float>,10> cases{{{0.f,0.14f},{0.2999f,0.14f},{0.3f,0.35f},{0.5f,0.43f},
      {0.7f,0.66f},{0.8f,0.66f},{0.9f,0.85f},{0.95f,0.85f},{0.99f,0.98f},{1.f,0.98f}}};
  test_require(qwen4_draft_bin(std::nanf(""))==-1,"NaN has no bin");
  for (const auto& [p,rate]:cases)
    test_require(qwen4_draft_acceptance(p)==rate,"acceptance("+std::to_string(p)+")");
  test_require(qwen4_draft_acceptance(std::nanf(""))==0.f,"a NaN probability is never accepted");
}
void keep() {
  // 0.98 * 0.85 = 0.833, then * 0.35 = 0.2916: below 0.35 at the third draft.
  const std::vector<float> p{0.995f,0.96f,0.4f};
  test_require(qwen4_draft_keep(p,0,0.35f) && qwen4_draft_keep(p,1,0.35f),"sure drafts stay");
  test_require(!qwen4_draft_keep(p,2,0.35f),"the joint chance decays below the threshold");
  test_require(qwen4_draft_keep(p,2,0.25f),"a lower threshold keeps it");
  test_require(qwen4_draft_keep(p,2,0.f),"threshold 0 keeps every draft");
  test_require(!qwen4_draft_keep(std::span(p).first(1),1,0.f),"a draft that was not made does not stay");
  // A middling first draft (0.43) is proposed, a poor one (0.14) is not.
  test_require(qwen4_draft_keep(std::vector<float>{0.6f},0,0.35f),"a middling first draft stays");
  test_require(!qwen4_draft_keep(std::vector<float>{0.25f},0,0.35f),"a poor first draft goes");
}
void threshold() {
  Qwen4DraftThreshold base;
  test_require(base.value()==0.35f,"the threshold starts at the base");
  // Drafts accepted as often as the table predicts leave it there.
  Qwen4DraftThreshold even;
  const std::vector<float> sure{0.995f,0.995f};
  for (int i=0;i<200;++i) even.observe(sure,(i%25)==0?1:2);   // expected 1.94 a window, observed 1.96
  test_require(even.value()<0.35f && even.value()>0.25f,"a small surplus lowers it part of the way");
  // A run of fully accepted middling drafts (far above the table) takes it to the floor.
  Qwen4DraftThreshold good;
  const std::vector<float> middling{0.6f,0.6f,0.6f};
  for (int i=0;i<50;++i) good.observe(middling,3);
  test_require(std::abs(good.value()-0.25f)<1e-6f,"running well: the floor, "+std::to_string(good.value()));
  // Rejected drafts raise it back to the base.
  for (int i=0;i<300;++i) good.observe(middling,0);
  test_require(good.value()==0.35f,"running badly: the base, "+std::to_string(good.value()));
  // Too little evidence (under half a draft expected) changes nothing.
  Qwen4DraftThreshold little;
  little.observe(std::vector<float>{0.1f},1);
  test_require(little.value()==0.35f,"one unlikely draft is not evidence");
  good.reset();
  test_require(good.value()==0.35f,"reset returns to the base");
  // Old windows fade: a good start is forgotten after 60 rejected windows. Counted in full, it would still
  // hold the floor.
  for (int i=0;i<50;++i) good.observe(middling,3);
  for (int i=0;i<60;++i) good.observe(middling,0);
  test_require(good.value()==0.35f,"old windows decay, "+std::to_string(good.value()));
}
}
int main() {
  table();
  keep();
  threshold();
}
