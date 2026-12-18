// The Level Zero Qwen4 against the CPU reference on the real model, token by
// token and layer by layer. With --layers only the first layers are loaded.
// With --profile the reference is not run: the GPU time per dispatch name is
// printed, averaged over the tokens after the first.
// With --draft the MTP block drafts before every token after the first, checked against the reference: its
// full head, or with --screen the screened head (the rows it scores, and the token).
// With --speculate N the reference is not run: N tokens of greedy decoding after the prompt, one at a time
// and then with speculate(), must be the same; the drafts accepted are printed. Its draft head is screened
// unless --full-head. With --temp T the tokens are sampled (top-p 0.95, the same seed for both runs).
// --drafts D: up to D drafts per speculative step, 1 to 3, fewer where granit's rule stops the chain; with
// --all-drafts every step verifies all D.
// --qsa K: sparse attention keeps K positions (a multiple of 4) on the GPU and in the reference, so tokens
// select from position K + 3 on: the model's 2048 would need prompts the reference takes most of an hour over.
// --prompt FILE: the file's text, tokenized, follows any TOKEN arguments.
// --nvfp4: the KV cache as NVFP4 rows (kv_nvfp4.hpp), on the GPU and in the reference.
// --text FILE [--dflash2 DIR [--exact-tail N]] compares batched prefill logits with one-token decoding.
// --state --text FILE: checkpoints and the prompt cache on the GPU, logits and the next tokens identical to the
//        sequence that never stopped; with --draft or --dflash2 DIR the decoding is speculative.
// --vs-fp32 --text FILE: the logits after prefixes of the text with an FP32 cache against an NVFP4 cache (with --qsa K, the
// sparse path and its FP8 indexer too), batched and one token at a time: KL(FP32 || NVFP4) and top-token agreement.
// usage: qwen4_ze_check MODEL ENGRAM KERNEL_DIR [--layers N] [--qsa K] [--nvfp4] [--profile] [--batched] [--draft [--screen]]
//        [--speculate N [--dflash2 DIR] [--drafts D] [--all-drafts] [--ngram N] [--full-head] [--temp T]] (TOKEN... [--prompt FILE] | --text FILE...)
#include "core/file_read.hpp"
#include "reference/reference.hpp"
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"

#include <algorithm>
#include <charconv>
#include <cstring>
#include <chrono>
#include <set>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>

