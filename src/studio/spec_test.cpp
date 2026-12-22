#include "core/test_support.hpp"
#include "studio/spec.hpp"

int main() {
  using namespace zero;
  const std::string good=R"(name: t
buffers:
  a: {bytes: 64, fill: noise}
  c: {bytes: 64}
stages:
  - kernel: add
    grid: [2, 1, 1]
    group: [8, 1, 1]
    args: [a, a, c, 7]
    variants:
      wide: {grid: [1, 1, 1], group: [16, 1, 1]}
outputs: [c]
)";
  const auto parsed=test_value(parse_studio_case(good));
  test_require(parsed.name=="t" && parsed.buffers.size()==2 && parsed.stages.size()==1,"case shape");
  test_require(parsed.buffers[0].noise && !parsed.buffers[1].noise,"fills");
  const auto& stage=parsed.stages[0];
  test_require(stage.launch.grid[0]==2 && stage.variants.at("wide").group[0]==16 && stage.args.size()==4,"stage");
  const auto rejects=[&](std::string_view from, std::string_view to) {
    std::string bad=good;
    bad.replace(bad.find(from),from.size(),to);
    test_require(!parse_studio_case(bad),std::string("accepted ")+std::string(to));
  };
  rejects("bytes: 64, fill: noise","bytes: x");
  rejects("fill: noise","fill: other");
  rejects("args: [a, a, c, 7]","args: [a, missing]");
  rejects("outputs: [c]","outputs: [d]");
  rejects("grid: [2, 1, 1]","grid: [2, 1]");
  rejects("name: t","nom: t");
  rejects("outputs: [c]","outputs: [c]\nreference: nothing");
  rejects("outputs: [c]","outputs: [c]\nreference: add");  // needs elements
  test_require(!parse_studio_case("["),"accepted broken YAML");
  return 0;
}
