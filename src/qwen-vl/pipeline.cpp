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
 "vl_norm_pack256","vl_qkv_packed64_slm","vl_vision_rope_joint","vl_attention_packed_out","vl_rope_interleave","vl_attention_small_slm",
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
  ZeBuffer flag;
  size_t peak_retained=0;
  size_t retained() const {
    return preprocessor->retained_bytes()+tower->retained_bytes()+flag.size();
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
  const PipelineImage image{bytes,expected,&output,labels};
  return encode_group({&image,1},context);
}
Status Pipeline::encode_group(std::span<const PipelineImage> images,uint32_t context) {
  if(!impl_ || !context || images.empty() || images.size()>max_images) return failure("invalid pipeline group");
  auto& p=*impl_;
  std::array<VisionGrid,max_images> grids{};
  for(size_t i=0;i<images.size();++i) grids[i]=images[i].grid;
  const auto group=std::span(grids).first(images.size());
  ZERO_CHECK(tower_cells(group));
  std::array<MergerDestination,max_images> outputs{};
  for(size_t i=0;i<images.size();++i) {
    const auto& image=images[i];
    const size_t cells=size_t(image.grid.width)*image.grid.height;
    if(!image.output || cells>context) return failure("invalid pipeline output or grid");
    const auto bytes=cells*2048*4;
    ZERO_CHECK(check_output(p.ctx,*image.output,bytes));
    const auto dst=uintptr_t(image.output->mapped());
    const auto overlaps=[&](const ZeBuffer& b,size_t length) {
      const auto src=uintptr_t(b.mapped());
      return src<=dst ? dst-src<length : src-dst<bytes;
    };
    for(const auto* weight:p.all_weights)
      if(overlaps(*weight,weight->size())) return failure("pipeline output overlaps projector weights",ErrorCode::validation);
    outputs[i]={image.grid,image.output};
  }
  auto& k=p.kernels; const auto& w=p.tensors;
  auto patch=[&](size_t i,const ZeBuffer& dst)->Status {
    const auto& src=images[i];
    const auto grid=src.grid;
    ZERO_ASSIGN(image,p.preprocessor->prepare(src.bytes,context,src.labels));
    if(image.grid.width!=grid.width || image.grid.height!=grid.height)
      return failure("image grid does not match expected grid");
    const auto& packed=p.tower->scratch_f16_;
    p.observe();
    ZERO_ASSIGN(batch,ZeBatch::create(p.ctx,3));
    batch.set_section("vision.patch");
    if(!image.packed) ZERO_CHECK(record_patch_input(p.ctx,batch,k[patch_input].kernel,grid,image.pixels,packed));
    ZERO_CHECK(record_patch_embedding(p.ctx,batch,grid,k[position].kernel,k[patch_conv].kernel,
      {*w[0],*w[1],*w[2],*w[3]},image.packed?image.pixels:packed,dst));
    ZERO_CHECK(batch.prepare());
    return batch.run(DispatchTrace::current()!=nullptr);
  };
  ZERO_ASSIGN(rows,p.tower->run_group(group,patch));
  p.observe();
  // Tower reads have completed. Both buffers are dead until the next image
  // and have exactly the merger's FP32 [cells,4608] capacity.
  ZERO_ASSIGN(batch,ZeBatch::create(p.ctx,4+2*uint32_t(images.size())));
  batch.set_section("vision.merger");
  ZERO_CHECK(record_merger_group(p.ctx,batch,std::span(outputs).first(images.size()),
    {k[merger_norm].kernel,k[merger_pack].kernel,k[merger_matmul].kernel,k[merger_init].kernel,k[merger_final].kernel},
    {*w[4],*w[5],*w[6],*w[7],*w[8],*w[9]},*rows,p.tower->input_,p.tower->post_attention_,p.flag));
  ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run(DispatchTrace::current()!=nullptr));
  if(*p.flag.data<uint32_t>()!=1) return failure("nonfinite image projection",ErrorCode::validation);
  return {};
}
}
