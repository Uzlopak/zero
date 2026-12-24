#include "core/test_support.hpp"
#include "qwen-image/scratch.hpp"

int main() {
  using namespace zero;
  auto context=test_value(ZeContext::create());
  qwen_image::Scratch scratch(*context);
  constexpr size_t mb=size_t(1)<<20;
  auto at=[](const ZeBuffer* b) { return static_cast<const char*>(b->mapped()); };
  ZeBuffer* large=test_value(scratch.take(8*mb));
  const char* start=at(large);
  const size_t reserved=scratch.reserved();
  test_require(large->size()==8*mb && reserved>=8*mb,"first range");
  test_ok(scratch.give(large));
  test_require(!scratch.give(large),"a range given back twice is rejected");
  // A freed range is split between smaller tensors.
  ZeBuffer* a=test_value(scratch.take(3*mb));
  ZeBuffer* b=test_value(scratch.take(3*mb));
  ZeBuffer* c=test_value(scratch.take(100));
  test_require(at(a)==start && at(b)==start+3*mb && at(c)==start+6*mb && scratch.reserved()==reserved,"split");
  // Neighbours merge in either order of return.
  test_ok(scratch.give(a));
  test_ok(scratch.give(c));
  test_ok(scratch.give(b));
  test_require(at(test_value(scratch.take(8*mb)))==start && scratch.reserved()==reserved,"merge");
  test_require(at(test_value(scratch.take(mb)))!=start && scratch.reserved()>reserved,"a second block");
  test_require(!scratch.take(0),"an empty range is rejected");
  // A dry run of the same calls gives the size of the one block that holds them all.
  qwen_image::Scratch plan(*context,qwen_image::Scratch::Mode::plan), planned(*context);
  auto calls=[](qwen_image::Scratch& s) {
    ZeBuffer* first=test_value(s.take(4*mb));
    ZeBuffer* second=test_value(s.take(2*mb));
    test_ok(s.give(first));
    test_value(s.take(5*mb));
    test_ok(s.give(second));
    test_value(s.take(mb));
  };
  calls(plan);
  test_require(plan.used()==11*mb && !plan.reserved(),"planned size");
  test_ok(planned.reserve(plan.used()));
  const size_t one=planned.reserved();
  test_ok(planned.reserve(size_t(5)<<30));
  test_require(planned.reserved()==one,"nothing reserved past the largest allocation");
  calls(planned);
  test_require(planned.reserved()==one && planned.used()==plan.used(),"one block is enough");
}
