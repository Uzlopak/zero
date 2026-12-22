#include "runner/write_through.hpp"
#include "core/test_support.hpp"

using namespace zero;
namespace {
std::vector<uint32_t> tokens(size_t count, uint32_t seed=0) {
  std::vector<uint32_t> out(count);
  for (size_t i=0;i<count;++i) out[i]=uint32_t(i)+seed;
  return out;
}
std::shared_ptr<const Checkpoint> at(size_t count, uint32_t seed=0) {
  auto entry=std::make_shared<Checkpoint>();
  entry->tokens=tokens(count,seed);
  return entry;
}
}

int main() {
  WriteThrough writes;
  const auto longest=at(500), shorter=at(300), foreign=at(900,7);
  const std::shared_ptr<const Checkpoint> entries[]{shorter,foreign,longest};
  auto choice=writes.choose(entries,tokens(600));
  test_require(choice.entry==longest && choice.replaces.empty(),"the longest that begins the sequence");
  test_require(!writes.choose(entries,tokens(100,3)).entry,"nothing of another conversation");
  writes.wrote(choice.entry->tokens);

  const auto due=[&](size_t n) {
    const std::shared_ptr<const Checkpoint> one[]{at(n)};
    return writes.choose(one,tokens(n+10));
  };
  test_require(!due(500).entry && !due(500+WriteThrough::every-1).entry,"not until it has grown enough");
  auto second=due(500+WriteThrough::every);
  test_require(second.entry && second.replaces.empty(),"the previous write is kept");
  writes.wrote(second.entry->tokens);
  auto third=due(500+2*WriteThrough::every);
  test_require(third.entry && third.replaces==tokens(500),"the one before it goes");
  writes.wrote(third.entry->tokens);
  const std::shared_ptr<const Checkpoint> other[]{at(200,9)};
  choice=writes.choose(other,tokens(200,9));
  test_require(choice.entry && choice.replaces.empty(),"another conversation is written at once and replaces nothing");
}
