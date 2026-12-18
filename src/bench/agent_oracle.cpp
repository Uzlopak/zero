#include "bench/agent_inspect.hpp"
#include <cstring>
#include <fstream>
#include <iostream>

namespace zero::agent {
// The checkpoint is the only forced capture. Normal replays never take administrative leases.
Status oracle(Replay& replay,const CacheInspection& inspection,const std::string& path) {
  auto* slots=replay.slots();
  if(!slots || slots->size()!=2) return failure("the fork oracle needs two token slots");
  std::ofstream output(path,std::ios::binary);
  if(!output) return failure("cannot create logit file");
  ZERO_ASSIGN(json,fixture("fork",320,2));
  ZERO_ASSIGN(trace,parse_trace(json));
  if(trace.size()!=3 || trace[1].tokens.size()!=336 || trace[2].tokens.size()!=336) return failure("invalid fork fixture");
  for(unsigned pass=0;pass<2;++pass) {
    auto a=trace[1].tokens,b=trace[2].tokens;
    if(a.size()!=336 || b.size()!=336) return failure("unexpected branch length");
    a.front()+=pass;b.front()+=pass;
    auto mismatch=a;
    if(mismatch.size()<=319) return failure("missing mismatch position");
    ++mismatch[319];
    std::vector<uint32_t> prefix(a.begin(),a.begin()+320);
    {
      auto parent=slots->control(0);
      if(!parent) return failure("missing parent slot");
      ZERO_CHECK(parent->model().rewind(0));
      ZERO_CHECK(parent->model().feed(prefix,16));
      ZERO_CHECK(parent->model().checkpoint(false));
      ZERO_CHECK(parent->model().rewind(0));
    }
    for(unsigned test=0;test<4;++test) {
      const auto& input=test==0?a:test==1?b:test==2?mismatch:prefix;
      size_t slot=test%2;
      auto lease=slots->control(slot);
      if(!lease) return failure("slot unavailable");
      serve::SamplingParams p;
      p.temperature=pass?0.7:0;p.seed=42;p.max_tokens=4;
      std::vector<float> logits;
      std::vector<int32_t> ids;
      const auto run=[&](bool cold)->Result<serve::Generation> {
        size_t pos=0;
        auto emit=[&](int32_t token)->Result<bool> {
          ZERO_ASSIGN(values,inspection.logits(slot));
          if(cold) {
            if(pos>=ids.size() || token!=ids[pos] || (pos+1)*values.size()>logits.size() ||
               std::memcmp(logits.data()+pos*values.size(),values.data(),values.size_bytes()))
              return failure("cold token or logits differ at output "+std::to_string(pos));
          } else {
            ids.push_back(token);
            logits.insert(logits.end(),values.begin(),values.end());
            output.write(reinterpret_cast<const char*>(values.data()),std::streamsize(values.size_bytes()));
          }
          ++pos;return true;
        };
        return lease->session().run(input,p,emit);
      };
      ZERO_ASSIGN(warm,run(false));
      if(warm.cached_tokens!=(test<2?320u:0u) || ids.empty()) return failure("wrong fork boundary for case "+
          std::to_string(test)+": "+std::to_string(warm.cached_tokens));
      ZERO_CHECK(lease->session().erase_slot());
      ZERO_ASSIGN(cold,run(true));
      if(cold.cached_tokens || warm.completion_tokens!=cold.completion_tokens || warm.finish!=cold.finish)
        return failure("cold finish or length mismatch");
      std::cout<<"{\"kind\":\"oracle\",\"case\":"<<test<<",\"temperature\":"<<p.temperature
               <<",\"cached\":"<<warm.cached_tokens<<",\"evaluated\":"<<input.size()-warm.cached_tokens
               <<",\"logit_bytes\":"<<logits.size()*sizeof(float)<<",\"ids\":[";
      for(size_t i=0;i<ids.size();++i) std::cout<<(i?",":"")<<ids[i];
      std::cout<<"]}"<<std::endl;
    }
  }
  if(!output.flush()) return failure("failed to save logits");
  return {};
}
}
