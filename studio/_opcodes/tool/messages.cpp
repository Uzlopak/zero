// Memory, fence, barrier and image messages. The kernels are studio/_opcodes/<family>/.
#include "lanes.hpp"
#include <algorithm>

namespace zero::opcodes {
namespace {
constexpr uint32_t untouched=0xcdcdcdcd;  // what the runner fills the output with

// a: words the loads take, with floats at 24..31; b: the lanes' places, integer and float operands, image rows.
Inputs data(size_t a_words) {
  Inputs in{random_words(11,a_words),random_words(12,32)};
  const uint32_t place[8]={3,0,7,1,6,2,5,4}, row[8]={2,5,0,7,1,6,3,4};
  const float left[8]={1.5f,-2.25f,100.f,.5f,-7.f,3.f,1024.f,-.125f}, right[8]={2.f,.25f,-1000.f,8.f,-3.f,-4.f,.5f,16.f};
  for (size_t n=0;n<8;++n) {
    in.b[n]=place[n]; in.b[24+n]=row[n];
    in.a[24+n]=std::bit_cast<uint32_t>(left[n]); in.b[16+n]=std::bit_cast<uint32_t>(right[n]);
  }
  return in;
}

template<class F>
Probe words(std::string name, uint32_t slot, uint32_t count, F fill) {
  return {std::move(name),slot,count,[fill,count](const Inputs& in, uint32_t thread, uint32_t* out) {
    std::fill_n(out,count,untouched);
    fill(in,thread,out);
  }};
}
// One value a lane.
template<class F>
Probe lanes(std::string name, uint32_t slot, F value) {
  return words(std::move(name),slot,8,[value](const Inputs& in, uint32_t thread, uint32_t* out) {
    for (uint32_t i=0;i<8;++i) out[i]=value(in,thread,i);
  });
}

uint32_t byte_of(const Inputs& in, uint32_t at) { return (in.a[at/4]>>(8*(at%4)))&0xff; }
float real(uint32_t v) { return std::bit_cast<float>(v); }

// An atomic's old and new value: the word each lane owns starts as `first`.
template<class First, class New>
void atomic(std::vector<Probe>& probes, const std::string& name, uint32_t slot, First first, New next) {
  probes.push_back(lanes(name+" old",slot,[first](const Inputs& in, uint32_t, uint32_t i) { return first(in,i); }));
  probes.push_back(lanes(name+" new",slot+1,[first,next](const Inputs& in, uint32_t, uint32_t i) {
    return next(in,i,first(in,i)); }));
}

Family lsc() {
  std::vector<Probe> p;
  // Gathers: lane i reads element b[i].
  p.push_back(lanes("load d8u32",0,[](const Inputs& in, uint32_t, uint32_t i) { return byte_of(in,in.b[i]); }));
  p.push_back(lanes("load d16u32",1,[](const Inputs& in, uint32_t, uint32_t i) {
    return byte_of(in,2*in.b[i])|byte_of(in,2*in.b[i]+1)<<8; }));
  p.push_back(lanes("load d32",2,[](const Inputs& in, uint32_t, uint32_t i) { return in.a[in.b[i]]; }));
  const auto qwords=[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<8;++i) for (uint32_t k=0;k<2;++k) out[2*i+k]=in.a[2*in.b[i]+k];
  };
  p.push_back(words("load d64 (QW gather)",3,16,qwords));
  p.push_back(words("load d64x2",5,32,[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<8;++i)
      for (uint32_t k=0;k<2;++k) { out[2*i+k]=in.a[4*in.b[i]+k]; out[16+2*i+k]=in.a[4*in.b[i]+2+k]; }
  }));
  p.push_back(words("load d32x4",9,32,[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<8;++i) for (uint32_t k=0;k<4;++k) out[8*k+i]=in.a[4*in.b[i]+k];
  }));
  p.push_back(words("slm load d64",13,16,qwords));
  p.push_back(lanes("slm load d8u32",15,[](const Inputs& in, uint32_t, uint32_t i) { return byte_of(in,in.b[i]); }));

  // Atomics on SLM, one word a lane.
  const auto word=[](const Inputs& in, uint32_t i) { return in.a[i]; };
  const auto number=[](const Inputs& in, uint32_t i) { return in.a[24+i]; };
  atomic(p,"atomic_iadd d32",16,word,[](const Inputs& in, uint32_t i, uint32_t old) { return old+in.b[8+i]; });
  atomic(p,"atomic_umax d32",18,word,[](const Inputs& in, uint32_t i, uint32_t old) { return std::max(old,in.b[8+i]); });
  atomic(p,"atomic_icas d32",20,word,[](const Inputs& in, uint32_t i, uint32_t old) {
    return i&1 ? old : in.b[8+i]; });  // odd lanes compare with old + 1
  atomic(p,"atomic_fadd d32",22,number,[](const Inputs& in, uint32_t i, uint32_t old) {
    return std::bit_cast<uint32_t>(real(old)+real(in.b[16+i])); });
  atomic(p,"atomic_fmax d32",24,number,[](const Inputs& in, uint32_t i, uint32_t old) {
    return std::bit_cast<uint32_t>(std::max(real(old),real(in.b[16+i]))); });
  p.push_back(words("atomic_iadd d64 old",26,16,[](const Inputs& in, uint32_t, uint32_t* out) {
    std::copy_n(in.a.data(),16,out); }));
  p.push_back(words("atomic_iadd d64 new",28,16,[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<8;++i) {
      const uint64_t sum=(uint64_t(in.a[2*i])|uint64_t(in.a[2*i+1])<<32)+(uint64_t(in.b[8+i])|uint64_t(in.b[16+i])<<32);
      out[2*i]=uint32_t(sum); out[2*i+1]=uint32_t(sum>>32);
    }
  }));
  p.push_back(words("load_quad xz",30,16,[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<8;++i) { out[i]=in.a[4*in.b[i]]; out[8+i]=in.a[4*in.b[i]+2]; }
  }));

  // Scatters: lane i writes its data to place b[i].
  p.push_back(words("store d8u32",32,8,[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<8;++i) {
      const uint32_t at=in.b[i];
      out[at/4]=(out[at/4]&~(0xffu<<(8*(at%4)))) | (in.a[i]&0xff)<<(8*(at%4));
    }
  }));
  p.push_back(words("store d64 (QW scatter)",33,16,[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<8;++i) for (uint32_t k=0;k<2;++k) out[2*in.b[i]+k]=in.a[2*i+k];
  }));
  p.push_back(words("store d64x2",35,32,[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<8;++i)
      for (uint32_t k=0;k<2;++k) { out[4*in.b[i]+k]=in.a[2*i+k]; out[4*in.b[i]+2+k]=in.a[16+2*i+k]; }
  }));
  p.push_back(words("store_quad xz",39,32,[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<8;++i) { out[4*in.b[i]]=in.a[i]; out[4*in.b[i]+2]=in.a[8+i]; }
  }));
  return {"lsc",1,43*32,data(32),std::move(p),true};
}