namespace zero {
namespace {
[[nodiscard]] Result<uint32_t> number(std::string_view text) {
  uint32_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value);
  if (error!=std::errc{} || end!=text.data()+text.size()) return failure("not a number: "+std::string(text));
  return value;
}
// Largest difference relative to the largest reference magnitude.
[[nodiscard]] Result<double> difference(std::span<const float> got, std::span<const float> want) {
  if (got.size()<want.size() || want.empty()) return failure("size mismatch");
  double largest=0, scale=0;
  for (size_t i=0;i<want.size();++i) {
    if (!std::isfinite(got[i])) return failure("a GPU value is not finite");
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  return scale>0?largest/scale:largest;
}
// Arc 140T streams about this much (GB/s).
constexpr double kBandwidth=70.0;
// Per token and weight-reading kernel: what it read, how fast, and the most it could gain by reading at the
// bandwidth limit. Largest gap first.
void ledger(const ZeProfile& profile, double count) {
  struct Row { double gap, ms, mb; std::string name; };
  std::vector<Row> rows;
  Row total{0,0,0,"total"};
  for (const auto& [name,cost]:profile) {
    const double ms=cost.ms/count, mb=double(cost.weight_bytes)/count/1e6;
    if (mb<1.0) continue;  // norms and other vectors: not a bandwidth-bound kernel
    rows.push_back({ms-mb/kBandwidth,ms,mb,name});
    total.gap+=rows.back().gap; total.ms+=ms; total.mb+=mb;
  }
  std::ranges::sort(rows,std::greater<>(),&Row::gap);
  rows.push_back(total);
  std::cout<<"\nweights per token      ms       MB    GB/s  ms over "<<kBandwidth<<" GB/s\n";
  for (const auto& r:rows)
    std::cout<<std::left<<std::setw(18)<<r.name<<std::right<<std::setw(7)<<r.ms<<std::setw(9)<<r.mb<<std::setw(8)
             <<(r.ms>0?r.mb/r.ms:0.0)<<std::setw(8)<<r.gap<<'\n';
}
// With `draft` the MTP block drafts each token before the trunk takes it; its rows start with "draft ".
[[nodiscard]] Status report(Qwen4Ze& gpu, std::span<const uint32_t> tokens, bool batched, bool draft) {
  if (tokens.size()<2) return failure("--profile needs at least two tokens");
  // Batched: the whole prompt as chunks (its last token goes alone); otherwise one token at a time.
  if (batched) { ZERO_CHECK(gpu.prefill(tokens)); gpu.reset(); }
  else ZERO_CHECK(gpu.forward(tokens[0]));  // warms the GPU up
  gpu.enable_profile(true);
  const auto start=std::chrono::steady_clock::now();
  if (batched) ZERO_CHECK(gpu.prefill(tokens));
  else for (const uint32_t token:tokens.subspan(1)) {
    if (draft) ZERO_CHECK(gpu.draft(token));
    ZERO_CHECK(gpu.forward(token));
  }
  const double count=double(tokens.size()-(batched?0:1));
  const double wall=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-start).count()/count;
  std::vector<std::pair<double,std::string>> rows;
  double sum=0, drafting=0;
  for (const auto& [name,cost]:gpu.profile()) {
    rows.emplace_back(cost.ms/count,name);
    sum+=cost.ms/count;
    if (name.starts_with("draft ")) drafting+=cost.ms/count;
  }
  std::ranges::sort(rows,std::greater<>());
  std::cout<<std::fixed<<std::setprecision(2);
  for (const auto& [ms,name]:rows) std::cout<<std::setw(8)<<ms<<" ms "<<std::setw(5)<<(sum>0?100*ms/sum:0.0)<<"%  "<<name<<'\n';
  ledger(gpu.profile(),count);
  if (draft) std::cout<<"draft "<<drafting<<" ms of the GPU time\n";
  std::cout<<"GPU "<<sum<<" ms, wall "<<wall<<" ms per token\n";
  return {};
}
// Decoding of `count` tokens after the prompt, one token at a time and then speculatively: the same tokens,
// since every verify row is bit-identical to decoding its token alone and, sampled, takes the same draw.
[[nodiscard]] Status speculative(Qwen4Ze& gpu, std::span<const uint32_t> prompt, uint32_t count, double temperature,
                                 bool profile) {
  using clock=std::chrono::steady_clock;
  uint32_t steps=0;
  struct { uint64_t width=0, steps=0, distinct=0, counted=0, layers=0, gate_up=0, down=0; } routes;  // ZERO_ZE_ROUTES=1 with --profile
  const auto decode=[&](bool speculate, std::vector<uint32_t>& out)->Result<double> {
    gpu.reset();
    ZERO_CHECK(gpu.set_sampling(temperature,0.95,1));
    ZERO_CHECK(gpu.prefill(prompt));
    ZERO_ASSIGN(first,gpu.selected());
    out={uint32_t(first)};
    gpu.enable_profile(profile && speculate);
    const auto start=clock::now();
    while (out.size()<count) {
      if (speculate) {
        ++steps;
        ZERO_ASSIGN(known,gpu.speculate(out.back()));
        if (speculate && profile) {
          const auto log=gpu.route_log();
          if (log.width) { routes.width+=log.width; ++routes.steps; routes.layers=log.layers; routes.gate_up=log.gate_up_bytes; routes.down=log.down_bytes;
            const size_t per=size_t(log.width)*2*log.used;
            for (uint32_t l=0;l<log.layers;++l) {
              std::set<uint32_t> seen;
              bool written=false;
              for (uint32_t t=0;t<log.width;++t) for (uint32_t s=0;s<log.used;++s) {
                seen.insert(log.words[l*per+t*2*log.used+s]);
                written|=log.words[l*per+t*2*log.used+log.used+s]!=0;
              }
              if (written) { routes.distinct+=seen.size(); ++routes.counted; }
            } }
        }
        out.insert(out.end(),known.begin(),known.end());
        continue;
      }
      ZERO_CHECK(gpu.forward(out.back()));
      ZERO_ASSIGN(next,gpu.selected());
      out.push_back(uint32_t(next));
    }
    const double ms=std::chrono::duration<double,std::milli>(clock::now()-start).count();
    gpu.enable_profile(false);
    out.resize(count);
    return ms;
  };
  std::vector<uint32_t> plain, fast;
  ZERO_ASSIGN(plain_ms,decode(false,plain));
  const uint32_t drafted=gpu.drafted(), accepted=gpu.accepted();
  ZERO_ASSIGN(fast_ms,decode(true,fast));
  const auto at=std::ranges::mismatch(plain,fast).in1-plain.begin();
  std::cout<<"one by one:  ";
  for (const uint32_t token:plain) std::cout<<' '<<token;
  std::cout<<"\nspeculative: ";
  for (const uint32_t token:fast) std::cout<<' '<<token;
  std::cout<<"\naccepted "<<gpu.accepted()-accepted<<" of "<<gpu.drafted()-drafted<<" drafts in "<<steps<<" steps; "<<std::fixed
           <<std::setprecision(1)<<plain_ms<<" ms one at a time, "<<fast_ms
           <<" ms speculative (the MTP block follows every position in both)\n";
  if (profile) {
    // GPU time per speculative step, by dispatch name.
    std::vector<std::pair<double,std::string>> rows;
    double sum=0;
    for (const auto& [name,cost]:gpu.profile()) { rows.emplace_back(cost.ms/steps,name); sum+=cost.ms/steps; }
    std::ranges::sort(rows,std::greater<>());
    for (const auto& [ms,name]:rows) std::cout<<std::setw(8)<<ms<<" ms  "<<name<<'\n';
    std::cout<<"GPU "<<sum<<" ms per speculative step, "<<steps<<" steps\n";
    if (routes.steps && routes.counted) {
      const double width=double(routes.width)/double(routes.steps), distinct=double(routes.distinct)/double(routes.counted);
      const double layers=double(routes.counted)/double(routes.steps);
      const double gate_up_gb=distinct*layers*double(routes.gate_up)/1e9, down_gb=distinct*layers*double(routes.down)/1e9;
      double up_ms=0, down_ms=0;
      for (const auto& [name,cost]:gpu.profile()) {
        const double ms=cost.ms;
        if (name.find("moe_iq4xs")!=std::string::npos) up_ms+=ms/steps;
        if (name.find("moe_q4k")!=std::string::npos) down_ms+=ms/steps;
      }
      std::cout<<"routes: width "<<width<<", "<<distinct<<" distinct experts per layer over "<<layers<<" layers\n"
               <<"  gate+up "<<gate_up_gb<<" GB in "<<up_ms<<" ms = "<<(up_ms>0?gate_up_gb/up_ms*1e3:0.0)<<" GB/s\n"
               <<"  down    "<<down_gb<<" GB in "<<down_ms<<" ms = "<<(down_ms>0?down_gb/down_ms*1e3:0.0)<<" GB/s\n";
    }
  }
  if (size_t(at)<plain.size()) return failure("the tokens differ from position "+std::to_string(at));
  return {};
}
// Logits after the prompt, batched against one token at a time: how far the approximation drifts.
struct Drift { double kl=0; bool same_top=false; };
[[nodiscard]] Result<Drift> drift(Qwen4Ze& gpu, std::span<const uint32_t> tokens) {
  const auto run=[&](bool batched, std::vector<float>& out)->Status {
    gpu.reset();
    gpu.set_batched(batched);
    ZERO_CHECK(gpu.prefill(tokens));
    ZERO_ASSIGN(logits,gpu.logits());
    out.assign(logits.begin(),logits.end());
    return {};
  };
  std::vector<float> exact, batched;
  ZERO_CHECK(run(false,exact));
  ZERO_CHECK(run(true,batched));
  const auto log_softmax=[](std::span<const float> v) {
    const double top=*std::ranges::max_element(v);
    double sum=0;
    for (float x:v) sum+=std::exp(x-top);
    std::vector<double> out(v.size());
    for (size_t i=0;i<v.size();++i) out[i]=v[i]-top-std::log(sum);
    return out;
  };
  const auto p=log_softmax(exact), q=log_softmax(batched);
  double kl=0;
  for (size_t i=0;i<p.size();++i) kl+=std::exp(p[i])*(p[i]-q[i]);
  const auto best=[](const std::vector<float>& v) { return std::ranges::max_element(v)-v.begin(); };
  ZERO_ASSIGN(error,difference(batched,exact));
  std::cout<<tokens.size()<<" tokens: KL "<<kl<<" nats, largest relative logit difference "<<error
           <<"; top token exact "<<best(exact)<<", batched "<<best(batched)<<'\n';
  return Drift{kl,best(exact)==best(batched)};
}
// A text file's tokens.
[[nodiscard]] Result<std::vector<uint32_t>> encode(const GgufFile& file, const char* path) {
  std::ifstream in(path,std::ios::binary);
  if (!in) return failure(std::string("cannot read ")+path);
  ZERO_ASSIGN(text,read_text(in,path));
  if (text.empty()) return failure(std::string("cannot read ")+path);
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(encoded,tokenizer.encode(text));
  return std::vector<uint32_t>(encoded.begin(),encoded.end());
}
// The logits after a prefix, batched or one token at a time.
[[nodiscard]] Result<std::vector<float>> logits_after(Qwen4Ze& gpu, std::span<const uint32_t> tokens, bool batched) {
  gpu.reset();
  gpu.set_batched(batched);
  ZERO_CHECK(gpu.prefill(tokens));
  ZERO_ASSIGN(logits,gpu.logits());
  return std::vector<float>(logits.begin(),logits.end());
}
constexpr size_t cache_cuts[]={33,65,129,257,385,513,769,1025};
// Logits at each cut of `ids` for both paths, from one engine; the cuts that fit its positions.
[[nodiscard]] Result<std::vector<std::vector<float>>> cache_logits(const GgufFile& file, const Qwen4Engram& engram,
                                                                   const char* kernels, Qwen4ZeOptions options,
                                                                   std::span<const uint32_t> ids) {
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,kernels,options));
  std::vector<std::vector<float>> out;
  for (const bool batched:{true,false})
    for (const size_t length:cache_cuts) {
      if (length>ids.size() || length>gpu->positions()) { out.emplace_back(); continue; }
      ZERO_ASSIGN(logits,logits_after(*gpu,ids.first(length),batched));
      out.push_back(std::move(logits));
    }
  return out;
}
// KL(FP32 cache || NVFP4 cache) of the same path (batched, then one token at a time) at each cut. The two engines
// load one after the other, never together.
[[nodiscard]] Status cache_survey(const GgufFile& file, const Qwen4Engram& engram, const char* kernels,
                                  Qwen4ZeOptions options, const char* path) {
  ZERO_ASSIGN(ids,encode(file,path));
  options.nvfp4_kv=false;
  ZERO_ASSIGN(exact,cache_logits(file,engram,kernels,options,ids));
  options.nvfp4_kv=true;
  ZERO_ASSIGN(packed,cache_logits(file,engram,kernels,options,ids));
  const auto log_softmax=[](std::span<const float> v) {
    const double top=*std::ranges::max_element(v);
    double sum=0;
    for (float x:v) sum+=std::exp(x-top);
    std::vector<double> out(v.size());
    for (size_t i=0;i<v.size();++i) out[i]=v[i]-top-std::log(sum);
    return out;
  };
  const size_t cuts=std::size(cache_cuts);
  for (size_t path_index=0;path_index<2;++path_index) {
    double total=0, worst=0;
    size_t count=0, same=0;
    std::cout<<(path_index?"one token at a time":"batched")<<", FP32 cache against NVFP4 cache:\n";
    for (size_t c=0;c<cuts;++c) {
      const auto& a=exact[path_index*cuts+c];
      const auto& b=packed[path_index*cuts+c];
      if (a.empty() || a.size()!=b.size()) continue;
      const auto p=log_softmax(a), q=log_softmax(b);
      double kl=0;
      for (size_t i=0;i<p.size();++i) kl+=std::exp(p[i])*(p[i]-q[i]);
      const bool top=std::ranges::max_element(a)-a.begin()==std::ranges::max_element(b)-b.begin();
      std::cout<<"  "<<cache_cuts[c]<<" tokens: KL "<<kl<<" nats, same top token "<<(top?"yes":"NO")<<'\n';
      total+=kl; worst=std::max(worst,kl); same+=top; ++count;
    }
    if (count) std::cout<<"  mean KL "<<total/double(count)<<", worst "<<worst<<", same top token "<<same<<" of "<<count<<'\n';
  }
  return {};
}
// What a sequence gives after `rest`: the logits, then the tokens of a few decode steps (speculative with a drafter).
struct Continued {
  std::vector<float> logits;
  std::vector<uint32_t> tokens;
  bool operator==(const Continued&) const=default;
};
[[nodiscard]] Result<Continued> continued(Qwen4Ze& gpu, std::span<const uint32_t> rest, bool speculating) {
  if (!rest.empty()) ZERO_CHECK(gpu.prefill(rest));
  Continued out;
  ZERO_ASSIGN(logits,gpu.logits());
  out.logits.assign(logits.begin(),logits.end());
  ZERO_ASSIGN(first,gpu.selected());
  out.tokens={uint32_t(first)};
  for (int step=0;step<8;++step) {
    if (speculating) {
      ZERO_ASSIGN(more,gpu.speculate(out.tokens.back()));
      out.tokens.insert(out.tokens.end(),more.begin(),more.end());
    } else {
      ZERO_CHECK(gpu.forward(out.tokens.back()));
      ZERO_ASSIGN(token,gpu.selected());
      out.tokens.push_back(uint32_t(token));
    }
  }
  return out;
}
// Checkpoints and the prompt cache: a sequence restored from either must continue exactly as the one that never
// stopped. The same calls, so the same chunks, and so identical logits and tokens.
[[nodiscard]] Status state_round_trip(Qwen4Ze& gpu, const GgufFile& file, const char* path, size_t cap, bool speculating) {
  ZERO_ASSIGN(ids,encode(file,path));
  const size_t head=std::min<size_t>(cap,ids.size()/2), total=std::min<size_t>(head+100,ids.size()), mid=head/2;
  if (mid<2 || total<=head+1) return failure("the text is too short for --state");
  const std::span<const uint32_t> all(ids), prefix=all.first(head), whole=all.first(total), tail=whole.subspan(head);
  const std::string cache=std::string(path)+".state";
  const auto same=[](const Continued& got, const Continued& want, const std::string& what)->Status {
    std::cout<<what<<": "<<(got==want?"identical":"DIFFERENT")<<'\n';
    if (got!=want) return failure(what+" continues differently");
    return {};
  };
  const auto restored=[&](std::span<const uint32_t> input, size_t want)->Status {
    const auto start=std::chrono::steady_clock::now();
    ZERO_ASSIGN(got,gpu.restore_checkpoint(input));
    const double ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-start).count();
    if (got!=want || (want && gpu.position()!=want))
      return failure("restored "+std::to_string(got)+" tokens, not "+std::to_string(want));
    if (want) std::cout<<"restored "<<got<<" tokens in "<<ms<<" ms\n";
    return {};
  };
  // The file.
  gpu.reset();
  ZERO_CHECK(gpu.prefill(prefix));
  ZERO_CHECK(gpu.save_state(cache));
  ZERO_ASSIGN(want,continued(gpu,tail,speculating));
  gpu.reset();
  ZERO_ASSIGN(none,gpu.load_state(cache,prefix));
  if (none!=0 || gpu.position()!=0) return failure("a prompt that is not longer than the cache must not load it");
  ZERO_ASSIGN(other,gpu.load_state(cache,all.subspan(1,total-1)));
  if (other!=0) return failure("a prompt with another prefix must not load the cache");
  ZERO_ASSIGN(loaded,gpu.load_state(cache,whole));
  if (loaded!=head || gpu.position()!=head) return failure("the cache restored "+std::to_string(loaded)+" tokens, not "+std::to_string(head));
  ZERO_ASSIGN(from_file,continued(gpu,tail,speculating));
  std::error_code ignored;
  std::cout<<head<<" tokens cached, "<<std::filesystem::file_size(cache,ignored)/1024/1024<<" MB\n";
  ZERO_CHECK(same(from_file,want,"from the file"));
  std::filesystem::remove(cache,ignored);
  // Two checkpoints of one sequence, sharing its rows.
  gpu.reset();
  ZERO_CHECK(gpu.prefill(prefix.first(mid)));
  ZERO_CHECK(gpu.checkpoint());
  ZERO_CHECK(gpu.prefill(prefix.subspan(mid)));
  ZERO_CHECK(gpu.checkpoint());
  ZERO_ASSIGN(split,continued(gpu,tail,speculating));
  std::cout<<gpu.checkpoint_count()<<" checkpoints, "<<gpu.checkpoint_bytes()/(1<<20)<<" MB\n";
  ZERO_CHECK(restored(whole,head));
  ZERO_ASSIGN(longer,continued(gpu,tail,speculating));
  ZERO_CHECK(same(longer,split,"the longer checkpoint"));
  ZERO_CHECK(restored(prefix,mid));
  ZERO_CHECK(gpu.prefill(prefix.subspan(mid)));
  ZERO_ASSIGN(shorter,continued(gpu,tail,speculating));
  ZERO_CHECK(same(shorter,split,"the shorter checkpoint"));
  // A new sequence right after a checkpoint, while its rows are only in the state: reset copies them out.
  gpu.reset();
  ZERO_CHECK(gpu.prefill(prefix.first(mid)));
  ZERO_CHECK(gpu.prefill(prefix.subspan(mid)));
  ZERO_CHECK(gpu.checkpoint());
  gpu.reset();
  ZERO_CHECK(gpu.prefill(all.subspan(1,head)));
  ZERO_CHECK(restored(whole,head));
  ZERO_ASSIGN(unsettled,continued(gpu,tail,speculating));
  ZERO_CHECK(same(unsettled,split,"kept through a reset"));
  // Out of memory: no checkpoint is taken, rows still in the state are given up with those that share them, and the
  // sequence goes on as before.
  gpu.reset();
  ZERO_CHECK(gpu.prefill(prefix.first(mid)));
  ZERO_CHECK(gpu.checkpoint());
  gpu.set_checkpoint_reserve(uint64_t(1)<<60);
  ZERO_CHECK(gpu.prefill(prefix.subspan(mid)));
  ZERO_CHECK(gpu.checkpoint());
  if (gpu.checkpoint_count()) return failure("without memory a checkpoint was kept");
  ZERO_ASSIGN(starved,continued(gpu,tail,speculating));
  ZERO_CHECK(same(starved,split,"without memory"));
  gpu.reset();
  ZERO_ASSIGN(lost,gpu.restore_checkpoint(whole,0));
  if (lost) return failure("a checkpoint without its rows was restored");
  gpu.set_checkpoint_reserve(uint64_t(1)<<30);
  ZERO_CHECK(gpu.prefill(prefix.first(mid)));
  ZERO_CHECK(gpu.checkpoint());
  ZERO_CHECK(gpu.prefill(prefix.subspan(mid)));
  ZERO_CHECK(gpu.checkpoint());
  ZERO_CHECK(restored(prefix,mid));
  ZERO_CHECK(gpu.prefill(prefix.subspan(mid)));
  ZERO_ASSIGN(recovered,continued(gpu,tail,speculating));
  ZERO_CHECK(same(recovered,split,"with memory again"));
  // Another sequence in between overwrites the state; the checkpoint brings this one back.
  gpu.reset();
  ZERO_CHECK(gpu.prefill(all.subspan(1,head)));
  ZERO_CHECK(gpu.checkpoint());
  ZERO_CHECK(restored(whole,head));
  ZERO_ASSIGN(after,continued(gpu,tail,speculating));
  ZERO_CHECK(same(after,split,"after another sequence"));
  // A checkpoint after decoding, where drafted rows lie past the sequence's end.
  std::vector<uint32_t> sequence(whole.begin(),whole.end());
  sequence.insert(sequence.end(),after.tokens.begin(),after.tokens.end()-1);
  const std::vector<uint32_t> next{after.tokens.back()};
  gpu.reset();
  ZERO_CHECK(gpu.prefill(prefix.first(mid)));
  ZERO_CHECK(gpu.prefill(prefix.subspan(mid)));
  ZERO_ASSIGN(replayed,continued(gpu,tail,speculating));
  ZERO_CHECK(same(replayed,after,"decoding repeated"));
  if (gpu.position()!=sequence.size()) return failure("decoding left another length");
  ZERO_CHECK(gpu.checkpoint());
  ZERO_ASSIGN(on,continued(gpu,next,speculating));
  gpu.reset();
  sequence.push_back(next[0]);
  ZERO_CHECK(restored(sequence,sequence.size()-1));
  ZERO_ASSIGN(again,continued(gpu,next,speculating));
  ZERO_CHECK(same(again,on,"after decoding"));
  return {};
}
// The drift after prefixes of a text, each one token past a whole number of chunks.
[[nodiscard]] Status survey(Qwen4Ze& gpu, const GgufFile& file, const char* path) {
  ZERO_ASSIGN(ids,encode(file,path));
  double total=0, worst=0;
  int cuts=0, same=0;
  for (const size_t length:{33uz,65uz,97uz,129uz,193uz,257uz,321uz,385uz}) {
    if (length>ids.size() || length>gpu.positions()) break;
    ZERO_ASSIGN(one,drift(gpu,std::span(ids).first(length)));
    total+=one.kl;
    worst=std::max(worst,one.kl);
    same+=one.same_top;
    ++cuts;
  }
  if (!cuts) return failure("the text is shorter than 33 tokens");
  std::cout<<path<<": mean KL "<<total/cuts<<", worst "<<worst<<", same top token "<<same<<" of "<<cuts<<'\n';
  return {};
}
[[nodiscard]] Status check(int argc, char** argv) {
  Qwen4ZeOptions options;
  options.trace=true;
  std::string dflash2;
  bool state=false, vs_fp32=false, profile=false, batched=false, draft=false, screened=false, full_head=false, no_draft=false;
  uint32_t speculate=0;
  double temperature=0;
  std::vector<const char*> texts;
  const char* prompt=nullptr;
  std::vector<uint32_t> tokens;
  for (int i=4;i<argc;++i) {
    if (std::string_view(argv[i])=="--layers" && i+1<argc) {
      ZERO_ASSIGN(layers,number(argv[++i]));
      options.layers=layers;
      continue;
    }
    if (std::string_view(argv[i])=="--qsa" && i+1<argc) {
      ZERO_ASSIGN(budget,number(argv[++i]));
      options.qsa=budget;
      continue;
    }
    if (std::string_view(argv[i])=="--nvfp4") { options.nvfp4_kv=true; continue; }
    if (std::string_view(argv[i])=="--exact-tail" && i+1<argc) {
      ZERO_ASSIGN(count,number(argv[++i]));
      options.dflash2_exact_tail=count;
      continue;
    }
    if (std::string_view(argv[i])=="--exact-prefill") { options.batched=false; continue; }   // the prompt one token at a time
    if (std::string_view(argv[i])=="--state") { state=true; options.trace=false; continue; }
    if (std::string_view(argv[i])=="--vs-fp32") { vs_fp32=true; options.trace=false; continue; }
    if (std::string_view(argv[i])=="--profile") { profile=true; options.trace=false; continue; }
    if (std::string_view(argv[i])=="--batched") { batched=true; options.trace=false; continue; }
    if (std::string_view(argv[i])=="--draft") { draft=true; options.draft=true; continue; }
    if (std::string_view(argv[i])=="--dflash2" && i+1<argc) { dflash2=argv[++i]; continue; }
    if (std::string_view(argv[i])=="--dflash2-sample") { options.dflash2_sampled=true; continue; }
    if (std::string_view(argv[i])=="--screen") { screened=true; continue; }
    if (std::string_view(argv[i])=="--full-head") { full_head=true; continue; }
    if (std::string_view(argv[i])=="--all-drafts") { options.adaptive=false; continue; }
    if (std::string_view(argv[i])=="--no-draft") { no_draft=true; continue; }
    if (std::string_view(argv[i])=="--ngram" && i+1<argc) {
      ZERO_ASSIGN(count,number(argv[++i]));
      options.ngram=count;
      continue;
    }
    if (std::string_view(argv[i])=="--drafts" && i+1<argc) {
      ZERO_ASSIGN(count,number(argv[++i]));
      options.drafts=count;
      continue;
    }
    if (std::string_view(argv[i])=="--temp" && i+1<argc) {
      const std::string_view text=argv[++i];
      const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),temperature);
      if (error!=std::errc{} || end!=text.data()+text.size() || !std::isfinite(temperature) || temperature<0)
        return failure("bad --temp");
      continue;
    }
    if (std::string_view(argv[i])=="--speculate" && i+1<argc) {
      ZERO_ASSIGN(count,number(argv[++i]));
      if (!count) return failure("--speculate needs a count of at least 1");
      speculate=count;
      options.draft=true;
      options.trace=false;
      continue;
    }
    if (std::string_view(argv[i])=="--text" && i+1<argc) { texts.push_back(argv[++i]); options.trace=false; continue; }
    if (std::string_view(argv[i])=="--prompt" && i+1<argc) { prompt=argv[++i]; continue; }
    if (const std::string_view flag=argv[i]; flag.starts_with("--")) {
      for (const std::string_view valued:{"--layers","--qsa","--exact-tail","--dflash2","--ngram","--drafts","--temp",
                                          "--speculate","--text","--prompt"})
        if (flag==valued) return failure(std::string(flag)+" needs a value");
      return failure("unknown option "+std::string(flag));
    }
    ZERO_ASSIGN(token,number(argv[i]));
    tokens.push_back(token);
  }
  if (speculate && tokens.empty() && !prompt) return failure("--speculate needs a prompt: TOKEN... or --prompt FILE");
  // ZERO_STATE_HEAD sets how many tokens the --state cache holds, to time a long one.
  size_t state_head=300;
  if (const char* text=std::getenv("ZERO_STATE_HEAD"); state && text && *text) {
    const auto [end,error]=std::from_chars(text,text+std::strlen(text),state_head);
    if (error!=std::errc{} || *end) return failure("bad ZERO_STATE_HEAD");
  }
  if (no_draft && speculate) options.draft=false;   // the draftless lookup alone (--ngram)
  if (!dflash2.empty()) {
    const bool survey_text=!texts.empty() && !profile && !vs_fp32;
    if (!speculate && !state && !survey_text) return failure("--dflash2 needs --speculate, --state or --text");
    options.draft=false;
    options.dflash2=dflash2;
  }
  // The reference check compares the full draft head unless --screen; speculation and profiles use the
  // screen unless --full-head.
  options.screen=speculate || profile?!full_head:screened;
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  if (prompt) {
    ZERO_ASSIGN(ids,encode(file,prompt));
    tokens.insert(tokens.end(),ids.begin(),ids.end());
  }
  if (tokens.empty() && texts.empty()) return failure("no tokens");
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  if (vs_fp32) {
    if (texts.empty()) return failure("--vs-fp32 needs --text FILE");
    for (const char* path:texts) ZERO_CHECK(cache_survey(file,engram,argv[3],options,path));
    return {};
  }
  // Load the GPU first: its memory check should see the reference's pages as free.
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  if (temperature!=0 && !speculate) return failure("--temp applies to --speculate");
  if (speculate) return speculative(*gpu,tokens,speculate,temperature,profile);
  if (profile) return report(*gpu,tokens,batched,draft);
  if (!texts.empty()) {
    if (state) {
      for (const char* path:texts) ZERO_CHECK(state_round_trip(*gpu,file,path,state_head,
          options.draft || !options.dflash2.empty()));
      return {};
    }
    for (const char* path:texts) ZERO_CHECK(survey(*gpu,file,path));
    return {};
  }
  if (batched) { ZERO_CHECK(drift(*gpu,tokens)); return {}; }
  ZERO_ASSIGN(reference,Qwen4Reference::create(file,engram));
  if (options.qsa) ZERO_CHECK(reference.limit_qsa(options.qsa));
  if (options.nvfp4_kv) ZERO_CHECK(reference.store_nvfp4());
  const uint32_t layers=options.layers?options.layers:config.layers;
  const bool head=layers==config.layers;
  double worst=0;
  if (draft && !head) return failure("--draft needs every layer");
  for (size_t t=0;t<tokens.size();++t) {
    // The MTP block pairs token t with the residual after position t - 1, before forward(t) replaces it.
    if (draft && t) {
      ZERO_CHECK(gpu->draft(tokens[t]));
      ZERO_ASSIGN(got,gpu->draft_logits());
      ZERO_ASSIGN(guess,gpu->draft_token());
      ZERO_ASSIGN(want,reference.draft(tokens[t],reference.residual(layers-1)));
      const auto best=std::ranges::max_element(want)-want.begin();
      // The screened head scores only some rows; the others are -inf.
      std::vector<float> scored,expected;
      for (size_t i=0;i<want.size()&&i<got.size();++i)
        if (!screened || std::isfinite(got[i])) { scored.push_back(got[i]); expected.push_back(want[i]); }
      ZERO_ASSIGN(error,difference(scored,expected));
      worst=std::max(worst,error);
      std::cout<<"draft "<<t<<" ("<<tokens[t]<<"): "<<scored.size()<<" logits "<<std::scientific<<std::setprecision(2)<<error
               <<"; greedy gpu "<<guess<<", reference "<<best<<'\n';
      if (guess!=best) return failure("draft tokens differ");
    }
    const auto start=std::chrono::steady_clock::now();
    ZERO_CHECK(gpu->forward(tokens[t]));
    const double ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-start).count();
    ZERO_ASSIGN(want,reference.forward(tokens[t],head));
    std::cout<<"token "<<t<<" ("<<tokens[t]<<"): gpu "<<std::fixed<<std::setprecision(1)<<ms<<" ms with readback\n"
             <<std::scientific<<std::setprecision(2);
    for (uint32_t i=0;i<layers;++i) {
      ZERO_ASSIGN(got,gpu->residual(i));
      ZERO_ASSIGN(error,difference(got,reference.residual(i)));
      worst=std::max(worst,error);
      std::cout<<"  layer "<<i<<(config.recurrent[i]?" gdn  ":" attn ")<<error<<'\n';
    }
    if (!head) continue;
    ZERO_ASSIGN(got,gpu->logits());
    ZERO_ASSIGN(error,difference(got,want));
    ZERO_ASSIGN(chosen,gpu->selected());
    const auto best=std::ranges::max_element(want)-want.begin();
    worst=std::max(worst,error);
    std::cout<<"  logits "<<error<<"; greedy gpu "<<chosen<<", reference "<<best<<'\n';
    if (chosen!=best) return failure("greedy tokens differ");
  }
  std::cout<<"largest relative difference "<<worst<<'\n';
  if (worst>1e-2) return failure("the GPU and the reference disagree");
  return {};
}
}
}
int main(int argc, char** argv) {
  if (argc<5) { std::cerr<<"usage: qwen4_ze_check MODEL ENGRAM KERNEL_DIR [--layers N] TOKEN...\n"; return 2; }
  const auto status=zero::check(argc,argv);
  if (status) return 0;
  std::cerr<<"qwen4_ze_check: "<<status.error().message<<'\n';
  return 1;
}
