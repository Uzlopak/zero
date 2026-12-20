#include "qwen-vl/mlp.hpp"
#include "qwen-vl/block.hpp"
#include "qwen-vl/attention_interleaved.hpp"
#include "qwen-vl/attn_projection_packed.hpp"
#include "core/status.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <chrono>
#include <bit>
#include <fstream>
#include <iostream>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
Result<std::vector<uint8_t>> tensor(const GgufFile& f,std::string_view name,GgufType type,std::vector<uint64_t> shape) {
  auto it=std::ranges::find(f.tensors(),name,&GgufTensor::name);
  if(!(it!=f.tensors().end() && it->type==type && it->shape==shape)) return failure("merger weight");
  std::vector<uint8_t> v(it->byte_size); ZERO_CHECK(f.read_into(it->byte_offset,v)); return v;
}
Result<std::vector<float>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); if(!(in && in.tellg()==std::streamoff(count*4))) return failure("capture size");
  std::vector<float> v(count); if(!(bool(in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(count*4))))) return failure("capture read"); return v;
}
Result<ZeBuffer> upload(ZeContext& ctx,const std::vector<uint8_t>& v) {
  ZERO_ASSIGN(b,ZeBuffer::create(ctx,v.size(),ZeMemory::device_unfilled)); ZERO_CHECK(ctx.copy(b.mapped(),v.data(),v.size())); return b;
}
Result<ZeBuffer> upload_tensor(ZeContext& ctx,const GgufFile& f,std::string_view name,GgufType type,std::vector<uint64_t> shape) {
  ZERO_ASSIGN(data,tensor(f,name,type,std::move(shape))); return upload(ctx,data);
}
}
[[nodiscard]] Status run_bench(int argc,char** argv) {
  if(argc!=7) return failure("usage: vision_mlp_block_bench KERNELS MMPROJ MLP_PREFIX GRID_W GRID_H BLOCK_PREFIX");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[4],"grid width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[5],"grid height"));
  if(!w || !h || uint64_t(w)*h>1024) return failure("invalid grid");
  const size_t rows=size_t(w)*h*4;
  ZERO_ASSIGN(input,read(std::string(argv[6])+".input.f32",rows*1152)); ZERO_ASSIGN(expected,read(std::string(argv[3])+".output.f32",rows*1152));
  ZERO_ASSIGN(file,GgufFile::open(argv[2])); ZERO_ASSIGN(ctx,ZeContext::create());
  ZERO_ASSIGN(nw,upload_tensor(*ctx,file,"v.blk.0.ln2.weight",GgufType::F32,{1152}));
  ZERO_ASSIGN(nb,upload_tensor(*ctx,file,"v.blk.0.ln2.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(upw,upload_tensor(*ctx,file,"v.blk.0.ffn_up.weight",GgufType::F16,{1152,4304}));
  ZERO_ASSIGN(upb,upload_tensor(*ctx,file,"v.blk.0.ffn_up.bias",GgufType::F32,{4304}));
  ZERO_ASSIGN(downw,upload_tensor(*ctx,file,"v.blk.0.ffn_down.weight",GgufType::F16,{4304,1152}));
  ZERO_ASSIGN(downb,upload_tensor(*ctx,file,"v.blk.0.ffn_down.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(n1w,upload_tensor(*ctx,file,"v.blk.0.ln1.weight",GgufType::F32,{1152}));
  ZERO_ASSIGN(n1b,upload_tensor(*ctx,file,"v.blk.0.ln1.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(qw,upload_tensor(*ctx,file,"v.blk.0.attn_qkv.weight",GgufType::F16,{1152,3456}));
  ZERO_ASSIGN(qb,upload_tensor(*ctx,file,"v.blk.0.attn_qkv.bias",GgufType::F32,{3456}));
  ZERO_ASSIGN(aw,upload_tensor(*ctx,file,"v.blk.0.attn_out.weight",GgufType::F16,{1152,1152}));
  ZERO_ASSIGN(ab,upload_tensor(*ctx,file,"v.blk.0.attn_out.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(norm,Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_pack"));
  ZERO_ASSIGN(up,Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_up"));
  ZERO_ASSIGN(up_fused,Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_up_fused"));
  ZERO_ASSIGN(gelu,Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_gelu_pack"));
  ZERO_ASSIGN(down,Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_down"));
  for(const ZeKernel* k:{&norm.kernel,&up.kernel,&gelu.kernel,&down.kernel}) if(k->info().spill_bytes) return failure("MLP kernel spills");
  ZERO_ASSIGN(qk,Qwen4ZeKernel::load(*ctx,argv[1],"vl_qkv_packed64_slm"));
  ZERO_ASSIGN(rope,Qwen4ZeKernel::load(*ctx,argv[1],"vl_vision_rope_joint"));
  ZERO_ASSIGN(ap,Qwen4ZeKernel::load(*ctx,argv[1],"vl_attention_interleave_nr"));
  ZERO_ASSIGN(attn,Qwen4ZeKernel::load(*ctx,argv[1],"vl_attention_interleaved_nr128"));
  ZERO_ASSIGN(pp,Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_pack"));
  ZERO_ASSIGN(proj,Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_packed"));
  ZERO_ASSIGN(x,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(a,ZeBuffer::create(*ctx,rows*4304*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(b,ZeBuffer::create(*ctx,rows*4304*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(packed,ZeBuffer::create(*ctx,rows*1152*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(qkv,ZeBuffer::create(*ctx,rows*3456*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(attention,ZeBuffer::create(*ctx,rows*1152*4,ZeMemory::device_unfilled));
  const size_t padded=(rows+127)/128; ZERO_ASSIGN(kv,ZeBuffer::create(*ctx,(16*padded*16*320+16*padded*8*576)*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(post,ZeBuffer::create(*ctx,rows*1152*4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(x.mapped(),input.data(),x.size())); ZERO_ASSIGN(full,ZeBatch::create(*ctx,11)); ZERO_ASSIGN(fuse,ZeBatch::create(*ctx,11));
  for(auto* batch:{&full,&fuse}) {
    ZERO_CHECK(record_block_input(*ctx,*batch,norm.kernel,qk.kernel,rope.kernel,{w,h},x,n1w,n1b,qw,qb,packed,qkv));
    ZERO_CHECK(record_attention_interleaved(*ctx,*batch,ap.kernel,attn.kernel,{w,h},qkv,kv,attention));
    ZERO_CHECK(record_attn_projection_packed(*ctx,*batch,pp.kernel,proj.kernel,{w,h},attention,aw,ab,x,packed,post,2));
    ZERO_CHECK(record_mlp(*ctx,*batch,{w,h},{norm.kernel,batch==&full?up.kernel:up_fused.kernel,gelu.kernel,down.kernel},{nw,nb,upw,upb,downw,downb},post,a,b,out));
    ZERO_CHECK(batch->prepare()); ZERO_CHECK(batch->run()); std::vector<float> actual(expected.size()); ZERO_CHECK(ctx->copy(actual.data(),out.mapped(),out.size()));
    for(size_t i=0;i<actual.size();++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) return failure("block output mismatch");
  }
  const bool reverse=std::getenv("ZERO_MLP_REVERSE")!=nullptr; std::cout << "sample,mode,microseconds\n";
  for(int sample=0;sample<21;++sample) for(int turn=0;turn<2;++turn) {
    const bool active=(sample+turn+(reverse?1:0))%2; auto* batch=active?&fuse:&full;
    auto begin=std::chrono::steady_clock::now(); ZERO_CHECK(batch->run()); auto end=std::chrono::steady_clock::now();
    std::cout << sample << "," << (active?"fused":"separate") << "," << std::chrono::duration<double,std::micro>(end-begin).count() << "\n";
  }
  return {};
}
int main(int argc,char** argv) { auto s=run_bench(argc,argv); if(!s) std::cerr << s.error().message << "\n"; return s?0:1; }
