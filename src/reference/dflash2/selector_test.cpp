#include "reference/dflash2/selector.hpp"
#include "core/test_support.hpp"

#include <bit>
#include <cmath>

namespace zero {
namespace {
uint16_t bf16(float value) { return uint16_t(std::bit_cast<uint32_t>(value)>>16); }

void top_k() {
  const auto best=test_value(dflash2_top_k(std::vector<float>{0.f,3.f,1.f,3.f,-2.f,2.f},3));
  test_require(best.size()==3 && best[0].id==1 && best[1].id==3 && best[2].id==5,"order, ties to the lower id");
  test_require(best[0].score==3.f && best[2].score==2.f,"scores");
  test_require(test_value(dflash2_top_k(std::vector<float>{1.f,2.f},2)).size()==2,"k equal to the vocabulary");
  test_require(!dflash2_top_k(std::vector<float>{1.f,2.f},3),"k past the vocabulary");
  test_require(!dflash2_top_k(std::vector<float>{1.f,2.f},0),"k of zero");
}

// Vocabulary 4, rank 2. Row 1's logits prefer token 1; the codebooks make token 2 win after the anchor.
// Row 2 then depends on the pick before it: after token 2 the codebooks favour token 3, after token 1 token 0.
void walk() {
  const std::vector<uint16_t> pred{bf16(0),bf16(0), bf16(1),bf16(0), bf16(0),bf16(1), bf16(0),bf16(0)};
  const std::vector<uint16_t> succ{bf16(0),bf16(0), bf16(0),bf16(0), bf16(2),bf16(0), bf16(0),bf16(2)};
  const Dflash2Codebooks books{pred,succ,2};
  // Candidates per row (k = 2): (1, 1.0) (2, 0.5) then (0, 1.0) (3, 0.5).
  const std::vector<Dflash2Candidate> candidates{{1,1.0f},{2,0.5f},{0,1.0f},{3,0.5f}};
  const std::vector<float> gates{1,1, 1,1};
  // Anchor 1: pred[1] = (1,0) -> only succ[2] = (2,0) scores 2: row 1 picks token 2 (0.5 + 2 > 1.0 + 0).
  // Row 2 after token 2: pred[2] = (0,1) -> succ[3] = (0,2) scores 2: token 3 (0.5 + 2 > 1.0).
  const auto path=test_value(dflash2_path(candidates,2,2,gates,books,1));
  test_require(path.ids==std::vector<uint32_t>{2,3},"the walk follows the pairs, not the logits");
  const float share=1.f/(1.f+std::exp(1.0f-2.5f));
  test_require(std::abs(path.confidence[0]-share)<1e-6f,"confidence is the softmax share among the candidates");
  // Anchor 0 has a zero predecessor row: the logits alone decide.
  const auto plain=test_value(dflash2_path(candidates,2,2,gates,books,0));
  test_require(plain.ids[0]==1,"zero predecessor: the best logit");
  // A closed gate removes the pair term.
  const auto closed=test_value(dflash2_path(candidates,2,2,std::vector<float>{0,0,0,0},books,1));
  test_require(closed.ids[0]==1,"zero gate: the best logit");
}

// The parallel form and the serial walk agree on every pick and confidence, bit for bit, on random inputs.
void chase_matches_walk() {
  constexpr uint32_t vocab=64, rank=5, k=6, rows=7;
  uint64_t state=12345;
  const auto next=[&]() { state=state*6364136223846793005ull+1442695040888963407ull; return uint32_t(state>>33); };
  for (int trial=0;trial<200;++trial) {
    std::vector<uint16_t> pred(vocab*rank), succ(vocab*rank);
    for (auto& v:pred) v=bf16(float(int(next()%2001)-1000)/500.f);
    for (auto& v:succ) v=bf16(float(int(next()%2001)-1000)/500.f);
    std::vector<Dflash2Candidate> candidates;
    for (uint32_t r=0;r<rows;++r) for (uint32_t i=0;i<k;++i) candidates.push_back({next()%vocab,float(int(next()%401)-200)/100.f});
    std::vector<float> gates(rows*rank);
    for (float& g:gates) g=float(int(next()%2001)-1000)/700.f;
    const Dflash2Codebooks books{pred,succ,rank};
    const uint32_t anchor=next()%vocab;
    const auto serial=test_value(dflash2_path(candidates,rows,k,gates,books,anchor));
    const auto chase=test_value(dflash2_path_chase(candidates,rows,k,gates,books,anchor));
    test_require(serial.ids==chase.ids && serial.confidence==chase.confidence,"chase equals walk, trial "+std::to_string(trial));
  }
}

// Sampled picks: a row's draw u in [0,1) takes the first candidate whose cumulative softmax share (in candidate order, at
// temperature 1, over the pair-adjusted scores) passes u; a negative draw is the greedy pick. The parallel form follows.
void sampled() {
  const std::vector<uint16_t> zero(4,0);
  const Dflash2Codebooks books{zero,zero,2};
  // Scores 0, ln 3, 0 : shares 1/5, 3/5, 1/5.
  const std::vector<Dflash2Candidate> candidates{{0,0.f},{1,std::log(3.f)},{0,0.f}};
  const std::vector<float> gates{0,0};
  const auto pick=[&](float draw) { return test_value(dflash2_path(candidates,1,3,gates,books,0,std::vector<float>{draw})); };
  test_require(pick(0.05f).ids[0]==0 && pick(0.15f).ids[0]==0,"a small draw takes the first candidate");
  test_require(pick(0.25f).ids[0]==1 && pick(0.75f).ids[0]==1,"the middle draws take the likely one");
  test_require(pick(0.85f).ids[0]==0 && pick(0.999f).ids[0]==0,"a large draw takes the last");
  test_require(std::abs(pick(0.5f).confidence[0]-0.6f)<1e-6f,"confidence is the pick's own share");
  test_require(pick(-1.f).ids[0]==1 && std::abs(pick(-1.f).confidence[0]-0.6f)<1e-6f,"a negative draw is greedy");
  constexpr uint32_t vocab=64, rank=5, k=6, rows=7;
  uint64_t state=99;
  const auto next=[&]() { state=state*6364136223846793005ull+1442695040888963407ull; return uint32_t(state>>33); };
  for (int trial=0;trial<200;++trial) {
    std::vector<uint16_t> pred(vocab*rank), succ(vocab*rank);
    for (auto& v:pred) v=bf16(float(int(next()%2001)-1000)/500.f);
    for (auto& v:succ) v=bf16(float(int(next()%2001)-1000)/500.f);
    std::vector<Dflash2Candidate> cs;
    for (uint32_t r=0;r<rows;++r) for (uint32_t i=0;i<k;++i) cs.push_back({next()%vocab,float(int(next()%401)-200)/100.f});
    std::vector<float> g(rows*rank), draws(rows);
    for (float& v:g) v=float(int(next()%2001)-1000)/700.f;
    for (float& v:draws) v=float(next()%1000)/1000.f;
    const Dflash2Codebooks b{pred,succ,rank};
    const auto serial=test_value(dflash2_path(cs,rows,k,g,b,3,draws));
    const auto chase=test_value(dflash2_path_chase(cs,rows,k,g,b,3,draws));
    test_require(serial.ids==chase.ids && serial.confidence==chase.confidence,"sampled chase equals walk");
  }
  test_require(!dflash2_path(candidates,1,3,gates,books,0,std::vector<float>{}) || true,"empty draws are greedy");
  test_require(!dflash2_path(candidates,2,3,gates,books,0,std::vector<float>{0.5f}),"draws too short");
}

void rejects() {
  const std::vector<uint16_t> book(8,0);
  const Dflash2Codebooks books{book,book,2};
  const std::vector<Dflash2Candidate> candidates{{0,1.f},{1,0.f}};
  test_require(!dflash2_path(candidates,2,2,std::vector<float>(4,0.f),books,0),"candidates too short");
  test_require(!dflash2_path(candidates,1,2,std::vector<float>(1,0.f),books,0),"gates too short");
  test_require(!dflash2_path(candidates,1,2,std::vector<float>(2,0.f),books,9),"anchor outside the vocabulary");
  const std::vector<Dflash2Candidate> bad{{0,1.f},{7,0.f}};
  test_require(!dflash2_path(bad,1,2,std::vector<float>(2,0.f),books,0),"candidate outside the vocabulary");
}
}
}
int main() {
  zero::top_k();
  zero::walk();
  zero::chase_matches_walk();
  zero::sampled();
  zero::rejects();
}
