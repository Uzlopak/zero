// Records and runs the tower of src/qwen-vl with the mergers of a DeepStack projector.
#include "qwen-image/vision_gpu.hpp"
#include "format/gguf.hpp"
#include "qwen-vl/merger_matmul_packed.hpp"
#include "qwen-vl/merger_pack.hpp"
#include "qwen-vl/patch.hpp"
#include "qwen-vl/patch_input.hpp"
#include "qwen-vl/preprocess.hpp"
#include "qwen-vl/tower.hpp"
#include "qwen-vl/weights.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>

namespace zero::qwen_image {
namespace {
enum Kernel : size_t { resize, patch_input, position, patch_conv, norm_pack, qkv, rope, attention, interleave, small_attention,
  attention_pack, attention_out, mlp_up, mlp_down, rows, bias, init, matmul, pack, kernels };
constexpr std::array<const char*,kernels> names{"vl_resize","vl_patch_input","vl_patch_position_ir","vl_patch_conv_post",
    "vl_norm_pack256","vl_qkv_packed64_slm","vl_vision_rope_joint","vl_attention_packed_out","vl_rope_interleave",
    "vl_attention_small_slm","vl_attn_projection_pack","vl_attn_projection_packed","vl_mlp_up_fused","vl_mlp_down",
    "dit_rows","vl_merger_bias","vl_merger_input_pack_init","vl_merger_matmul_slm","vl_merger_pack"};
constexpr uint32_t hidden=vl::ProjectorConfig::width, merged=4*hidden;
struct Merger {
  uint32_t norm_width{};  // the last merger normalizes each patch, the DeepStack ones the four together
  ZeBuffer scale;         // the norm's weight - 1, as dit_rows takes it
  const ZeBuffer *norm_bias{}, *up{}, *up_bias{}, *down{}, *down_bias{};
};
}

struct VisionGpu::State {
  ZeContext* context{};
  std::vector<Qwen4ZeKernel> loaded;
  std::optional<vl::ProjectorWeights> weights;
  std::optional<vl::Tower> tower;
  std::optional<vl::ImagePreprocessor> preprocessor;
  std::vector<uint32_t> taps;  // the DeepStack blocks and the last one
  std::vector<Merger> mergers;
  ZeBuffer flag, output, packed;

