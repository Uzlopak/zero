// Alternate two independent prefixes with one shared prompt graph. Compare
// continuation logits outside the measured interval, after both slots advance.
#include "runner/ze.hpp"
#include <chrono>
#include <cstring>
#include <iostream>

namespace {
using namespace zero;
using Clock=std::chrono::steady_clock;
[[nodiscard]] Status run(int argc,char** argv) {
  bool mtp=false,edges=false,sparse=false;
  for (int i=4;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--mtp") mtp=true;
    else if (flag=="--edges") edges=true;
    else if (flag=="--sparse") sparse=edges=true;
    else return failure("unknown option");
  }
  if (argc<4) return failure("usage: paired_prefill_bench MODEL PLE KERNELS [--mtp] [--edges|--sparse]");
  Qwen4ZeOptions options;
  options.positions=4096; options.nvfp4_kv=true; options.paged_state=true;
  if (sparse) options.qsa=64;
  options.expert_activity=true; options.max_expert_cache=0; options.draft=mtp; options.drafts=3;
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(a,Qwen4Ze::create(file,engram,argv[3],options));
  ZERO_ASSIGN(b,a->new_sequence());
  const auto loads=a->expert_load_metrics();
  if (!a->expert_cache_file().empty() || !loads || loads->loaded!=uint64_t(config.layers)*config.experts)
    return failure("benchmark requires resident experts");
  std::vector<uint32_t> valid(32,21),invalid(32,31);
  invalid.back()=config.vocab;
  ZERO_ASSIGN(same,a->prefill_pair(*a,valid,valid));
  ZERO_ASSIGN(short_input,a->prefill_pair(*b,valid,std::span(valid).first(7)));
  if (same || short_input || a->prefill_pair(*b,valid,invalid) || a->position() || b->position())
    return failure("invalid pair consumed input or accepted an invalid token");
  std::cerr<<"{\"runtime\":{\"max_expert_cache_slots_per_layer\":0,\"expert_cache_file\":null,\"profiling\":false}}\n";
  std::cout<<"left,right,iteration,shared,ms,tokens_per_second\n";
  using Cases=std::vector<std::pair<unsigned,unsigned>>;
  const Cases cases=edges?Cases{{30,29},{67,97},{8,16},{288,312},{127,128},{512,504}}:
                          Cases{{32,32},{64,64},{128,128},{128,64},{256,256},{512,512}};
  for (auto [left,right]:cases) {
    std::vector<uint32_t> x(left),y(right);
    for (unsigned i=0;i<left;++i) x[i]=(97*i+13)%30000;
    for (unsigned i=0;i<right;++i) y[i]=(313*i+101)%30000;
    std::vector<float> expected[2],drafts[2];
    std::vector<uint64_t> expected_counts;
    for (unsigned rep=0;rep<(edges?2u:4u);++rep) for (unsigned pair:{rep%2,1-rep%2}) {
      a->reset(); b->reset();
      const size_t start_a=edges?96:0,start_b=edges?152:0;
      if (edges) {
        ZERO_CHECK(a->prefill_only(std::vector<uint32_t>(start_a,31),left+1));
        ZERO_CHECK(b->prefill_only(std::vector<uint32_t>(start_b,91),right+1));
      }
      const auto before=a->expert_activity()->snapshot().prefill;
      const auto start=Clock::now();
      if (pair) {
        ZERO_ASSIGN(done,rep%2?b->prefill_pair(*a,y,x):a->prefill_pair(*b,x,y));
        if (!done) return failure("shared pass declined");
      } else {
        ZERO_CHECK(a->prefill_only(x,1));
        ZERO_CHECK(b->prefill_only(y,1));
      }
      const double ms=std::chrono::duration<double,std::milli>(Clock::now()-start).count();
      auto after=a->expert_activity()->snapshot().prefill;
      if (after.rows-before.rows!=left+right || (pair && after.latest_rows!=left+right))
        return failure("wrong paired prefill activity rows");
      for (size_t j=0;j<after.counts.size();++j) after.counts[j]-=before.counts[j];
      if (!rep && !pair) expected_counts=after.counts;
      if (after.counts!=expected_counts) return failure("paired expert counts differ from separate prompts");
      if (a->position()!=start_a+left || b->position()!=start_b+right || a->expert_reads().experts || b->expert_reads().experts)
        return failure("invalid paired prompt progress or expert reads");
      for (unsigned i:{0u,1u}) {
        auto& runner=i?*b:*a;
        ZERO_CHECK(runner.forward(117+i));
        ZERO_ASSIGN(logits,runner.logits());
        if (!rep && !pair) expected[i].assign(logits.begin(),logits.end());
        if (expected[i].size()!=logits.size() || std::memcmp(expected[i].data(),logits.data(),logits.size_bytes()))
          return failure("continuation logits differ for width "+std::to_string(left)+" slot "+std::to_string(i));
        if (mtp) {
          ZERO_CHECK(runner.draft(371+i));
          ZERO_ASSIGN(draft,runner.draft_logits());
          if (!rep && !pair) drafts[i].assign(draft.begin(),draft.end());
          if (drafts[i].size()!=draft.size() || std::memcmp(drafts[i].data(),draft.data(),draft.size_bytes()))
            return failure("MTP logits differ for width "+std::to_string(left)+" slot "+std::to_string(i));
        }
      }
      std::cout<<left<<','<<right<<','<<rep<<','<<pair<<','<<ms<<','<<(left+right)*1000/ms<<std::endl;
    }
  }
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}
