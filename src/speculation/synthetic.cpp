#include "speculation/synthetic.hpp"
#include "runner/ze.hpp"

#include <algorithm>
#include <cmath>
#include <numeric>

namespace zero {
namespace {
[[nodiscard]] Status check_rates(std::span<const double> rates) {
  if (rates.empty() || rates.size()>7) return failure("synthetic acceptance needs 1..7 probabilities");
  double last=1;
  for (const auto p:rates) {
    if (!(p>=0 && p<=last)) return failure("acceptance rates must be non-increasing and within [0,1]");
    last=p;
  }
  return {};
}
}

Result<std::vector<double>> synthetic_probabilities(uint32_t width,std::optional<double> length,std::string_view rates) {
  if (!width || width>7) return failure("synthetic acceptance requires a drafter with 1..7 proposals");
  std::vector<double> probabilities;
  if (length) {
    if (!rates.empty()) return failure("choose either --spec-synth-len or --spec-synth-rates");
    if (!(*length>=1 && *length<=width+1)) return failure("--spec-synth-len must be within [1, drafts + 1]");
    // The target contributes one token. Solve 1+p+...+p^width=L
    // using the same conditional probability p at every position.
    double lo=0,hi=1;
    for (unsigned step=0;step<64;++step) {
      const auto p=std::midpoint(lo,hi);
      double mean=1;
      for (uint32_t i=0;i<width;++i) mean=1+p*mean;
      if (mean<*length) lo=p;
      else hi=p;
    }
    const double p=*length==1?0:*length==width+1?1:std::midpoint(lo,hi);
    double survival=1;
    for (uint32_t i=0;i<width;++i) probabilities.push_back(survival*=p);
  } else {
    for (;;) {
      const auto comma=rates.find(',');
      ZERO_ASSIGN(rate,parse_number<double>(rates.substr(0,comma),"--spec-synth-rates"));
      probabilities.push_back(rate);
      if (comma==rates.npos) break;
      if (probabilities.size()>=width) return failure("too many --spec-synth-rates entries");
      rates.remove_prefix(comma+1);
    }
    if (probabilities.size()!=width) return failure("--spec-synth-rates needs one entry per draft position");
  }
  ZERO_CHECK(check_rates(probabilities));
  return probabilities;
}

Result<ZeBuffer> synthetic_table(ZeContext& context,const std::string& directory,std::span<const double> rates,
                                 uint64_t seed,uint32_t positions) {
  ZERO_CHECK(check_rates(rates));
  if (!positions || positions>UINT32_MAX-7) return failure("invalid synthetic acceptance context");
  // A single 24-bit uniform draw per position preserves nested survival events.
  // ceil implements strict draw/2^24 < rate including exact zero and one.
  std::array<uint32_t,7> thresholds{};
  for (size_t i=0;i<rates.size();++i) thresholds[i]=uint32_t(std::ceil(rates[i]*16777216.0));
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,"synthetic_accept"));
  if (kernel.kernel.info().spill_bytes) return failure("synthetic_accept spills");
  ZERO_ASSIGN(bounds,ZeBuffer::create(context,sizeof(thresholds),ZeMemory::device));
  ZERO_CHECK(context.copy(bounds.mapped(),thresholds.data(),sizeof(thresholds)));
  // A benchmark reads one byte at each verification, including joint passes.
  ZERO_ASSIGN(table,ZeBuffer::create(context,size_t(positions)*8));
  ZERO_ASSIGN(batch,ZeBatch::create(context,1));
  ZERO_CHECK(batch.add("synthetic acceptance",kernel.kernel,{(positions+7)/8,1,1},{8,1,1},
      {bounds,table,ZeArg::u32(positions),ZeArg::u32(uint32_t(seed)*0x9e3779b9u),ZeArg::u32(uint32_t(seed>>32)*0x85ebca6bu)}));
  ZERO_CHECK(batch.prepare());
  ZERO_CHECK(batch.run());
  return table;
}

Status Qwen4Ze::install_synthetic(std::span<const double> rates,uint64_t seed) {
  if (rates.size()!=options_.drafts || verify_.empty() || !tokens_.empty() || options_.adaptive || options_.disk_cache ||
      options_.checkpoints.bytes || options_.checkpoints.count)
    return failure("synthetic acceptance needs a fresh fixed-width benchmark without checkpoints");
  ZERO_ASSIGN(table,synthetic_table(*context_,kernel_directory_,rates,seed,positions_));
  synthetic_.emplace(std::move(table));
  return {};
}
}
