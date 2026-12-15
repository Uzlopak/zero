#include "runner/grammar.hpp"
#include "cli/model_sampler.hpp"

#include <array>
#include <limits>

namespace zero {
Result<std::unique_ptr<Qwen4ZeGrammar>> Qwen4ZeGrammar::create(ZeContext& context, const std::string& directory,
    std::span<const GrammarToken> vocabulary) {
  if (vocabulary.empty() || vocabulary.size() > size_t(INT32_MAX)) return failure("invalid grammar vocabulary size");
  auto out = std::unique_ptr<Qwen4ZeGrammar>(new Qwen4ZeGrammar(context));
  out->vocab_ = uint32_t(vocabulary.size());
  for (const char* name : {"grammar_prefix","grammar_mask","grammar_commit","greedy","sample"}) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    const auto& info = kernel.kernel.info();
    if (std::string_view(name).starts_with("grammar_") &&
        (info.subgroup_size != 8 || info.registers != 128 || info.spill_bytes || info.private_bytes))
      return failure("GPU grammar kernel exceeds its SIMD8/128-register/no-spill contract",ErrorCode::validation);
    out->kernels_.emplace(name,std::move(kernel));
  }
  std::vector<uint32_t> metadata;
  std::vector<uint8_t> bytes;
  bool terminal = false;
  for (const auto& token : vocabulary) {
    if (token.kind > 2 || token.bytes.size() > size_t(UINT32_MAX) - bytes.size()) return failure("invalid grammar token bytes");
    const uint32_t kind = token.bytes.empty() && token.kind == 0 ? 2 : token.kind;
    terminal |= kind == 1;
    metadata.insert(metadata.end(),{uint32_t(bytes.size()),kind == 0 ? uint32_t(token.bytes.size()) : 0u,kind});
    if (kind == 0) bytes.insert(bytes.end(),token.bytes.begin(),token.bytes.end());
  }
  if (!terminal) return failure("a grammar vocabulary needs an end-of-sequence token");
  if (bytes.empty()) bytes.push_back(0);
  const auto allocate = [&](ZeBuffer& buffer,size_t size)->Status {
    ZERO_ASSIGN(made,ZeBuffer::create(context,size,ZeMemory::device)); buffer=std::move(made); return {};
  };
  ZERO_CHECK(allocate(out->control_,4*8)); ZERO_CHECK(allocate(out->state_,4)); ZERO_CHECK(allocate(out->row_states_,8*4));
  ZERO_CHECK(allocate(out->metadata_,metadata.size()*4)); ZERO_CHECK(allocate(out->bytes_,bytes.size()));
  ZERO_CHECK(context.copy(out->metadata_.mapped(),metadata.data(),out->metadata_.size()));
  ZERO_CHECK(context.copy(out->bytes_.mapped(),bytes.data(),out->bytes_.size()));
  return out;
}
Status Qwen4ZeGrammar::configure(const ByteGrammar* program) {
  enabled_ = false;
  if (!program) return {};
  const auto& words = program->words;
  if (words.size() < 4 || !words[0] || words[0] > 8193 || !words[1] || words[1] >= words[0] ||
      words.size() != 4 + size_t(words[0])*257) return failure("invalid GPU grammar program");
  for (size_t i=4;i<4+words[0];++i) if (words[i]>1 || (i==4 && words[i])) return failure("invalid GPU grammar acceptance flags");
  for (size_t i=4+words[0];i<words.size();++i) if (words[i]>=words[0]) return failure("invalid GPU grammar transition");
  ZERO_ASSIGN(device,ZeBuffer::create(context_,words.size()*4,ZeMemory::device));
  ZERO_CHECK(context_.copy(device.mapped(),words.data(),device.size()));
  const std::array<uint64_t,4> control{uint64_t(reinterpret_cast<uintptr_t>(device.mapped())),
      uint64_t(reinterpret_cast<uintptr_t>(metadata_.mapped())),uint64_t(reinterpret_cast<uintptr_t>(bytes_.mapped())),
      uint64_t(reinterpret_cast<uintptr_t>(state_.mapped()))};
  ZERO_CHECK(context_.copy(control_.mapped(),control.data(),sizeof(control)));
  ZERO_CHECK(context_.copy(state_.mapped(),&words[1],4));
  program_ = std::move(device); enabled_ = true;
  return {};
}
Status Qwen4ZeGrammar::record(ZeBatch& batch,const Buffers& b,uint32_t rows,ZeGate& sampling) {
  if (!enabled_ || !rows || rows>8) return failure("invalid GPU grammar selection shape");
  const uint32_t tiles=(vocab_+1023)/1024, chunks=(vocab_+kSampleChunk-1)/kSampleChunk;
  if (b.logits.size()<size_t(rows)*vocab_*4 || b.partials.size()<size_t(rows)*tiles*8 ||
      b.picks.size()<(rows==1?40:size_t(rows)*64) || b.params.size()<size_t(rows)*16 ||
      b.sampled.size()<(rows==1?4:size_t(rows)*16) || b.sample_partials.size()<size_t(rows)*chunks*kSampleBins*4 ||
      b.ids.size()<size_t(rows)*4) return failure("incomplete GPU grammar selection buffers");
  const auto u=[](uint32_t value){return ZeArg::u32(value);};
  ZERO_CHECK(batch.add("grammar_prefix",kernels_.at("grammar_prefix").kernel,{1,1,1},{8,1,1},
      {control_,b.ids,row_states_,u(vocab_),u(rows)}));
  ZERO_CHECK(batch.add("grammar_mask",kernels_.at("grammar_mask").kernel,{(vocab_+127)/128,rows,1},{128,1,1},
      {control_,row_states_,b.logits,u(vocab_),u(rows)}));
  for(uint32_t pass=0;pass<2;++pass)
    ZERO_CHECK(batch.add("greedy",kernels_.at("greedy").kernel,{pass?1:tiles,rows,1},{128,1,1},
        {b.logits,b.partials,b.picks,u(vocab_),u(pass),u(tiles)}));
  const auto pass=[&](uint32_t mode,uint32_t groups) {
    return batch.add("sample",kernels_.at("sample").kernel,{groups,rows,1},{128,1,1},
        {b.logits,b.picks,b.sample_partials,b.params,b.sampled,u(vocab_),u(mode)});
  };
  batch.set_gate(&sampling);
  ZERO_CHECK(pass(0,1));
  for(uint32_t round=0;round<6;++round){ZERO_CHECK(pass(1,chunks));ZERO_CHECK(pass(2,1));}
  ZERO_CHECK(pass(3,chunks));ZERO_CHECK(pass(4,1));ZERO_CHECK(pass(5,1));
  batch.set_gate(nullptr);
  return batch.add("grammar_commit",kernels_.at("grammar_commit").kernel,{1,1,1},{8,1,1},
      {control_,row_states_,b.picks,b.sampled,sampling.args,b.ids,u(vocab_),u(rows)});
}
}
