#include "status.hpp"
#include <algorithm>
#include <cmath>
#include <fstream>
#include <iostream>

namespace {
zero::Status run(int argc,char** argv) {
  using namespace zero;
  if (argc!=3) return failure("usage: logit_compare BASELINE.f32 CANDIDATE.f32");
  std::ifstream reference(argv[1],std::ios::binary),candidate(argv[2],std::ios::binary);
  if (!reference || !candidate) return failure("cannot open logit vectors",ErrorCode::io);
  uint64_t count=0,mismatches=0;
  double max_abs=0,max_scaled=0;
  float a=0,b=0;
  for (;;) {
    reference.read(reinterpret_cast<char*>(&a),sizeof(a));
    candidate.read(reinterpret_cast<char*>(&b),sizeof(b));
    if (!reference || !candidate) {
      if (reference.bad() || candidate.bad() || reference.gcount()!=0 || candidate.gcount()!=0 ||
          !reference.eof() || !candidate.eof()) return failure("logit file lengths differ or read failed",ErrorCode::io);
      break;
    }
    if (!std::isfinite(a) || !std::isfinite(b)) return failure("nonfinite logit",ErrorCode::validation);
    const double error=std::abs(double(a)-b),bound=2e-4+2e-5*std::abs(double(a));
    max_abs=std::max(max_abs,error); max_scaled=std::max(max_scaled,error/bound);
    mismatches+=error>bound; ++count;
  }
  std::cout<<"values="<<count<<" max_abs="<<max_abs<<" max_bound_ratio="<<max_scaled
      <<" mismatches="<<mismatches<<" abs_tol=0.0002 rel_tol=0.00002\n";
  if (!count || mismatches) return failure("logit parity failed",ErrorCode::validation);
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<status.error().message<<'\n'; return 1; }
}
