#include "gguf.hpp"
#include "model_moe_pack.hpp"
#include "q8_codec.hpp"
#include "weight_repack.hpp"
#include <algorithm>
#include <cstring>
#include <iostream>

namespace {
uint64_t checksum(std::span<const uint8_t> bytes) {
  uint64_t value=14695981039346656037ull;
  size_t i=0;
  for (;i+8<=bytes.size();i+=8) {
    uint64_t word; std::memcpy(&word,bytes.data()+i,8);
    value=(value^word)*1099511628211ull;
  }
  for (;i<bytes.size();++i) value=(value^bytes[i])*1099511628211ull;
  return value;
}
zero::Status verify(const char* path) {
  using namespace zero;
  ZERO_ASSIGN(file,GgufFile::open(path));
  std::vector<const GgufTensor*> eligible;
  // Validate every CPU packer's shape before creating Vulkan or reporting work.
  for (const auto& t:file.tensors()) {
    const bool expert=t.shape.size()==3 && t.name.find("_exps.weight")!=t.name.npos;
    if ((!expert && (t.type!=GgufType::Q8_0 || t.shape.size()!=2)) ||
        (expert && t.type!=GgufType::Q8_0 && t.type!=GgufType::NVFP4)) continue;
    if (t.byte_offset>file.mapped_size() || t.byte_size>file.mapped_size()-t.byte_offset)
      return failure("verification tensor outside file");
    if (expert) {
      const bool gate=t.name.find("gate_up")!=t.name.npos;
      const auto raw=std::span(file.data()+t.byte_offset,size_t(t.byte_size));
      if (t.shape[0]%64 || (gate && t.shape[1]%2) ||
          std::ranges::any_of(t.shape, [](auto n) { return n>UINT32_MAX; }) ||
          !valid_xmx_source(raw,uint32_t(t.shape[1]/(gate?2:1)),uint32_t(t.shape[0]/64),
                            uint32_t(t.shape[2]),gate,t.type==GgufType::Q8_0))
        return failure("verification requires complete expert tiles");
    } else if (!t.shape[0] || t.shape[0]%32 || !t.shape[1] || !t.byte_size || t.byte_size%34 ||
               t.byte_size/34>UINT32_MAX/32) {
      return failure("verification requires complete dense Q8 blocks");
    }
    eligible.push_back(&t);
  }
  if (eligible.empty()) return failure("verification found no eligible tensors");
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  ZERO_ASSIGN(gpu,WeightRepack::create(ctx,file));
  uint64_t tensors=0,total=0;
  for (const auto* selected : eligible) {
    const auto& t=*selected;
    const bool expert=t.shape.size()==3;
    const auto raw=std::span(file.data()+t.byte_offset,size_t(t.byte_size));
    const size_t payload_bytes=expert?raw.size():raw.size()/34*32;
    ZERO_ASSIGN(output,Buffer::create(ctx,payload_bytes,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    std::vector<uint8_t> expected;
    uint64_t scale_hash=0;
    if (expert) {
      const bool gate=t.name.find("gate_up")!=t.name.npos;
      const uint32_t rows=uint32_t(t.shape[1]/(gate?2:1)),blocks=uint32_t(t.shape[0]/64),experts=uint32_t(t.shape[2]);
      expected.resize(raw.size());
      if (t.type==GgufType::Q8_0) pack_xmx_q8(raw,expected.data(),rows,blocks,experts,gate);
      else pack_xmx_nvfp4(raw,expected.data(),rows,blocks,experts,gate);
      ZERO_CHECK(gpu->xmx(raw,output,rows,blocks,experts,gate,t.type==GgufType::Q8_0));
    } else {
      ZERO_ASSIGN(reference,pack_q8_rows(raw));
      expected.resize(payload_bytes);
      std::memcpy(expected.data(),reference.payload.data(),payload_bytes);
      ZERO_ASSIGN(scales,Buffer::create(ctx,reference.scales.size()*4,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
      ZERO_CHECK(gpu->split(raw,output,scales,0,raw.size()/34));
      if (std::memcmp(scales.mapped(),reference.scales.data(),scales.size())!=0)
        return failure("GPU/CPU dense scale mismatch: "+t.name,ErrorCode::validation);
      scale_hash=checksum({scales.data<uint8_t>(),size_t(scales.size())});
    }
    if (std::memcmp(output.mapped(),expected.data(),payload_bytes)!=0)
      return failure("GPU/CPU weight mismatch: "+t.name,ErrorCode::validation);
    const auto cpu_hash=checksum(expected),gpu_hash=checksum({output.data<uint8_t>(),payload_bytes});
    if (cpu_hash!=gpu_hash) return failure("GPU/CPU checksum mismatch",ErrorCode::validation);
    std::cout<<t.name<<'\t'<<raw.size()<<'\t'<<cpu_hash<<'\t'<<gpu_hash<<'\t'<<scale_hash<<"\tPASS\n";
    ++tensors; total+=raw.size();
    ZERO_CHECK(file.discard_source_pages(raw));
  }
  std::cout<<"verified_tensors="<<tensors<<" source_bytes="<<total<<'\n';
  return {};
}
}
int main(int argc,char** argv) {
  if (argc!=2) { std::cerr<<"usage: weight_repack_verify MODEL.gguf\n"; return 2; }
  const auto status=verify(argv[1]);
  if (!status) { std::cerr<<status.error().message<<'\n'; return 1; }
}
