#include "reference/dflash2/selector.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <numeric>

namespace zero {
Result<std::vector<Dflash2Candidate>> dflash2_top_k(std::span<const float> logits, uint32_t k) {
  if (!k || k>logits.size()) return failure("DFlash2 top-k: k outside the vocabulary");
  std::vector<uint32_t> order(logits.size());
  std::iota(order.begin(),order.end(),0u);
  const auto better=[&](uint32_t a, uint32_t b) { return logits[a]>logits[b] || (logits[a]==logits[b] && a<b); };
  std::partial_sort(order.begin(),order.begin()+k,order.end(),better);
  std::vector<Dflash2Candidate> best(k);
  for (uint32_t i=0;i<k;++i) best[i]={order[i],logits[order[i]]};
  return best;
}

namespace {
float bf16(uint16_t bits) { return std::bit_cast<float>(uint32_t(bits)<<16); }
}

namespace {
struct Pick { uint32_t index; float confidence; };

[[nodiscard]] Status validate(std::span<const Dflash2Candidate> candidates, uint32_t rows, uint32_t k,
                              std::span<const float> gates, const Dflash2Codebooks& books, uint32_t anchor,
                              std::span<const float> draws) {
  if (!draws.empty() && draws.size()<rows) return failure("DFlash2 path: fewer draws than rows");
  const size_t rank=books.rank;
  if (!rank || !k || books.predecessor.size()!=books.successor.size() || books.predecessor.size()%rank)
    return failure("DFlash2 path: invalid codebooks");
  const size_t vocab=books.predecessor.size()/rank;
  if (candidates.size()<size_t(rows)*k || gates.size()<size_t(rows)*rank) return failure("DFlash2 path: inputs too short");
  if (anchor>=vocab) return failure("DFlash2 path: anchor outside the vocabulary");
  for (size_t i=0;i<size_t(rows)*k;++i)
    if (candidates[i].id>=vocab) return failure("DFlash2 path: candidate outside the vocabulary");
  return {};
}

// One row's pick after the token `previous`: the best of score + the pair term, and its softmax share.
Pick pick(const Dflash2Candidate* entries, uint32_t k, const float* gate, const Dflash2Codebooks& books, uint32_t previous,
          float draw) {
  const size_t rank=books.rank;
  std::vector<float> scores(k);
  uint32_t best=0;
  for (uint32_t i=0;i<k;++i) {
    float pair=0.f;
    for (size_t r=0;r<rank;++r)
      pair+=bf16(books.predecessor[size_t(previous)*rank+r])*gate[r]*bf16(books.successor[size_t(entries[i].id)*rank+r]);
    scores[i]=entries[i].score+pair;
    if (scores[i]>scores[best]) best=i;
  }
  std::vector<float> weights(k);
  float denominator=0.f;
  for (uint32_t i=0;i<k;++i) { weights[i]=std::exp(scores[i]-scores[best]); denominator+=weights[i]; }
  uint32_t chosen=best;
  if (draw>=0.f) {   // the first candidate whose running share passes the draw (the last when rounding leaves a sliver)
    const float target=draw*denominator;
    float running=0.f;
    chosen=k-1;
    for (uint32_t i=0;i<k;++i) {
      running+=weights[i];
      if (running>target) { chosen=i; break; }
    }
  }
  return {chosen,weights[chosen]/denominator};
}
}

Result<Dflash2Path> dflash2_path(std::span<const Dflash2Candidate> candidates, uint32_t rows, uint32_t k,
                                 std::span<const float> gates, const Dflash2Codebooks& books, uint32_t anchor,
                                 std::span<const float> draws) {
  ZERO_CHECK(validate(candidates,rows,k,gates,books,anchor,draws));
  const auto draw_of=[&](uint32_t row) { return draws.empty()?-1.f:draws[row]; };
  Dflash2Path path;
  uint32_t previous=anchor;
  for (uint32_t row=0;row<rows;++row) {
    const auto* entries=&candidates[size_t(row)*k];
    const Pick chosen=pick(entries,k,&gates[size_t(row)*books.rank],books,previous,draw_of(row));
    path.ids.push_back(entries[chosen.index].id);
    path.confidence.push_back(chosen.confidence);
    previous=entries[chosen.index].id;
  }
  return path;
}

Result<Dflash2Path> dflash2_path_chase(std::span<const Dflash2Candidate> candidates, uint32_t rows, uint32_t k,
                                       std::span<const float> gates, const Dflash2Codebooks& books, uint32_t anchor,
                                 std::span<const float> draws) {
  ZERO_CHECK(validate(candidates,rows,k,gates,books,anchor,draws));
  const auto draw_of=[&](uint32_t row) { return draws.empty()?-1.f:draws[row]; };
  // picks[row][s]: row's pick after candidate s of the row before; row 0 has the anchor as its only state.
  std::vector<uint32_t> picks(size_t(rows)*k,0);
  for (uint32_t row=0;row<rows;++row)
    for (uint32_t s=0;s<(row?k:1);++s) {
      const uint32_t previous=row?candidates[size_t(row-1)*k+s].id:anchor;
      picks[size_t(row)*k+s]=pick(&candidates[size_t(row)*k],k,&gates[size_t(row)*books.rank],books,previous,draw_of(row)).index;
    }
  Dflash2Path path;
  uint32_t state=0;
  for (uint32_t row=0;row<rows;++row) {
    const auto* entries=&candidates[size_t(row)*k];
    const uint32_t previous=row?candidates[size_t(row-1)*k+state].id:anchor;
    const Pick chosen=pick(entries,k,&gates[size_t(row)*books.rank],books,previous,draw_of(row));
    state=picks[size_t(row)*k+state];
    path.ids.push_back(entries[state].id);
    path.confidence.push_back(chosen.confidence);
  }
  return path;
}
}
