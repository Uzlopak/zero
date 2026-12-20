#include "qwen-vl/pipeline.hpp"
#include "qwen-vl/preprocess.hpp"
#include "qwen-vl/patch_input.hpp"
#include "qwen-vl/patch.hpp"
#include "qwen-vl/tower.hpp"
#include "qwen-vl/merger_fused.hpp"
#include "qwen-vl/weights.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <array>
#include <vector>
namespace zero::vl {
namespace {
enum Kernel : size_t { resize,resize_patch,patch_input,position,patch_conv,norm_pack,qkv,rope,attention,interleave,small,
  attn_pack,attn_out,mlp_up,mlp_down,merger_norm,merger_pack,merger_matmul,merger_init,merger_final,kernel_count };
constexpr std::array<const char*,kernel_count> names={"vl_resize","vl_resize_patch","vl_patch_input","vl_patch_position_ir","vl_patch_conv_post",
 "vl_layer_norm_pack","vl_qkv_packed64_slm","vl_vision_rope_joint","vl_attention_interleaved_qslm","vl_attention_interleave_nr","vl_attention_small_slm",
 "vl_attn_projection_pack","vl_attn_projection_packed","vl_mlp_up_fused","vl_mlp_down",
 "vl_layer_norm_simd8","vl_merger_pack","vl_merger_matmul_slm","vl_merger_input_pack_init","vl_merger_bias_finite"};
constexpr std::array<const char*,10> weight_names={"v.patch_embd.weight","v.patch_embd.weight.1","v.patch_embd.bias","v.position_embd.weight",
 "v.post_ln.weight","v.post_ln.bias","mm.0.weight","mm.0.bias","mm.2.weight","mm.2.bias"};
constexpr std::array<const char*,12> block_names={"ln1.weight","ln1.bias","attn_qkv.weight","attn_qkv.bias","attn_out.weight","attn_out.bias",
 "ln2.weight","ln2.bias","ffn_up.weight","ffn_up.bias","ffn_down.weight","ffn_down.bias"};
[[nodiscard]] Status check_output(ZeContext& ctx,const ZeBuffer& output,size_t bytes) {
  if(output.allocation_context()!=ctx.context() || !output.mapped() || uintptr_t(output.mapped())%4 || output.size()<bytes)
    return failure("invalid pipeline output");
  ze_memory_allocation_properties_t properties{}; properties.stype=ZE_STRUCTURE_TYPE_MEMORY_ALLOCATION_PROPERTIES;
  ze_device_handle_t device{};
  ZERO_CHECK(ze_check(zeMemGetAllocProperties(ctx.context(),output.mapped(),&properties,&device),"zeMemGetAllocProperties"));
  if(properties.type!=ZE_MEMORY_TYPE_DEVICE || device!=ctx.device()) return failure("pipeline output must be device memory");
  void* base{}; size_t size{};
  ZERO_CHECK(ze_check(zeMemGetAddressRange(ctx.context(),output.mapped(),&base,&size),"zeMemGetAddressRange"));
  const auto start=uintptr_t(base), ptr=uintptr_t(output.mapped());
  if(ptr<start || ptr-start>size || output.size()>size-(ptr-start)) return failure("pipeline output exceeds allocation");
  return {};
}
}
struct Pipeline::Impl {
  Impl(ZeContext& c,const ProjectorWeights& w):ctx(c),weights(w) {}
  ZeContext& ctx;
  const ProjectorWeights& weights;
  std::vector<Qwen4ZeKernel> kernels;
  std::array<const ZeBuffer*,weight_names.size()> tensors{};
  std::vector<const ZeBuffer*> all_weights;
  std::unique_ptr<ImagePreprocessor> preprocessor;
  std::unique_ptr<Tower> tower;
  ZeBuffer packed,patch_rows,merger0,merger1,flag;
  size_t peak_retained=0;
  [[nodiscard]] Status ensure(ZeBuffer& b,size_t bytes) {
    if(b.size()>=bytes) return {};
    b={}; ZERO_ASSIGN(next,ZeBuffer::create(ctx,bytes,ZeMemory::device_unfilled)); b=std::move(next); return {};
  }
  size_t retained() const {
    return preprocessor->retained_bytes()+tower->retained_bytes()+packed.size()+patch_rows.size()+merger0.size()+merger1.size()+flag.size();
  }
  void observe() { peak_retained=std::max(peak_retained,retained()); }
};
Pipeline::Pipeline(std::unique_ptr<Impl> p):impl_(std::move(p)) {}
Pipeline::~Pipeline()=default;
Pipeline::Pipeline(Pipeline&&) noexcept=default;
Pipeline& Pipeline::operator=(Pipeline&&) noexcept=default;
Result<Pipeline> Pipeline::create(ZeContext& ctx,const ProjectorWeights& weights,const std::string& directory) {
  auto p=std::make_unique<Impl>(ctx,weights);
  p->kernels.reserve(kernel_count);
  for(const char* name:names) { ZERO_ASSIGN(k,Qwen4ZeKernel::load(ctx,directory,name)); p->kernels.push_back(std::move(k)); }
  for(size_t i=0;i<weight_names.size();++i) {
    p->tensors[i]=weights.find(weight_names[i]);
    if(!p->tensors[i] || p->tensors[i]->allocation_context()!=ctx.context()) return failure("missing pipeline weight "+std::string(weight_names[i]));
    p->all_weights.push_back(p->tensors[i]);
  }
  for(uint32_t layer=0;layer<ProjectorConfig::layers;++layer) for(const char* suffix:block_names) {
    const auto name="v.blk."+std::to_string(layer)+'.'+suffix;
    const auto* tensor=weights.find(name);
    if(!tensor || tensor->allocation_context()!=ctx.context()) return failure("missing pipeline weight "+name);
    p->all_weights.push_back(tensor);
  }
  auto& k=p->kernels;
  p->preprocessor=std::make_unique<ImagePreprocessor>(ctx,k[resize].kernel,&k[resize_patch].kernel);
  ZERO_ASSIGN(tower,Tower::create(ctx,weights,{k[norm_pack].kernel,k[qkv].kernel,k[rope].kernel,k[attention].kernel,
    k[attn_pack].kernel,k[attn_out].kernel,k[mlp_up].kernel,std::nullopt,k[mlp_down].kernel,&k[interleave].kernel,&k[small].kernel}));
  p->tower=std::make_unique<Tower>(std::move(tower));
  ZERO_ASSIGN(flag,ZeBuffer::create(ctx,4,ZeMemory::shared)); p->flag=std::move(flag);
  p->observe();
  return Pipeline(std::move(p));
}
size_t Pipeline::retained_bytes() const { return impl_?impl_->retained():0; }
size_t Pipeline::peak_retained_bytes() const { return impl_?impl_->peak_retained:0; }
Status Pipeline::encode(std::span<const uint8_t> bytes,uint32_t context,VisionGrid expected,const ZeBuffer& output,ImageLabels labels) {
  if(!impl_) return failure("pipeline is moved from");
  auto& p=*impl_;
  const uint64_t cells=uint64_t(expected.width)*expected.height;
  if(!context || !cells || cells>1024) return failure("invalid pipeline grid or context");
  ZERO_CHECK(check_output(p.ctx,output,size_t(cells)*2048*4));
  const uintptr_t dst=uintptr_t(output.mapped());
  const size_t output_bytes=size_t(cells)*2048*4;
  for(const auto* weight:p.all_weights) {
    const uintptr_t src=uintptr_t(weight->mapped());
    if(src<=dst ? dst-src<weight->size() : src-dst<output_bytes)
      return failure("pipeline output overlaps projector weights",ErrorCode::validation);
  }
  ZERO_ASSIGN(image,p.preprocessor->prepare(bytes,context,labels));
  p.observe();
  if(image.grid.width!=expected.width || image.grid.height!=expected.height) return failure("image grid does not match expected grid");
  const size_t rows=size_t(cells)*4, patch_bytes=rows*768*2, row_bytes=rows*1152*4, merger_bytes=size_t(cells)*4608*4;
  ZERO_CHECK(p.ensure(p.patch_rows,row_bytes));
  ZERO_CHECK(p.ensure(p.merger0,merger_bytes)); ZERO_CHECK(p.ensure(p.merger1,merger_bytes));
  if(!image.packed) ZERO_CHECK(p.ensure(p.packed,patch_bytes));
  p.observe();
  auto& k=p.kernels; const auto& w=p.tensors;
  ZERO_ASSIGN(patch_batch,ZeBatch::create(p.ctx,3));
  patch_batch.set_section("vision.patch");
  if(!image.packed) ZERO_CHECK(record_patch_input(p.ctx,patch_batch,k[patch_input].kernel,expected,image.pixels,p.packed));
  const ZeBuffer& packed=image.packed?image.pixels:p.packed;
  ZERO_CHECK(record_patch_embedding(p.ctx,patch_batch,expected,k[position].kernel,k[patch_conv].kernel,
    {*w[0],*w[1],*w[2],*w[3]},packed,p.patch_rows));
  ZERO_CHECK(patch_batch.prepare()); ZERO_CHECK(patch_batch.run(DispatchTrace::current()!=nullptr));
  ZERO_ASSIGN(rows_out,p.tower->run(expected,p.patch_rows));
  p.observe();
  ZERO_ASSIGN(merger_batch,ZeBatch::create(p.ctx,6));
  merger_batch.set_section("vision.merger");
  ZERO_CHECK(record_merger_fused(p.ctx,merger_batch,expected,
    {k[merger_norm].kernel,k[merger_pack].kernel,k[merger_matmul].kernel,k[merger_init].kernel,k[merger_final].kernel},
    {*w[4],*w[5],*w[6],*w[7],*w[8],*w[9]},*rows_out,p.merger0,p.merger1,output,p.flag));
  ZERO_CHECK(merger_batch.prepare()); ZERO_CHECK(merger_batch.run(DispatchTrace::current()!=nullptr));
  if(*p.flag.data<uint32_t>()!=1) return failure("nonfinite image projection",ErrorCode::validation);
  return {};
}
}
