// The exact values the math_sweep results are held against, and the counting.
#include "sweep.hpp"
#include <array>
#include <bit>
#include <cfloat>
#include <cmath>
#include <limits>

namespace zero::opcodes {
namespace {
double exp_two(double x, double) { return std::exp2(x); }
double log_two(double x, double) { return std::log2(x); }
double root(double x, double) { return std::sqrt(x); }
double reciprocal_root(double x, double) { return 1.0/std::sqrt(x); }
double reciprocal(double x, double) { return 1.0/x; }
double sine(double x, double) { return std::sin(x); }
double cosine(double x, double) { return std::cos(x); }
double quotient(double x, double y) { return x/y; }
// Math function 0: the root of |x|, of twice x where its exponent is even, and infinity read as 2^128.
double odd_root(double x, double) {
  x=std::abs(x);
  if (std::isinf(x)) return std::ldexp(std::sqrt(2.0),64);
  return std::isfinite(x) && x!=0 && !(std::ilogb(x)&1) ? std::sqrt(2*x) : std::sqrt(x);
}
// Math function 8: 1/x, but x itself for a zero.
double nonzero_reciprocal(double x, double) { return x==0 ? x : 1.0/x; }

constexpr std::array<Column,11> kColumns={{
    {"exp",0,exp_two},{"log",1,log_two},{"sqt",2,root},{"rsqt",3,reciprocal_root},{"inv",4,reciprocal},
    {"sin",5,sine,true},{"cos",6,cosine,true},{"rsqtm",7,reciprocal_root},{"invm",kRawInvmSlot,reciprocal,false,true},
    {"x/y",10,quotient,false,true},{"sqrt macro",11,root}}};
constexpr std::array<Column,3> kCodes={{
    {"math 0",2,odd_root},{"math 8",3,nonzero_reciprocal,false,false,4},{"inv",4,reciprocal}}};
constexpr const char* kGeneric[kKinds]={"moderate","denormal","zero/inf/nan","negative","extreme"};
constexpr const char* kPeriodic[kKinds]={"|x|<=2^16","|x|<=2^17","|x|<=2^20","larger","inf/nan"};

bool special(float v) { return v==0 || !std::isfinite(v); }
bool denormal(float v) { return v!=0 && std::abs(v)<FLT_MIN; }
bool extreme(float v) { return std::abs(v)<0x1p-64f || std::abs(v)>=0x1p64f; }
uint32_t bits(float v) { return std::bit_cast<uint32_t>(v); }
}

double ulp_error(float got, double exact) {
  constexpr double wrong=std::numeric_limits<double>::infinity();
  if (std::isnan(exact)) return std::isnan(got)?0:wrong;
  if (std::isnan(got)) return wrong;
  const float nearest=float(exact);
  if (std::isinf(nearest) || std::isinf(got)) return got==nearest?0:wrong;
  const int exponent=exact==0?-149:std::max(std::ilogb(exact)-23,-149);
  return std::abs(double(got)-exact)/std::ldexp(1.0,exponent);
}

std::span<const Column> columns() { return kColumns; }
std::span<const Column> code_columns() { return kCodes; }

size_t kind_of(const Column& column, float x, float y, double exact) {
  if (column.periodic) {
    if (!std::isfinite(x)) return 4;
    const float size=std::abs(x);
    return size<=0x1p16f?0:size<=0x1p17f?1:size<=0x1p20f?2:3;
  }
  if (special(x) || (column.binary && special(y))) return 2;
  if (std::isnan(exact)) return 3;
  if (denormal(x) || (column.binary && denormal(y)) || (exact!=0 && std::abs(exact)<double(FLT_MIN))) return 1;
  return extreme(x) || (column.binary && extreme(y))?4:0;
}

const char* kind_name(const Column& column, size_t kind) { return column.periodic?kPeriodic[kind]:kGeneric[kind]; }

void Tally::add(float x, float y, float got, double exact) {
  ++count;
  if ((std::isnan(exact) && std::isnan(got)) || bits(got)==bits(float(exact))) { ++rounded; return; }
  const double error=ulp_error(got,exact);
  if (std::isinf(error)) {
    if (!wrong++) { wrong_x=bits(x); wrong_y=bits(y); }
    return;
  }
  if (error>1) ++over_one;
  if (error>worst) { worst=error; worst_x=bits(x); worst_y=bits(y); worst_got=bits(got); }
  const double difference=std::abs(double(got)-exact);
  if (std::isfinite(difference) && difference>off) { off=difference; off_x=bits(x); }
}

void Tally::merge(const Tally& other) {
  if (!wrong && other.wrong) { wrong_x=other.wrong_x; wrong_y=other.wrong_y; }
  if (other.worst>worst) { worst=other.worst; worst_x=other.worst_x; worst_y=other.worst_y; worst_got=other.worst_got; }
  if (other.off>off) { off=other.off; off_x=other.off_x; }
  count+=other.count; rounded+=other.rounded; over_one+=other.over_one; wrong+=other.wrong; differs+=other.differs;
}

Score::Score(std::span<const Column> set) : tallies(set.size(),std::vector<Tally>(kKinds)), scored(set) {}

void Score::add(std::span<const float> x, std::span<const float> y, std::span<const float> out, size_t from, size_t to) {
  for (size_t i=from;i<to;++i) {
    const float* group=out.data()+(i/8)*kSweepSlots*8;
    const size_t lane=i%8;
    for (size_t c=0;c<scored.size();++c) {
      const Column& column=scored[c];
      const double exact=column.exact(x[i],y[i]);
      Tally& tally=tallies[c][kind_of(column,x[i],y[i],exact)];
      const float got=group[size_t(column.slot)*8+lane];
      tally.add(x[i],y[i],got,exact);
      if (column.twin>=0 && bits(got)!=bits(group[size_t(column.twin)*8+lane])) ++tally.differs;
    }
    if (!bits(group[size_t(kFlagSlot)*8+lane])) continue;
    ++flags;
    const float got=group[size_t(kRawInvmSlot)*8+lane];
    const double other=double(y[i])/double(x[i]);
    if (std::isnan(other)?std::isnan(got):bits(got)==bits(float(other))) ++flags_y_over_x;
  }
}

void Score::merge(const Score& other) {
  for (size_t c=0;c<tallies.size();++c)
    for (size_t k=0;k<kKinds;++k) tallies[c][k].merge(other.tallies[c][k]);
  flags+=other.flags;
  flags_y_over_x+=other.flags_y_over_x;
}
}
