#include "runner/prompt_graphs.hpp"
#include "core/test_support.hpp"

namespace {
using namespace zero;
struct Graph {
  uint32_t width;
  unsigned id;
  unsigned& live;
  Graph(uint32_t w,unsigned n,unsigned& count):width(w),id(n),live(count) { ++live; }
  ~Graph() { --live; }
};
}
int main() {
  using namespace zero;
  unsigned made=0,live=0;
  {
    PromptGraphs<Graph,3> graphs;
    const auto get=[&](uint32_t width) {
      return graphs.get(width,[&]() -> Result<std::unique_ptr<Graph>> {
        if (!width) return failure("recording failed",ErrorCode::level_zero);
        return std::make_unique<Graph>(width,++made,live);
      });
    };
    auto* a=test_value(get(4));
    auto* b=test_value(get(3));
    auto* c=test_value(get(2));
    test_require(test_value(get(4))==a && test_value(get(3))==b && test_value(get(2))==c && made==3,
                 "alternating widths should reuse the recorded graph");
    test_require(test_value(get(4))==a,"a cache hit must promote its graph");
    auto failed=get(0);
    test_require(!failed && failed.error().code==ErrorCode::level_zero && live==3,
                 "a recording error must propagate without evicting a working graph");
    test_require(test_value(get(7))->id==4 && live==3,"retained graphs must be bounded");
    test_require(test_value(get(2))==c && test_value(get(4))==a,"two recently used graphs survive eviction");
    test_require(test_value(get(3))->id==5 && live==3,"the least recently used graph must be recorded again");
    PromptGraphs<Graph,3> sibling;
    auto* other=test_value(sibling.get(4,[&]() -> Result<std::unique_ptr<Graph>> {
      return std::make_unique<Graph>(4,++made,live);
    }));
    test_require(other!=a && other->id==6,"graphs must stay local to their sequence");
  }
  test_require(live==0,"destroying the cache must release each graph");
}
