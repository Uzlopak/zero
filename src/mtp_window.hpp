#pragma once
#include <algorithm>
#include <array>
#include <span>

namespace zero {
// Request-local expected tokens / elapsed millisecond policy. Costs include
// every drafted row, even when a shorter prefix is sent to verification.
class MtpWindow {
 public:
  void reset() { costs_={}; tested_={}; accepted_={}; }
  void observe(unsigned verified, unsigned accepted, double ms,std::span<const double> chance={}) {
    if (verified>7 || !(ms>0)) return;
    costs_[verified]=costs_[verified]>0 ? 0.8*costs_[verified]+0.2*ms : ms;
    for (unsigned i=0;i<std::min<size_t>(chance.size(),accepted+1);++i) {
      const auto b=bin(chance[i]);
      tested_[b]=0.98*tested_[b]+1;
      accepted_[b]=0.98*accepted_[b]+(i<accepted?1:0);
    }
  }
  unsigned choose(std::span<const double> chance,double spent) const {
    double expected=1, joint=1, best=1/cost(0,spent);
    unsigned picked=0;
    for (unsigned i=0;i<std::min<size_t>(7,chance.size());++i) {
      joint*=rate(chance[i]); expected+=joint;
      const double rate=expected/cost(i+1,spent);
      if (rate>best) { best=rate; picked=i+1; }
    }
    return picked;
  }
  bool extend(std::span<const double> chance,unsigned maximum,double spent,double tail_ms=0) const {
    if (maximum<=chance.size() || chance.empty() || maximum>7) return false;
    std::array<double,7> optimistic{};
    std::copy(chance.begin(),chance.end(),optimistic.begin());
    // Unknown continuation at its optimistic upper bound: a negative decision
    // avoids work even if all later drafts were accepted.
    std::fill(optimistic.begin()+chance.size(),optimistic.end(),1.0);
    const auto prefix=choose(chance,spent);
    double e=1,joint=1,best=1/cost(0,spent),prefix_expected=1;
    for (unsigned i=0;i<maximum;++i) {
      joint*=rate(optimistic[i]); e+=joint;
      if (i+1==prefix) prefix_expected=e;
      if (i>=chance.size()) best=std::max(best,e/cost(i+1,spent+tail_ms));
    }
    return best>prefix_expected/cost(prefix,spent);
  }
 private:
  double cost(unsigned n,double spent) const {
    // Unmeasured verification cost is a prior. Add every already computed
    // draft, including any suffix excluded from this verifier window.
    double scale=1;
    for (unsigned measured=0;measured<8;++measured)
      if (costs_[measured]>0) {scale=costs_[measured]/(1+0.35*measured);break;}
    double estimated=scale*(1+0.35*n);
    if (n>3 && costs_[3]>0 && costs_[7]>0)
      estimated=costs_[3]+(costs_[7]-costs_[3])*double(n-3)/4;
    return spent + (costs_[n]>0 ? costs_[n] : estimated);
  }
  std::array<double,8> costs_{};
  static unsigned bin(double c) { return unsigned(std::clamp(c,0.0,1.0)*8); }
  double rate(double c) const {
    const auto b=bin(c);
    return (accepted_[b]+10*std::clamp(c,0.0,1.0))/(tested_[b]+10);
  }
  std::array<double,9> tested_{},accepted_{};
};
}
