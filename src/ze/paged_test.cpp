#include "ze/paged.hpp"
#include "core/test_support.hpp"
#include <array>
#include <limits>

using namespace zero;
int main() {
  auto ctx=test_value(ZeContext::create());
  test_require(!ZePagedMemory::create(*ctx,0),"empty reservation");
  test_require(!ZePagedMemory::create(*ctx,std::numeric_limits<size_t>::max()),"overflow reservation");
  auto memory=test_value(ZePagedMemory::create(*ctx,5u<<20));
  const auto* address=memory->buffer().mapped();
  test_require(memory->committed()==0&&memory->buffer().size()==5u<<20,"reservation allocates no physical pages");
  test_ok(memory->commit(1));
  test_require(memory->committed()>=1&&memory->committed()<memory->buffer().size(),"bounded initial backing");
  std::array<uint32_t,4> read{},values{1,2,3,4};
  test_ok(ctx->copy(read.data(),address,sizeof(read)));
  test_require(read==std::array<uint32_t,4>{},"new pages are zeroed");
  test_ok(ctx->copy(memory->buffer().mapped(),values.data(),sizeof(values)));
  test_ok(memory->commit((3u<<20)+17));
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
}
