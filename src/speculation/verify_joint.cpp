#include "speculation/verify.hpp"
#include "speculation/gdn_pending.hpp"
#include "runner/grammar.hpp"
#include "runner/sampling.hpp"
#include "layers/attn.hpp"
#include <algorithm>
#include <bit>
#include <cstring>

namespace zero {
Status Qwen4ZeVerify::initialize_segments(const std::string& directory,std::span<const SegmentSpec> specs) {
  uint32_t first=0;
  for(const auto& spec:specs) {
    if(!spec.weights||!spec.rows||spec.rows>width-first)return failure("invalid verifier segment");
    first+=spec.rows;
  }
  if(first!=width)return failure("verifier segments do not fill its rows");
  segments_.reserve(specs.size());
  first=0;
  for(const auto& spec:specs) {
    Segment s{};
    s.weights=spec.weights;
    s.taps=spec.taps;
    s.first=first;
    s.count=spec.rows;
    ZERO_ASSIGN(pending,s.weights->pending_gdn(directory,c_));
    s.pending=pending;
    ZERO_ASSIGN(step,ZeBuffer::create(context_,16));
    s.step=std::move(step);
    ZERO_ASSIGN(commit,ZeBuffer::create(context_,16));
    s.commit=std::move(commit);
    const uint32_t values[]{0,s.count,std::bit_cast<uint32_t>(c_.epsilon),std::bit_cast<uint32_t>(c_.rope_base)};
    std::memcpy(s.step.mapped(),values,sizeof(values));
    std::memcpy(s.commit.mapped(),values,sizeof(values));
    ZERO_ASSIGN(dense,ZeGate::create(context_));
    s.dense=std::move(dense);
    ZERO_ASSIGN(sparse,ZeGate::create(context_,false,qwen4_qsa_gate_slots));
    s.sparse=std::move(sparse);
    ZERO_ASSIGN(sample,ZeGate::create(context_,false,16*(Qwen4ZeGrammar::variants+1)));
    s.sample=std::move(sample);
    first+=s.count;
    segments_.push_back(std::move(s));
  }
  return {};
}
Result<const ZeBuffer*> Qwen4ZeVerify::view(const ZeBuffer& buffer,size_t offset,size_t bytes) {
  ZERO_ASSIGN(v,ZeBuffer::view(buffer,offset,bytes));
  views_.push_back(std::move(v));
  return &views_.back();
}
Status Qwen4ZeVerify::record_segment_sample(uint32_t index) {
  if(index>=segments_.size())return failure("invalid selection segment");
  auto& s=segments_[index];
  const uint32_t tiles=(c_.vocab+1023)/1024,chunks=(c_.vocab+kSampleChunk-1)/kSampleChunk;
  const std::pair<const ZeBuffer*,size_t> source[]{
    {buffers_.at("vocab_logits"),size_t(c_.vocab)*4},{buffers_.at("vocab_partials"),tiles*8},
    {&picks_,64},{buffers_.at("sample_partials"),size_t(chunks)*kSampleBins*4},{&params_,16},{&sampled_,16},{&ids_,4}};
  for(size_t i=0;i<std::size(source);++i) {
    ZERO_ASSIGN(v,view(*source[i].first,size_t(s.first)*source[i].second,size_t(s.count)*source[i].second));
    s.selection[i]=v;
  }
  ZERO_ASSIGN(batch,ZeBatch::create(context_,32));
  s.sampling.emplace(std::move(batch));
  ZERO_CHECK(qwen4_record_sample(*s.sampling,kernels_.at("sample").kernel,
      {*s.selection[0],*s.selection[2],*s.selection[3],*s.selection[4],*s.selection[5]},
      c_.vocab,true,nullptr,nullptr,s.count));
  return s.sampling->prepare();
}
Status Qwen4ZeVerify::run_joint(std::span<const SegmentRun> runs,const std::function<Status()>& read_rows,ZeProfile* profile) {
  if(runs.size()!=segments_.size()||runs.empty())return failure("invalid joint verifier inputs");
  ran_=false;
  sampling_=false;
  uint32_t last=0;
  ZERO_CHECK(sample_gate_->close());
  for(size_t i=0;i<runs.size();++i) {
    auto& s=segments_[i];
    const auto& r=runs[i];
    if(r.tokens.size()!=s.count||(!r.draws.empty()&&r.draws.size()!=s.count))return failure("invalid segment rows/draws");
    s.sampled=!r.draws.empty();
    s.constrained=r.grammar&&r.grammar->enabled();
    s.variant=s.constrained?r.grammar->variant():0u;
    auto& selection=s.grammar[s.variant];
    if(s.constrained&&s.grammar_owner&&s.grammar_owner!=r.grammar)return failure("joint grammar owner changed");
    if(s.constrained&&!selection) {
      ZERO_ASSIGN(batch,ZeBatch::create(context_,32));
      ZERO_CHECK(r.grammar->record(batch,{*s.selection[0],*s.selection[1],*s.selection[2],*s.selection[3],
        *s.selection[4],*s.selection[5],*s.selection[6]},s.count,s.sample));
      ZERO_CHECK(batch.prepare());
      selection.emplace(std::move(batch));
      s.grammar_owner=r.grammar;
    }
    // Recording a new grammar populates its gate slots. Apply the runtime choice afterwards,
    // including the first greedy run, so grammar_commit uses the same selector as pick().
    if(s.sampled) {
      std::memcpy(params_.data<char>()+size_t(s.first)*16,r.draws.data(),r.draws.size()*sizeof(SampleParams));
      ZERO_CHECK(s.sample.open());
    }else ZERO_CHECK(s.sample.close());
    std::memcpy(ids_.data<uint32_t>()+s.first,r.tokens.data(),s.count*4);
    s.step.data<uint32_t>()[0]=r.position;
    s.commit.data<uint32_t>()[0]=r.position;
    for(uint32_t row=0;row<s.count;++row)step_.data<uint32_t>()[(s.first+row+1)*4]=r.position+row;
    last=std::max(last,r.position+s.count-1);
    ZERO_CHECK(qwen4_qsa_open(s.dense,s.sparse,r.position+s.count-1,c_.indexer_top_k/c_.pool));
  }
  ZERO_CHECK(qwen4_qsa_open(*dense_gate_,*sparse_gate_,last,c_.indexer_top_k/c_.pool));
  // As run(): the GPU is released and waited for even when the read fails.
  ZERO_CHECK(trunk_->start(profile!=nullptr));
  const auto read=read_rows();
  ZERO_CHECK(trunk_->release());
  ZERO_CHECK(trunk_->finish());
  ZERO_CHECK(read);
  for(auto& s:segments_)s.pending->passed();
  ZERO_CHECK(collect_batch(*trunk_,profile));
  for(size_t i=0;i<segments_.size();++i) {
    auto& s=segments_[i];
    if (auto* p=runs[i].penalties) {
      ZERO_CHECK(p->prepare(s.penalty_batch,*s.selection[0],*s.selection[1],*s.selection[2],s.count));
      ZERO_CHECK(s.penalty_batch->run(profile!=nullptr));
      ZERO_CHECK(collect_batch(*s.penalty_batch,profile));
    }
    ZeBatch* selection=s.constrained?&*s.grammar[s.variant]:s.sampled?&*s.sampling:nullptr;
    if(selection) {
      std::optional<DispatchTrace::Scope> stage;
      if(auto* trace=profile?DispatchTrace::current():nullptr)
        stage.emplace(*trace,std::string(trace->context())+" | selector segment "+std::to_string(&s-segments_.data()));
      ZERO_CHECK(selection->run(profile!=nullptr));
      ZERO_CHECK(collect_batch(*selection,profile));
    }
  }
  ran_=true;
  return {};
}
Status Qwen4ZeVerify::commit_joint(std::span<const uint32_t> accepted,ZeProfile* profile) {
  if(!ran_||accepted.size()!=segments_.size())return failure("invalid joint commit");
  for(size_t i=0;i<accepted.size();++i) {
    if(!accepted[i]||accepted[i]>segments_[i].count)return failure("invalid segment acceptance");
    segments_[i].commit.data<uint32_t>()[1]=accepted[i];
  }
  ZERO_CHECK(commit_->run(profile!=nullptr));
  ran_=false;
  for(size_t i=0;i<accepted.size();++i)segments_[i].pending->accept(accepted[i]);
  return collect_batch(*commit_,profile);
}
Status Qwen4ZeVerify::collect_batch(const ZeBatch& batch,ZeProfile* profile) {
  if(!profile)return {};
  const std::string prefix=segments_.empty()?"verify ":"joint ";
  ZERO_ASSIGN(times,batch.timings());
  double busy=0;
  for(size_t i=0;i<times.dispatch_ms.size();++i) {
    auto& cost=(*profile)[prefix+batch.name(i)];
    cost.ms+=times.dispatch_ms[i];
    cost.weight_bytes+=times.dispatch_weight_bytes[i];
    busy+=times.dispatch_ms[i];
  }
  (*profile)[prefix+"(between dispatches)"].ms+=times.total_ms-busy;
  return {};
}
}
