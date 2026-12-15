// Session semantics adapted from completion/cache/context/speculative tests.
#include "serve/generate.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <iostream>

using namespace zero;
using namespace zero::serve;
namespace {
struct Counter : ServeModel {
  std::vector<uint32_t> state;
  uint32_t width=0;
  size_t resets=0;
  Status configure(const SamplingParams&) override{return {};}
  Status feed(std::span<const uint32_t> input,size_t) override{state.insert(state.end(),input.begin(),input.end());return {};}
  Result<int32_t> select(std::span<const uint32_t> input) override {
    if(input.empty())return failure("selection requires input");
    ZERO_CHECK(feed(input,0));return int32_t(input.back()+1);
  }
  Status rewind(uint32_t position) override {
    if(position>state.size())return failure("cannot rewind forward");
    if(!position)++resets;
    state.resize(position);return {};
  }
  uint32_t draft_width() const override{return width;}
  Result<std::vector<uint32_t>> draft(uint32_t pending) override {
    if(!width)return failure("this fixture has no drafter");
    state.push_back(pending);std::vector<uint32_t> selected;
    for(uint32_t i=1;i<=width+1;++i)selected.push_back(pending+i);
    state.insert(state.end(),selected.begin(),selected.end()-1);return selected;
  }
};
void capped_fallback() {
  for(uint32_t width:{0u,3u}) {
    Counter model;model.width=width;ServeModel& base=model;
    const auto known=test_value(base.draft(5,0));
    test_require(known==std::vector<uint32_t>{6}&&model.state==std::vector<uint32_t>{5},"zero drafts always use one scalar selection, even without a drafter");
    if(width) {
      const auto prior=model.state;
      test_require(!base.draft(6,2)&&model.state==prior,"an unsupported partial cap does not consume input");
      test_require(test_value(base.draft(6,width)).size()==width+1,"the full ceiling keeps the ordinary drafter");
    }
  }
}
struct Cached final : Counter {
  std::optional<size_t> file_count,checkpoint_count;
  std::vector<std::vector<uint32_t>> snapshots;
  size_t loads=0;
  bool file_error=false;
  Result<size_t> load_state(const std::string&,std::span<const uint32_t> prompt) override {
    ++loads;if(file_error)return failure("corrupt cache",ErrorCode::validation);
    const size_t count=file_count.value_or(0);if(count)state.assign(prompt.begin(),prompt.begin()+std::ptrdiff_t(std::min(count,prompt.size())));
    return count;
  }
  Result<size_t> restore_checkpoint(std::span<const uint32_t> prompt,size_t beyond) override {
    if(checkpoint_count){if(*checkpoint_count)state.assign(prompt.begin(),prompt.begin()+std::ptrdiff_t(std::min(*checkpoint_count,prompt.size())));return *checkpoint_count;}
    size_t best=0;
    for(const auto& item:snapshots)if(item.size()>beyond&&item.size()<prompt.size()&&item.size()>best&&
        std::equal(item.begin(),item.end(),prompt.begin()))best=item.size();
    if(best)state.assign(prompt.begin(),prompt.begin()+std::ptrdiff_t(best));
    return best;
  }
};
void budgets() {
  for(uint32_t context:{8u,16u})for(uint32_t width:{0u,1u,3u,7u})for(uint32_t prompt_size:{1u,3u,context-1})
    for(uint32_t limit:{0u,1u,2u,20u}) {
      Counter model;model.width=width;Session session(model,context,[](int32_t t){return t==9999;});
      const std::vector<uint32_t> prompt(prompt_size,1);SamplingParams params;params.max_tokens=limit;
      std::vector<int32_t> output;const auto result=test_value(session.run(prompt,params,[&](int32_t t)->Result<bool>{output.push_back(t);return true;}));
      const uint32_t expected=std::min(context-prompt_size,limit?limit:context);
      test_require(result.finish==Finish::length&&result.completion_tokens==expected&&output.size()==expected,
          "scalar/draft output must respect both request and context token budgets");
      for(size_t i=0;i<output.size();++i)test_require(output[i]==int32_t(i+2),"scalar and draft token sequence differs");
      test_require(model.state.size()<=context,"draft execution exceeded physical context");
    }
}
void cache() {
  const std::vector<uint32_t> a{1,2,3,4},b{7,8,9,10};SamplingParams params;params.max_tokens=1;
  const TokenSink collect=[](int32_t token)->Result<bool>{test_require(token>=0,"invalid selection after restore");return true;};
  Cached model;model.file_count=2;model.snapshots={{1,2}};
  Session session(model,16,[](int32_t t){return t==9999;},{"memory",false});
  const auto initial=test_value(session.run(a,params,collect));
  test_require(initial.start==Start::file&&initial.cached_tokens==2&&model.state==a,"normal file-cache continuation");
  test_require(test_value(session.run(b,params,collect)).cached_tokens==0&&model.state==b,"unrelated dialogue resets state");
  const auto restored=test_value(session.run(a,params,collect));
  test_require(restored.start==Start::snapshot&&restored.cached_tokens==2&&model.state==a&&model.loads==1,
      "checkpoint restores an earlier dialogue without rereading the file");
  for(bool file:{true,false})for(const size_t count:{a.size(),a.size()+1,SIZE_MAX}) {
    Cached broken;if(file)broken.file_count=count;else broken.checkpoint_count=count;
    Session invalid(broken,16,[](int32_t t){return t==9999;},file?PromptCache{"memory",false}:PromptCache{});
    size_t emitted=0;
    const auto rejected=invalid.run(a,params,[&](int32_t)->Result<bool>{++emitted;return false;});
    test_require(!rejected&&rejected.error().code==ErrorCode::internal&&emitted==0,
        "restore must return a proper prefix, never the entire prompt or an out-of-range length");
    broken.file_count=0;broken.checkpoint_count=0;
    const auto recovered=test_value(invalid.run(a,params,collect));
    test_require(!recovered.cached_tokens&&broken.state==a&&broken.resets>0,"bad restore is recoverable without stale state");
  }
  for(const size_t count:{size_t(1),size_t(2)}) {
    Cached broken;broken.file_count=2;broken.checkpoint_count=count;
    Session invalid(broken,16,[](int32_t t){return t==9999;},{"memory",false});
    size_t emitted=0;
    const auto rejected=invalid.run(a,params,[&](int32_t)->Result<bool>{++emitted;return false;});
    test_require(!rejected&&rejected.error().code==ErrorCode::internal&&emitted==0,
        "checkpoint must advance strictly beyond the usable prefix");
    broken.checkpoint_count=0;
    test_require(!test_value(invalid.run(a,params,collect)).cached_tokens&&broken.state==a&&broken.resets>0,
        "non-advancing checkpoint recovery resets stale state");
  }
  Cached corrupt;corrupt.file_error=true;Session invalid(corrupt,16,[](int32_t t){return t==9999;},{"bad-file",false});
  test_require(!invalid.run(a,params,collect),"cache read failure propagates");corrupt.file_error=false;
  test_value(invalid.run(a,params,collect));test_require(corrupt.state==a&&corrupt.loads==1,"failed cache is not retried on every request");
}
}
int main(){capped_fallback();cache();budgets();std::cout<<"96 scalar/draft budget combinations, cache switching and restore recovery passed\n";}
