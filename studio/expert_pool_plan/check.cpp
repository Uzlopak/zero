// Runs two builds of expert_pool_plan and the sequential version below on the same random pools and compares every
// output word. Not part of the build.
// Usage: check OLD_KERNEL_DIR NEW_KERNEL_DIR [cases] [seed]
// OLD_KERNEL_DIR is build/studio/expert_pool_plan/shipped-compiled, NEW_KERNEL_DIR build/ze or another variant.
// Build it as a test program against the engine's library (see README.md).
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstdio>
#include <numeric>
#include <random>
#include <string>
#include <vector>
using namespace zero;

namespace {
constexpr uint32_t none=0xffffffffu;
constexpr size_t plan_words=784,slot_words=48,hit_words=4,mail_words=272;

struct Case {
  uint32_t layer,n,used,capacity,rows,member,members;
  std::vector<uint32_t> input,state;
};
struct Out { std::vector<uint32_t> state,plan,slots,hit,mail; uint32_t total=0; };

Case draw(std::mt19937& random) {
  const auto pick=[&](uint32_t bound) { return uint32_t(random()%bound); };
  Case c;
  c.members=std::array<uint32_t,5>{1,2,3,7,20}[pick(5)];
  const uint32_t per_layer=std::array<uint32_t,8>{1,3,8,64,96,128,192,256}[pick(8)];
  c.capacity=c.members*per_layer;
  c.member=pick(c.members);
  c.layer=pick(40);
  c.n=pick(8)?256:16;
  c.used=8;
  c.rows=std::array<uint32_t,6>{0,0,1,1,8,3}[pick(6)];
  c.state.assign(size_t(c.members)*512,0);
  // Distinct owners in random slots, some empty, some disabled, and owner-like words past the capacity.
  std::vector<uint32_t> codes(c.members*c.n);
  for (uint32_t m=0;m<c.members;++m)
    for (uint32_t e=0;e<c.n;++e) codes[m*c.n+e]=m*256+e+1;
  std::ranges::shuffle(codes,random);
  const uint32_t empty=pick(3)==0?pick(101):0,disabled=pick(4)==0?pick(60):0;
  size_t next=0;
  for (uint32_t s=0;s<c.members*256;++s) {
    if (s>=c.capacity) c.state[s]=pick(2)?codes[pick(uint32_t(codes.size()))]:pick(2)?none:0;
    else if (pick(100)<disabled) c.state[s]=none;
    else if (pick(100)>=empty && next<codes.size()) c.state[s]=codes[next++];
  }
  const bool ties=pick(2);
  for (size_t i=size_t(c.members)*256;i<c.state.size();++i)
    c.state[i]=std::bit_cast<uint32_t>(ties?float(pick(5))*.5f:float(pick(1000000))*1e-5f);
  if (c.rows) {
    c.input.assign(size_t(c.rows)*2*c.used,0);
    std::vector<uint32_t> held;
    for (uint32_t s=0;s<c.capacity;++s)
      if (c.state[s] && c.state[s]!=none && (c.state[s]-1)/256==c.member) held.push_back((c.state[s]-1)&255);
    const uint32_t fresh=pick(101);
    for (uint32_t t=0;t<c.rows;++t)
      for (uint32_t k=0;k<c.used;++k)
        c.input[t*2*c.used+k]=!held.empty() && pick(100)>=fresh?held[pick(uint32_t(held.size()))]:
                                                                c.rows>1 && pick(20)==0?c.n+pick(9):pick(c.n);
  } else {
    c.input.assign(2*c.n,0);
    const uint32_t chosen=pick(101);
    for (uint32_t e=0;e<c.n;++e) c.input[e]=pick(100)<chosen?1+pick(ties?3u:300u):0;
  }
  return c;
}

// What one dispatch computes, written sequentially.
Out expected(const Case& c) {
  Out o;
  o.state=c.state;
  o.plan.assign(plan_words,0x5a5a5a5a);
  o.slots.assign(slot_words,0x5a5a5a5a);
  o.hit.assign(hit_words,0x5a5a5a5a);
  o.mail.assign(mail_words,0x5a5a5a5a);
  std::array<uint32_t,256> where{},freq{},mapped{};
  for (uint32_t s=0;s<c.capacity;++s) {
    const uint32_t owner=c.state[s];
    if (owner && owner!=none && (owner-1)/256==c.member) where[(owner-1)&255]=s+1;
  }
  if (!c.rows) for (uint32_t e=0;e<c.n;++e) freq[e]=c.input[e];
  for (uint32_t t=0;t<c.rows;++t)
    for (uint32_t k=0;k<c.used;++k) {
      const uint32_t e=c.input[t*2*c.used+k];
      if (e<c.n) ++freq[e];
    }
  std::vector<uint32_t> missed;
  uint64_t sum=0;
  for (uint32_t e=0;e<256;++e) {
    if (freq[e] && !where[e]) missed.push_back(e);
    sum+=freq[e];
  }
  std::ranges::stable_sort(missed,[&](uint32_t a,uint32_t b) { return freq[a]>freq[b]; });
  o.total=uint32_t(missed.size());
  std::vector<uint32_t> victim(256,0);
  if (o.total) {
    std::vector<uint32_t> key(c.capacity),who(c.capacity),held(32,0);
    uint32_t off=0;
    for (uint32_t s=0;s<c.capacity;++s) {
      const uint32_t owner=c.state[s];
      who[s]=!owner?254:owner==none?255:(owner-1)/256;
      key[s]=0;
      if (who[s]==255) { key[s]=none; ++off; }
      else if (who[s]!=254) {
        ++held[who[s]];
        key[s]=who[s]==c.member && freq[(owner-1)&255]?none:c.state[c.members*256+owner-1];
      }
    }
    const uint32_t share=(c.capacity-off)/c.members;
    for (uint32_t r=0;r<o.total;++r) {
      uint32_t best=none,at=none;
      for (uint32_t s=0;s<c.capacity;++s) {
        const uint32_t w=who[s];
        if (!c.rows && w<c.members && w!=c.member && (held[c.member]>=share || held[w]<=share)) continue;
        if (key[s]<best) { best=key[s]; at=s; }
      }
      if (at==none) break;
      victim[r]=at+1;
      key[at]=none;
      if (who[at]!=c.member) {
        ++held[c.member];
        if (who[at]<c.members) --held[who[at]];
      }
    }
  }
  std::array<uint32_t,256> slot{};
  for (uint32_t e=0;e<256;++e) slot[e]=where[e];
  for (uint32_t r=0;r<o.total;++r) {
    const uint32_t e=missed[r];
    slot[e]=victim[r];
    o.mail[2+r]=e|(slot[e]<<16);
    o.plan[512+r]=e;
  }
  for (uint32_t e=0;e<256;++e) {
    mapped[e]=slot[e];
    o.plan[e]=freq[e]?slot[e]:0;
    o.plan[256+e]=0;
  }
  for (uint32_t r=0;r<o.total;++r) o.plan[256+missed[r]]=r+1;
  o.plan[768]=o.total;
  o.hit[0]=!o.total;
  if (o.total) { o.mail[0]=c.layer; o.mail[1]=o.total; }
  for (uint32_t e=0;e<c.n;++e) {
    const float weight=freq[e]?std::min(float(freq[e])*(c.rows?1.f:float(c.used)*(1.f/float(sum))),1.f):0.f;
    auto& score=o.state[size_t(c.members+c.member)*256+e];
    score=std::bit_cast<uint32_t>(std::bit_cast<float>(score)*std::bit_cast<float>(0x3F75257Du)+weight);
  }
  if (c.rows==1)
    for (uint32_t x=0;x<c.used;++x) {
      const uint32_t e=c.input[x];
      if (e>=256) continue;
      const uint32_t at=mapped[e]-1;
      o.slots[x]=at;
      o.slots[16+x]=where[e]?at:none;
      o.slots[32+x]=where[e]?none:at;
    }
  return o;
}

struct Side {
  ZeContext& ctx;
  Qwen4ZeKernel kernel;
  Out run(const Case& c) {
    const auto make=[&](size_t words) {
      return test_value(ZeBuffer::create(ctx,words*4,ZeMemory::device));
    };
    auto input=make(c.input.size()+8),state=make(c.state.size()),plan=make(plan_words),slots=make(slot_words),
         hit=make(hit_words),mail=make(mail_words);
    const std::vector<uint32_t> fill(std::max(plan_words,mail_words),0x5a5a5a5a);
    test_ok(ctx.copy(input.mapped(),c.input.data(),c.input.size()*4));
    test_ok(ctx.copy(state.mapped(),c.state.data(),c.state.size()*4));
    test_ok(ctx.copy(plan.mapped(),fill.data(),plan_words*4));
    test_ok(ctx.copy(slots.mapped(),fill.data(),slot_words*4));
    test_ok(ctx.copy(hit.mapped(),fill.data(),hit_words*4));
    test_ok(ctx.copy(mail.mapped(),fill.data(),mail_words*4));
    auto batch=test_value(ZeBatch::create(ctx,1));
    const auto u=[](uint32_t v) { return ZeArg::u32(v); };
    test_ok(batch.add("expert_pool_plan",kernel.kernel,{1,1,1},{256,1,1},
        {input,state,plan,slots,hit,mail,u(c.layer),u(c.n),u(c.used),u(c.capacity),u(c.rows),u(c.member),u(c.members)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    Out o;
    const auto back=[&](ZeBuffer& buffer,size_t words) {
      std::vector<uint32_t> data(words);
      test_ok(ctx.copy(data.data(),buffer.mapped(),words*4));
      return data;
    };
    o.state=back(state,c.state.size());
    o.plan=back(plan,plan_words);
    o.slots=back(slots,slot_words);
    o.hit=back(hit,hit_words);
    o.mail=back(mail,mail_words);
    return o;
  }
};

// Words that differ; scores of a prompt piece may be `ulps` apart, as the GPU's reciprocal is not exact.
size_t differ(const std::vector<uint32_t>& a,const std::vector<uint32_t>& b,size_t scores,uint32_t ulps,size_t& first) {
  size_t wrong=0;
  for (size_t i=0;i<a.size();++i) {
    const bool near=i>=scores && std::max(a[i],b[i])-std::min(a[i],b[i])<=ulps;
    if (a[i]!=b[i] && !near && !wrong++) first=i;
  }
  return wrong;
}
}

int main(int argc,char** argv) {
  test_require(argc>=3,"usage: check OLD_KERNEL_DIR NEW_KERNEL_DIR [cases]");
  auto context=test_value(ZeContext::create());
  Side old_side{*context,test_value(Qwen4ZeKernel::load(*context,argv[1],"expert_pool_plan"))};
  Side new_side{*context,test_value(Qwen4ZeKernel::load(*context,argv[2],"expert_pool_plan"))};
  const int cases=argc>3?std::stoi(argv[3]):400;
  std::mt19937 random(argc>4?std::stoi(argv[4]):11);
  int failed=0,misses=0,prompts=0,verify=0;
  for (int i=0;i<cases && failed<5;++i) {
    const Case c=draw(random);
    const Out want=expected(c),was=old_side.run(c),now=new_side.run(c);
    misses+=want.total>0;
    prompts+=c.rows==0;
    verify+=c.rows>1;
    const auto compare=[&](const char* against,const Out& other,uint32_t ulps) {
      size_t wrong=0,first=0;
      const auto part=[&](const char* name,const std::vector<uint32_t>& a,const std::vector<uint32_t>& b,size_t scores,
                          uint32_t tolerance) {
        const size_t count=differ(a,b,scores,tolerance,first);
        if (count && !wrong)
          std::printf("case %d (members %u member %u capacity %u rows %u n %u misses %u) against %s: %s word %zu is "
                      "%u, not %u (%zu differ)\n",i,c.members,c.member,c.capacity,c.rows,c.n,want.total,against,name,
                      first,a[first],b[first],count);
        wrong+=count;
      };
      part("state",now.state,other.state,size_t(c.members)*256,c.rows?0:ulps);
      part("plan",now.plan,other.plan,plan_words,0);
      part("slots",now.slots,other.slots,slot_words,0);
      part("hit",now.hit,other.hit,hit_words,0);
      part("mail",now.mail,other.mail,mail_words,0);
      return wrong==0;
    };
    const bool same=compare("the old kernel",was,0) && compare("the sequential version",want,2);
    failed+=!same;
    if (!same)
      for (uint32_t x=0,shown=0;x<256 && shown<12;++x)
        if (now.plan[x]!=was.plan[x] && ++shown) {
          std::printf("  expert %u: new %u, old %u\n",x,now.plan[x],was.plan[x]);
          for (uint32_t slot:{now.plan[x],was.plan[x]}) {
            if (!slot || slot>c.capacity) continue;
            const uint32_t owner=c.state[slot-1];
            const bool real=owner && owner!=none;
            bool used=false;
            if (real && (owner-1)/256==c.member) {
              if (!c.rows) used=(owner-1)%256<c.n && c.input[(owner-1)%256];
              else for (uint32_t t=0;t<c.rows*c.used;++t) used|=c.input[(t/c.used)*2*c.used+t%c.used]==(owner-1)%256;
            }
            std::printf("    slot %u: owner %u (member %d expert %d)%s score %g\n",slot-1,owner,
                        real?int((owner-1)/256):-1,real?int((owner-1)%256):-1,used?" used":"",
                        real?std::bit_cast<float>(c.state[size_t(c.members)*256+owner-1]):0.f);
          }
        }
  }
  std::printf("%d cases (%d with misses, %d prompt pieces, %d of 2-8 rows): %s\n",cases,misses,prompts,verify,
              failed?"FAILED":"all words equal");
  return failed!=0;
}
