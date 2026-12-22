#include "cli/options.hpp"
#include "core/test_support.hpp"
#include <vector>

namespace {
using namespace zero;
Result<CliOptions> parse(std::vector<const char*> arguments) {
  arguments.insert(arguments.begin(),"zero");
  return parse_cli(int(arguments.size()),arguments.data());
}
}
int main() {
  const auto vision=test_value(parse({"--model","m","--ple","e","--mmproj","v","--image","a","--image","b","--prompt","hi"}));
  test_require(vision.mmproj=="v" && vision.images==std::vector<std::string>{"a","b"},"image order");
  const auto packed=test_value(parse({"--model","m","--ple","e","--mmproj","v","-ctk","nvfp4","-ctv","nvfp4"}));
  test_require(packed.kv==KvCacheType::nvfp4 && packed.mmproj=="v","packed vision KV for serve");
  test_require(!parse({"--model","m","--ple","e","--mmproj","v","-ctk","nvfp4"}),"mixed vision KV");
  test_require(!parse({"--model","m","--ple","e","--image","a","--prompt","hi"}),"missing projector");
  test_require(!parse({"--model","m","--ple","e","--mmproj","a","--mmproj","b"}),"duplicate projector");
  const auto visual_mtp=test_value(parse({"--model","m","--ple","e","--mmproj","v","--image","i","--draft"}));
  test_require(visual_mtp.draft && visual_mtp.drafts==3 && visual_mtp.images.size()==1,"vision with MTP");
  const auto server_mtp=test_value(parse({"--model","m","--ple","e","--mmproj","v","-ctk","nvfp4","-ctv","nvfp4",
                                         "--spec-type","draft-mtp","--spec-draft-n-max","2"}));
  test_require(server_mtp.draft && server_mtp.drafts==2 && server_mtp.kv==KvCacheType::nvfp4,"packed vision with MTP");
  for (const auto type:{"ngram-mod","ngram-mod,draft-mtp"})
    test_require(!parse({"--model","m","--ple","e","--mmproj","v","--spec-type",type}),"vision with lookup");
  test_require(!parse({"--model","m","--ple","e","--mmproj","v","--model-draft","d"}),"vision with DFlash");
  test_require(!parse({"--model","m","--ple","e","--mmproj","v","--image","i","--prompt-cache","c"}),"unsafe image cache");
  // The chat options (llama.cpp's names); --ple is required, so each case carries it.
  for (const char* old:{"--gguf","--max-tokens","--context"})
    test_require(!parse({"--model","m","--ple","e","--prompt","hi",old,"1"}),"a former spelling was accepted");
  const auto plain=test_value(parse({"--model","m","--ple","e","--prompt","hi"}));
  const auto fit=test_value(parse({"--model","m","--ple","e","--fit","--fit-target","4096","--fit-dry-run",
      "--expert-cache-max-slots","0","--expert-cache-memory-reserve-mib","0"}));
  test_require(fit.fit && fit.fit_dry_run && fit.fit_target_mib==4096 && fit.expert_slots_explicit &&
               fit.explicit_reserve_mib==0,"dry run keeps explicit settings including zeros");
  for(const char* target:{"-1","1.5","4294967296",""})
    test_require(!parse({"--model","m","--ple","e","--fit-target",target}),"invalid memory reserve");
  test_require(!plain.chat && plain.prompt=="hi" && plain.temperature==0,"prompt defaults");
  test_require(!plain.penalties.enabled() && plain.penalties.repeat_last_n==64,"neutral penalty defaults");
  auto custom=test_value(parse({"--model","m","--ple","e","--typical","0.75","--seed","123","--dry-multiplier","1",
                                "--samplers","min_p,top_k","--dry-sequence-breaker","-p"}));
  const auto& advanced=custom.filters.advanced;
  test_require(advanced.seed==123 && advanced.typical_p==.75 && advanced.samplers.front()=="min_p" &&
               advanced.dry_sequence_breakers==std::vector<std::string>{"-p"},"custom sampling options");
  test_require(!parse({"--model","m","--ple","e","--xtc-threshold","1"}),"invalid XTC threshold");
  const auto penalized=test_value(parse({"--model","m","--ple","e","--prompt","hi","--repeat-penalty","1.125",
      "--repeat-last-n","-1","--presence-penalty","-0.5","--frequency-penalty","2"}));
  const auto& p=penalized.penalties;
  test_require(p.enabled() && p.repeat_penalty==1.125f && p.repeat_last_n==-1 && p.presence_penalty==-0.5f &&
               p.frequency_penalty==2.f && penalized.temperature==0,"greedy penalty options");
  test_require(!test_value(parse({"--model","m","--ple","e","--repeat-last-n","0","--repeat-penalty","1.1"}))
               .penalties.enabled(),"chat window zero disables penalties");
  for (const char* flag:{"--repeat-penalty","--repeat-last-n","--presence-penalty","--frequency-penalty"}) {
    test_require(!parse({"--model","m","--ple","e",flag}),"accepted missing penalty value");
    test_require(!parse({"--model","m","--ple","e",flag,"--draft","1"}),"skipped a flag inside a penalty value");
    test_require(!parse({"--model","m","--ple","e",flag,"1",flag,"1"}),"accepted duplicate penalty");
  }
  test_require(test_value(parse({"--model","m","--ple","e","--prompt","--repeat-penalty"})).prompt=="--repeat-penalty",
               "prompt text parsed as penalty option");
  for (const char* value:{"-2","1.5","2147483648",""})
    test_require(!parse({"--model","m","--ple","e","--repeat-last-n",value}),"accepted bad window");
  for (const char* value:{"-1","0","inf","nan","1e-80","1e80"})
    test_require(!parse({"--model","m","--ple","e","--repeat-last-n","0","--repeat-penalty",value}),
                 "accepted invalid disabled penalty");
  test_require(!parse({"--model","m","--ple","e","--precise-prefill"}),"obsolete prefill option accepted");
  test_require(plain.max_expert_cache==0,"experts should be resident by default");
  test_require(test_value(parse({"--model","m","--ple","e","--experts-cache-max-slots","32"})).max_expert_cache==32,
               "plural cache spelling");
  test_require(test_value(parse({"--model","m","--ple","e","--expert-cache-unpacked-path","my dir",
      "--expert-cache-max-slots","64"})).expert_cache_unpacked_path=="my dir","expert directory lost");
  test_require(!parse({"--model","m","--ple","e","--expert-cache-unpacked-path","dir"}),"resident unpack");
  test_require(!parse({"--model","m","--ple","e","--expert-cache-max-slots","8","--expert-cache-unpacked-path",""}),
               "empty expert directory");
  test_require(plain.eviction_idle_seconds==300,"default expert eviction timeout");
  test_require(plain.expert_cache_memory_reserve_mib==2048 && plain.expert_cache_read_threads==16,
               "expert cache tuning defaults");
  const auto tuned=test_value(parse({"--model","m","--ple","e","--expert-cache-max-slots","64",
      "--expert-cache-memory-reserve-mib","4096","--expert-cache-read-threads","1"}));
  test_require(tuned.expert_cache_memory_reserve_mib==4096 && tuned.expert_cache_read_threads==1,
               "expert tuning values lost");
  for (const char* flag:{"--expert-cache-memory-reserve-mib","--expert-cache-read-threads"}) {
    test_require(!parse({"--model","m","--ple","e",flag}),"missing expert setting accepted");
    for (const char* value:{"-1","1.5","x","4294967296"})
      test_require(!parse({"--model","m","--ple","e",flag,value}),"invalid expert setting accepted");
  }
  for (const char* count:{"0","769"})
    test_require(!parse({"--model","m","--ple","e","--expert-cache-read-threads",count}),"invalid worker count");
  test_require(test_value(parse({"--model","m","--ple","e","--expert-cache-max-slots","64",
      "--expert-cache-idle-timeout","45"})).eviction_idle_seconds==45,"custom expert eviction timeout");
  test_require(test_value(parse({"--model","m","--ple","e","--expert-cache-idle-timeout","0"})).eviction_idle_seconds==0,
               "cannot disable idle eviction");
  for (const char* value:{"-1","1.5","3m","4294967296",""})
    test_require(!parse({"--model","m","--ple","e","--expert-cache-idle-timeout",value}),"invalid idle timeout accepted");
  test_require(!parse({"--model","m","--ple","e","--expert-cache-idle-timeout"}),"missing idle timeout accepted");
  test_require(test_value(parse({"--model","m","--ple","e","--expert-cache-max-slots","64"})).max_expert_cache==64,
      "expert cache size lost");
  test_require(test_value(parse({"--model","m","--ple","e","--expert-cache-max-slots","0"})).max_expert_cache==0,
      "explicit resident mode");
  for (const char* size:{"-1","257","x","2.5"})
    test_require(!parse({"--model","m","--ple","e","--expert-cache-max-slots",size}),"invalid expert cache size accepted");
  test_require(!parse({"--model","m","--ple","e","--expert-cache-max-slots"}),"missing expert cache size accepted");
  const auto chat=test_value(parse({"--conversation","--model","m","--ple","e","--ctx-size","512","--predict","9"}));
  test_require(chat.chat && chat.temperature==0.7 && chat.context==512 && chat.max_tokens==9,"chat options");
  const auto sampled=test_value(parse({"--model","m","--ple","e","--prompt","x","--temp","1","--seed","4","--top-p","0.5"}));
  test_require(sampled.temperature==1 && sampled.seed==4 && sampled.top_p==0.5,"sampling options");
  const auto bare=test_value(parse({"--model","m","--ple","e"}));  // as llama-cli: without a prompt, chat
  test_require(bare.chat && bare.temperature==0.7 && bare.prompt.empty(),"chat without a prompt");
  test_require(!parse({"--ple","e","--prompt","x"}),"accepted no model");
  test_require(!parse({"--model","m","--ple","e","--prompt","x","--conversation"}),"accepted both modes");
  test_require(!parse({"--model","m","--ple","e","--prompt","x","--ctx-size","9"}),"accepted --ctx-size without chat");
  // Ranges are checked here, before the model loads; temperature 0 is greedy.
  for (const char* temperature:{"-1","-0.5","nan","inf"})
    test_require(!parse({"--model","m","--ple","e","--temp",temperature}),"accepted a bad temperature");
  for (const char* top_p:{"0","-0.1","1.5","nan"})
    test_require(!parse({"--model","m","--ple","e","--top-p",top_p}),"accepted a bad top-p");
  test_require(bool(parse({"--model","m","--ple","e","--temp","3","--top-p","1"})),"rejected the ends of the ranges");
  test_require(parse({"--model","m","--ple","e","--temp","-1"}).error().message.ends_with(": -1"),"the bad --temp is named");
  test_require(parse({"--model","m","--ple","e","--top-p","2"}).error().message.ends_with(": 2"),"the bad --top-p is named");
  test_require(!parse({"--model","m","--ple","e","--prompt"}),"accepted a missing value");
  const auto options=test_value(parse({"--model","m","--ple","e","--prompt","hi","--predict","5"}));
  test_require(options.engram=="e" && options.gguf=="m" && options.prompt=="hi" &&
      options.max_tokens==5,"options");
  test_require(test_value(parse({"--ple","e","--model","m","--conversation"})).chat,"chat");
  test_require(!parse({"--model","m","--prompt","hi"}),"accepted no engram");
  // A stray argument is named, not hidden behind the missing engram table.
  test_require(parse({"--model","m","foo"}).error().message.find("foo")!=std::string::npos,"a stray argument is not named");
  test_require(!parse({"--model","m","--prompt","hi","--ple"}),"accepted --ple without a file");
  const auto drafting=test_value(parse({"--model","m","--ple","e","--prompt","hi","--draft"}));
  test_require(drafting.draft && drafting.drafts==3,"drafting: three chained drafts by default");
  test_require(!test_value(parse({"--model","m","--ple","e","--prompt","hi"})).draft,"drafting by default");
  // The MTP block chains 1 to 3 drafts (the verify kernels take four tokens), greedy or sampled.
  test_require(test_value(parse({"--model","m","--ple","e","--prompt","hi","--draft","--spec-draft-n-max","1"})).drafts==1,
      "one draft");
  test_require(test_value(parse({"--model","m","--ple","e","--draft","--spec-draft-n-max","2"})).drafts==2,"two drafts");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-n-max","4"}),"accepted four drafts");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-n-max","0"}),"accepted no drafts");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-n-max","x"}),"accepted a draft count of x");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-n-max"}),"accepted no draft count");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-p-min","0.5"}),"accepted a draft threshold");
  test_require(bool(parse({"--model","m","--ple","e","--draft"})),"drafting in chat at the default temperature");
  // A DFlash 2 drafter directory (llama.cpp's --model-draft) drafts instead of the MTP block, up to 7 per step.
  const auto dflash=test_value(parse({"--model","m","--ple","e","--prompt","hi","--model-draft","d"}));
  test_require(dflash.drafter=="d" && !dflash.draft && dflash.drafts==7,"a drafter directory, seven drafts by default");
  test_require(test_value(parse({"--model","m","--ple","e","--model-draft","d","--spec-draft-n-max","2"})).drafts==2,"drafts with a drafter");
  test_require(test_value(parse({"--model","m","--ple","e","--model-draft","d","--spec-draft-n-max","7"})).drafts==7,"seven drafts with a drafter");
  test_require(!parse({"--model","m","--ple","e","--model-draft","d","--spec-draft-n-max","8"}),"accepted eight drafts");
  test_require(!parse({"--model","m","--ple","e","--model-draft"}),"accepted --model-draft without a directory");
  test_require(!parse({"--model","m","--ple","e","--model-draft","d","--draft"}),"accepted the MTP block and a drafter");
  test_require(bool(parse({"--model","m","--ple","e","--model-draft","d","--prompt-cache","c"})),"a prompt cache with a drafter");
  test_require(bool(parse({"--model","m","--ple","e","--draft","--prompt-cache","c"})),"a prompt cache with the MTP block");
  // llama.cpp's checkpoint flags: the host memory in MiB and the count.
  const auto kept=test_value(parse({"--model","m","--ple","e"}));
  test_require(kept.cache_ram_mib==2048 && kept.checkpoints==32,"2 GiB and 32 checkpoints by default");
  const auto limited=test_value(parse({"--model","m","--ple","e","--cache-ram","0","--ctx-checkpoints","5"}));
  test_require(limited.cache_ram_mib==0 && limited.checkpoints==5,"checkpoint limits");
  test_require(!parse({"--model","m","--ple","e","--cache-ram","x"}) && !parse({"--model","m","--ple","e","--cache-ram"}) &&
               !parse({"--model","m","--ple","e","--ctx-checkpoints","-1"}),"bad checkpoint limits");
  // The conversation-start checkpoint: opt-in, a directory that needs it, a size that needs the directory.
  test_require(!kept.start_prompt_cache && kept.start_cache_dir.empty() && kept.start_cache_mib==2048,"start cache off by default");
  const auto start=test_value(parse({"--model","m","--ple","e","--start-prompt-cache","--start-cache-dir","s","--start-cache-max-size","512"}));
  test_require(start.start_prompt_cache && start.start_cache_dir=="s" && start.start_cache_mib==512,"start cache options");
  test_require(test_value(parse({"--model","m","--ple","e","--start-prompt-cache"})).start_prompt_cache,"start prompt cache alone");
  test_require(!parse({"--model","m","--ple","e","--start-cache-dir","s"}),"accepted a start cache directory without --start-prompt-cache");
  test_require(!parse({"--model","m","--ple","e","--start-prompt-cache","--start-cache-max-size","512"}),
               "accepted a start cache size without a directory");
  test_require(!parse({"--model","m","--ple","e","--start-prompt-cache","--start-cache-dir","s","--start-cache-max-size","0"}) &&
               !parse({"--model","m","--ple","e","--start-prompt-cache","--start-cache-dir","s","--start-cache-max-size","x"}) &&
               !parse({"--model","m","--ple","e","--start-prompt-cache","--start-cache-dir"}),"bad start cache options");
  test_require(!parse({"--model","m","--ple","e","--start-prompt-cache","--start-cache-dir","d","--cache-disk","d"}),
               "accepted one directory for both caches");
  // llama.cpp's --spec-ngram-size-n: draft from the sequence's own repeats (needs a drafter); 0 or absent is off.
  test_require(test_value(parse({"--model","m","--ple","e","--model-draft","d","--spec-ngram-size-n","6"})).ngram==6,"an n-gram size");
  test_require(test_value(parse({"--model","m","--ple","e","--model-draft","d"})).ngram==0,"no n-gram lookup by default");
  test_require(!parse({"--model","m","--ple","e","--model-draft","d","--spec-ngram-size-n","65"}),"accepted a size of 65");
  // llama.cpp's --spec-type: a stacked list, the draftless lookup first and at most one model drafter.
  test_require(test_value(parse({"--model","m","--ple","e","--spec-ngram-size-n","6"})).ngram==6,"the lookup alone");
  const auto stacked=test_value(parse({"--model","m","--ple","e","--model-draft","d","--spec-type","ngram-mod,draft-dflash2"}));
  test_require(stacked.ngram==6 && stacked.drafter=="d" && !stacked.draft && stacked.drafts==7,"ngram-mod stacked on the drafter");
  const auto mtp=test_value(parse({"--model","m","--ple","e","--spec-type","ngram-mod,draft-mtp"}));
  test_require(mtp.ngram==6 && mtp.draft && mtp.drafts==3,"ngram-mod stacked on the MTP block");
  // The server checks a step's result against this: a repeat drafts past --spec-draft-n-max, up to the widest verify pass.
  test_require(step_drafts(mtp)==7,"the lookup drafts up to the widest step");
  test_require(step_drafts(test_value(parse({"--model","m","--ple","e","--spec-type","ngram-mod"})))==7,"the lookup alone");
  test_require(step_drafts(test_value(parse({"--model","m","--ple","e","--draft","--spec-draft-n-max","2"})))==2,"the drafter's own limit");
  test_require(step_drafts(test_value(parse({"--model","m","--ple","e"})))==0,"no speculation, no drafts");
  test_require(test_value(parse({"--model","m","--ple","e","--spec-type","draft-mtp"})).ngram==0,"no lookup unless listed");
  test_require(test_value(parse({"--model","m","--ple","e","--spec-type","ngram-mod","--spec-ngram-size-n","9"})).ngram==9,"an explicit size wins");
  test_require(!parse({"--model","m","--ple","e","--spec-type","draft-dflash2"}),"accepted draft-dflash2 without --model-draft");
  test_require(!parse({"--model","m","--ple","e","--model-draft","d","--spec-type","draft-mtp,draft-dflash2"}),"accepted two model drafters");
  test_require(!parse({"--model","m","--ple","e","--spec-type","ngram-cache"}),"accepted an unknown spec type");
  // Flags that would be dropped or overridden without a word are errors.
  test_require(!parse({"--model","m","--ple","e","--spec-draft-n-max","2"}),"accepted a draft count without a drafter");
  test_require(!parse({"--model","m","--ple","e","--spec-type",""}),"accepted an empty spec type");
  test_require(!parse({"--model","m","--ple","e","--spec-type","ngram-mod","--spec-ngram-size-n","0"}),
      "accepted ngram-mod with its lookup off");
  test_require(test_value(parse({"--model","m","--ple","e","--spec-ngram-size-n","0"})).ngram==0,"a size of 0 is off");
  test_require(!parse({"--model","m","--ple","e","--ctx-size","0"}),"accepted an empty context");
  test_require(bool(parse({"--model","m","--ple","e","--draft","--temp","0"})),"greedy drafting in chat");
  test_require(bool(parse({"--model","m","--ple","e","--prompt","hi","--draft","--temp","0.5"})),"sampled drafting");
  test_require(!parse({"--model","m","--ple","e","--prompt","hi","--exact"}),"accepted --exact");
  test_require(test_value(parse({"--model","m","--ple","e"})).kv==KvCacheType::f32,"the KV cache defaults to FP32");
  test_require(test_value(parse({"--model","m","--ple","e","--cache-type-k","nvfp4","--cache-type-v","nvfp4"})).kv==
      KvCacheType::nvfp4,"NVFP4 KV cache");
  test_require(!parse({"--model","m","--ple","e","--cache-type-v","nvfp4"}),"accepted NVFP4 values alone");
  test_require(!parse({"--model","m","--ple","e","--cache-type-k"}),"accepted --cache-type-k without a type");
  test_require(test_value(parse({"--model","m","--ple","e","--prompt-cache","c.state"})).prompt_cache=="c.state","the prompt cache file");
  test_require(test_value(parse({"--model","m","--ple","e"})).prompt_cache.empty(),"no prompt cache by default");
  test_require(!parse({"--model","m","--ple","e","--prompt-cache"}),"accepted --prompt-cache without a file");
  const auto sampling=test_value(parse({"--model","m","--ple","e","--top-k","4","--min-p","0.2","--grammar-file","g","--grammar-depth","6"}));
  test_require(sampling.filters.top_k==4 && sampling.filters.min_p==0.2 && sampling.grammar_file=="g" && sampling.grammar_depth==6,"GPU filters and grammar");
  test_require(!parse({"--model","m","--ple","e","--json-schema-file","s","--grammar-file","g"}),"conflicting constraints");
  test_require(!parse({"--model","m","--ple","e","--min-p","1.2"}),"invalid min-p");
  test_require(!parse({"--model","m","--ple","e","--grammar-depth","1"}),"depth without grammar");
  for(const char* limit:{"0","65","-1","1.5"}) test_require(!parse({"--model","m","--ple","e","--grammar-file","g",
      "--grammar-depth",limit}),"invalid grammar depth");
  const auto disk=test_value(parse({"--model","m","--ple","e","--cache-disk","dir","--cache-disk-max-size","100","--json-schema-file","s"}));
  test_require(disk.cache_disk=="dir" && disk.cache_disk_mib==100 && disk.json_schema_file=="s","cache and schema options");
  const auto aged=test_value(parse({"--model","m","--ple","e","--cache-disk","d","--cache-disk-max-age","0",
      "--start-prompt-cache","--start-cache-dir","s","--start-cache-max-age","7"}));
  test_require(disk.cache_disk_min_tokens==1000 &&
               test_value(parse({"--model","m","--ple","e","--cache-disk","d","--cache-disk-min-tokens","0"})).cache_disk_min_tokens==0 &&
               !parse({"--model","m","--ple","e","--cache-disk-min-tokens","5"}),"a minimum of 1000 tokens unless said");
  test_require(aged.cache_disk_days==0 && aged.start_cache_days==7 && disk.cache_disk_days==30 && disk.start_cache_days==30,
               "age limits, 30 days unless said");
  test_require(!parse({"--model","m","--ple","e","--cache-disk-max-age","5"}) &&
               !parse({"--model","m","--ple","e","--start-prompt-cache","--start-cache-max-age","5"}) &&
               !parse({"--model","m","--ple","e","--cache-disk","d","--cache-disk-max-age","x"}),"age needs a directory and a number");
  test_require(!parse({"--model","m","--ple","e","--cache-disk-max-size","5"}),"disk size without directory");
  test_require(test_value(parse({"--model","m","--ple","e","--cache-disk","c","--cache-ram","0"})).cache_ram_mib==0,"disk without RAM");
  const auto flags=test_value(parse({"--model","m","--ple","e","--prompt-cache","c.state","--prompt-cache-ro","--prompt-cache-all"}));
  test_require(flags.prompt_cache_ro && flags.prompt_cache_all,"the companion flags");
  test_require(!test_value(parse({"--model","m","--ple","e","--prompt-cache","c.state"})).prompt_cache_ro,"read-write by default");
  test_require(!parse({"--model","m","--ple","e","--prompt-cache-ro"}),"accepted --prompt-cache-ro without a file");
  test_require(!parse({"--model","m","--ple","e","--prompt-cache-all"}),"accepted --prompt-cache-all without a file");
  // --trace takes a comma-separated list of phases.
  const auto traced=test_value(parse({"--model","m","--ple","e","--trace","startup,decode"})).trace;
  test_require(traced.startup && traced.decode && !traced.prefill,"the listed phases");
  const auto media=test_value(parse({"--model","m","--ple","e","--mmproj","v","--image","a",
      "--trace","vision,prefill,decode","--trace-graph","g"})).trace;
  test_require(media.vision && media.prefill && media.decode && !media.startup,"separate vision phase");
  test_require(test_value(parse({"--model","m","--ple","e","--mmproj","v","--image","a",
      "--trace","vision","--trace-graph","g"})).trace.vision,"vision-only graph");
  test_require(!parse({"--model","m","--ple","e","--trace","vision"}),"vision trace without input");
  test_require(test_value(parse({"--model","m","--ple","e","--trace","prefill"})).trace.prefill,"one phase");
  test_require(!test_value(parse({"--model","m","--ple","e"})).trace.startup,"tracing by default");
  for (const char* list:{"","load","decode,,startup","decode,"})
    test_require(!parse({"--model","m","--ple","e","--trace",list}),"accepted a bad trace list");
  test_require(!parse({"--model","m","--ple","e","--trace"}),"accepted --trace without a list");
  test_require(test_value(parse({"--model","m","--ple","e","--trace","decode","--trace-graph","g"})).trace.graph_dir=="g",
      "the graph directory");
  test_require(!parse({"--model","m","--ple","e","--trace-graph","g"}),"accepted --trace-graph without --trace");
  test_require(!parse({"--model","m","--ple","e","--trace","decode","--trace-graph"}),"accepted --trace-graph without a directory");
}