  [[nodiscard]] Result<const ZeBuffer*> weight(const std::string& name) const {
    const ZeBuffer* found=weights->find(name);
    if (!found) return failure("vision tower: "+name+" is missing",ErrorCode::validation);
    return found;
  }
  [[nodiscard]] Status add_merger(const GgufFile&, TensorReader&, const std::string& norm, uint32_t width, const std::string& up,
                                  const std::string& down);
  [[nodiscard]] Result<std::vector<float>> merge(const Merger&, VisionGrid, const ZeBuffer& x, const ZeBuffer& a, const ZeBuffer& b);
};

Status VisionGpu::State::add_merger(const GgufFile& file, TensorReader& from, const std::string& norm, uint32_t width,
                                    const std::string& up, const std::string& down) {
  Merger m;
  m.norm_width=width;
  for (const auto& [to,name]:{std::pair{&m.norm_bias,norm+".bias"},{&m.up,up+".weight"},{&m.up_bias,up+".bias"},
                              {&m.down,down+".weight"},{&m.down_bias,down+".bias"}}) {
    ZERO_ASSIGN(found,weight(name));
    *to=found;
  }
  const auto tensor=std::ranges::find(file.tensors(),norm+".weight",&GgufTensor::name);
  if (tensor==file.tensors().end() || tensor->byte_size!=size_t(width)*4)
    return failure("vision tower: "+norm+".weight has another size",ErrorCode::validation);
  std::vector<float> scale(width);
  ZERO_ASSIGN(bytes,from.get({file.data()+tensor->byte_offset,tensor->byte_size}));
  std::memcpy(scale.data(),bytes.data(),bytes.size());
  for (float& s:scale) s-=1.0f;
  ZERO_ASSIGN(buffer,ZeBuffer::create(*context,scale.size()*4,ZeMemory::device));
  ZERO_CHECK(context->copy(buffer.mapped(),scale.data(),scale.size()*4));
  m.scale=std::move(buffer);
  mergers.push_back(std::move(m));
  return {};
}

// x [4 cells][1152] to [cells][output]: norm, up, GELU, down. `a` and `b` are as large as x.
Result<std::vector<float>> VisionGpu::State::merge(const Merger& m, VisionGrid grid, const ZeBuffer& x, const ZeBuffer& a,
                                                   const ZeBuffer& b) {
  const uint32_t cells=grid.width*grid.height, count=cells*merged, width=weights->config().output;
  const auto add_bias=[&](ZeBatch& batch, const ZeBuffer& buffer, const ZeBuffer& values, uint32_t n, uint32_t w) {
    return batch.add("vl_merger_bias",loaded[bias].kernel,{(n+255)/256,1,1},{256,1,1},
                     {buffer,values,buffer,ZeArg::u32(n),ZeArg::u32(w)});
  };
  ZERO_ASSIGN(batch,ZeBatch::create(*context,8));
  batch.set_section("vision.merger");
  constexpr uint32_t layer_norm=0;
  ZERO_CHECK(batch.add("dit_rows",loaded[rows].kernel,{count/m.norm_width,1,1},{8,1,1},
      {x,m.scale,a,ZeArg::u32(count/m.norm_width),ZeArg::u32(m.norm_width),ZeArg::u32(layer_norm),ZeArg::u32(0)}));
  ZERO_CHECK(add_bias(batch,a,*m.norm_bias,count,m.norm_width));
  ZERO_CHECK(batch.add("vl_merger_input_pack_init",loaded[init].kernel,{(count/2+255)/256,1,1},{256,1,1},
      {a,b,ZeArg::u32(count/2),flag}));
  ZERO_CHECK(vl::record_merger_matmul_packed(*context,batch,loaded[matmul].kernel,grid,merged,b,*m.up,a));
  ZERO_CHECK(vl::record_merger_pack(*context,batch,loaded[pack].kernel,grid,a,*m.up_bias,b));
  ZERO_CHECK(vl::record_merger_matmul_packed(*context,batch,loaded[matmul].kernel,grid,width,b,*m.down,output));
  ZERO_CHECK(add_bias(batch,output,*m.down_bias,cells*width,width));
  ZERO_CHECK(batch.prepare());
  ZERO_CHECK(batch.run());
  std::vector<float> out(size_t(cells)*width);
  ZERO_CHECK(context->copy(out.data(),output.mapped(),out.size()*4));
  if (std::ranges::any_of(out,[](float v) { return !std::isfinite(v); }))
    return failure("vision tower: the picture gave non-finite rows",ErrorCode::validation);
  return out;
}

VisionGpu::VisionGpu() : state_(std::make_unique<State>()) {}
VisionGpu::~VisionGpu()=default;

Result<std::unique_ptr<VisionGpu>> VisionGpu::create(ZeContext& context, const std::string& directory, const GgufFile& file) {
  std::unique_ptr<VisionGpu> gpu(new VisionGpu);
  State& s=*gpu->state_;
  s.context=&context;
  // The weights are read past the page cache.
  ZERO_ASSIGN(reader,TensorReader::create(file.descriptor(),{file.data(),file.mapped_size()}));
  ZERO_ASSIGN(weights,vl::ProjectorWeights::load_deepstack(context,file,size_t(16)<<20,&reader));
  s.weights.emplace(std::move(weights));
  s.loaded.reserve(kernels);
  for (const char* name:names) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    s.loaded.push_back(std::move(kernel));
  }
  const auto& k=s.loaded;
  // Without the patch kernel the preprocessor leaves the fitted RGB, which the VAE needs too.
  s.preprocessor.emplace(context,k[resize].kernel);
  ZERO_ASSIGN(tower,vl::Tower::create(context,*s.weights,{k[norm_pack].kernel,k[qkv].kernel,k[rope].kernel,k[attention].kernel,
      k[attention_pack].kernel,k[attention_out].kernel,k[mlp_up].kernel,std::nullopt,k[mlp_down].kernel,&k[interleave].kernel,
      &k[small_attention].kernel}));
  s.tower.emplace(std::move(tower));
  s.taps=s.weights->config().deep;
  for (const uint32_t block:s.taps) {
    const std::string base="v.deepstack."+std::to_string(block);
    ZERO_CHECK(s.add_merger(file,reader,base+".norm",merged,base+".fc1",base+".fc2"));
  }
  s.taps.push_back(vl::ProjectorConfig::layers-1);
  ZERO_CHECK(s.add_merger(file,reader,"v.post_ln",hidden,"mm.0","mm.2"));
  ZERO_ASSIGN(flag,ZeBuffer::create(context,4));
  s.flag=std::move(flag);
  return gpu;
}

