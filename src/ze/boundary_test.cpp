// Kernels whose buffers cross a 4 GiB address boundary must give the same bits as anywhere else. The studio checks
// every kernel that has a case (ze_studio --boundary 1); this covers the delta net, whose replay has none.
#include "ze/boundary.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cstring>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: ze_boundary_test KERNEL_DIR");
  auto ze=test_value(ZeContext::create());
  for (const size_t below:{size_t(0),size_t(100),size_t(4096)})
    test_require(!ZeBoundaryMemory::create(*ze,4096,below),"accepted an impossible split");
  constexpr uint32_t heads=32,keys=16,width=128,rows=heads*width,channels=(heads+2*keys)*width;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937 rng(1701);
  const auto upload=[&](const auto& data) { return qwen4_test_upload(*ze,data); };
  const auto initial=qwen4_test_noise(rng,size_t(rows)*width,0.1f);
  const size_t bytes=initial.size()*4;
  const auto x=upload(qwen4_test_noise(rng,channels,0.12f)), bias=upload(std::vector<float>(heads,0.5f)),
             a=upload(std::vector<float>(heads,-0.3f)), alpha=upload(qwen4_test_noise(rng,heads,2.f)),
             beta=upload(qwen4_test_noise(rng,heads,2.f)), step=upload(std::vector<uint32_t>{31,1,0,0}),
             pending=upload(std::vector<uint32_t>{0,0}), log=upload(std::vector<float>(size_t(2)*8*heads*272,0.f)),
             store=upload(std::vector<uint32_t>{0,0,1});
  const auto normal=test_value(ZeBuffer::create(*ze,bytes,ZeMemory::device));
  // Before, inside and after the middle head's rows.
  for (const size_t below:{size_t(256),ZeBoundaryMemory::middle(bytes),bytes/2+17*512+256}) {
    const auto crossing=test_value(ZeBoundaryMemory::create(*ze,bytes,below));
    const auto edge=reinterpret_cast<uintptr_t>(crossing->buffer().mapped())+below;
    test_require(edge%(uint64_t(1)<<32)==0,"the buffer does not cross a boundary");
    for (const std::string name:{"gdn","gdn_decode","gdn_replay"}) {
      const auto kernel=test_value(Qwen4ZeKernel::load(*ze,argv[1],name.c_str()));
      std::vector<float> outputs[2],states[2];
      for (int run=0;run<2;++run) {
        const auto& state=run?crossing->buffer():normal;
        test_ok(ze->copy(state.mapped(),initial.data(),bytes));
        const auto out=upload(std::vector<float>(rows,-778.f));
        auto batch=test_value(ZeBatch::create(*ze,1));
        if (name=="gdn_replay") test_ok(batch.add(name,kernel.kernel,{2,heads,1},{128,1,1},
            {x,bias,a,out,state,alpha,beta,log,step,pending,u(heads),u(keys)}));
        else if (name=="gdn_decode") test_ok(batch.add(name,kernel.kernel,{2,heads,1},{128,1,1},
            {x,bias,a,out,state,alpha,beta,step,log,store}));
        else test_ok(batch.add(name,kernel.kernel,{2,heads,1},{128,1,1},
            {x,bias,a,out,state,alpha,beta,step,u(heads),u(keys)}));
        test_ok(batch.prepare());
        test_ok(batch.run());
        outputs[run].assign(out.data<float>(),out.data<float>()+rows);
        states[run].resize(initial.size());
        test_ok(ze->copy(states[run].data(),state.mapped(),bytes));
      }
      test_require(!std::memcmp(outputs[0].data(),outputs[1].data(),rows*sizeof(float)),
          name+": other output across a 4 GiB boundary, bytes below it "+std::to_string(below));
      test_require(!std::memcmp(states[0].data(),states[1].data(),bytes),
          name+": other state across a 4 GiB boundary, bytes below it "+std::to_string(below));
    }
  }
}
