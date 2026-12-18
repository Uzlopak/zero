#include "runner/advanced.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <numeric>

using namespace zero;
namespace {
constexpr uint32_t n=521,rows=3;
using History=std::vector<uint32_t>;
// Independent scalar oracle. The fixture uses one ASCII byte per token.
void reference(std::span<float> logits,const SamplingFilters& f,std::span<const uint32_t> history) {
  const auto& a=f.advanced;
  const auto position=uint32_t(history.size());
  for (const auto& sampler:a.samplers) {
    std::vector<uint32_t> ids;
    for (uint32_t i=0;i<logits.size();++i) if (std::isfinite(logits[i])) ids.push_back(i);
    std::stable_sort(ids.begin(),ids.end(),[&](uint32_t i,uint32_t j){return logits[i]>logits[j];});
    test_require(!ids.empty(),"reference needs an eligible token");
    const auto maximum=logits[ids.front()];
    if (sampler=="dry" && a.dry_enabled()) {
      if (a.dry_penalty_last_n>0 && history.size()>uint32_t(a.dry_penalty_last_n))
        history=history.last(uint32_t(a.dry_penalty_last_n));
      std::vector<size_t> best(n);
      std::string text(history.begin(),history.end());
      std::vector<bool> breaker(history.size());
      for (const auto& b:a.dry_sequence_breakers)
        for (auto i=text.find(b);i!=text.npos;i=text.find(b,i+1)) breaker[i+b.size()-1]=true;
      for (size_t i=1;i<history.size();++i) if (!breaker[i]) {
        size_t length=0;
        while (length<i && !breaker[i-length-1] && !breaker[history.size()-length-1] &&
            history[i-length-1]==history[history.size()-length-1]) ++length;
        best[history[i]]=std::max(best[history[i]],length);
      }
      for (auto id:ids) if (best[id]>=uint32_t(a.dry_allowed_length))
        logits[id]-=float(a.dry_multiplier*std::pow(a.dry_base,double(best[id]-uint32_t(a.dry_allowed_length))));
    } else if (sampler=="top_k" && f.top_k) {
      for (size_t i=f.top_k;i<ids.size();++i) logits[ids[i]]=-INFINITY;
    } else if (sampler=="min_p" && f.min_p>0) {
      for (auto id:ids) if (logits[id]<maximum+std::log(f.min_p)) logits[id]=-INFINITY;
    } else if ((sampler=="typical_p" && a.typical_p<1) || (sampler=="xtc" && a.xtc_probability>0)) {
      std::vector<double> probabilities(n);
      double sum=0;
      for (auto id:ids) sum+=(probabilities[id]=std::exp(double(logits[id]-maximum)));
      double entropy=0;
      for (auto id:ids) {probabilities[id]/=sum;entropy-=probabilities[id]*std::log(probabilities[id]);}
      if (sampler=="typical_p") {
        const auto key=[&](uint32_t i) {return std::abs(-std::log(probabilities[i])-entropy);};
        std::sort(ids.begin(),ids.end(),[&](auto i,auto j){return key(i)==key(j)?i<j:key(i)<key(j);});
        double kept=0;
        for (auto id:ids) {
          if (kept>a.typical_p) logits[id]=-INFINITY;
          kept+=probabilities[id];
        }
      } else {
        uint32_t x=position+uint32_t(a.seed)*0x9e3779b9u;
        x^=x>>16; x*=0x7feb352du; x^=x>>15; x*=0x846ca68bu; x^=x>>16;
        x^=uint32_t(a.seed>>32)*0x85ebca6bu;
        if (double(x>>8)/16777216.0<a.xtc_probability)
          for (size_t i=1;i<ids.size() && probabilities[ids[i]]>=a.xtc_threshold;++i) logits[ids[i-1]]=-INFINITY;
      }
    }
  }
}
}

