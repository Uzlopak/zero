#include "runner/state_rows.hpp"
#include "runner/fit.hpp"

#include "cli/options.hpp"
#include "dflash2/model.hpp"
#include "layers/screen.hpp"
#include "model/tensors.hpp"
#include "runner/expert_file.hpp"
#include "runner/prefill.hpp"
#include "runner/prefill_scratch.hpp"

#include <algorithm>
#include <filesystem>

namespace zero {
namespace {
constexpr uint64_t mib=1u<<20;

// Only the widest graph owns activations. Narrow graphs keep their own
// engram rows and step descriptors.
uint64_t prompt_bytes(const Qwen4Config& c,uint32_t positions,uint64_t row,bool grouped,bool stream,
                      uint32_t parallel,bool reuse_partials=false) {
  const auto widths=Qwen4ZePrefill::widths_for(positions);
  if (widths.empty()) return 0;
  const uint64_t m=std::max(widths.front(),std::min({positions/8*8,widths.front()+64,Qwen4ZePrefill::widths.front()}));
  uint64_t bytes=0;
  const size_t lists=c.experts*(stream?2u:1u);
  const size_t count_rows=stream?c.layers+1:grouped?c.layers:1;
  for (const auto& b:prefill_scratch(c,m,std::max(1u,positions/c.pool),lists,count_rows,reuse_partials))
    bytes+=4*b.capacity*(!stream && shared_prefill_owner(b.name)?1:parallel);
  for (const auto width:widths) bytes+=parallel*(width*(row+20)+32);
  return bytes;
}

[[nodiscard]] Status draft_bytes(FitSizes& s,const CliOptions& o,const Qwen4Config& c,uint32_t parallel) {
  const uint64_t positions=o.context;
  if (o.draft) {
    const auto screen=Qwen4ZeScreen::device_bytes(c.vocab,c.hidden);
    s.draft+=screen+(parallel-1)*Qwen4ZeScreen::scratch_bytes(c.vocab,c.hidden)+parallel*16*mib;
    s.loading+=screen;
  }
  if (!o.drafter.empty()) {
    ZERO_ASSIGN(model,Dflash2Model::open(o.drafter));
    const auto& d=model.config();
    if (d.hidden!=c.hidden || d.vocab!=c.vocab || d.targets.size()!=5 || d.block!=8 || d.rank!=256 ||
        d.heads!=16 || d.kv_heads!=2 || d.head_dim!=128 || d.ff!=6144 || d.conv_group!=16 || d.conv_kernel!=2 ||
        d.layers>1024 || d.window>2048 || d.top_k!=16 || d.mask_id>=d.vocab ||
        std::ranges::any_of(d.targets,[&](uint32_t t){return t>=c.layers-1;}))
      return failure("fit: unsupported DFlash2 configuration",ErrorCode::unsupported);
    const uint64_t h=d.hidden,kv=uint64_t(d.kv_heads)*d.head_dim;
    const uint64_t matrix=h*(d.targets.size()*h+d.rank)+d.layers*h*(2*h+2*kv+3ull*d.ff+4*d.conv_kernel*h/d.conv_group);
    const uint64_t norms=2*h+d.layers*(2*h+2*d.head_dim+4*d.conv_kernel*h);
    const uint64_t ring=2*2048*kv*d.layers;
    const uint64_t taps=qwen4_tap_rows(positions)*h*d.targets.size()*4;
    s.draft+=parallel*(2*matrix+4*(norms+ring+uint64_t(d.vocab)*d.rank)+32*mib);
    // Each sequence uploads a separate drafter. Widened host matrices and
    // the largest narrowed upload exist only while one drafter is loading.
    s.loading+=4*(matrix+norms)+2*d.targets.size()*h*h;
    s.state_start+=parallel*taps;
    s.state_full+=parallel*taps;
  }
  if (o.ngram) s.draft+=parallel*(positions*4+1*mib);
  if (o.draft || !o.drafter.empty() || o.ngram) {
    // All verifier widths from 2 through drafts+1 have independent scratch.
    // The verifier keeps GDN commit inputs and logits for each row.
    const uint64_t rows=o.drafts*(o.drafts+3ull)/2;
    const uint64_t channels=2ull*c.key_heads*c.state_size+c.inner;
    const uint64_t recurrent=uint64_t(std::ranges::count(c.recurrent,true));
    const uint64_t retained=recurrent*(2*channels+c.value_heads+c.inner);
    s.draft+=parallel*rows*(4*(retained+c.vocab+positions/c.pool+c.heads*qwen4_attn_segments*(c.head_dim+2ull))+mib);
  }
  return {};
}
}

Result<FitSizes> estimate_fit(const CliOptions& o,uint32_t parallel) {
  if (!parallel || parallel>8) return failure("fit: --parallel must be 1 to 8");
  ZERO_ASSIGN(file,GgufFile::open(o.gguf));
  ZERO_ASSIGN(c,Qwen4Config::create(file));
  ZERO_CHECK(qwen4_check_tensors(file,c));
  ZERO_ASSIGN(engram,Qwen4Engram::open(o.engram,c));
  if (!o.context || o.context>c.context) return failure("fit: requested context exceeds the model limit or is zero");
  ZERO_CHECK(Qwen4ZePrefill::check(c,c.layers,o.context,8,nullptr));
  const bool nv=o.kv==KvCacheType::nvfp4;
  const uint64_t length=o.context,kv=uint64_t(c.kv_heads)*qwen4_kv_row_bytes(nv);
  if (kv>UINT32_MAX/length || c.layers>65536 || c.value_heads>65536 || c.key_heads>65536 ||
      c.heads!=8ull*c.kv_heads || c.conv_taps!=4 || c.pool!=qwen4_qsa_block || c.indexer_heads!=qwen4_qsa_heads ||
      c.indexer_dim!=qwen4_qsa_width || c.indexer_top_k>UINT32_MAX-4 || c.ple.conv_taps>65536)
    return failure("fit: unsupported model or cache geometry",ErrorCode::unsupported);
  FitSizes s;
  s.layers=c.layers;
  s.min_slots=c.experts_used;
  s.max_slots=c.experts;
  s.page=2*mib;
  bool has_mtp=false;
  for (const auto& t:file.tensors()) {
    bool expert=false;
    if (t.name.starts_with("blk.")) {
      const auto dot=t.name.find('.',4);
      if (dot==t.name.npos) return failure("fit: invalid layer name");
      ZERO_ASSIGN(layer,parse_number<uint32_t>(std::string_view(t.name).substr(4,dot-4),"layer index"));
      if (layer>c.layers || (layer==c.layers && !o.draft)) continue;
      has_mtp|=layer==c.layers;
      expert=layer<c.layers && t.name.ends_with("_exps.weight");
    }
    auto& bytes=expert?s.experts:s.weights;
    if (t.byte_size>UINT64_MAX-bytes) return failure("fit: weight size overflow");
    bytes+=t.byte_size;
  }
  if (o.draft && !has_mtp) return failure("fit: model is missing the MTP block");
  ZERO_ASSIGN(fixed,ExpertCache::startup_bytes(c,c.layers,c.experts_used,false));
  const uint64_t blocks=uint64_t(c.hidden)*c.expert_width/256;
  s.gate_bytes=blocks*136;
  s.down_bytes=blocks*144;
  if (s.experts!=blocks*416*c.experts*c.layers) return failure("fit: unsupported expert tensor layout");
  // Include host staging even for packed experts because direct placement
  // can fall back to staging after Level Zero checks the mapping.
  const auto row=uint64_t(c.ple.heads())*engram.row_bytes();
  const bool grouped=Qwen4ZePrefill::group_layers(parallel>1,nv,!o.mmproj.empty());
  const bool adjacent=parallel==1 && !o.draft && o.drafter.empty() && !o.ngram && o.mmproj.empty() &&
                      adjacent_supported(c,o.context);
  s.prefill=prompt_bytes(c,o.context,row,grouped,false,parallel,adjacent);
  if (adjacent) s.adjacent_prefill=adjacent_bytes(c,row);
  const auto streamed=prompt_bytes(c,o.context,row,grouped,true,parallel,adjacent);
  s.stream_fixed=fixed-3*s.page*c.layers+(streamed-s.prefill);
  const auto packed=ExpertFile::open(file,c,expert_file_path(o.gguf,o.expert_cache_unpacked_path));
  if (!o.expert_cache_unpacked_path.empty() && !packed) {
    if (packed.error().native_code!=ENOENT) return std::unexpected(packed.error());
    std::error_code ec;
    if ((std::filesystem::exists(o.expert_cache_unpacked_path,ec) &&
         !std::filesystem::is_empty(o.expert_cache_unpacked_path,ec)) || ec)
      return failure("fit: expert directory must be new or empty");
    s.stream_loading=32*mib+o.expert_cache_read_threads*2*mib;
  }
  s.reader=packed?(*packed)->scratch_bytes():o.expert_cache_read_threads*2*mib;
  const uint64_t recurrent=uint64_t(std::ranges::count(c.recurrent,true)),attention=c.layers-recurrent+o.draft;
  const uint64_t channels=2ull*c.key_heads*c.state_size+c.inner;
  const uint64_t whole=4*(recurrent*(c.value_heads*uint64_t(c.state_size)*c.state_size+channels*(c.conv_taps-1))+
                           uint64_t(c.hidden)*c.hc_count*(c.ple.conv_taps-1)*c.ple.ngram);
  const uint64_t index=length*qwen4_qsa_width*4,pooled=std::max<uint64_t>(1,length/c.pool)*qwen4_qsa_width*qwen4_qsa_pooled_bytes(nv);
  const auto backing=[&](uint64_t bytes){return parallel==1?bytes:(bytes+s.page-1)/s.page*s.page;};
  s.state_full=parallel*(whole+attention*(2*backing(length*kv)+backing(index)+backing(pooled)));
  s.state_start=parallel==1?s.state_full:parallel*(whole+attention*4*s.page);
  // Two 64 MiB upload slots, allowance for arena tails, module recording
  // and decode work.
  s.workspace=(128+parallel*384ull)*mib;
  // A prefill graph records plain and timed command lists per layer. Allow
  // the native default 1 MiB per list, including segmented streaming lists.
  s.workspace+=parallel*2*mib*c.layers*Qwen4ZePrefill::widths_for(o.context).size();
  // Keep the conservative joint reserve for the shared high-water mark
  // and up to 16 recordings with private gates, samplers and native lists.
  s.joint=parallel>1?16*64*mib:0;
  s.loading=64*mib;
  s.checkpoints=o.checkpoints?o.cache_ram_mib*mib:0;
  if (!o.cache_disk.empty()) s.disk_limit=o.cache_disk_mib*mib;
  // Account for the independent guards in Qwen4Ze::create and ZePagedMemory::grow
  // even when the user requests less additional headroom.
  s.startup_guard=1536*mib+(parallel==1?s.state_full-whole:0)+(o.draft?Qwen4ZeScreen::device_bytes(c.vocab,c.hidden):0);
  s.growth_guard=1024*mib;
  ZERO_CHECK(draft_bytes(s,o,c,parallel));
  // Disk-backed experts record more command lists and were not measured: they keep the allowances above.
  if (nv && o.drafter.empty() && !o.ngram && o.mmproj.empty()) {
    const auto measured=fit_measured_overhead(parallel);
    s.stream_reserve=s.workspace-measured.workspace+s.joint-measured.joint;
    s.workspace=measured.workspace;
    s.joint=measured.joint;
  }
  return s;
}
}
