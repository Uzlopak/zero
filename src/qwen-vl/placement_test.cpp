#include "qwen-vl/placement.hpp"
#include "core/test_support.hpp"

int main() {
  using namespace zero;
  using namespace zero::vl;
  const ResizeShape tiny{2,1,128,64,6,3};
  test_require(test_value(select_resize(tiny)) == ResizePlacement::cpu, "first tiny resize uses CPU");
  test_require(test_value(select_resize(tiny,tiny)) == ResizePlacement::replay, "exact recorded shape replays");
  auto mismatch=tiny;
  mismatch.source_width=3;
  mismatch.stride=9;
  test_require(test_value(select_resize(tiny,mismatch)) == ResizePlacement::cpu, "source mismatch cannot replay");
  mismatch=tiny; mismatch.stride=8;
  test_require(test_value(select_resize(tiny,mismatch)) == ResizePlacement::cpu, "stride mismatch cannot replay");
  mismatch=tiny; mismatch.channels=4; mismatch.stride=8;
  test_require(test_value(select_resize(tiny,mismatch)) == ResizePlacement::cpu, "pixel format mismatch cannot replay");
  mismatch=tiny; ++mismatch.target_height;
  test_require(test_value(select_resize(tiny,mismatch)) == ResizePlacement::cpu, "output mismatch cannot replay");
  const ResizeShape below{360,360,352,352,1080,3};
  const ResizeShape boundary{400,400,384,384,1200,3};
  test_require(test_value(select_resize(below)) == ResizePlacement::cpu, "below crossover starts on CPU");
  test_require(test_value(select_resize(boundary)) == ResizePlacement::record, "crossover records GPU work");
  const ResizeShape medium{296,296,288,288,888,3};
  test_require(test_value(select_resize(medium)) == ResizePlacement::cpu, "first medium image avoids setup");
  test_require(test_value(select_resize(medium,{},medium)) == ResizePlacement::record, "promote repeated resize");
  test_require(test_value(select_resize(medium,{},below)) == ResizePlacement::cpu, "no promotion on mismatch");
  test_require(test_value(select_resize(tiny,{},tiny)) == ResizePlacement::cpu, "tiny images stay on CPU");
  const ResizeShape identity{128,128,128,128,384,3};
  test_require(test_value(select_resize(identity)) == ResizePlacement::direct, "packed identity bypasses resize");
  auto alpha=identity; alpha.channels=4; alpha.stride=512;
  test_require(test_value(select_resize(alpha)) == ResizePlacement::cpu, "identity RGBA requires conversion");
  auto invalid=tiny; invalid.stride=5;
  test_require(!select_resize(invalid), "reject short source stride");
  invalid=tiny; invalid.target_width=0;
  test_require(!select_resize(invalid), "reject zero output dimension");
  test_require(!select_resize({1,32000000,65536,1,3,3}),
               "bound the horizontal intermediate before allocating it");
}
