// The studio on a small add: the shipped kernel, an equal copy and a copy launched over half the grid.
#include "core/test_support.hpp"
#include "studio/run.hpp"
#include "studio/accuracy.hpp"
#include "studio/reference.hpp"
#include "studio/stats.hpp"
#include <bit>
#include <cstring>
#include <cmath>
#include <filesystem>
#include <limits>

int main(int argc, char** argv) {
  using namespace zero;
  namespace fs=std::filesystem;
  test_require(argc==3,"usage: ze_studio_run_test KERNEL_DIR WORK_DIR");
  const fs::path work=argv[2];
  std::error_code error;
  for (const char* name:{"same","half"}) {
    fs::create_directories(work/"add"/name,error);
    fs::copy_file(fs::path(argv[1])/"add.bin",work/"add"/name/"add.bin",fs::copy_options::overwrite_existing,error);
    test_require(!error,"cannot prepare the variants");
  }
  const auto spec=test_value(parse_studio_case(R"(name: small
buffers:
  a: {bytes: 4096, fill: noise}
  b: {bytes: 4096, fill: noise}
  c: {bytes: 4096}
stages:
  - kernel: add
    grid: [4, 1, 1]
    group: [256, 1, 1]
    args: [a, b, c]
    variants:
      half: {grid: [2, 1, 1], group: [256, 1, 1]}
outputs: [c]
)"));
  const auto timed=test_value(run_studio_case(spec,{argv[1],work.string(),false,2}));
  for (const auto& r:timed) test_require(r.ms.size()==2,"one time a repeat for "+r.variant);
  // The same on the plain list: outputs are still checked, and each time is one call's share of 5 calls.
  const auto plain=test_value(run_studio_case(spec,{argv[1],work.string(),false,2,5}));
  for (const auto& r:plain)
    test_require(r.passed==(r.variant!="half") && r.ms.size()==2 && r.ms[0]>0 && r.counters.empty(),
                 "a plain-list time a repeat for "+r.variant);
  // A kernel used by two stages reports under two names, so each stage is compared with its own shipped row.
  const auto twice=test_value(parse_studio_case(R"(name: twice
buffers:
  a: {bytes: 4096, fill: noise}
  b: {bytes: 4096, fill: noise}
  c: {bytes: 4096}
  d: {bytes: 4096}
stages:
  - kernel: add
    grid: [4, 1, 1]
    group: [256, 1, 1]
    args: [a, b, c]
  - kernel: add
    grid: [4, 1, 1]
    group: [256, 1, 1]
    args: [a, c, d]
    variants:
      half: {grid: [2, 1, 1], group: [256, 1, 1]}
outputs: [d]
)"));
  const auto rows=test_value(run_studio_case(twice,{argv[1],work.string(),false,0}));
  std::string names;
  for (const auto& r:rows) names+=r.kernel+"/"+r.variant+" ";
  test_require(names.starts_with("add/shipped add#2/shipped ") && names.find("add#2/half ")!=std::string::npos,names);
  // A sibling runs on the same data under its own name and launch: add over half the grid is wrong.
  auto family=spec;
  family.stages[0].variants.clear();
  family.stages[0].siblings["add"]={spec.stages[0].variants.at("half"),{}};
  const auto kin=test_value(run_studio_case(family,{argv[1],(work/"none").string(),false,0}));
  test_require(kin.size()==2 && kin[1].kernel=="add" && kin[1].variant=="add" && kin[0].passed && !kin[1].passed,"sibling");
  // Its own arguments: b + b into c differs from the stage's a + b even over the whole grid.
  family.stages[0].siblings["add"]={spec.stages[0].launch,{"b","b","c"}};
  test_require(!test_value(run_studio_case(family,{argv[1],(work/"none").string(),false,0}))[1].passed,"sibling arguments were ignored");
  test_require(studio_quantile({3,1,2},0.5)==2 && studio_quantile({},0.5)==0,"quantile");
  test_require(studio_speedups({4,9},{2,3})==std::vector<double>({2,3}),"speedups pair by round");
  const auto pack=[](std::initializer_list<float> v) {
    std::vector<char> out(v.size()*4);
    std::memcpy(out.data(),v.begin(),out.size());
    return out;
  };
  {
    const float one=1.f, up=std::nextafter(1.f,2.f), two_up=std::nextafter(up,2.f);
    const auto a=studio_accuracy(pack({up,one,two_up,-0.f}),pack({one,up,up,0.f}),pack({one,one,one,0.f}));
    test_require(a.max_ulp==2 && a.off==2 && a.closer==1 && a.farther==2,"accuracy counts");
  }
  test_require(studio_matches(pack({1.000001f,0.f}),pack({1.f,0.f}),1e-5f),"within tolerance");
  test_require(!studio_matches(pack({1.01f}),pack({1.f}),1e-5f),"outside tolerance");
  test_require(!studio_matches(pack({1e-9f}),pack({0.f}),1e-5f),"a zero must stay exactly zero");
  test_require(!studio_matches(pack({1.000001f}),pack({1.f}),0.f),"no tolerance means equal bits");
  test_require(studio_matches(pack({1.5e-6f}),pack({1e-6f}),1e-5f,2e-6f),"near zero the absolute allowance counts");
  test_require(!studio_matches(pack({1e-3f}),pack({1e-6f}),1e-5f,2e-6f),"but not beyond it");
  test_require(!studio_matches(pack({std::bit_cast<float>(uint32_t(6))}),pack({std::bit_cast<float>(uint32_t(5))}),1e-5f,2e-6f),
               "an index in a float buffer stays exact");
  test_require(studio_matches(pack({std::bit_cast<float>(uint32_t(3000001))}),pack({std::bit_cast<float>(uint32_t(3000000))}),1e-5f,2e-6f),
               "a denormal's rounding is within the allowance");
  test_require(!studio_matches(pack({std::bit_cast<float>(uint32_t(60001))}),pack({std::bit_cast<float>(uint32_t(60000))}),3e-5f,3e-5f),
               "a small pattern may be a token id");
  test_require(studio_matches(pack({std::bit_cast<float>(uint32_t(60001))}),pack({std::bit_cast<float>(uint32_t(60000))}),3e-5f,3e-5f,"f32"),
               "as: f32 says it is not one");
  test_require(studio_error(pack({101.f}),pack({100.f}),"f32")==studio_error(pack({101.f}),pack({100.f})),"f32 elements are four bytes");
  test_require(studio_matches(pack({0.f}),pack({1e-7f}),1e-5f,2e-6f),"a flushed tiny value too");
  {
    const auto halves=[&](uint16_t low, uint16_t high) { return pack({std::bit_cast<float>(uint32_t(low)|uint32_t(high)<<16)}); };
    test_require(studio_matches(halves(0x3c01,0x3c00),halves(0x3c00,0x3c00),2e-3f,0.f,"fp16"),"fp16: one ulp in the low half");
    test_require(!studio_matches(halves(0x4000,0x3c00),halves(0x3c00,0x3c00),2e-3f,0.f,"fp16"),
                 "fp16: a wrong low half is not hidden by the high half");
    test_require(!studio_matches(halves(0x3c00,0x3c01),halves(0x3c00,0),2e-3f,1.f,"fp16"),"fp16: a zero stays zero");
    test_require(studio_matches(halves(101,200),halves(100,200),0.f,1.f,"i16"),"integers within the allowance");
    test_require(!studio_matches(halves(102,200),halves(100,200),0.f,1.f,"i16"),"integers beyond it");
  }
  test_require(studio_error(pack({1.f,2.f}),pack({1.f,2.f}))==0,"equal bits have no error");
  test_require(studio_error(pack({101.f,0.5f}),pack({100.f,0.25f}))==0.25,"relative above one, absolute below");
  const float nan=std::numeric_limits<float>::quiet_NaN();
  test_require(std::isinf(studio_error(pack({nan}),pack({1.f}))),"a NaN that differs is no small error");
  const auto halves=[&](uint16_t low, uint16_t high) { return pack({std::bit_cast<float>(uint32_t(low)|uint32_t(high)<<16)}); };
  test_require(studio_error(halves(0x4000,0x3c00),halves(0x3c00,0x3c00),"fp16")==1,"fp16: each half is a number");
  test_require(studio_error(halves(0x3f80,0x4000),halves(0x3f80,0x3f80),"bf16")==1,"bf16 halves");
  test_require(studio_error(halves(3,0xffff),halves(3,0xfffe),"i16")==0.5,"signed 16-bit integers");
  test_require(studio_error(halves(0x0302,0x0000),halves(0x0202,0x0000),"i8")==0.5,"signed bytes");
  // A kernel that writes its own input starts from the same data in every variant: c += b.
  auto inplace=spec;
  inplace.stages[0].args={"a","b","a"};
  inplace.stages[0].variants.clear();
  inplace.outputs={"a"};
  for (const auto& r:test_value(run_studio_case(inplace,{argv[1],work.string(),false,2})))
    test_require(r.passed,"an input was not restored for "+r.variant);
  auto unbuilt=spec;
  unbuilt.stages[0].variants["absent"]=unbuilt.stages[0].launch;
  test_require(!run_studio_case(unbuilt,{argv[1],work.string(),false,0}),"an unbuilt variant was skipped");
  const auto results=test_value(run_studio_case(spec,{argv[1],work.string(),false,0}));
  test_require(results.size()==3,"shipped and two variants");
  for (const auto& r:results) {
    test_require(r.ms.empty() && r.bytes==3*4096,"no timing was asked for");
    test_require(r.exact==r.passed && (r.error==0)==r.passed && r.same_as_shipped==r.passed,"marks of "+r.variant);
    test_require(r.passed==(r.variant!="half"),"wrong verdict for "+r.variant);
  }
  return 0;
}
