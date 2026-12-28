#include "dflash2/ze.hpp"

#include <algorithm>
#include <bit>

namespace zero {
namespace {
// The kernels index the weights by the config's sizes, so a missing or short tensor would be read past its end.
bool fits(const Dflash2Weights& w) {
  const auto& c=w.config;
  const size_t h=c.hidden, q=size_t(c.heads)*c.head_dim, kv=size_t(c.kv_heads)*c.head_dim,
               projected=size_t(2)*c.conv_kernel*(h/c.conv_group), base=size_t(2)*c.conv_kernel*h;
  if (!c.layers || w.layers.size()!=c.layers || w.fc.size()!=h*c.targets.size()*h || w.hidden_norm.size()!=h ||
      w.norm.size()!=h) return false;
  return std::ranges::all_of(w.layers,[&](const Dflash2Layer& l) {
    return l.input_norm.size()==h && l.post_norm.size()==h && l.q_norm.size()==c.head_dim && l.k_norm.size()==c.head_dim &&
        l.q.size()==q*h && l.k.size()==kv*h && l.v.size()==kv*h && l.o.size()==h*q && l.gate.size()==c.ff*h &&
        l.up.size()==c.ff*h && l.down.size()==h*c.ff && l.attention_base.size()==base && l.mlp_base.size()==base &&
        l.attention_projection.size()==projected*h && l.mlp_projection.size()==projected*h;
  });
}
}

Result<const ZeBuffer*> Dflash2Ze::keep(const std::vector<float>& values, bool bf16) {
  std::vector<uint16_t> narrow;
  const void* source=values.data();
  size_t bytes=values.size()*4;
  if (bf16) {   // the checkpoint's BF16 values were widened exactly, so the top half is the whole value
    narrow.resize(values.size());
    for (size_t i=0;i<values.size();++i) narrow[i]=uint16_t(std::bit_cast<uint32_t>(values[i])>>16);
    source=narrow.data();
    bytes=narrow.size()*2;
  }
  ZERO_ASSIGN(buffer,ZeBuffer::create(context_,bytes,ZeMemory::device));
  ZERO_CHECK(context_.copy(buffer.mapped(),source,bytes));
  buffer.mark_weights();
  buffers_.push_back(std::move(buffer));
  return &buffers_.back();
}

Result<const ZeBuffer*> Dflash2Ze::scratch(size_t floats) {
  ZERO_ASSIGN(buffer,ZeBuffer::create(context_,floats*4,ZeMemory::device));
  ZERO_CHECK(context_.fill_zero(buffer.mapped(),floats*4));
  buffers_.push_back(std::move(buffer));
  return &buffers_.back();
}

Result<Dflash2Ze> Dflash2Ze::create(ZeContext& context, const std::string& directory, const Dflash2Weights& w,
                                    uint32_t ring_rows) {
  const auto& c=w.config;
  if (c.hidden!=2048 || c.heads!=16 || c.kv_heads!=2 || c.head_dim!=128 || c.ff!=6144 || c.conv_group!=16 ||
      c.conv_kernel!=2 || c.targets.size()!=5 || c.block!=8 || ring_rows<c.window || c.window+c.block>2056)
    return failure("DFlash2 GPU: the kernels run the released geometry only",ErrorCode::unsupported);
  if (!fits(w)) return failure("DFlash2 GPU: the weights do not have their config's sizes",ErrorCode::validation);
  Dflash2Ze z(context,c);
  z.ring_rows_=ring_rows;
  for (const char* name:{"dflash2_bf16","dflash2_bf16_prefill","hc_norm","dflash2_conv_ze","dflash2_heads_ze","dflash2_attn_ze","add","swiglu","tap_copy"}) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    z.kernels_.emplace(name,std::move(kernel));
  }
  ZERO_ASSIGN(fc,z.keep(w.fc,true)); z.fc_=fc;
  ZERO_ASSIGN(hidden_norm,z.keep(w.hidden_norm,false)); z.hidden_norm_=hidden_norm;
  ZERO_ASSIGN(norm,z.keep(w.norm,false)); z.norm_=norm;
  const size_t kv=size_t(c.kv_heads)*c.head_dim;
  for (const auto& l:w.layers) {
    Layer layer{};
    const std::pair<const ZeBuffer**,const std::vector<float>*> bf16[]{{&layer.q,&l.q},{&layer.k,&l.k},{&layer.v,&l.v},
        {&layer.o,&l.o},{&layer.gate,&l.gate},{&layer.up,&l.up},{&layer.down,&l.down},
        {&layer.attention_projection,&l.attention_projection},{&layer.mlp_projection,&l.mlp_projection}};
    const std::pair<const ZeBuffer**,const std::vector<float>*> fp32[]{{&layer.input_norm,&l.input_norm},
        {&layer.post_norm,&l.post_norm},{&layer.q_norm,&l.q_norm},{&layer.k_norm,&l.k_norm},
        {&layer.attention_base,&l.attention_base},{&layer.mlp_base,&l.mlp_base}};
    for (const auto& [slot,values]:bf16) { ZERO_ASSIGN(made,z.keep(*values,true)); *slot=made; }
    for (const auto& [slot,values]:fp32) { ZERO_ASSIGN(made,z.keep(*values,false)); *slot=made; }
    ZERO_ASSIGN(ring_k,z.scratch(size_t(ring_rows)*kv)); layer.ring_k=ring_k;
    ZERO_ASSIGN(ring_v,z.scratch(size_t(ring_rows)*kv)); layer.ring_v=ring_v;
    z.layers_.push_back(layer);
  }
  const size_t h=c.hidden, rows=c.block, kvd=kv, ing=ingest_rows;
  const std::pair<const char*,size_t> sizes[]{{"x0",rows*h},{"x1",rows*h},{"normed",rows*h},{"dyn",rows*512},{"prepared",rows*h},
      {"q",rows*h},{"k",rows*kvd},{"v",rows*kvd},{"attended",rows*h},{"o",rows*h},{"attn_out",rows*h},{"hres",rows*h},
      {"ffn_in",rows*h},{"ffn_dyn",rows*512},{"ffn_prepared",rows*h},{"gate",rows*c.ff},{"up",rows*c.ff},{"act",rows*c.ff},
      {"down",rows*h},{"ffn_out",rows*h},{"output",rows*h},
      {"ingest_taps",ing*c.targets.size()*h},{"i_ctx",ing*h},{"i_normed",ing*h},{"i_k",ing*kvd},{"i_v",ing*kvd}};
  for (const auto& [name,count]:sizes) { ZERO_ASSIGN(made,z.scratch(count)); z.work_[name]=made; }
  z.output_=z.work_["output"];
  z.ingest_taps_=z.work_["ingest_taps"];
  const auto host=[&](ZeBuffer& buffer)->Status {
    ZERO_ASSIGN(made,ZeBuffer::create(context,16));
    buffer=std::move(made);
    return {};
  };
  ZERO_CHECK(host(z.block_step_));
  ZERO_CHECK(host(z.ingest_step_));
  // record_block: 22 dispatches a layer and the final norm.
  ZERO_ASSIGN(batch,ZeBatch::create(context,22*c.layers+1));
  z.block_.emplace(std::move(batch));
  ZERO_CHECK(z.record_block(*z.block_));
  ZERO_CHECK(z.block_->prepare());
  return z;
}