// Fences of one shared function, each waited for: all 6 operations x 5 scopes, or one operation's five.
Family fence(const char* name, uint32_t count) {
  return {name,1,128,data(32),{
    lanes("fences returned",0,[count](const Inputs&, uint32_t, uint32_t) { return count; }),
    lanes("data after them",1,[](const Inputs& in, uint32_t, uint32_t i) { return in.a[i]; })},true};
}

// Eight threads: each writes 0x100 + its number to SLM, later for later pairs, and reads the word of the thread two
// further on. Threads 2n and 2n+1 run fused, so they wait alike.
Probe neighbour(const char* name, bool synchronised) {
  return lanes(name,0,[synchronised](const Inputs&, uint32_t thread, uint32_t) {
    const uint32_t other=(thread+2)&7;
    return synchronised || thread>=6 ? 0x100+other : 0xdead0000+other;
  });
}

Family threads(const char* name, std::vector<Probe> probes) { return {name,8,64,data(32),std::move(probes),true}; }

Family image_family(const char* name, std::vector<Probe> probes) {
  Family family{name,1,128,data(64),std::move(probes),true};
  family.image=8;
  return family;
}
uint32_t texel(const Inputs& in, uint32_t i) { return in.a[in.b[24+i]*8+in.b[i]]; }

