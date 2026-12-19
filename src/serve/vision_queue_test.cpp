#include "core/test_support.hpp"
#include "model/projection_batch.hpp"
#include "serve/sequences.hpp"
#include <array>

namespace {
using namespace zero;
using namespace zero::serve;
constexpr VisionTokens markers{90,91,92};
constexpr std::array<int32_t,3> input{90,91,92};

struct Encoder final:Projector {
  Encoder():Projector(markers,91,1,16) {}
  ProjectionCache cache{5};  // One compressed byte and one FP32 row.
  size_t encoded=0;
  float arena=0;
  Result<VisionPrompt> prepare(std::span<const int32_t> tokens,std::span<const ImageBytes> images,bool encode) override {
    auto decode=[](size_t)->Result<VisionGrid>{return VisionGrid{1,1};};
    auto project=[&](size_t i)->Result<std::span<const float>> {
      ++encoded;
      arena=images[i].front();
      return std::span(&arena,1);
    };
    return project_images(cache,tokens,markers,images,16,1,encode,decode,project);
  }
};
struct Model final:ServeModel {
  const float* original=nullptr;
  std::weak_ptr<const VisionPrompt> queued;
  size_t uploads=0;
  Status configure(const SamplingParams&) override {return {};}
  Status rewind(uint32_t) override {return {};}
  Status set_vision(const VisionPrompt& plan) override {
    test_require(!queued.expired() && plan.embeddings.data()==original && plan.embeddings.front()==7,
                 "upload uses the original rows after eviction");
    ++uploads;
    return {};
  }
  Status feed(std::span<const uint32_t>,size_t) override {return {};}
  Result<int32_t> select(std::span<const uint32_t>) override {
    test_require(queued.expired(),"no host rows pinned after synchronous upload");
    return 17;
  }
};

void queued_request(bool cancel) {
  Encoder encoder;
  Model model;
  SequenceSlots slots(model,{},16,[](int32_t){return false;},{},{});
  auto busy=slots.control(0);
  auto prepared=test_value(encoder.prepare_lease(input,{{7}}));
  auto& plan=prepared.prompt;
  model.queued=plan;
  model.original=plan->embeddings.data();
  const std::vector<uint32_t> prompt(plan->tokens.begin(),plan->tokens.end());
  auto admitted=test_value(slots.acquire_while(prompt,"image",[&](size_t n) {
    test_require(n==1 && encoder.retained_bytes()==prepared.retained_bytes,"one queued charge");
    { auto other=test_value(encoder.prepare_lease(input,{{8}}));
      test_require(encoder.retained_bytes()==prepared.retained_bytes+other.retained_bytes,
                   "the displaced request is still charged"); }
    test_require(encoder.cache.get({7}).rows.empty() && encoder.encoded==2,"second request evicted first");
    busy.reset();
  },&plan->identity,[&]{return !cancel;}));
  if (cancel) {
    plan.reset();
    test_require(!admitted && !model.uploads && !encoder.retained_bytes(),"cancel releases queued rows and key");
    return;
  }
  test_require(admitted.has_value(),"queued image admitted");
  SamplingParams params;
  params.max_tokens=1;
  auto& session=admitted->session();
  test_value(session.run(prompt,params,[](int32_t)->Result<bool>{return true;},{},{},{},std::move(plan)));
  test_require(model.uploads==1 && encoder.retained_bytes() && encoder.retained_bytes()<prepared.retained_bytes,
               "slot retains just the image key");
  const uint32_t longer[]={90,91,92,17};
  auto same=test_value(encoder.prepare_lease(input,{{7}}));
  Encoder replaced;
  auto other=test_value(replaced.prepare_lease(input,{{7}}));
  test_require(session.prefix_match(longer,&same.prompt->identity)==3 &&
               !session.prefix_match(longer,&other.prompt->identity) && !session.prefix_match(longer),
               "only this projector and the same ordered bytes can extend a live slot");
  same.prompt.reset();
  test_value(session.erase_slot());
  test_require(!encoder.retained_bytes(),"erase releases the last compressed key");
}
}
int main() {queued_request(true);queued_request(false);}
