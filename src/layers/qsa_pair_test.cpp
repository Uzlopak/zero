#include "layers/attn.hpp"
#include "reference/kv_nvfp4.hpp"
#include "reference/qsa.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <bit>
#include <cstring>
#include <random>
#include <span>

using namespace zero;
namespace {
void check(ZeContext& ze, Qwen4ZeKernel& scalar, Qwen4ZeKernel& pair, Qwen4ZeKernel& select,
           uint32_t m, uint32_t first, uint32_t stride, uint32_t budget, unsigned mode,uint32_t tile) {
  std::mt19937 rng(31);
  const auto code=[&]() { return uint8_t((rng()&128u)|((5u+rng()%4u)<<3)|(rng()%8u)); };
  const auto full=[&]() {
    uint8_t value=uint8_t(rng());
    return uint8_t((value&127u)==127u ? value-1 : value);
  };
  std::vector<uint8_t> keys(size_t(stride)*128);
  for (auto& x:keys) x=mode==1 ? 0 : mode==3 ? uint8_t(rng()%256) : mode==4 ? full() : code();
  std::vector<float> query(size_t(m)*512);
  for (auto& x:query) x=mode==1 ? -0.f : qwen4_e4m3(mode==3 ? uint8_t(rng()%256) : mode==4 ? full() : code());
  const auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(ze,bytes,ZeMemory::device)); };
  auto k=device(keys.size()), q=device(query.size()*4);
  test_ok(ze.copy(k.mapped(),keys.data(),keys.size()));
  test_ok(ze.copy(q.mapped(),query.data(),query.size()*4));
  auto steps=test_value(ZeBuffer::create(ze,size_t(m)*16));
  for (uint32_t t=0;t<m;++t) {
    // Include nonmonotone pairs as well as ordinary consecutive prompt rows.
    steps.data<uint32_t>()[t*4]=mode==2 && (t&1) ? 0 : first+t;
  }
  const uint32_t row=qwen4_qsa_row(budget);
  const size_t bytes=size_t(m)*stride*4, cell_bytes=size_t(m)*row*4;
  auto a=device(bytes), b=device(bytes), ca=device(cell_bytes), cb=device(cell_bytes);
  std::vector<uint32_t> initial(size_t(m)*stride,0xdeadbeef);
  test_ok(ze.copy(a.mapped(),initial.data(),bytes));
  test_ok(ze.copy(b.mapped(),initial.data(),bytes));
  std::vector<uint32_t> cell_initial(size_t(m)*row,0xdeadbeef);
  test_ok(ze.copy(ca.mapped(),cell_initial.data(),cell_bytes));
  test_ok(ze.copy(cb.mapped(),cell_initial.data(),cell_bytes));
  const auto u=ZeArg::u32;
  auto batch=test_value(ZeBatch::create(ze,4));
  test_ok(batch.add("scalar",scalar.kernel,{qwen4_qsa_groups(stride),1,m},{128,1,1},
      {q,k,a,steps,u(budget),u(stride)}));
  test_ok(batch.add("pair",pair.kernel,{8,1,(m+tile-1)/tile},{128,1,1},
      {q,k,b,steps,u(budget),u(stride),u(m)}));
  for (unsigned i=0;i<2;++i)
    test_ok(batch.add("select",select.kernel,{m,1,1},{128,1,1},
        {i?b:a,i?cb:ca,steps,u(budget),u(stride),u(row)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  std::vector<uint32_t> got(initial.size()), want(initial.size());
  test_ok(ze.copy(want.data(),a.mapped(),bytes));
  test_ok(ze.copy(got.data(),b.mapped(),bytes));
  const auto mismatch=std::mismatch(got.begin(),got.end(),want.begin());
  test_require(mismatch.first==got.end(),"all score bits and untouched padding: m="+std::to_string(m)+
      " mode="+std::to_string(mode)+" first="+std::to_string(first)+
      " word="+std::to_string(size_t(mismatch.first-got.begin()))+
      (mismatch.first==got.end()?"":" got="+std::to_string(*mismatch.first)+" want="+std::to_string(*mismatch.second)));
  std::vector<uint32_t> ac(cell_initial.size()), bc(cell_initial.size());
  test_ok(ze.copy(ac.data(),ca.mapped(),cell_bytes));
  test_ok(ze.copy(bc.data(),cb.mapped(),cell_bytes));
  test_require(ac==bc,"all selected cells and padding");
  const Qwen4QsaShape shape{4,128,4,budget,64,1e7f,1e-6f};
  for (uint32_t t=0;t<m;++t) {
    const uint32_t p=steps.data<uint32_t>()[t*4], visible=(p+1)/4;
    std::vector<float> scores(visible);
    std::ranges::transform(std::span(got).subspan(size_t(t)*stride,visible),scores.begin(),
        [](uint32_t word){return std::bit_cast<float>(word);});
    const auto expected=test_value(qwen4_qsa_cells(scores,p,shape));
    const auto* cells=bc.data()+size_t(t)*row;
    test_require(cells[0]==expected.size() && std::equal(expected.begin(),expected.end(),cells+1),
        "CPU selection oracle");
  }
}
}
int main(int argc, char** argv) {
  test_require(argc>=2 && argc<=4,"usage: qsa_pair_test KERNEL_DIR [KERNEL [quad|octa]]");
  const bool quad=argc==4 && std::string_view(argv[3])=="quad";
  const bool octa=argc==4 && std::string_view(argv[3])=="octa";
  test_require(argc!=4 || quad || octa,"expected quad or octa");
  const uint32_t tile=octa?8:quad?4:2;
  auto ze=test_value(ZeContext::create());
  auto scalar=test_value(Qwen4ZeKernel::load(*ze,argv[1],"qsa_score_e4m3"));
  auto select=test_value(Qwen4ZeKernel::load(*ze,argv[1],"qsa_select"));
  auto pair=test_value(Qwen4ZeKernel::load(*ze,argv[1],argc>=3 ? argv[2] : "qsa_score_e4m3_pair"));
  const auto& info=pair.kernel.info();
  test_require((info.registers==128 || ((quad || octa) && info.registers==256)) && info.spill_bytes==0 && info.private_bytes==0 &&
      info.required_subgroup_size==8,"SIMD8, supported GRFs, no scratch");
  for (unsigned mode=0;mode<5;++mode) {
    for (uint32_t m:{1u,2u,3u,4u,5u,6u,7u,8u,31u,32u}) {
      check(*ze,scalar,pair,select,m,15,64,4,mode,tile);
      check(*ze,scalar,pair,select,m,2046,1024,512,mode,tile);
    }
    check(*ze,scalar,pair,select,3,262141,65536,512,mode,tile);
    check(*ze,scalar,pair,select,3,16382,8192,512,mode,tile);
    check(*ze,scalar,pair,select,129,2050,1024,512,mode,tile);
  }
}
