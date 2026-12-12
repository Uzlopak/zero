#include "qwen4/reference/qwen4_qsa.hpp"
#include "core/test_support.hpp"

#include <cmath>
#include <vector>

namespace {
using namespace zero;
bool near(float a, float b) { return std::abs(a-b)<1e-5f; }
// Two heads of width 4, blocks of 4 positions, two blocks kept, the first two dimensions rotated.
const Qwen4QsaShape shape{2,4,4,2,2,10000.f,0.f};

void pool() {
  // The mean {2, 2, 2, 2} has RMS 2; normed it is the norm's weights.
  const std::vector<float> raw{1,2,3,4, 3,2,1,0, 1,1,1,1, 3,3,3,3}, norm{1,2,1,1};
  std::vector<float> pooled(4);
  test_ok(qwen4_qsa_pool(raw,norm,0,shape,pooled));
  test_require(near(pooled[0],1) && near(pooled[1],2) && near(pooled[2],1) && near(pooled[3],1),
      "a block's key is the norm of its raw keys' mean");
  // Rotated to its first position: only the pair (0, 1), by angle 3.
  test_ok(qwen4_qsa_pool(raw,norm,3,shape,pooled));
  test_require(near(pooled[0],std::cos(3.f)-2*std::sin(3.f)) && near(pooled[1],std::sin(3.f)+2*std::cos(3.f)) &&
      near(pooled[2],1) && near(pooled[3],1),"a block's key is rotated to its first position");
  test_require(!qwen4_qsa_pool(std::vector<float>(12),norm,0,shape,pooled),"a block takes four raw keys");
}

void query() {
  std::vector<float> q{2,2,2,2, 0,0,0,4};
  test_ok(qwen4_qsa_query(q,std::vector<float>{1,1,1,1},0,shape));
  test_require(near(q[0],1) && near(q[3],1) && near(q[6],0) && near(q[7],2),"each head is normed by itself");
  test_require(!qwen4_qsa_query(q,std::vector<float>{1,1,1},0,shape),"the norm has the key width");
}

void scores() {
  // Head 0 reads dimension 0, head 1 dimension 1; negative head scores count as 0.
  const std::vector<float> q{1,0,0,0, 0,1,0,0}, pooled{2,-1,0,0, -3,5,0,0, -1,-1,0,0};
  std::vector<float> score(3);
  test_ok(qwen4_qsa_scores(q,pooled,shape,score));
  test_require(score[0]==2 && score[1]==5 && score[2]==0,"a block scores the sum of its rectified head dots");
  std::vector<float> short_scores(2);
  test_require(!qwen4_qsa_scores(q,pooled,shape,short_scores),"one score per pooled key");
}

void cells() {
  // Up to 2 * 4 + 3 = 11 positions every cell is kept.
  test_require(!qwen4_qsa_selects(10,shape) && qwen4_qsa_selects(11,shape),"selection starts past two blocks and a tail");
  const auto all=test_value(qwen4_qsa_cells({},10,shape));
  test_require(all.size()==11 && all.front()==0 && all.back()==10,"before selection a token sees every cell");
  // Position 11: blocks 0..1 complete plus block 2 (8..11), three blocks, no tail.
  const auto three=test_value(qwen4_qsa_cells(std::vector<float>{0.5f,2,1},11,shape));
  test_require(three==std::vector<uint32_t>{4,5,6,7,8,9,10,11},"the best two blocks, ascending");
  // Position 13: three complete blocks and the tail 12, 13.
  const auto tail=test_value(qwen4_qsa_cells(std::vector<float>{0.5f,2,1},13,shape));
  test_require(tail==std::vector<uint32_t>{4,5,6,7,8,9,10,11,12,13},"the tail follows the blocks");
  const auto ties=test_value(qwen4_qsa_cells(std::vector<float>{1,1,1},13,shape));
  test_require(ties==std::vector<uint32_t>{0,1,2,3,4,5,6,7,12,13},"equal scores keep the lower block");
  // A NaN score counts as 0, so it ties with block 0 and loses to it.
  const float nan=std::nanf("");
  const auto odd=test_value(qwen4_qsa_cells(std::vector<float>{0,nan,0,5},15,shape));
  test_require(odd==std::vector<uint32_t>{0,1,2,3,12,13,14,15},"a NaN score counts as 0");
  test_require(!qwen4_qsa_cells(std::vector<float>{1,2},13,shape),"one score per complete block");
}
}

int main() {
  pool();
  query();
  scores();
  cells();
}
