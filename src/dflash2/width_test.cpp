#include "dflash2/width.hpp"
#include "core/test_support.hpp"

#include <limits>
#include <vector>

namespace zero {
namespace {
// Confident drafts are all verified, doubtful ones are not, and a draft that cannot pay for its row ends the walk.
void choose() {
  Dflash2Width width;
  test_require(width.choose(std::vector<float>{0.95f,0.95f,0.95f,0.95f,0.95f,0.95f,0.95f})==7,"confident: every row");
  // A row costs about a sixteenth of a step, so only a draft less likely than that cannot pay for itself.
  test_require(width.choose(std::vector<float>{0.2f})==1,"one in five pays for a row");
  test_require(width.choose(std::vector<float>{0.03f,0.03f,0.03f})==0,"doubtful: none");
  const uint32_t mixed=width.choose(std::vector<float>{0.95f,0.9f,0.02f,0.9f,0.9f});
  test_require(mixed>=1 && mixed<=2,"a doubtful draft stops the chain before it pays");
  test_require(width.choose(std::vector<float>{})==0,"no drafts");
  // A confidence that is not a number counts as none at all, in choosing and in counting.
  const std::vector<float> broken{std::numeric_limits<float>::quiet_NaN(),0.95f};
  test_require(width.choose(broken)==0,"a draft without a confidence was verified");
  width.observe(broken,2,2);
  // Every verified draft stayed, however many the caller says.
  width.observe(std::vector<float>{0.95f},1,UINT32_MAX);
}

// Counts move the estimate from the draft's own confidence toward what verification kept.
void calibrate() {
  Dflash2Width width;
  const std::vector<float> overconfident{0.9f,0.9f,0.9f};
  test_require(width.choose(overconfident)==3,"before any evidence the confidence is the estimate");
  for (int step=0;step<200;++step) width.observe(overconfident,3,0);  // the first draft is always wrong
  test_require(width.choose(overconfident)==0,"drafts that never stay are not verified");
  Dflash2Width fresh;
  const std::vector<float> doubtful{0.3f,0.3f,0.3f};
  for (int step=0;step<200;++step) fresh.observe(doubtful,3,3);
  test_require(fresh.choose(doubtful)==3,"drafts that always stay are verified despite a low confidence");
}

// Later drafts count only when the ones before them stayed.
void reached() {
  Dflash2Width width;
  const std::vector<float> chain{0.95f,0.5f,0.5f};
  for (int step=0;step<200;++step) width.observe(chain,3,1);  // the first stays, the second never
  test_require(width.choose(chain)==1,"the second draft is not worth its row");
}

}
}

int main() {
  zero::choose();
  zero::calibrate();
  zero::reached();
  return 0;
}
