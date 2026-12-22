#include "cli/fit.hpp"
#include "runner/fit.hpp"
#include "core/test_support.hpp"
using namespace zero;

int main() {
  CliOptions options;
  options.max_expert_cache=34;
  options.expert_cache_memory_reserve_mib=3072;
  const char* argv[]={"zero","serve","--fit","--fit-target","3072","--fit-dry-run","--model","a b'c","--api-key","secret",
                      "--alias","--fit","--prompt","private","--expert-cache-max-slots","34"};
  const auto command=fit_command(argv,options);
  test_require(!command.contains("secret") && !command.contains("private") && command.contains("ZERO_API_KEY") &&
      command.contains("ZERO_PROMPT") && command.contains("a b'\\''c") && command.contains("--alias --fit ") &&
      !command.contains("--fit-dry-run") && !command.contains("--fit-target") &&
      command.find("--expert-cache-max-slots")==command.rfind("--expert-cache-max-slots") &&
      command.contains("--expert-cache-memory-reserve-mib 3072"),"reproducible command quotes arguments and hides prompt and key");
  test_require(!test_value(apply_memory_fit(options,1,argv)),"fit disabled must not inspect files");
  options.fit=true;
  test_require(!apply_memory_fit(options,1,argv),"fit needs readable model files");
  constexpr uint64_t mib=1u<<20;
  FitSizes sizes{
    .weights=2000*mib,.experts=6400*mib,.state_start=128*mib,.state_full=512*mib,
    .workspace=512*mib,.draft=100*mib,.loading=128*mib,.checkpoints=512*mib,
    .stream_fixed=512*mib,.reader=32*mib,.layers=10,.min_slots=8,.max_slots=64,
    .gate_bytes=3*mib,.down_bytes=4*mib,.page=2*mib
  };
  FitRequest r{.available=11000*mib,.reserve=512*mib};
  auto plan=test_value(fit_memory(sizes,r));
  test_require(!plan.slots && plan.peak==10036*mib && plan.startup==9268*mib,"resident estimate");
  sizes.disk_limit=256*mib;
  r.available=12000*mib;
  plan=test_value(fit_memory(sizes,r));
  test_require(!plan.slots && plan.disk_staging==768*mib && plan.peak==10804*mib && plan.startup==9268*mib,
               "one incoming sequence checkpoint and bounded heap writer");
  r.parallel=2;
  sizes.checkpoints=0;
  sizes.disk_limit=8192*mib;
  test_require(test_value(fit_memory(sizes,r)).disk_staging==512*mib,
               "disk-only staging shared by slots and limited by one full sequence");
  sizes.disk_limit=0;
  sizes.checkpoints=512*mib;
  r.parallel=1;
  r.available=6748*mib;
  plan=test_value(fit_memory(sizes,r));
  test_require(plan.slots==20 && plan.peak==6180*mib,"largest cache considering projection alignment");
  r.available=6180*mib+1024*mib;
  r.reserve=1024*mib;
  test_require(test_value(fit_memory(sizes,r)).slots==20,"exact fit");
  --r.available;
  test_require(test_value(fit_memory(sizes,r)).slots==19,"one byte over budget");
  r.slots=20;
  const auto shortfall=fit_memory(sizes,r);
  test_require(!shortfall && shortfall.error().message.contains("short"),"explicit slots must never be reduced");
  r.slots=0;
  test_require(!fit_memory(sizes,r),"explicit resident selection");
  r.slots.reset();
  r.parallel=2;
  test_require(test_value(fit_memory(sizes,r)).slots==19,"two sequences share the same expert capacity");
  r.parallel=1;
  r.available=UINT64_MAX;
  r.slots=9;
  test_require(test_value(fit_memory(sizes,r)).slots==9,"explicit streaming");
  r.require_stream=true;
  r.slots.reset();
  test_require(test_value(fit_memory(sizes,r)).slots==64,"an explicit unpacked directory requests streaming");
  r.slots=0;
  test_require(!fit_memory(sizes,r),"explicit resident conflicts with streaming directory");
  r.require_stream=false;
  r.slots=7;
  test_require(!fit_memory(sizes,r),"below expert fanout");
  r.slots.reset();
  r.available=4000*mib;
  test_require(!fit_memory(sizes,r),"no feasible placement");
  r.available=10100*mib;
  r.reserve=0;
  sizes.startup_guard=4000*mib;
  test_require(test_value(fit_memory(sizes,r)).slots>0,"respect the runner startup floor even without a fit reserve");
  sizes.startup_guard=0;
  r.available=6200*mib;
  sizes.growth_guard=1024*mib;
  test_require(test_value(fit_memory(sizes,r)).slots<20,"respect the mapped memory growth floor");
  sizes.growth_guard=0;
  r.reserve=1024*mib;
  r.available=10000*mib;
  sizes.loading=6000*mib;
  test_require(!fit_memory(sizes,r),"transient loading peak must fit");
  sizes.weights=UINT64_MAX;
  test_require(!fit_memory(sizes,r),"byte sum overflow");

  // Measured on the model with MTP at 32k, all experts resident (MiB): what was held beyond weights, experts, state,
  // prefill and draft buffers was about 550 with one slot and 730 with four. The allowance keeps a margin over that.
  test_require(fit_measured_overhead(1).workspace==768*mib && !fit_measured_overhead(1).joint,"one slot");
  test_require(fit_measured_overhead(4).workspace==1536*mib && fit_measured_overhead(4).joint==256*mib,"four slots");
  test_require(fit_measured_overhead(8).workspace==2560*mib && fit_measured_overhead(8).joint==256*mib,"eight slots");

  // What a resident plan no longer counts stays counted for disk-backed experts, which were not measured.
  FitSizes before=sizes,after=sizes;
  before.weights=after.weights=100*mib;
  before.workspace=1000*mib;
  after.workspace=400*mib;
  after.stream_reserve=600*mib;
  FitRequest streamed;
  streamed.available=UINT64_MAX;
  streamed.slots=9;
  const auto old=test_value(fit_memory(before,streamed)),kept=test_value(fit_memory(after,streamed));
  test_require(old.startup==kept.startup && old.peak==kept.peak && old.required==kept.required,"streaming totals keep");
}
