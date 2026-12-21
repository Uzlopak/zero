// Opt-in real-model check. Exercise both chunk schedules, the projected row
// cache, a fresh sequence after reset and a divergent reply after a prompt backup.
#include "cli/qwen4_prompt.hpp"
#include "model/projector.hpp"
#include "runner/ze.hpp"
#include <algorithm>
#include <bit>
#include <fstream>
#include <iostream>

namespace {
using namespace zero;
[[nodiscard]] Result<std::vector<uint32_t>> bits(Qwen4Ze& gpu) {
  ZERO_ASSIGN(logits,gpu.logits());
  std::vector<uint32_t> out;
  for (const float x:logits) out.push_back(std::bit_cast<uint32_t>(x));
  ZERO_ASSIGN(token,gpu.selected());
  out.push_back(uint32_t(token));
  return out;
}

void report(Qwen4Ze& gpu,const char* stage) {
  for (const auto& [name,cost]:gpu.profile()) std::cout<<stage<<" "<<cost.ms<<" "<<name<<'\n';
  gpu.clear_profile();
}

// Start inside the image and end in text. Also inspect the next decode to
// detect padded rows accidentally advancing recurrent state or the KV cursor.
[[nodiscard]] Status check_tails(Qwen4Ze& gpu,const VisionPrompt& plan,std::span<const uint32_t> tokens) {
  if (plan.identity.spans.size()!=1) return failure("expected one visual span");
  const auto& span=plan.identity.spans.front();
  const size_t rows=size_t(span.width)*span.height;
  const size_t start=span.start+rows-std::min<size_t>(rows,3);
  if (!start || start>tokens.size() || tokens.size()-start<8) return failure("missing visual tail test rows");
  gpu.reset();
  ZERO_CHECK(gpu.set_vision(plan));
  ZERO_CHECK(gpu.prefill_only(tokens.first(start),8));
  ZERO_ASSIGN(saved,gpu.keep_vision());
  if (!saved) return failure("insufficient space for tail test snapshot");
  const auto tail=tokens.subspan(start,8);
  std::vector<std::vector<uint32_t>> reference;
  for (const uint32_t token:tail) {
    ZERO_CHECK(gpu.forward(token));
    ZERO_ASSIGN(row,bits(gpu));
    reference.push_back(std::move(row));
  }
  // Replay each tail alone, then with the preceding full tile in the same
  // graph. Both schedules must end at exactly the same recurrent/KV state.
  for (size_t tile:{0u,8u}) {
    if (tile>=start) continue;
    if (tile) {
      gpu.reset();
      ZERO_CHECK(gpu.set_vision(plan));
      ZERO_CHECK(gpu.prefill_only(tokens.first(start-tile),tile+tail.size()));
      ZERO_ASSIGN(kept,gpu.keep_vision());
      if (!kept) return failure("insufficient space for partial tile snapshot");
    }
    for (size_t n=tile?1:2;n<tail.size();++n) {
      ZERO_CHECK(gpu.restore_vision(start-tile));
      ZERO_CHECK(gpu.prefill(tokens.subspan(start-tile,tile+n)));
      ZERO_ASSIGN(last,bits(gpu));
      ZERO_CHECK(gpu.forward(tail[n]));
      ZERO_ASSIGN(next,bits(gpu));
      if (last!=reference[n-1] || next!=reference[n])
        return failure("visual tail or next decode differed at width "+std::to_string(tile+n));
    }
  }
  return {};
}

[[nodiscard]] Status check_mtp(Qwen4Ze& gpu,const VisionPrompt& plan,std::span<const uint32_t> tokens) {
  gpu.reset();
  ZERO_CHECK(gpu.set_vision(plan));
  ZERO_CHECK(gpu.set_sampling(0,1,42));
  ZERO_CHECK(gpu.prefill(tokens));
  ZERO_ASSIGN(first,gpu.selected());
  ZERO_ASSIGN(saved,gpu.keep_vision());
  if (!saved) return failure("insufficient space for MTP snapshot");
  std::vector<uint32_t> expected{uint32_t(first)};
  while (expected.size()<17) {
    ZERO_CHECK(gpu.forward(expected.back()));
    ZERO_ASSIGN(next,gpu.selected());
    expected.push_back(uint32_t(next));
  }
  ZERO_CHECK(gpu.forward(77));
  ZERO_ASSIGN(reference,bits(gpu));
  const auto before=gpu.drafted();
  for (uint32_t cap:{1u,2u,3u}) {
    ZERO_CHECK(gpu.restore_vision(tokens.size()));
    size_t i=0;
    while (i+1<expected.size()) {
      ZERO_ASSIGN(known,gpu.speculate(expected[i],std::min(cap,uint32_t(expected.size()-i-2))));
      if (known.empty() || known.size()>expected.size()-i-1 ||
          !std::equal(known.begin(),known.end(),expected.begin()+i+1))
        return failure("visual MTP changed the continuation at "+std::to_string(i));
      i+=known.size();
    }
    // A speculative selection need not expose logits. Replay a fixed final token instead.
    ZERO_CHECK(gpu.forward(77));
    ZERO_ASSIGN(actual,bits(gpu));
    if (actual!=reference) return failure("visual MTP changed continuation logits at cap "+std::to_string(cap));
  }
  if (gpu.drafted()==before) return failure("no visual MTP proposals");
  std::cout<<"visual MTP widths 1-3 matched ordinary tokens and continuation logits\n";
  return {};
}

[[nodiscard]] Status run(int argc,char** argv) {
  if (argc<6) return failure("usage: vision_check MODEL PLE MMPROJ KERNEL_DIR [--mtp|--mtp-nvfp4] IMAGE [IMAGE ...]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  Qwen4ZeOptions options;
  options.positions=1024;
  const std::string_view mode=argv[5];
  options.draft=mode=="--mtp" || mode=="--mtp-nvfp4";
  if (options.draft) { options.drafts=3; options.adaptive=false; }
  options.nvfp4_kv=mode=="--mtp-nvfp4";
  if (options.draft && argc<7) return failure("missing MTP test image");
  options.max_expert_cache=options.draft?0:16;
  options.model_path=argv[1];
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[4],options));
  ZERO_ASSIGN(projector,Projector::open_device(argv[3],file,config,tokenizer,options.positions,gpu->vision_context(),argv[4]));
  ZERO_ASSIGN(ids,qwen4_prompt(tokenizer,"Describe the image in one sentence.",true,1));
  const std::vector<int32_t> input(ids.begin(),ids.end());
  for (int i=options.draft?6:5;i<argc;++i) {
    std::ifstream in(argv[i],std::ios::binary|std::ios::ate);
    const auto size=in.tellg();
    if (size<=0 || size>std::streamoff(max_image_bytes)) return failure("invalid image size");
    ImageBytes image(static_cast<size_t>(size));
    if (!in.seekg(0).read(reinterpret_cast<char*>(image.data()),size)) return failure("cannot read image");
    std::vector<uint32_t> expected;
    for (unsigned pass=0;pass<3;++pass) {
      ZERO_ASSIGN(plan,projector->prepare(input,{&image,1},true));
      const std::vector<uint32_t> tokens(plan.tokens.begin(),plan.tokens.end());
      if (tokens.size()<2 || tokens.size()+1>=options.positions) return failure("invalid test prompt length");
      if (options.draft) {
        ZERO_CHECK(check_mtp(*gpu,plan,tokens));
        break;
      }
      gpu->reset();
      ZERO_CHECK(gpu->set_vision(plan));
      gpu->enable_profile(pass==2);
      gpu->clear_profile();
      if (!pass) {
        const size_t head=(tokens.size()-1)/8*8;
        if (head) ZERO_CHECK(gpu->prefill_only(std::span(tokens).first(head),tokens.size()-head));
        for (size_t j=head;j+1<tokens.size();++j)
          ZERO_CHECK(gpu->prefill_only(std::span(tokens).subspan(j,1),tokens.size()-j-1));
        ZERO_CHECK(gpu->prefill(std::span(tokens).last(1)));
      } else ZERO_CHECK(gpu->prefill(tokens));
      ZERO_ASSIGN(actual,bits(*gpu));
      if (!pass) expected=actual;
      if (actual!=expected) return failure("prompt logits or selection differ");
      if (pass==2) {
        if (std::has_single_bit(config.experts_used) && !gpu->profile().contains("vision_expert_rank"))
          return failure("visual prefill did not rank streamed experts");
        report(*gpu,"pp");
      }
      ZERO_ASSIGN(kept,gpu->keep_vision());
      if (!kept) return failure("insufficient space for test snapshot");
      ZERO_CHECK(gpu->forward(actual.back()));
      ZERO_ASSIGN(next,bits(*gpu));
      if (pass==2) {
        const auto& profile=gpu->profile();
        if (config.expert_width==512 && (!profile.contains("moe_iq4xs_row") ||
            !profile.contains("moe_q4k_row") || profile.contains("moe_iq4xs_joint")))
          return failure("visual decode did not use physical expert slots for row projections");
        report(*gpu,"tg");
      }
      gpu->enable_profile(false);
      ZERO_CHECK(gpu->restore_vision(tokens.size()));
      ZERO_CHECK(gpu->forward(tokens.back()));
      ZERO_CHECK(gpu->restore_vision(tokens.size()));
      ZERO_CHECK(gpu->forward(actual.back()));
      ZERO_ASSIGN(replayed,bits(*gpu));
      if (next!=replayed) return failure("restoring the visual prompt changed decode logits or selection");
      if (pass==2) {
        ZERO_CHECK(check_tails(*gpu,plan,tokens));
        std::cout<<tokens.size()<<" tokens, "<<actual.size()-1<<" logits and selection matched, visual tails checked\n";
      }
    }
  }
  return {};
}
}

int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}