// SLM gathers with 16-bit addresses, 16 packed words in one register. The kernel stores the 32 words of a at byte 0
// and at 0x1F80 of an 8 KB SLM; lane l gathers word b[l], lanes 8..15 word 16 + b[24 + l - 8].
Family slm_a16() {
  const auto gather=[](std::string name, uint32_t slot) {
    return words(std::move(name),slot,16,[](const Inputs& in, uint32_t, uint32_t* out) {
      for (uint32_t i=0;i<16;++i) out[i]=in.a[i<8 ? in.b[i] : 16+in.b[24+i-8]];
    });
  };
  // The addresses moe_iq4xs_joint would make: bytes 0 (lanes 0..7) and 2 (8..15) of a register, times 32, plus
  // the lane's copy of the table.
  const auto made=words("shl and add :uw",6,16,[](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t i=0;i<16;++i) out[i]=((in.a[i&7]>>(i<8?0:16))&0xff)*32+4*(i&7);
  });
  return {"slm_a16",1,8*32,data(32),{gather("control: a32 gather",0),gather("a16 gather",2),
                                     gather("a16 gather at 0x1f80",4),made},true};
}
}

std::vector<Family> message_families() {
  const auto read=[](const Inputs& in, uint32_t, uint32_t i) { return texel(in,i); };
  const auto written=[](const Inputs& in, uint32_t, uint32_t i) { return in.b[8+i]; };
  const std::vector<Probe> lsc_load{lanes("load_quad.tgm",0,read),lanes("control: read by dc1",2,read)};
  const std::vector<Probe> lsc_store{lanes("store_quad.tgm, read by dc1",1,written),lanes("control: read by dc1",2,read)};
  std::vector<Family> families{lsc(),fence("fence_ugm",30),fence("fence_slm",30),fence("fence_tgm",30),
          threads("barrier",{neighbour("neighbour after the barrier",true)}),
          threads("split_barrier",{neighbour("neighbour after signal and wait",true)}),
          threads("barrier_control",{neighbour("neighbour without a barrier",false)}),
          threads("barrier_count2",{neighbour("neighbour after the barrier",true)}),  // barrier_count 2: the driver aborts
          threads("named_barrier",{
            lanes("pair on its own barrier",0,[](const Inputs&, uint32_t thread, uint32_t) { return 0x100+(thread^2); }),
            lanes("producer and consumer",1,[](const Inputs&, uint32_t thread, uint32_t) {
              return thread&2 ? 0x300+thread : 0x200+(thread^2); })}),
          image_family("typed",{lanes("typed read (dc1)",0,read),lanes("typed write, read back (dc1)",1,written)}),
          image_family("lsc_typed",{lanes("load_quad.tgm",0,read),lanes("store_quad.tgm, read by dc1",1,written),
                                    lanes("control: read by dc1",2,read)}),
          image_family("lsc_typed_load",lsc_load),image_family("lsc_typed_store",lsc_store)};
  for (const char* name:{"fence_ugm_none","fence_ugm_evict","fence_ugm_invalidate","fence_ugm_discard",
                         "fence_ugm_clean","fence_ugm_flushl3"})
    families.push_back(fence(name,5));
  for (const char* name:{"fence_ugm_group","fence_ugm_local","fence_ugm_tile","fence_ugm_gpu","fence_ugm_sysrel"})
    families.push_back(fence(name,6));
  families.push_back(slm_a16());
  return families;
}
}
