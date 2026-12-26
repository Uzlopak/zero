#include "runner/grammar.hpp"
#include "runner/model_sampler.hpp"

#include <array>
#include <limits>

namespace zero {
Result<std::unique_ptr<Qwen4ZeGrammar>> Qwen4ZeGrammar::create(ZeContext& context, const std::string& directory,
    std::span<const GrammarToken> vocabulary) {
  if (vocabulary.empty() || vocabulary.size() > size_t(INT32_MAX)) return failure("invalid grammar vocabulary size");
  auto out = std::unique_ptr<Qwen4ZeGrammar>(new Qwen4ZeGrammar(context));
  out->directory_ = directory;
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
Status Qwen4ZeGrammar::force(std::optional<uint32_t> token) {
  if (!token && !forced_) return {};
  if (token) {
    if (forced_ || *token>=vocab_) return failure("invalid forced token");
    resume_=enabled_;
    if (!enabled_) {
      // One live state accepts any bytes. The device token table below
      // permits only the closing marker, including its whole spelling.
      ByteGrammar open;
      open.words.resize(4+2*257);
      open.words[0]=2;open.words[1]=1;open.words[5]=1;
      std::fill_n(open.words.end()-256,256,1u);
      ZERO_CHECK(configure(&open));
    }
    if (!single_) {
      ZERO_ASSIGN(table,ZeBuffer::create(context_,metadata_.size(),ZeMemory::device));
      single_.emplace(std::move(table));
    }
    ZERO_CHECK(context_.fill_zero(single_->mapped(),single_->size()));
    const auto at=size_t(*token)*3;
    ZERO_CHECK(context_.copy(single_->data<uint32_t>()+at,metadata_.data<uint32_t>()+at,12));
  }
  // Keep the live DFA and its state. The same GPU commit that selects the
  // closing marker advances a constrained reply to the answer grammar.
  const auto table=uint64_t(reinterpret_cast<uintptr_t>(token?single_->mapped():metadata_.mapped()));
  ZERO_CHECK(context_.copy(control_.data<uint64_t>()+1,&table,sizeof table));
  forced_=token.has_value();
  if (!forced_) enabled_=resume_;
  return {};
}
namespace {
constexpr uint32_t stack_workers=2048;
}
Status Qwen4ZeGrammar::reset_program(const ByteGrammar& program) {
  if (!stack_) return context_.copy(state_.mapped(),&program.words[1],4);
  // grammar_stack.cl uses nine configuration rows, a shared return-frame
  // arena and an independent search workspace per mask worker.
  if (!workspace_.size()) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context_,directory_,"grammar_stack"));
    const auto& info=kernel.kernel.info();
    if (info.subgroup_size!=8 || info.registers!=128 || info.spill_bytes || info.private_bytes)
      return failure("stack grammar kernel exceeds its SIMD8/128-register/no-spill contract",ErrorCode::validation);
    constexpr size_t words=1+9*2050+2*4194304+size_t(stack_workers)*8192;
    ZERO_ASSIGN(workspace,ZeBuffer::create(context_,words*4,ZeMemory::device));
    workspace_=std::move(workspace);
    kernels_.emplace("grammar_stack",std::move(kernel));
  }
  const std::array<uint32_t,5> initial{0,1,0,program.words[1],0};
  return context_.copy(workspace_.mapped(),initial.data(),sizeof initial);
}

