#include "core/test_support.hpp"
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <bit>

int main() {
  using namespace zero::opcodes;
  using zero::test_require;
  const auto families=message_families();
  const std::array<const char*,25> names{"lsc","fence_ugm","fence_slm","fence_tgm","barrier","split_barrier",
                                         "barrier_control","barrier_count2","named_barrier","typed","lsc_typed","lsc_typed_load",
                                         "lsc_typed_store","fence_ugm_none","fence_ugm_evict","fence_ugm_invalidate",
                                         "fence_ugm_discard","fence_ugm_clean","fence_ugm_flushl3","fence_ugm_group",
                                         "fence_ugm_local","fence_ugm_tile","fence_ugm_gpu","fence_ugm_sysrel",
                                         "slm_a16"};
  test_require(families.size()==names.size(),"twenty-five kernels");
  for (size_t i=0;i<names.size();++i)
    test_require(families[i].name==names[i] && families[i].on_request,std::string(names[i])+" runs only when named");
  const auto expected=[&](const std::string& family, const std::string& probe, uint32_t thread) {
    const auto f=std::find_if(families.begin(),families.end(),[&](const Family& x) { return x.name==family; });
    test_require(f!=families.end(),"no family "+family);
    const auto p=std::find_if(f->probes.begin(),f->probes.end(),[&](const Probe& x) { return x.name==probe; });
    test_require(p!=f->probes.end(),family+": no probe "+probe);
    std::vector<uint32_t> out(p->words);
    p->expect(f->inputs,thread,out.data());
    return out;
  };
  const Inputs& in=families[0].inputs;
  const uint32_t at=in.b[0];  // lane 0 gathers element b[0]
  test_require(at==3,"the lanes go to permuted places");
  test_require(expected("lsc","load d8u32",0)[0]==(in.a[0]>>24),"byte 3 of the first word");
  test_require(expected("lsc","load d64 (QW gather)",0)[1]==in.a[2*at+1],"the high word of qword 3");
  test_require(expected("lsc","load d32x4",0)[8]==in.a[4*at+1],"vector element 1 of lane 0 starts the second register");
  const auto scattered=expected("lsc","store d8u32",0);
  test_require((scattered[0]>>24)==(in.a[0]&0xff) && scattered[2]==0xcdcdcdcd,"one byte a lane, the rest untouched");
  const auto quad=expected("lsc","store_quad xz",0);
  test_require(quad[4*at]==in.a[0] && quad[4*at+2]==in.a[8] && quad[4*at+1]==0xcdcdcdcd,"y and w are not written");
  test_require(expected("lsc","atomic_icas d32 new",0)[0]==in.b[8] && expected("lsc","atomic_icas d32 new",0)[1]==in.a[1],
               "the swap happens where the compare value matches");
  const auto wide=expected("lsc","atomic_iadd d64 new",0);
  const uint64_t sum=(uint64_t(in.a[0])|uint64_t(in.a[1])<<32)+(uint64_t(in.b[8])|uint64_t(in.b[16])<<32);
  test_require(wide[0]==uint32_t(sum) && wide[1]==uint32_t(sum>>32),"a 64-bit add carries");

  test_require(expected("barrier","neighbour after the barrier",5)[0]==0x107,"a thread reads two further, in the next fused pair");
  test_require(expected("barrier_control","neighbour without a barrier",0)[0]==0xdead0002 &&
               expected("barrier_control","neighbour without a barrier",6)[0]==0x100,"without one the reader is early");
  test_require(expected("named_barrier","pair on its own barrier",1)[0]==0x103,"the partner of thread 1");
  test_require(expected("named_barrier","producer and consumer",1)[0]==0x203 &&
               expected("named_barrier","producer and consumer",2)[0]==0x302,"the consumer reads, the producer goes on");

  test_require(expected("fence_ugm_evict","fences returned",0)[0]==5 && expected("fence_ugm","fences returned",0)[0]==30,"one scope a fence");
  const Inputs& image=families[9].inputs;
  test_require(image.a.size()==64 && families[9].image==8,"an 8x8 image from a");
  test_require(expected("typed","typed read (dc1)",0)[0]==image.a[image.b[24]*8+image.b[0]],"row-major texels");

  const Inputs& slm=families[24].inputs;
  const auto a16=expected("slm_a16","a16 gather",0);
  test_require(a16.size()==16 && a16[0]==slm.a[slm.b[0]] && a16[8]==slm.a[16+slm.b[24]],"sixteen lanes, a word each");
  test_require(expected("slm_a16","a16 gather at 0x1f80",0)==a16,"the same table at the top of 8 KB");
  const auto made=expected("slm_a16","shl and add :uw",0);
  test_require(made[1]==(slm.a[1]&0xff)*32+4 && made[9]==((slm.a[1]>>16)&0xff)*32+4,"bytes 0 and 2, and the lane's copy");
}
