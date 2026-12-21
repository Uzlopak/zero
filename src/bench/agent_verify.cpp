#include "bench/agent_inspect.hpp"
#include <bit>
#include <algorithm>
#include <fstream>
#include <iostream>

namespace zero::agent {
namespace {
// Chat text escapes control tokens. Feed the exact expanded IDs to the same
// session without image data, while the visual state is still live.
Status check_placeholders(Replay& replay,const CacheInspection& inspection,const Row& visual,size_t turn) {
  if(visual.input.empty() || visual.input.size()!=visual.result.prompt_tokens)
    return failure("missing expanded vision prompt");
  auto lease=replay.slots()->control(visual.slot);
  if(!lease || lease->session().prefix_match(visual.input))
    return failure("visual state matched a text-only request");
  serve::SamplingParams p;
  p.seed=42;p.temperature=0;p.max_tokens=4;
  std::vector<int32_t> ids;
  std::vector<uint32_t> bits;
  const auto run=[&](bool cold)->Result<serve::Generation> {
    size_t index=0;
    return lease->session().run(visual.input,p,[&](int32_t id)->Result<bool> {
      ZERO_ASSIGN(values,inspection.logits(visual.slot));
      if(cold) {
        if(index>=ids.size() || id!=ids[index] || (index+1)*values.size()>bits.size())
          return failure("placeholder token mismatch");
        for(size_t k=0;k<values.size();++k)
          if(bits[index*values.size()+k]!=std::bit_cast<uint32_t>(values[k]))
            return failure("placeholder logit mismatch at vocabulary row "+std::to_string(k));
      } else {
        ids.push_back(id);
        for(float x:values) bits.push_back(std::bit_cast<uint32_t>(x));
      }
      ++index;
      return true;
    });
  };
  ZERO_ASSIGN(warm,run(false));
  ZERO_CHECK(lease->session().erase_slot());
  ZERO_ASSIGN(cold,run(true));
  if(warm.cached_tokens || cold.cached_tokens || warm.finish!=cold.finish ||
     warm.completion_tokens!=cold.completion_tokens || ids.empty())
    return failure("invalid text-only placeholder control");
  std::cout<<"{\"kind\":\"placeholder_control\",\"turn\":"<<turn<<",\"tokens\":"<<visual.input.size()
           <<",\"generated\":"<<ids.size()<<",\"cached\":"<<warm.cached_tokens<<"}\n";
  return {};
}
}
// Serialize logit readbacks. Joint decoding shares scratch and may release the GPU turn before emission.
Status verify(Replay& replay,const CacheInspection& inspection,const Trace& trace,const std::string& directory,bool split_seeds,bool pair,bool contended,bool ids_only) {
  if (ids_only && (pair || contended)) return failure("ID-only verification runs serial text turns");
  const auto path=directory+"/logits.f32";
  std::ofstream output(path,std::ios::binary|std::ios::noreplace);
  if(!output) return failure("need a fresh writable verification directory");
  Rows saved(trace.size());
  std::fstream state;
  std::optional<serve::SequenceSlots::Lease> peer;
  if (contended) {
    if (trace.size()!=1 || !trace[0].messages.empty() || trace[0].tokens.empty() || inspection.runners.size()<2)
      return failure("adaptive verification needs a single token prompt and two or more slots");
    state.open(directory+"/prompt.state",std::ios::in|std::ios::out|std::ios::binary|std::ios::trunc|std::ios::noreplace);
    if (!state) return failure("cannot create prompt state file");
    // Retain a live decoder without racing the shared logit readback.
    // Releasing this lease below restores native-width cold prefill.
    Turn seed;
    seed.tokens={trace[0].tokens.front()?0u:1u};
    seed.limit=1;
    ZERO_ASSIGN(lease,replay.slots()->acquire(seed.tokens,"peer",[](size_t){}));
    peer.emplace(std::move(lease));
    Row idle;
    ZERO_CHECK(replay.request(seed,idle,1,false,&*peer));
  }
  replay.epoch=Clock::now();
  replay.inspect=[&](size_t slot,int32_t)->Status {
    ZERO_ASSIGN(values,inspection.logits(slot));
    if(!output.write(reinterpret_cast<const char*>(values.data()),std::streamsize(values.size_bytes())))
      return failure("cannot save logit bits");
    return {};
  };
  if (ids_only) replay.inspect={};
  if (pair) ZERO_CHECK(replay.verify_pair(trace,saved));
  for(size_t i=pair?2:0;i<trace.size();++i) {
    auto& r=saved[i];
    r.arrival=Clock::now();
    // Hold the first slot out of admission for the second seed. Logits can
    // then be read serially while keeping two competing histories alive.
    auto held=split_seeds && i==1?replay.slots()->control(saved.front().slot):std::nullopt;
    if(split_seeds && i==1 && !held) return failure("could not isolate routing seeds");
    ZERO_CHECK(replay.request(trace[i],r,i,true));
    r.end=Clock::now();
  }
  peer.reset();
  if (contended) {
    ZERO_CHECK(inspection.prompt_state(saved.front().slot,state,false));
    if (!state.seekg(0)) return failure("cannot rewind prompt state");
  }
  output.close();
  if(!output) return failure("cannot finish logit file");
  ZERO_CHECK(report(trace,saved,replay.epoch,true));
  std::ifstream input(path,std::ios::binary);
  if(!input) return failure("cannot reopen logit file");
  std::vector<uint32_t> expected;
  for(size_t i=0;i<trace.size();++i) {
    ZERO_CHECK(replay.clear_slots());
    Row cold;
    replay.inspect=[&](size_t slot,int32_t)->Status {
      ZERO_ASSIGN(values,inspection.logits(slot));
      expected.resize(values.size());
      if(!input.read(reinterpret_cast<char*>(expected.data()),std::streamsize(values.size_bytes())))
        return failure("missing saved logit bits");
      for(size_t k=0;k<values.size();++k) if(expected[k]!=std::bit_cast<uint32_t>(values[k]))
        return failure("logit mismatch at turn "+std::to_string(i)+" emitted token "+
                       std::to_string(cold.ids.size()-1)+" vocabulary row "+std::to_string(k));
      return {};
    };
    if (ids_only) replay.inspect={};
    ZERO_CHECK(replay.request(trace[i],cold,i,true));
    const auto& warm=saved[i];
    if (contended) {
      if (cold.prefill_yields || (!warm.prefill_yields && warm.prefill_feeds<=cold.prefill_feeds))
        return failure("adaptive verification did not exercise the contended policy");
      ZERO_CHECK(inspection.prompt_state(cold.slot,state,true));
      std::cout<<"{\"kind\":\"verified_state\",\"layer_yields\":"<<warm.prefill_yields<<"}\n";
    }
    if(cold.result.cached_tokens || cold.finish!=warm.finish || cold.ids!=warm.ids ||
       cold.result.prompt_tokens!=warm.result.prompt_tokens)
      return failure("cold output or boundary mismatch at turn "+std::to_string(i));
    if(cold.visual && !cold.cancelled) ZERO_CHECK(check_placeholders(replay,inspection,cold,i));
  }
  replay.inspect={};
  if(input.peek()!=std::char_traits<char>::eof()) return failure("extra logit data");
  std::cout<<"{\"kind\":\"verified\",\"turns\":"<<trace.size()<<",\"logits\":"<<(ids_only?"false":"true")<<"}\n";
  return {};
}
}