Status Dflash2Ze::run(uint32_t pos) {
  block_step_.data<uint32_t>()[0]=pos;
  block_step_.data<uint32_t>()[1]=config_.block;
  return run_timed(*block_,"dflash block ");
}

Status Dflash2Ze::forward(const ZeBuffer& embeddings, uint32_t pos) {
  if (embeddings.size()<size_t(config_.block)*config_.hidden*4) return failure("DFlash2 GPU: embeddings too short");
  ZERO_CHECK(context_.copy(work_.at("x0")->mapped(),embeddings.mapped(),size_t(config_.block)*config_.hidden*4));
  return run(pos);
}

Status Dflash2Ze::read_hidden(std::vector<float>& out) const {
  const size_t bytes=size_t(config_.block)*config_.hidden*4;
  ZERO_ASSIGN(staging,ZeBuffer::create(context_,bytes));
  ZERO_CHECK(context_.copy(staging.mapped(),output_->mapped(),bytes));
  out.assign(staging.data<float>(),staging.data<float>()+bytes/4);
  return {};
}
}

namespace zero {
Status Dflash2Ze::add_times(const ZeBatch& batch, const std::string& prefix, ZeProfile& sink) {
  ZERO_ASSIGN(times,batch.timings());
  double busy=0;
  for (size_t i=0;i<times.dispatch_ms.size();++i) {
    ZeCost& cost=sink[prefix+batch.name(i)];
    cost.ms+=times.dispatch_ms[i];
    cost.weight_bytes+=times.dispatch_weight_bytes[i];
    busy+=times.dispatch_ms[i];
  }
  sink[prefix+"(between dispatches)"].ms+=times.total_ms-busy;
  return {};
}

Status Dflash2Ze::run_timed(ZeBatch& batch, const std::string& prefix) const {
  ZERO_CHECK(batch.run(profile_!=nullptr));
  return profile_?add_times(batch,prefix,*profile_):Status{};
}
}