int main(int argc,char** argv) {
  test_require(argc==2,"advanced_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto allocate=[&](size_t size){return test_value(ZeBuffer::create(*context,size,ZeMemory::device));};
  auto scores=allocate(rows*n*4),metadata=allocate(n*12),bytes=allocate(n);
  std::vector<uint32_t> words;
  std::vector<uint8_t> characters;
  for (uint32_t i=0;i<n;++i) {words.insert(words.end(),{i,1,0});characters.push_back(uint8_t(i));}
  test_ok(context->copy(metadata.mapped(),words.data(),metadata.size()));
  test_ok(context->copy(bytes.mapped(),characters.data(),bytes.size()));
  auto sampler=test_value(Qwen4Advanced::create(*context,argv[1],n,metadata,bytes));
  auto batch=test_value(ZeBatch::create(*context,9));
  auto chain=test_value(Qwen4ZeKernel::load(*context,argv[1],"sampler_chain"));
  auto shortlist=test_value(Qwen4ZeKernel::load(*context,argv[1],"sampler_shortlist"));
  test_ok(sampler->record(batch,chain.kernel,shortlist.kernel,scores,rows));
  test_ok(batch.prepare());
  SamplingFilters filters;
  auto& a=filters.advanced;
  const auto check=[&](std::string_view text,bool ties=false) {
    History tokens(text.begin(),text.end());
    test_ok(sampler->configure(filters));test_ok(sampler->update(tokens,rows));
    std::vector<float> logits(n*rows),observed(logits.size());
    for (uint32_t r=0;r<rows;++r) for (uint32_t i=0;i<n;++i)
      logits[n*r+i]=i%29==0?-INFINITY:ties?1.f:float(int((i*37+r)%n)-300)/29.f;
    test_ok(context->copy(scores.mapped(),logits.data(),scores.size()));
    test_ok(batch.run());
    test_ok(context->copy(observed.data(),scores.mapped(),scores.size()));
    for (uint32_t r=0;r<rows;++r)
      reference(std::span(logits).subspan(r*n,n),filters,std::span(tokens).first(tokens.size()-rows+r+1));
    for (size_t i=0;i<logits.size();++i)
      test_require(test_fp32_close(observed[i],logits[i]),"advanced GPU mismatch on "+std::string(text)+" at row "+std::to_string(i/n)+
          " ID "+std::to_string(i%n)+": expected "+std::to_string(logits[i])+", observed "+std::to_string(observed[i]));
  };
  check("abc");
  a.dry_multiplier=.8;
  check("abcAabcBabcAabc");check("abcabcabcabc");check("abc:abcabc:ab");
  // Cross the directly bound history capacity in both directions on
  // the same command list, with a suffix that has a known continuation.
  for (size_t size:{1024u,1025u,2049u,1023u})
    check(std::string(size-11,'x')+"abcAabcBabc");
  a.dry_sequence_breakers={"ab","bc"};check("abcabcabcabc");
  // The final row sees "abcab". A breaker starting before its window
  // must not suppress the penalty for repeating "abc".
  a.dry_penalty_last_n=5;a.dry_sequence_breakers={"za"};
  check("zabcab");check("yzabcab");check("zabcabx");
  a.dry_penalty_last_n=6;check("zabcab");
  // A second match at the same endpoint can still be inside the window.
  a.dry_penalty_last_n=5;a.dry_sequence_breakers={"zabc","abc"};
  check("yzabcab");
  std::ranges::reverse(a.dry_sequence_breakers);check("yzabcab");
  a.dry_sequence_breakers={"zabc"};check("yzabcab");
  a.dry_sequence_breakers={"zabcab"};check("yzabcab");
  a.dry_sequence_breakers={"za","x"};a.dry_penalty_last_n=1024;
  check("yzabc"+std::string(1019,'x')+"ab");
  a.dry_sequence_breakers.clear();a.dry_penalty_last_n=5;check("abcABCabcABC");
  a.dry_penalty_last_n=8;check("abcABCabcABC");
  a.dry_multiplier=0;a.typical_p=.73;check("abcd");check("abcd",true);
  a.typical_p=0;check("abcd",true);
  a.typical_p=1;a.xtc_probability=1;a.xtc_threshold=.01;check("abcd");
  a.xtc_threshold=0;check("abcd",true);
  a.xtc_probability=.5;a.seed=0x5abdcde54ull;check("abcabcd");check("abcabcde");
  filters.top_k=21;filters.min_p=.65;a.typical_p=.73;a.xtc_threshold=.04;
  check("abcd");check("abcd",true);
  test_ok(set_advanced_flag(a,"--samplers","xtc;typical_p;min_p;top_k;dry"));
  check("abcd");check("abcd",true);
  a.dry_multiplier=.8;a.dry_penalty_last_n=17;
  check("abcdeabcdeabcdeabcdeabcde");
  a.dry_base=1;a.dry_penalty_last_n=-1;
  check("abcabcabcabcabcabcabcabcabcabcabcabcabc");
  // Move the pair across both fused positions, then separate the filters
  // again without recording another command list.
  for (const char* order:{"top_k,min_p,dry,typical_p,xtc","dry,typical_p,xtc,top_k,min_p",
                         "top_k,dry,typical_p,xtc,min_p","min_p,typical_p,top_k,xtc,dry"}) {
    test_ok(set_advanced_flag(a,"--samplers",order));
    check("abcabcabcabcabc");check("abcabcabcabcabc",true);
  }
  filters={};check("abc");
  test_require(!sampler->update({},1) && !sampler->update(History{1},0),"invalid row shape");

  // Row seven starts at 'a'. The token for 'c' spells "zabz", so "zabz"
  // ends twice in that token. Only the second occurrence is fully visible.
  constexpr uint32_t width=8;
  auto wide_scores=allocate(width*n*4);
  auto wide=test_value(ZeBatch::create(*context,9));
  test_ok(sampler->record(wide,chain.kernel,shortlist.kernel,wide_scores,width));
  test_ok(wide.prepare());
  words[3*'c']=300;words[3*'c'+1]=4;
  std::ranges::copy(std::string_view("zabz"),characters.begin()+300);
  test_ok(context->copy(metadata.mapped(),words.data(),metadata.size()));
  test_ok(context->copy(bytes.mapped(),characters.data(),bytes.size()));
  const History history{'0','1','2','3','4','5','z','a','b','c','a','b'};
  a.dry_multiplier=.8;a.dry_penalty_last_n=5;
  const auto continuation=[&](std::string breaker,float expected) {
    a.dry_sequence_breakers={std::move(breaker)};
    test_ok(sampler->configure(filters));test_ok(sampler->update(history,width));
    test_ok(context->fill_zero(wide_scores.mapped(),wide_scores.size()));
    test_ok(wide.run());
    float score=0;
    test_ok(context->copy(&score,wide_scores.data<float>()+(width-1)*n+'c',sizeof score));
    test_require(score==expected,"incorrect DRY breaker at the last verification window");
  };
  continuation("zabzabz",-.8f);
  continuation("abzabz",0.f);
  continuation("zabz",0.f);
}