Status Qwen4ZeGrammar::configure(const ByteGrammar* program) {
  if (forced_) ZERO_CHECK(force({}));
  enabled_ = false;
  if (!program) return {};
  const auto& words = program->words;
  // A server shares an immutable program across turns. A live owner prevents
  // an allocator reusing a freed address from matching an older upload.
  if (const auto prior=uploaded_.lock(); prior && prior.get()==program) {
    ZERO_CHECK(reset_program(*program));
    enabled_ = true;
    return {};
  }
  uploaded_.reset();
  stack_=program->stack();
  if (!(stack_?program->valid_stack(vocab_):program->valid())) return failure("invalid GPU grammar program");
  counted_ = words[2]==1;
  ZERO_CHECK(reset_program(*program));
  if (counted_) {
    for (const char* name : {"grammar_counted_prefix","grammar_counted_mask","grammar_counted_commit"}) {
      if (kernels_.contains(name)) continue;
      ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context_,directory_,name));
      const auto& info=kernel.kernel.info();
      if (info.subgroup_size!=8 || info.registers!=128 || info.spill_bytes || info.private_bytes)
        return failure("counted grammar kernel exceeds its SIMD8/128-register/no-spill contract",ErrorCode::validation);
      kernels_.emplace(name,std::move(kernel));
    }
  }
  ZERO_ASSIGN(device,ZeBuffer::create(context_,words.size()*4,ZeMemory::device));
  ZERO_CHECK(context_.copy(device.mapped(),words.data(),device.size()));
  const std::array<uint64_t,4> control{uint64_t(reinterpret_cast<uintptr_t>(device.mapped())),
      uint64_t(reinterpret_cast<uintptr_t>(metadata_.mapped())),uint64_t(reinterpret_cast<uintptr_t>(bytes_.mapped())),
      uint64_t(reinterpret_cast<uintptr_t>(stack_?workspace_.mapped():state_.mapped()))};
  ZERO_CHECK(context_.copy(control_.mapped(),control.data(),sizeof(control)));
  program_ = std::move(device);
  uploaded_ = program->weak_from_this();
  enabled_ = true;
  return {};
}
Status Qwen4ZeGrammar::record(ZeBatch& batch,const Buffers& b,uint32_t rows,ZeGate& sampling) {
  if (!enabled() || !rows || rows>8) return failure("invalid GPU grammar selection shape");
  const uint32_t tiles=(vocab_+1023)/1024, chunks=(vocab_+kSampleChunk-1)/kSampleChunk;
  if (b.logits.size()<size_t(rows)*vocab_*4 || b.partials.size()<size_t(rows)*tiles*8 ||
      b.picks.size()<(rows==1?40:size_t(rows)*64) || b.params.size()<size_t(rows)*16 ||
      b.sampled.size()<(rows==1?4:size_t(rows)*16) || b.sample_partials.size()<size_t(rows)*chunks*kSampleBins*4 ||
      b.ids.size()<size_t(rows)*4) return failure("incomplete GPU grammar selection buffers");
  const auto u=[](uint32_t value){return ZeArg::u32(value);};
  const auto stack_pass=[&](uint32_t mode) {
    return batch.add("grammar_stack",kernels_.at("grammar_stack").kernel,{mode==1?stack_workers/128:1,1,1},{128,1,1},
        {control_,b.ids,b.logits,b.picks,b.sampled,sampling.args,u(vocab_),u(rows),u(mode)});
  };
  if (enabled_ && stack_) {
    ZERO_CHECK(stack_pass(0));
    ZERO_CHECK(stack_pass(1));
  } else if (enabled_) {
    ZERO_CHECK(batch.add("grammar_prefix",kernels_.at(counted_?"grammar_counted_prefix":"grammar_prefix").kernel,{1,1,1},{8,1,1},
        {control_,b.ids,row_states_,u(vocab_),u(rows)}));
    ZERO_CHECK(batch.add("grammar_mask",kernels_.at(counted_?"grammar_counted_mask":"grammar_mask").kernel,{(vocab_+127)/128,rows,1},{128,1,1},
        {control_,row_states_,b.logits,u(vocab_),u(rows)}));
  }
  if (filters_) {
    const auto& shortlist=kernels_.at("sampler_shortlist").kernel;
    if (use_advanced_) {
      const auto& chain=kernels_.at("sampler_chain").kernel;
      ZERO_CHECK(batch.add("sampling_bias",chain,{rows,kSamplerBlocks,1},{256,1,1},
          {b.logits,settings_,control_,bias_,u(vocab_),u(rows),u(kBasicFilterSlot)}));
      ZERO_CHECK(advanced_->record(batch,chain,shortlist,b.logits,rows));
    } else {
      ZERO_CHECK(batch.add("sampler_shortlist",shortlist,{rows,1,1},{256,1,1},
          {b.logits,settings_,bias_,u(vocab_),u(0)}));
    }
  }
  for(uint32_t pass=0;pass<2;++pass)
    ZERO_CHECK(batch.add("greedy",kernels_.at("greedy").kernel,{pass?1:tiles,rows,1},{8,1,1},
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
  if (filters_) ZERO_CHECK(batch.add("sampling_report",kernels_.at("sampling_report").kernel,{rows,1,1},{256,1,1},
      {b.logits,settings_,b.picks,b.sampled,sampling.args,b.ids,reports_,u(vocab_),u(rows),u(!enabled_)}));
  if (!enabled_) return {};
  if (stack_) return stack_pass(2);
  return batch.add("grammar_commit",kernels_.at(counted_?"grammar_counted_commit":"grammar_commit").kernel,{1,1,1},{8,1,1},
      {control_,row_states_,b.picks,b.sampled,sampling.args,b.ids,u(vocab_),u(rows)});
}
}
