#include "bench/agent_inspect.hpp"
#include "bench/agent_memory.hpp"
#include "serve/backend.hpp"
#include "serve/slot_control.hpp"
#include <format>
#include <iostream>

namespace zero::agent {
namespace {
#ifdef ZERO_AGENT_LEDGER
constexpr bool diagnostics=true;
#else
constexpr bool diagnostics=false;
#endif
Status execute(int argc,char** argv) {
  if(argc==5 && std::string_view(argv[1])=="--fixture") {
    ZERO_ASSIGN(prefix,parse_number<uint32_t>(argv[3],"prefix"));
    ZERO_ASSIGN(branches,parse_number<uint32_t>(argv[4],"branches"));
    ZERO_ASSIGN(json,fixture(argv[2],prefix,branches));
    ZERO_CHECK(parse_trace(json));
    std::cout<<json<<'\n';
    return {};
  }
  if(argc<6) return failure("expected --fixture NAME PREFIX BRANCHES or MODEL PLE SLOTS CONTEXT TRACE "
                            "[--eviction lru|saved|recent|rebuild] [--parking off|eager|displace|spare] [--prefill-chunk N] [--adaptive-prefill 0|256|512] [--slices-only] [--growth-window 0|1|32] [--closed] [--prefix-tree] [--share-prefill] [--device-kv-copy|--force-shared-kv] [--placement periodic|observed|turns|tail|space64|space256|cap3] [--longest-usable|--estimated-time] [--ram MIB] [--verify DIR [--split-seeds]] [--disk DIR] [--start-prompt-cache [--start-cache-dir DIR]] [--draft|--model-draft DIR] [--expert-cache-max-slots N] [--mmproj FILE] or MODEL PLE 2 512 --oracle LOGITS");
  ZERO_ASSIGN(slots,parse_number<uint32_t>(argv[3],"slots"));
  ZERO_ASSIGN(context,parse_number<uint32_t>(argv[4],"context"));
  if(!slots || slots>8 || !context) return failure("invalid slots or context");
  const bool check=std::string_view(argv[5])=="--oracle";
  bool slices_only=false,closed=false,split_seeds=false,tree=false,share=false,device_copy=false,force_shared=false;
  std::string_view placement,parking,eviction;
  auto routing=serve::ResumePolicy::token_match;
  uint32_t ram=2048,chunk=0;
  std::optional<size_t> growth_window,adaptive;
  std::string disk,projector,verify_dir,start_dir,drafter;
  bool start=false,draft=false;
  std::string expert_slots="0";  // correctness runs only: timing needs every expert resident
  Trace trace;
  if(check) {
    if(argc!=7 || slots!=2 || context<340 || !diagnostics) return failure("use the diagnostic binary for --oracle LOGITS with 2 slots");
  } else {
    ZERO_ASSIGN(json,read_trace(argv[5]));
    ZERO_ASSIGN(parsed,parse_trace(json));trace=std::move(parsed);
    for(int i=6;i<argc;++i) {
      const std::string_view flag=argv[i];
      if(flag=="--closed") closed=true;
      else if(flag=="--slices-only") slices_only=true;
      else if(flag=="--eviction" && i+1<argc) {
        if (!eviction.empty()) return failure("select one eviction policy");
        eviction=argv[++i];
        if (eviction!="lru" && eviction!="saved" && eviction!="recent" && eviction!="rebuild")
          return failure("eviction requires lru, saved, recent or rebuild");
      }
      else if(flag=="--parking" && i+1<argc) {
        if (!parking.empty()) return failure("select one parking policy");
        parking=argv[++i];
        if (parking!="off" && parking!="eager" && parking!="displace" && parking!="spare")
          return failure("parking requires off, eager, displace or spare");
      }
      else if(flag=="--adaptive-prefill" && i+1<argc) {
        ZERO_ASSIGN(n,parse_number<size_t>(argv[++i],"contended prefill"));
        if (n!=0 && n!=256 && n!=512) return failure("adaptive prefill must be 0, 256 or 512");
        adaptive=n;
      }
      else if(flag=="--prefill-chunk" && i+1<argc) {
        ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],"prefill chunk"));
        if (!n || n>1024) return failure("prefill chunk must be between 1 and 1024");
        chunk=n;
      }
      else if(flag=="--growth-window" && i+1<argc) {
        ZERO_ASSIGN(n,parse_number<size_t>(argv[++i],"growth window"));
        if (n!=0 && n!=1 && n!=32) return failure("growth window must be 0, 1 or 32");
        growth_window=n;
      }
      else if(flag=="--prefix-tree") tree=true;
      else if(flag=="--share-prefill") share=true;
      else if(flag=="--device-kv-copy") device_copy=true;
      else if(flag=="--force-shared-kv") force_shared=true;
      else if(flag=="--observed-forks" || (flag=="--placement" && i+1<argc)) {
        if (!placement.empty()) return failure("select one checkpoint placement policy");
        placement=flag=="--observed-forks"?"observed":argv[++i];
        if (placement!="periodic" && placement!="observed" && placement!="turns" && placement!="tail" &&
            placement!="space64" && placement!="space256" && placement!="cap3")
          return failure("unknown checkpoint placement policy");
      }
      else if(flag=="--split-seeds") split_seeds=true;
      else if(flag=="--longest-usable" || flag=="--estimated-time") {
        if(routing!=serve::ResumePolicy::token_match) return failure("select one routing policy");
        routing=flag=="--longest-usable"?serve::ResumePolicy::longest_usable:serve::ResumePolicy::estimated_time;
      }
      else if(flag=="--ram" && i+1<argc) {
        ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],"RAM MiB"));ram=n;
      } else if(flag=="--disk" && i+1<argc) disk=argv[++i];
      else if(flag=="--start-prompt-cache") start=true;
      else if(flag=="--start-cache-dir" && i+1<argc) start_dir=argv[++i];
      else if(flag=="--draft") draft=true;
      else if(flag=="--expert-cache-max-slots" && i+1<argc && diagnostics) expert_slots=argv[++i];
      else if(flag=="--model-draft" && i+1<argc) drafter=argv[++i];
      else if(flag=="--verify" && i+1<argc && diagnostics) verify_dir=argv[++i];
      else if(flag=="--mmproj" && i+1<argc) projector=argv[++i];
      else return failure("invalid replay option "+std::string(flag));
    }
  }
  if (expert_slots!="0" && verify_dir.empty()) return failure("--expert-cache-max-slots needs --verify: timing needs resident experts");
  if (slices_only && (chunk!=1024 || adaptive!=512)) return failure("--slices-only needs --prefill-chunk 1024 --adaptive-prefill 512");
  if (!eviction.empty() && (!projector.empty() || !disk.empty() || !ram || slots<2))
    return failure("eviction comparisons require parallel RAM-only text replay");
  if (!parking.empty() && parking!="off" && (!projector.empty() || !disk.empty() || !ram || slots<2))
    return failure("parking requires parallel RAM-only text replay");
  if(!placement.empty() && placement!="periodic" && (!projector.empty() || !disk.empty()))
    return failure("experimental placement requires RAM-only text replay");
  if(share && (!projector.empty() || !disk.empty() || (!placement.empty() && placement!="periodic")))
    return failure("shared prefill requires periodic RAM-only text replay");
  if(device_copy && (slots<2 || !ram || !projector.empty() || !disk.empty()))
    return failure("device KV copy requires multiple slots and RAM-only text replay");
  if(force_shared && (device_copy || slots<2 || !ram || !projector.empty() || !disk.empty()))
    return failure("forced KV sharing requires multiple RAM-only text slots without device copy");
  const bool pair=share && !verify_dir.empty() && slots>=2 && trace.size()>=2 && trace.front().messages.empty()
                  && !trace[1].after && !trace[1].arrival_ms && !trace[1].parent;
  if (pair && split_seeds) return failure("cannot split seeds during concurrent verification");
  serve::ApiOptions api;
  if(split_seeds && (verify_dir.empty() || slots!=2 || trace.size()<3 || !trace.front().messages.empty()))
    return failure("--split-seeds needs two slots and a verified token trace with at least three turns");
  api.routing=routing;
  constexpr double token_ms=1000/653.63;
  if(routing==serve::ResumePolicy::estimated_time) {
    if(!projector.empty() || !disk.empty()) return failure("timing calibration requires RAM-only NVFP4 replay");
    // Arc 140T experiment only. Interpolate the two row 1 transfer measurements.
    constexpr double local=(3.733-3.279)/(8192-320);
    constexpr double shared=(6.627-3.443)/(8192-320);
    api.resume_timing=serve::ResumeTiming{.token_ms=token_ms,.local_ms=3.279-320*local,
        .shared_ms=3.443-320*shared,.noise_ms=0.5,.local_per_token=local,.shared_per_token=shared,
        .batch_width=8,.exact_ms=38,.selection_ms=46,.batch_setup_ms=100};
  }
  if(!verify_dir.empty()) {
    ZERO_ASSIGN(directory,serve::SlotDirectory::create(verify_dir));
    api.slot_directory=std::move(directory);
    api.api_key="in-process-replay";
  }
  serve::BackendOptions options;
  options.parallel=slots;options.context=context;options.gguf=argv[1];
  const std::string kv=projector.empty()?"nvfp4":"f32";
  options.qwen4={"--ple",argv[2],"-ctk",kv,"-ctv",kv,"--expert-cache-max-slots",expert_slots,
                 "--cache-ram",std::to_string(ram),"--ctx-checkpoints","32"};
  if(!disk.empty()) options.qwen4.insert(options.qwen4.end(),{"--cache-disk",disk});
  if(!projector.empty()) options.qwen4.insert(options.qwen4.end(),{"--mmproj",projector});
  if(start) options.qwen4.push_back("--start-prompt-cache");
  if(!start_dir.empty()) options.qwen4.insert(options.qwen4.end(),{"--start-cache-dir",start_dir});
  if(draft) options.qwen4.push_back("--draft");
  if(!drafter.empty()) options.qwen4.insert(options.qwen4.end(),{"--model-draft",drafter});
  ZERO_ASSIGN(engine,serve::load_engine(options));
  if(engine.context!=context || engine.sequences.size()+1!=slots) return failure("backend changed workload dimensions");
  std::vector<std::vector<PrefillSpan>> events(diagnostics && chunk?slots:0);
  if (chunk) ZERO_CHECK(CacheInspection::limit_prefill(engine,chunk,events,slices_only));
  ZERO_ASSIGN(inspection,CacheInspection::bind(engine,expert_slots!="0"));
  if (diagnostics) inspection.measure_peak();
  if (!eviction.empty() && eviction!="saved") {
    using enum serve::EvictionPolicy;
    ZERO_CHECK(inspection.rank_checkpoints(eviction=="lru"?global_lru:
        eviction=="recent"?recent_session:recurrent_rebuild,token_ms));
  }
  if (eviction=="saved" && engine.info["checkpoint_eviction"]!="saved")
    return failure("the server did not enable saved-time eviction");
  if (!parking.empty()) {
    engine.cache.parking=parking=="spare"?serve::TurnParking::spare:
                         parking=="eager"?serve::TurnParking::eager:
                         parking=="displace"?serve::TurnParking::displace:serve::TurnParking::off;
  }
  if (tree) inspection.index_layout();
  if (device_copy) inspection.enable_device_kv_copy();
  if (force_shared) inspection.force_shared_kv();
  if (growth_window) engine.cache.growth_window=*growth_window;
  if (adaptive && *adaptive && !engine.cache.contended_prefill)
    return failure("adaptive prefill requires parallel text slots");
  if (adaptive || chunk) engine.cache.contended_prefill=adaptive.value_or(0);
  const auto contended=engine.cache.contended_prefill;
  engine.cache.share_prefill=share && ram;
  if (ram) {
    engine.cache.observed_forks=placement=="observed";
    engine.cache.turn_ends=placement=="turns";
    engine.cache.near_tail=placement=="tail";
    engine.cache.interval=placement=="space64"?64:placement=="space256"?256:0;
    engine.cache.path_cap=placement=="cap3"?3:0;
  }
  auto metrics=engine.checkpoint_metrics;
  auto loads=engine.expert_loads;
  const auto horizon=engine.cache.growth_window;
  Replay replay(std::move(engine),!check && !trace.front().messages.empty(),std::move(api));
  std::cout<<std::format(R"({{"kind":"runtime","slots":{},"context":{},"kv":"{}","growth_window":{},"ram_mib":{},"disk":{},"closed":{},"diagnostics":{},"runtime":{{"max_expert_cache_slots_per_layer":0,"expert_cache_file":null,"profiling":false}}}})",
                         slots,context,kv,horizon,ram,!disk.empty(),closed,diagnostics)<<std::endl;
  if (!parking.empty()) std::cout<<std::format(R"({{"kind":"parking","policy":"{}"}})",parking)<<'\n';
  if (!eviction.empty()) std::cout<<std::format(R"({{"kind":"eviction","policy":"{}"}})",eviction)<<'\n';
  if(diagnostics) ledger().begin_wave();
  if(check) {
    ZERO_CHECK(oracle(replay,inspection,argv[6]));
  } else if(!verify_dir.empty()) {
    ZERO_CHECK(verify(replay,inspection,trace,verify_dir,split_seeds,pair,adaptive.value_or(0)!=0,draft || !drafter.empty()));
  } else {
    ZERO_ASSIGN(rows,replay.run(trace,closed,diagnostics));
    ZERO_CHECK(inspection.resident());
    if(loads->cache_loads) return failure("expert reads during replay");
    ZERO_CHECK(report(trace,rows,replay.epoch,diagnostics));
  }
  if (chunk) std::cout<<std::format(R"({{"kind":"prefill_config","chunk":{},"contended":{}}})",chunk,contended)<<'\n';
  for (size_t i=0;i<events.size();++i) for (const auto& event:events[i]) {
    std::cout<<std::format(R"({{"kind":"prefill_feed","slot":{},"tokens":{},"begin_ms":{},"end_ms":{})",
                          i,event.tokens,ms(replay.epoch,event.begin),ms(replay.epoch,event.end));
    if (event.pause!=Clock::time_point{})
      std::cout<<std::format(R"(,"pause_ms":{},"resume_ms":{})",ms(replay.epoch,event.pause),ms(replay.epoch,event.resume));
    std::cout<<"}\n";
  }
  if (replay.slots()->reserved_growth()) return failure("outstanding growth reservations after replay");
  if(diagnostics) {
    if (!disk.empty()) {
      const auto begin=Clock::now();
      ZERO_CHECK(inspection.flush_disk());
      std::cout<<std::format(R"({{"kind":"disk_flush","elapsed_ms":{}}})",ms(begin,Clock::now()))<<'\n';
    }
    ZERO_CHECK(inspection.memory(std::cout));
    print_memory(std::cout,ledger().snapshot());
    if(metrics) std::cout<<std::format(R"({{"kind":"checkpoints","local":{},"shared":{},"pending":{},"disk":{},"start":{},"evictions":{},"disk_read_bytes":{},"disk_written_bytes":{}}})",
      metrics->local.count.load(),metrics->shared.count.load(),metrics->pending.count.load(),metrics->disk.count.load(),metrics->start.count.load(),
      metrics->ram_evictions.load(),metrics->disk_read_bytes.load(),metrics->disk_written_bytes.load())<<'\n';
  }
  return inspection.resident();
}
}
}
int main(int argc,char** argv) {
  auto status=zero::agent::execute(argc,argv);
  if(!status) {std::cerr<<status.error().message<<'\n';return 1;}
#ifdef ZERO_AGENT_LEDGER
  const auto left=zero::agent::ledger().snapshot();
  if(left.host || left.device || left.reserved || left.aliases) {
    std::cerr<<"outstanding Level Zero allocations after engine shutdown\n";
    return 1;
  }
#endif
}
