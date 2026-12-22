// The studio on a small add: the shipped kernel, an equal copy and a copy launched over half the grid.
#include "core/test_support.hpp"
#include "studio/run.hpp"
#include "studio/stats.hpp"
#include <filesystem>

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
  const auto timed=test_value(run_studio_case(spec,{argv[1],work.string(),2}));
  for (const auto& r:timed) test_require(r.ms.size()==2,"one time a repeat for "+r.variant);
  test_require(studio_quantile({3,1,2},0.5)==2 && studio_quantile({},0.5)==0,"quantile");
  test_require(studio_speedups({4,9},{2,3})==std::vector<double>({2,3}),"speedups pair by round");
  auto unbuilt=spec;
  unbuilt.stages[0].variants["absent"]=unbuilt.stages[0].launch;
  test_require(!run_studio_case(unbuilt,{argv[1],work.string(),0}),"an unbuilt variant was skipped");
  const auto results=test_value(run_studio_case(spec,{argv[1],work.string(),0}));
  test_require(results.size()==3,"shipped and two variants");
  for (const auto& r:results) {
    test_require(r.ms.empty() && r.bytes==3*4096,"no timing was asked for");
    test_require(r.identical==(r.variant!="half"),"wrong verdict for "+r.variant);
  }
  return 0;
}
