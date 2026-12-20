#include "qwen-asr/stem.hpp"
#include "qwen-asr/stem_conv1.hpp"
#include "qwen-asr/stem_layout.hpp"
#include "qwen-asr/config.hpp"
#include "format/safetensors.hpp"
#include <bit>
#include <cmath>
#include <cstring>

namespace zero::asr {
namespace {
constexpr size_t elements[]={480*9,480,480*480*9,480,480*480*9,480,896*7680};

uint16_t bf16(float value) {
  const auto bits=std::bit_cast<uint32_t>(value);
  return uint16_t((bits+0x7fffu+((bits>>16)&1u))>>16);
}

std::vector<uint16_t> positions() {
  std::vector<uint16_t> result(13*896);
  const float step=float(std::log(10000.)/447.);
  for (size_t c=0;c<448;++c) {
    const float rate=std::exp(-step*float(c));
    for (size_t t=0;t<13;++t) {
      result[t*896+c]=bf16(std::sin(float(t)*rate));
      result[t*896+c+448]=bf16(std::cos(float(t)*rate));
    }
  }
  return result;
}

// Pack directly from the file mapping. Each SIMD8 lane loads the next output
// channel's pair of BF16 weights. No second device copy of the OIHW tensor.
Status upload(ZeContext& ctx, ZeBuffer& dest, std::span<const uint8_t> source, size_t index) {
  if (index!=2 && index!=4 && index!=6)
    return ctx.copy(dest.mapped(),source.data(),source.size());
  const size_t channels=index==6 ? 896 : 480, taps=index==6 ? 1 : 9, depth=index==6 ? 7680 : 480;
  constexpr size_t tile=128;
  std::vector<uint16_t> packed(tile*channels);
  for (size_t tap=0;tap<taps;++tap) for (size_t base=0;base<depth;base+=tile) {
    const size_t n=std::min(tile,depth-base);
    for (size_t c=0;c<channels;++c) for (size_t k=0;k<n;++k) {
      const auto offset=((c*depth+base+k)*taps+tap)*2;
      std::memcpy(&packed[(k/2*channels+c)*2+k%2],source.data()+offset,2);
    }
    ZERO_CHECK(ctx.copy(dest.data<uint16_t>()+(tap*depth+base)*channels,packed.data(),n*channels*2));
  }
  return {};
}
}

Result<StemTensors> stem_tensors(const SafeTensorsFile& file) {
  ZERO_CHECK(validate_weights(file));
  StemTensors result;
  constexpr const char* names[]={"conv2d1.weight","conv2d1.bias","conv2d2.weight","conv2d2.bias",
                                 "conv2d3.weight","conv2d3.bias","conv_out.weight"};
  for (size_t i=0;i<result.size();++i) {
    ZERO_ASSIGN(t,file.find(std::string("thinker.audio_tower.")+names[i]));
    result[i]=t->bytes;
  }
  return result;
}

Result<Stem> Stem::create(ZeContext& ctx, const std::string& dir, const StemTensors& tensors) {
  for (size_t i=0;i<tensors.size();++i)
    if (tensors[i].size()!=elements[i]*2) return failure("invalid ASR stem tensor size",ErrorCode::validation);
  ZERO_ASSIGN(input,Qwen4ZeKernel::load(ctx,dir,"asr_stem_input"));
  ZERO_ASSIGN(conv,Qwen4ZeKernel::load(ctx,dir,"asr_stem_conv_tile"));
  ZERO_ASSIGN(project,Qwen4ZeKernel::load(ctx,dir,"asr_stem_project8"));
  ZERO_ASSIGN(single,Qwen4ZeKernel::load(ctx,dir,"asr_stem_project1"));
  for (auto k:{&input.kernel,&conv.kernel,&project.kernel,&single.kernel})
    if (k->info().spill_bytes || k->info().private_bytes || k->info().subgroup_size!=8)
      return failure("ASR stem requires spill-free SIMD8 kernels",ErrorCode::unsupported);
  Stem result(std::move(input),std::move(conv),std::move(project),std::move(single));
  const auto allocate=[&](size_t bytes){return ZeBuffer::create(ctx,bytes,ZeMemory::device_unfilled);};
  for (size_t i=0;i<tensors.size();++i) {
    ZERO_ASSIGN(buffer,allocate(tensors[i].size()));
    ZERO_CHECK(upload(ctx,buffer,tensors[i],i));
    buffer.mark_weights();
    result.weights_[i]=std::move(buffer);
  }
  const auto pos=positions();
  ZERO_ASSIGN(p,allocate(pos.size()*2));
  ZERO_ASSIGN(g,allocate(stem_gelu().size_bytes()));
  ZERO_CHECK(ctx.copy(p.mapped(),pos.data(),p.size()));
  ZERO_CHECK(ctx.copy(g.mapped(),stem_gelu().data(),g.size()));
  ZERO_ASSIGN(first,allocate(50*64*480*2));
  ZERO_ASSIGN(second,allocate(25*32*480*2));
  result.positions_=std::move(p);
  result.gelu_=std::move(g);
  result.first_=std::move(first);
  result.second_=std::move(second);
  return result;
}

Status Stem::record(ZeBatch& batch, const ZeBuffer& mel, const ZeBuffer& output, uint32_t frames, uint32_t skip_rows) const {
  ZERO_ASSIGN(rows,encoder_rows(frames));
  if (skip_rows>=rows || skip_rows%104) return failure("invalid ASR stem window offset");
  rows-=skip_rows;
  const auto src=reinterpret_cast<uintptr_t>(mel.mapped()), dst=reinterpret_cast<uintptr_t>(output.mapped());
  const bool overlap=src<=dst ? dst-src<size_t(frames)*512 : src-dst<size_t(rows)*896*2;
  if (!frames || rows>65536 || mel.size()/512<frames || output.size()/(896*2)<rows ||
      mel.size()>UINT32_MAX || output.size()>UINT32_MAX || src%4 || dst%2 || overlap ||
      mel.allocation_context()!=first_.allocation_context() || output.allocation_context()!=first_.allocation_context())
    return failure("invalid ASR stem dimensions or buffers",ErrorCode::validation);
  ZERO_ASSIGN(plan,stem_layout(frames,65536/13+1));
  uint32_t first=0;
  const auto& w=weights_;
  for (const auto& chunk:plan.chunks) {
    if (chunk.input_offset<(skip_rows/104)*800) continue;
    batch.set_section("asr.stem."+std::to_string(chunk.input_offset/100));
    ZERO_CHECK(record_stem_conv1(batch,input_.kernel,mel,w[0],w[1],gelu_,first_,frames,
                                 chunk.input_offset,chunk.conv1_required));
    ZERO_CHECK(batch.add("asr_stem_conv2",conv_.kernel,{5,4,chunk.conv2_required},{48,1,1},
        {first_,w[2],w[3],gelu_,second_,ZeArg::u32(64),ZeArg::u32(chunk.conv1_required)}));
    ZERO_CHECK(batch.add("asr_stem_conv3",conv_.kernel,{5,2,chunk.live_rows},{48,1,1},
        {second_,w[4],w[5],gelu_,first_,ZeArg::u32(32),ZeArg::u32(chunk.conv2_required)}));
    if (rows==1 && !skip_rows) {
      ZERO_CHECK(batch.add("asr_stem_project1",single_.kernel,{112,1,1},{8,8,1},
          {first_,w[6],positions_,output}));
    } else ZERO_CHECK(batch.add("asr_stem_project8",project_.kernel,{112,1,(chunk.live_rows+7)/8},{8,8,1},
        {first_,w[6],positions_,output,ZeArg::u32(first),ZeArg::u32(chunk.live_rows)}));
    first+=chunk.live_rows;
  }
  return {};
}
}
