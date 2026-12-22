#include "ze/paged.hpp"
#include "core/test_support.hpp"
#include <array>
#include <limits>
#include <sys/resource.h>

using namespace zero;
int main() {
  auto ctx=test_value(ZeContext::create());
  test_require(!ZePagedMemory::create(*ctx,0),"empty reservation");
  test_require(!ZePagedMemory::create(*ctx,std::numeric_limits<size_t>::max()),"overflow reservation");
  auto exported=test_value(ZePagedMemory::create(*ctx,8u<<20,true));
  test_ok(exported->commit_unfilled(1));
  const size_t boundary=exported->committed();
  test_ok(exported->commit_unfilled(boundary+64));
  for (uint8_t pat:{uint8_t(17),uint8_t(23)}) {
    ZeDmaWrites writes;
    std::vector<iovec> vec;
    test_require(!writes.append(*exported,exported->committed(),1,vec),"unbacked CPU write");
    test_ok(writes.append(*exported,boundary-32,64,vec));
    test_require(vec.size()==2,"expected two backing pages");
    for (auto v:vec) std::fill_n(static_cast<uint8_t*>(v.iov_base),v.iov_len,pat);
    test_ok(writes.finish());
    std::array<uint8_t,64> bytes{};
    test_ok(ctx->copy(bytes.data(),exported->buffer().data<uint8_t>()+boundary-32,64));
    for (auto v:bytes) test_require(v==pat,"DMA mapping readback");
    test_ok(exported->trim(1));
    test_ok(exported->commit_unfilled(boundary+64));
  }
  // Each exported page holds a descriptor; a full expert cache needs more than
  // the usual soft limit of 1024.
  rlimit files{};
  test_require(!getrlimit(RLIMIT_NOFILE,&files),"read descriptor limit");
  files.rlim_cur=32;
  test_require(!setrlimit(RLIMIT_NOFILE,&files),"lower descriptor limit");
  auto many=test_value(ZePagedMemory::create(*ctx,128u<<20,true));
  for (size_t i=0;i<40;++i) test_ok(many->commit_unfilled(many->committed()+1));
  auto weights=test_value(ZePagedMemory::create(*ctx,8u<<20));
  test_ok(weights->commit_unfilled(1));
  test_require(weights->committed()>0 && weights->committed()<=2u<<20,"unbounded initial mapping");
  const auto* start=weights->buffer().mapped();
  test_ok(weights->commit_unfilled(5u<<20));
  test_require(weights->buffer().mapped()==start && weights->committed()>=5u<<20,"weight growth changed binding");
  test_require(!weights->commit_unfilled(9u<<20),"overcommitted weight backing");
  test_require(!weights->trim(9u<<20),"trim beyond reservation");
  test_ok(weights->trim(1));
  test_require(weights->committed()<=2u<<20 && weights->buffer().mapped()==start,"did not return weight pages");
  test_ok(weights->commit_unfilled(5u<<20));
  test_require(weights->committed()>=5u<<20 && weights->buffer().mapped()==start,"failed to remap weights");
  auto memory=test_value(ZePagedMemory::create(*ctx,5u<<20));
  const auto* address=memory->buffer().mapped();
  test_require(!memory->first_mapping_bytes(),"no retained range before first commit");
  test_require(memory->committed()==0&&memory->buffer().size()==5u<<20,"reservation allocates no physical pages");
  test_ok(memory->commit(1));
  const auto initial=memory->committed();
  test_require(memory->committed()>=1&&memory->committed()<memory->buffer().size(),"bounded initial backing");
  std::array<uint32_t,4> read{},values{1,2,3,4};
  test_ok(ctx->copy(read.data(),address,sizeof(read)));
  test_require(read==std::array<uint32_t,4>{},"new pages are zeroed");
  test_ok(ctx->copy(memory->buffer().mapped(),values.data(),sizeof(values)));
  test_ok(memory->commit((3u<<20)+17));
  test_require(memory->first_mapping_bytes()==initial,"growth changed the first mapping");
  test_require(memory->buffer().mapped()==address,"growing preserves graph addresses");
  test_ok(ctx->copy(read.data(),address,sizeof(read)));
  test_require(read==values,"growth preserves earlier rows");
  test_ok(ctx->copy(read.data(),memory->buffer().data<char>()+(3u<<20),sizeof(read)));
  test_require(read==std::array<uint32_t,4>{},"later pages are zeroed");
  const auto committed=memory->committed();
  test_ok(memory->commit(0));test_ok(memory->commit(1));
  test_require(memory->committed()==committed,"backing never shrinks implicitly");
  test_require(!memory->commit(memory->buffer().size()+1)&&memory->committed()==committed,"past capacity preserves backing");
  test_ok(memory->commit(memory->buffer().size()));
  test_ok(memory->trim(1));
  test_require(memory->committed()==initial,"trim must preserve exactly the first mapping");
}
