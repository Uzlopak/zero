#include "serve/model_trace.hpp"
#include <algorithm>
#include <filesystem>
#include <format>

namespace zero::serve {
class TracedModel final:public ServeModel {
 public:
  TracedModel(std::unique_ptr<ServeModel> model,ModelTrace& trace,uint32_t slot):model_(std::move(model)),trace_(trace),slot_(slot) {}
  [[nodiscard]] Status configure(const SamplingParams& p) override {prompt_=true;return model_->configure(p);}
  [[nodiscard]] Status constrain(const ByteGrammar* p) override {return model_->constrain(p);}
  [[nodiscard]] Status feed(std::span<const uint32_t> p,size_t following) override {
    return run(ModelTrace::Phase::prefill,label(),p.size(),{model_.get()},[&]{return model_->feed(p,following);});
  }
  [[nodiscard]] Result<bool> feed_pair(ServeModel& peer,std::span<const uint32_t> a,
                                       std::span<const uint32_t> b) override {
    auto* other=dynamic_cast<TracedModel*>(&peer);
    if (!other || &other->trace_!=&trace_) return false;
    return run(ModelTrace::Phase::prefill,"paired "+label()+"+"+other->label(),a.size()+b.size(),
               {model_.get(),other->model_.get()},[&]{return model_->feed_pair(*other->model_,a,b);});
  }
  [[nodiscard]] Result<size_t> feed_piece(std::span<const uint32_t> p,size_t following,
                                          size_t limit=SIZE_MAX) override {
    return run(ModelTrace::Phase::prefill,label(),p.size(),{model_.get()},
               [&]{return model_->feed_piece(p,following,limit);});
  }
  [[nodiscard]] Result<int32_t> select(std::span<const uint32_t> p) override {
    auto result=run(prompt_?ModelTrace::Phase::prefill:ModelTrace::Phase::decode,label(),p.size(),{model_.get()},[&]{return model_->select(p);});
    if(result)prompt_=false;
    return result;
  }
  [[nodiscard]] Result<std::vector<uint32_t>> draft(uint32_t token) override {return draft(token,UINT32_MAX);}
  [[nodiscard]] Result<std::vector<uint32_t>> draft(uint32_t token,uint32_t maximum) override {
    return run(ModelTrace::Phase::decode,label(),1,{model_.get()},[&]{return maximum==UINT32_MAX?model_->draft(token):model_->draft(token,maximum);});
  }
  const void* batch_group() const override {return model_->batch_group();}
  [[nodiscard]] Result<DecodeBatch> batch(std::span<const ModelStep> steps) override {
    std::vector<ModelStep> unwrapped;std::vector<TracedModel*> peers;std::vector<ServeModel*> models;
    std::string context="joint slots ";size_t prompts=0;
    for(const auto& step:steps) {
      auto* peer=dynamic_cast<TracedModel*>(step.model);
      if(!peer||&peer->trace_!=&trace_)return failure("incompatible traced model");
      if(!peers.empty())context+='+';
      context+=std::to_string(peer->slot_);prompts+=peer->prompt_;
      peers.push_back(peer);models.push_back(peer->model_.get());
      unwrapped.push_back({peer->model_.get(),step.token,step.maximum,step.drafts});
    }
    if(peers.empty())return failure("empty traced batch");
    context+="; caps";for(const auto& s:steps)context+=' '+std::to_string(s.drafts?s.maximum:0u);
    const auto phase=!prompts?ModelTrace::Phase::decode:prompts==peers.size()?ModelTrace::Phase::prefill:ModelTrace::Phase::mixed;
    auto result=run(phase,std::move(context),steps.size(),models,[&]{return model_->batch(unwrapped);});
    if(result)for(auto* peer:peers)peer->prompt_=false;
    return result;
  }
  [[nodiscard]] Status rewind(uint32_t p) override {return model_->rewind(p);}
  size_t prefill_chunk() const override {return model_->prefill_chunk();}
  size_t prefill_piece(size_t count) const override {return model_->prefill_piece(count);}
  uint32_t draft_width() const override {return model_->draft_width();}
  Speculation speculation() const override {return model_->speculation();}
  [[nodiscard]] Status checkpoint(bool end) override {return model_->checkpoint(end);}
  [[nodiscard]] Status write_through() override {return model_->write_through();}
  [[nodiscard]] Status checkpoint_at(bool end,CheckpointRetention policy) override {return model_->checkpoint_at(end,policy);}
  [[nodiscard]] Result<size_t> restore_checkpoint(std::span<const uint32_t> p,size_t n) override {return model_->restore_checkpoint(p,n);}
  CheckpointUse checkpoint_use() const override {return model_->checkpoint_use();}
  [[nodiscard]] Result<size_t> load_state(const std::string& path,std::span<const uint32_t> p) override {return model_->load_state(path,p);}
  [[nodiscard]] Status save_state(const std::string& path) override {return model_->save_state(path);}
 private:
  std::unique_ptr<ServeModel> model_;ModelTrace& trace_;uint32_t slot_;bool prompt_=true;
  std::string label() const {return "slot "+std::to_string(slot_);}
  template<class F> auto run(ModelTrace::Phase phase,std::string context,size_t inputs,std::span<ServeModel* const> peers,F&& call)->decltype(call()) {
    auto& trace=trace_.recorder(phase);const auto before=trace.kernel_ms();
    DispatchTrace::Scope scope(trace,context);
    for(auto* model:peers)model->enable_profile(true);
    const auto start=std::chrono::steady_clock::now();auto result=call();const auto end=std::chrono::steady_clock::now();
    for(auto* model:peers)model->enable_profile(false);
    if constexpr(std::is_same_v<decltype(result),Result<bool>>) if (result && !*result) return result;
    size_t selected=0;
    if(result) {
      if constexpr(std::is_same_v<decltype(result),Result<size_t>>)inputs=*result;
      else if constexpr(std::is_same_v<decltype(result),Result<int32_t>>)selected=1;
      else if constexpr(std::is_same_v<decltype(result),Result<std::vector<uint32_t>>>)selected=result->size();
      else if constexpr(std::is_same_v<decltype(result),Result<DecodeBatch>>)
        for(const auto& tokens:result->tokens)selected+=tokens.size();
    }
    trace_.steps_.push_back({phase,std::move(context),std::chrono::duration<double,std::milli>(start-trace_.epoch_).count(),
        std::chrono::duration<double,std::milli>(end-start).count(),trace.kernel_ms()-before,inputs,selected,bool(result)});
    return result;
  }
  template<class F> auto run(ModelTrace::Phase phase,std::string context,size_t inputs,std::initializer_list<ServeModel*> peers,F&& call)->decltype(call()) {
    return run(phase,std::move(context),inputs,std::span<ServeModel* const>(peers.begin(),peers.size()),std::forward<F>(call));
  }
};
Result<std::unique_ptr<ServeModel>> trace_model(std::unique_ptr<ServeModel> model,ModelTrace& trace,uint32_t slot) {
  if(!model)return failure("tracing needs a model");
  return std::unique_ptr<ServeModel>(new TracedModel(std::move(model),trace,slot));
}
std::string ModelTrace::graph(Phase phase) const {
  size_t tokens=0;double wall=0;
  for(const auto& step:steps_)if(step.phase==phase){tokens+=phase==Phase::prefill?step.inputs:step.selected;wall+=step.wall_ms;}
  const auto name=phase==Phase::prefill?"prefill inputs":phase==Phase::decode?"decode selected":"mixed prefill/decode selected";
  return recorder(phase).mermaid(std::string(name)+" (sum of profiled model-call intervals)",tokens,wall/1000);
}
std::string ModelTrace::schedule() const {
  std::string out="flowchart TD\n  summary[\"Measured serialized model calls for two agents<br/>Profiling changes timing; these are not normal throughput measurements<br/>Kernel sums can overlap; wall also includes CPU and memory-copy work<br/>Gaps between model calls may include untraced copies and checkpoints\"]\n";
  for(size_t i=0;i<steps_.size();++i) {
    const auto& s=steps_[i];const auto phase=s.phase==Phase::prefill?"prefill":s.phase==Phase::decode?"decode":"mixed";
    out+=std::format("  n{}[\"{} | {}{}<br/>start {:.3f} ms | wall {:.3f} ms | kernel sum {:.3f} ms<br/>{} mandatory inputs | {} selected tokens\"]\n",
        i,phase,mermaid_text(s.context),s.ok?"":" FAILED",s.start_ms-steps_.front().start_ms,s.wall_ms,s.kernel_ms,s.inputs,s.selected);
    if(!i)out+="  summary --> n0\n";
    else out+=std::format("  n{} -->|\"gap {:.3f} ms\"| n{}\n",i-1,std::max(0.,s.start_ms-steps_[i-1].start_ms-steps_[i-1].wall_ms),i);
  }
  return out;
}
Status ModelTrace::save(const std::string& directory) const {
  std::error_code error;std::filesystem::create_directories(directory,error);
  if(error)return failure("cannot create trace directory: "+error.message(),ErrorCode::io);
  ZERO_CHECK(write_graph(directory,"schedule",schedule()));
  ZERO_CHECK(write_graph(directory,"prefill",graph(Phase::prefill)));
  ZERO_CHECK(write_graph(directory,"decode",graph(Phase::decode)));
  return write_graph(directory,"mixed",graph(Phase::mixed));
}
}
