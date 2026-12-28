#include "check_pairs_bits.hpp"
#include <algorithm>
#include <array>
#include <bit>

namespace zero {
namespace {
// Every bit up to the highest set one, and none below the `zeros` lowest.
uint32_t range(uint64_t bound, int zeros) {
  const uint32_t up=bound>~0u ? ~0u : uint32_t((uint64_t(1)<<std::bit_width(bound))-1);
  return zeros>=32 ? 0 : up&(~0u<<zeros);
}
// Equal low bits of the operands give equal low bits of a sum or a product, so a result differs from the lowest
// differing bit up.
uint32_t from_lowest(uint32_t differs, uint32_t ones) {
  return differs ? ones&(~0u<<std::countr_zero(differs)) : 0;
}
Bits add(Bits a, Bits b) {
  if (!(a.ones&b.ones)) return {a.differs|b.differs,a.ones|b.ones};   // no bit can carry
  const uint32_t ones=range(uint64_t(a.ones)+b.ones,std::min(std::countr_zero(a.ones),std::countr_zero(b.ones)));
  // A multiple of 2^k that is the same in both, plus a value that differs below bit k only: the low k bits are the
  // other's, and above them both threads add the same two numbers.
  const auto keeps=[](Bits same, Bits other) {
    return !same.differs && std::countr_zero(same.ones)>=std::bit_width(other.differs);
  };
  if (keeps(a,b)) return {b.differs,ones};
  if (keeps(b,a)) return {a.differs,ones};
  return {from_lowest(a.differs|b.differs,ones),ones};
}
Bits multiply(Bits a, Bits b) {
  const uint32_t ones=range(uint64_t(a.ones)*b.ones,std::countr_zero(a.ones)+std::countr_zero(b.ones));
  return {from_lowest(a.differs|b.differs,ones),ones};
}
}

bool bits_known(std::string_view base) {
  constexpr std::array<std::string_view,12> kBases{"mov","and","or","xor","shl","shr","asr","add","add3","mul","mad","sel"};
  return base=="cmp" || std::ranges::contains(kBases,base);
}

Bits bits_negated(Bits a) {
  const uint32_t ones=a.ones ? ~0u<<std::countr_zero(a.ones) : 0;
  return {from_lowest(a.differs,ones),ones};
}

std::optional<Bits> bits_apply(const AsmInstruction& in, const std::vector<Bits>& s) {
  const auto is=[&](std::string_view base, size_t sources) { return in.base==base && s.size()==sources; };
  if (is("mov",1)) return s[0];
  if (is("add3",3)) return add(add(s[0],s[1]),s[2]);
  if (is("mad",3)) return add(multiply(s[1],s[2]),s[0]);
  if (s.size()!=2) return {};
  const Bits a=s[0], b=s[1];
  if (in.base=="and") return Bits{(a.differs&b.ones)|(b.differs&a.ones),a.ones&b.ones};
  if (in.base=="or" || in.base=="xor") {
    // `or` with a constant: the bits it sets are 1 in both.
    const bool sets=in.base=="or" && in.operands.size()==3 && in.operands[2].file==AsmFile::immediate;
    return Bits{(a.differs|b.differs)&(sets ? ~b.ones : ~0u),a.ones|b.ones};
  }
  if (in.base=="add") return add(a,b);
  if (in.base=="mul") return multiply(a,b);
  if (in.base=="sel") {
    if (in.flag.empty()) return Bits{a.differs|b.differs,a.ones|b.ones};   // the predicate picks
    return a.differs|b.differs ? Bits{~0u,a.ones|b.ones} : Bits{0,a.ones|b.ones};   // min or max
  }
  // A shift: by a constant bit by bit, by a register only when both are the same in the pair.
  const bool constant=in.operands.size()==3 && in.operands[2].file==AsmFile::immediate;
  if (!constant) {
    if (a.differs|b.differs) return {};
    return Bits{0,in.base=="shl" ? (a.ones ? ~0u<<std::countr_zero(a.ones) : 0) : ~0u};
  }
  const uint32_t by=b.ones&31;
  if (in.base=="shl") return Bits{a.differs<<by,a.ones<<by};
  if (in.base=="shr") return Bits{a.differs>>by,a.ones>>by};
  return Bits{uint32_t(int32_t(a.differs)>>by),uint32_t(int32_t(a.ones)>>by)};
}

bool bits_compare_differs(std::string_view condition, Bits a, Bits b) {
  if (!(a.differs|b.differs)) return false;
  // x < bound is (x >> k) < (bound >> k) when bound is a multiple of 2^k; with x's differing bits below k, both
  // threads shift to the same number. The same holds for >=, and mirrored for bound > x and bound <= x.
  const auto same=[](Bits x, Bits bound) {
    return !bound.differs && std::bit_width(x.differs)<=std::countr_zero(bound.ones);
  };
  if (condition.starts_with("(lt)") || condition.starts_with("(ge)")) return !same(a,b);
  if (condition.starts_with("(gt)") || condition.starts_with("(le)")) return !same(b,a);
  return true;
}
}