Result<SeenPicture> VisionGpu::encode(std::span<const uint8_t> file, uint32_t cells) {
  State& s=*state_;
  ZERO_ASSIGN(picture,s.preprocessor->prepare(file,cells));
  const VisionGrid grid=picture.grid;
  const size_t count=size_t(grid.width)*grid.height, pixels=count*32*32;
  std::vector<uint8_t> rgb(pixels*3);
  ZERO_CHECK(s.context->copy(rgb.data(),picture.pixels.mapped(),rgb.size()));
  SeenPicture out;
  out.grid=grid;
  out.rgba.resize(pixels*4,255);
  for (size_t i=0;i<pixels;++i) std::copy_n(rgb.begin()+std::ptrdiff_t(i*3),3,out.rgba.begin()+std::ptrdiff_t(i*4));
  ZERO_ASSIGN(output,ZeBuffer::create(*s.context,count*s.weights->config().output*4,ZeMemory::device));
  s.output=std::move(output);
  ZERO_ASSIGN(packed,ZeBuffer::create(*s.context,pixels*3*2,ZeMemory::device));
  s.packed=std::move(packed);
  const auto patches=[&](size_t, const ZeBuffer& to) -> Status {
    ZERO_ASSIGN(first,s.weight("v.patch_embd.weight"));
    ZERO_ASSIGN(second,s.weight("v.patch_embd.weight.1"));
    ZERO_ASSIGN(offset,s.weight("v.patch_embd.bias"));
    ZERO_ASSIGN(table,s.weight("v.position_embd.weight"));
    ZERO_ASSIGN(batch,ZeBatch::create(*s.context,3));
    batch.set_section("vision.patch");
    ZERO_CHECK(vl::record_patch_input(*s.context,batch,s.loaded[patch_input].kernel,grid,picture.pixels,s.packed));
    ZERO_CHECK(vl::record_patch_embedding(*s.context,batch,grid,s.loaded[position].kernel,s.loaded[patch_conv].kernel,
        {*first,*second,*offset,*table},s.packed,to));
    ZERO_CHECK(batch.prepare());
    return batch.run();
  };
  out.image.height=grid.height;
  out.image.width=grid.width;
  size_t next=0;
  ZERO_CHECK(s.tower->run_tapped(grid,patches,s.taps,
      [&](uint32_t, const ZeBuffer& x, const ZeBuffer& a, const ZeBuffer& b) -> Status {
        ZERO_ASSIGN(made,s.merge(s.mergers[next++],grid,x,a,b));
        if (next==s.mergers.size()) out.image.rows=std::move(made);
        else out.image.deep.push_back(std::move(made));
        return {};
      }));
  return out;
}

uint32_t VisionGpu::output_width() const { return state_->weights->config().output; }
std::span<const uint32_t> VisionGpu::deep_blocks() const { return state_->weights->config().deep; }
}
