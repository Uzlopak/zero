#include "staging_copy.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <vector>

int main() {
  using namespace zero;
  test_require(!StagingCopy::create(0) && !StagingCopy::create(9),"invalid staging worker count accepted");
  constexpr size_t large=17*1024*1024+37;
  std::vector<uint8_t> source(large),destination(large+64,0xa5);
  for (size_t i=0;i<source.size();++i) source[i]=uint8_t(i*73+i/7);
  for (uint32_t threads : {1u,4u,8u}) {
    auto pool=test_value(StagingCopy::create(threads));
    for (size_t size : {size_t(19),large,size_t(4*1024*1024+3)}) {
      std::fill(destination.begin(),destination.end(),0xa5);
      test_ok(pool->start(std::span(destination).first(size),std::span(source).first(size)));
      pool->wait();
      test_require(std::ranges::equal(std::span(source).first(size),std::span(destination).first(size)),"parallel staging copy changed bytes");
      test_require(std::ranges::all_of(std::span(destination).subspan(size),[](auto v){return v==0xa5;}),"parallel copy overran destination");
    }
    test_require(!pool->start(std::span(destination).first(3),std::span(source).first(4)),"copy accepted mismatched spans");
    test_require(!pool->start(std::span(source).subspan(1,99),std::span(source).first(99)),"copy accepted overlapping spans");
    // Destruction must retire a pending copy before the borrowed spans expire.
    test_ok(pool->start(std::span(destination).first(large),source));
    pool.reset();
    test_require(std::equal(source.begin(),source.end(),destination.begin()),"copy owner did not join workers");
  }
}
