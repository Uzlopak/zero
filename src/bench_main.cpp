#include "moe_dispatch_status.hpp"
#include "model_chat.hpp"
#include "cli.hpp"
#include "inference_bench.hpp"
#include "serve_cli.hpp"
#include "qwen35_cli.hpp"
#include "qwen4_cli.hpp"
#include "mtp_bench.hpp"
#include "model_hotspots.hpp"
#include "model_cli.hpp"
#include "non_moe_gpu.hpp"
#include "gguf.hpp"
#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"
#include "moe_reference.hpp"
#include "nvfp4_gpu.hpp"
#include <algorithm>
#include <bitset>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>
#include <cstring>
#include <optional>

namespace {
using namespace zero;
Status vk_check(VkResult result, const char* call) {
  if (result != VK_SUCCESS)
    return failure(std::string(call) + " returned " + std::to_string(result), ErrorCode::vulkan);
  return {};
}
struct Runner {
  uint32_t m;
  VkDeviceContext ctx;
  ComputePipeline pipe;
  VkCommandPool pool{};
  VkQueryPool queries{};
  VkDescriptorPool dp{};
  VkDescriptorSet set{};
  Buffer input,norm,router,gate,up,down,handoff,output,state,routing,eviction;
  explicit Runner(uint32_t batch) : m(batch) {}
  static Result<std::unique_ptr<Runner>> create(uint32_t batch) {
    auto runner = std::unique_ptr<Runner>(new Runner(batch));
    ZERO_CHECK(runner->initialize());
    return runner;
  }
  Status initialize() {
    ZERO_ASSIGN(context, VkDeviceContext::create());
    ctx = std::move(context);
    ZERO_ASSIGN(pipeline, ComputePipeline::create(ctx, "build/moe_megakernel.spv", PipelineSpec{m,2048,768,128}));
    pipe = std::move(pipeline);
    ZERO_ASSIGN(input_buffer, Buffer::create(ctx, m*2048*sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    input = std::move(input_buffer);
    ZERO_ASSIGN(norm_buffer, Buffer::create(ctx, 2048*sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    norm = std::move(norm_buffer);
    ZERO_ASSIGN(router_buffer, Buffer::create(ctx, 128*2048*sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    router = std::move(router_buffer);
    ZERO_ASSIGN(gate_buffer, Buffer::create(ctx, 128*768*8*144, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    gate = std::move(gate_buffer);
    ZERO_ASSIGN(up_buffer, Buffer::create(ctx, 128*768*8*144, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    up = std::move(up_buffer);
    ZERO_ASSIGN(down_buffer, Buffer::create(ctx, 128*2048*3*144, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    down = std::move(down_buffer);
    ZERO_ASSIGN(handoff_buffer, Buffer::create(ctx, m*8*768*2, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    handoff = std::move(handoff_buffer);
    ZERO_ASSIGN(output_buffer, Buffer::create(ctx, m*2048*sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    output = std::move(output_buffer);
    ZERO_ASSIGN(state_buffer, Buffer::create(ctx, 16, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT|VK_BUFFER_USAGE_TRANSFER_DST_BIT));
    state = std::move(state_buffer);
    ZERO_ASSIGN(routing_buffer, Buffer::create(ctx, m*16u*sizeof(uint32_t)+m*2048u*sizeof(uint32_t), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    routing = std::move(routing_buffer);
    ZERO_ASSIGN(eviction_buffer, Buffer::create(ctx, 20u*1024u*1024u, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    eviction = std::move(eviction_buffer);
    auto fixture=make_fixture(m,2); fixture.norm.assign(2048,1.0f);
    std::memcpy(input.mapped(),fixture.input.data(),fixture.input.size()*sizeof(float));
    std::memcpy(norm.mapped(),fixture.norm.data(),norm.size());
    ZERO_CHECK(copy_fixture_router({router.data<float>(), router.size() / sizeof(float)}, fixture));
    std::memcpy(gate.mapped(),fixture.gate_q4k.data(),fixture.gate_q4k.size()*sizeof(float));
    std::memcpy(up.mapped(),fixture.up_q4k.data(),fixture.up_q4k.size()*sizeof(float));
    std::memcpy(down.mapped(),fixture.down_q4k.data(),fixture.down_q4k.size()*sizeof(float));
    VkCommandPoolCreateInfo ci{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO}; ci.queueFamilyIndex=ctx.queue_family(); ci.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    ZERO_CHECK(vk_check(vkCreateCommandPool(ctx.device(),&ci,nullptr,&pool), "command pool"));
    VkQueryPoolCreateInfo qi{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO}; qi.queryType=VK_QUERY_TYPE_TIMESTAMP; qi.queryCount=2;
    ZERO_CHECK(vk_check(vkCreateQueryPool(ctx.device(),&qi,nullptr,&queries), "query pool"));
    VkDescriptorPoolSize ps{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,12}; VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO}; di.maxSets=1; di.poolSizeCount=1; di.pPoolSizes=&ps;
    ZERO_CHECK(vk_check(vkCreateDescriptorPool(ctx.device(),&di,nullptr,&dp), "descriptor pool"));
    VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO}; ai.descriptorPool=dp; ai.descriptorSetCount=1; VkDescriptorSetLayout layout=pipe.descriptor_set_layout(); ai.pSetLayouts=&layout;
    ZERO_CHECK(vk_check(vkAllocateDescriptorSets(ctx.device(),&ai,&set), "descriptor set"));
    VkDescriptorBufferInfo bi[10]={{input.handle(),0,input.size()},{norm.handle(),0,norm.size()},{router.handle(),0,router.size()},{gate.handle(),0,gate.size()},{up.handle(),0,up.size()},{down.handle(),0,down.size()},{handoff.handle(),0,handoff.size()},{output.handle(),0,output.size()},{state.handle(),0,state.size()},{routing.handle(),0,routing.size()}}; VkWriteDescriptorSet ws[10]{};
    for(uint32_t i=0;i<10;++i){ws[i].sType=VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;ws[i].dstSet=set;ws[i].dstBinding=i;ws[i].descriptorCount=1;ws[i].descriptorType=VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;ws[i].pBufferInfo=&bi[i];} vkUpdateDescriptorSets(ctx.device(),10,ws,0,nullptr);
    return {};
  }
  ~Runner(){if(dp)vkDestroyDescriptorPool(ctx.device(),dp,nullptr);if(queries)vkDestroyQueryPool(ctx.device(),queries,nullptr);if(pool)vkDestroyCommandPool(ctx.device(),pool,nullptr);}
  Result<double> run(uint32_t grid) {
    VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};ai.commandPool=pool;ai.level=VK_COMMAND_BUFFER_LEVEL_PRIMARY;ai.commandBufferCount=1;VkCommandBuffer c{};ZERO_CHECK(vk_check(vkAllocateCommandBuffers(ctx.device(),&ai,&c), "command buffer"));
    std::memset(state.mapped(),0,state.size()); ZERO_CHECK(evict_cache(ctx,eviction)); VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO}; ZERO_CHECK(vk_check(vkBeginCommandBuffer(c,&bi), "begin"));
    vkCmdResetQueryPool(c,queries,0,2); vkCmdBindPipeline(c,VK_PIPELINE_BIND_POINT_COMPUTE,pipe.pipeline());vkCmdBindDescriptorSets(c,VK_PIPELINE_BIND_POINT_COMPUTE,pipe.layout(),0,1,&set,0,nullptr);vkCmdWriteTimestamp(c,VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,queries,0);ZERO_CHECK(pipe.dispatch(c,grid));vkCmdWriteTimestamp(c,VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,queries,1);
    publish_moe_readback(c);
    ZERO_CHECK(vk_check(vkEndCommandBuffer(c), "end"));ZERO_CHECK(ctx.submit_and_wait(c));
    ZERO_CHECK(check_scalar_completion(std::span<const uint32_t,4>(state.data<uint32_t>(),4),grid,
        uint64_t(m)*8*768,uint64_t(m)*2048));
    uint64_t ts[2]{};ZERO_CHECK(vk_check(vkGetQueryPoolResults(ctx.device(),queries,0,2,sizeof(ts),ts,sizeof(uint64_t),VK_QUERY_RESULT_64_BIT), "timestamp"));return double(ts[1]-ts[0])*ctx.properties().limits.timestampPeriod/1.0e6;
  }
};

double pct(std::vector<double> v,double p){std::sort(v.begin(),v.end());size_t i=static_cast<size_t>(p*double(v.size()-1));return v[i];}
Result<int> active(uint32_t m){
  ZERO_ASSIGN(runner, Runner::create(m));
  auto& r = *runner;
  ZERO_ASSIGN(diag, r.pipe.diagnostics());std::cout<<"pipeline subgroup="<<diag.subgroup_size<<" registers="<<diag.registers<<" spills="<<diag.spills<<" fills="<<diag.fills<<" slm_bytes="<<diag.slm_bytes<<" stats_available="<<diag.available<<"\n";for(int i=0;i<2;++i) ZERO_CHECK(r.run(2));
  constexpr uint32_t grid=24;
  for(int i=0;i<5;++i) ZERO_CHECK(r.run(grid));
  std::vector<double> t;
  for(int i=0;i<30;++i) {
    ZERO_ASSIGN(elapsed, r.run(grid));
    t.push_back(elapsed);
  }
  std::bitset<128> selected;
  for (const auto expert : std::span(r.routing.data<uint32_t>(),size_t(m)*8)) {
    if (expert>=selected.size()) return failure("scalar benchmark returned an invalid expert",ErrorCode::validation);
    selected.set(expert);
  }
  const double med=pct(t,.5), p95=pct(t,.95);
  const double bytes_per_expert=double(r.gate.size()+r.up.size()+r.down.size())/128;
  const double unique=double(selected.count())*bytes_per_expert/med/1e6;
  const double effective=m*8*bytes_per_expert/med/1e6;
  std::cout<<std::fixed<<std::setprecision(6)<<"M="<<m<<" grid_workgroups="<<grid<<" producer_tasks="<<(m*8*768)<<" down_tasks="<<(m*2048)<<" U="<<selected.count()<<" min_ms="<<pct(t,0)<<" median_ms="<<med<<" p95_ms="<<p95<<"\n";
  std::cout<<"modeled_unique_expert_GBps="<<unique<<" effective_token_expert_GBps="<<effective<<" peak_share_percent="<<effective/89.6*100.0<<"\n";
  std::cout<<"projected_48_layer_ms="<<med*48<<" projected_tokens_per_sec="<<(1000.0/(med*48))<<"\n";return med<.65?0:1;
}
Result<int> run_impl(int argc, char** argv) {
    constexpr std::string_view modes[]{"--dump-mermaid", "--profile-hotspots", "--bench-mtp", "--conversation", "--prompt"};
    constexpr std::string_view value_options[]{
      "--model", "--system-prompt", "--chat-request", "--jinja-dir", "--temp", "--top-p", "--seed", "--predict",
      "--draft-tokens", "--mtp", "--mtp-drafts", "--prefill-batch", "--prompt", "--file", "--steps",
      "--rounds", "--layer", "--batch", "--grid-workgroups", "--dump-mermaid", "--mermaid-profile",
      "--mermaid-samples", "--mermaid-warmup", "--mermaid-hot-blocks", "--mermaid-fusion-grf-limit",
      "--mermaid-hot-pct", "--mermaid-warm-pct", "--mermaid-block-hot-pct", "--mermaid-block-warm-pct",
      "--ctx-size", "--ple", "--spec-draft-n-max", "--spec-draft-n-min", "--spec-draft-p-min"
    };
    auto selected = std::end(modes);
    for (int i = 1; i < argc; ++i) {
      const std::string_view flag = argv[i];
      selected = std::min(selected, std::ranges::find(modes, flag));
      if (std::ranges::contains(value_options, flag) && i + 1 < argc) ++i;
    }
    if (selected != std::end(modes)) {
      if (*selected == "--dump-mermaid") return zero::run_model_graph_cli(argc, argv);
      if (*selected == "--profile-hotspots") return zero::run_model_hotspots_cli(argc, argv);
      if (*selected == "--bench-mtp") return zero::run_mtp_bench_cli(argc, argv);
      if ((*selected == "--conversation" || *selected == "--prompt") && zero::is_qwen35_command(argc, argv))
        return zero::run_qwen35_cli(argc, argv);
      if ((*selected == "--conversation" || *selected == "--prompt") && zero::is_qwen4_command(argc, argv))
        return zero::run_qwen4_cli(argc, argv);
      if (*selected == "--conversation") return zero::run_model_chat_cli(argc, argv);
      return zero::run_model_cli(argc, argv);
    }
    const std::string mode = argc > 1 ? argv[1] : "--bench-active";
    // Without -p or -cnv a Qwen model opens the chat, as llama-cli does; the benchmarks below keep their modes.
    if (!mode.starts_with("--bench") && mode != "--inspect-model") {
      if (zero::is_qwen35_command(argc, argv)) return zero::run_qwen35_cli(argc, argv);
      if (zero::is_qwen4_command(argc, argv)) return zero::run_qwen4_cli(argc, argv);
    }
    if (mode == "--bench-non-moe") {
      if ((argc != 4 && argc != 6) || std::string_view(argv[2]) != "--model" ||
          (argc == 6 && std::string_view(argv[4]) != "--layer"))
        return failure("usage: zero --bench-non-moe --model FILE [--layer N]");
      if (argc == 6) {
        const std::string_view n = argv[5];
        if (n != "0" && n != "1" && n != "6" && n != "17")
          return failure("invalid --bench-non-moe --layer");
        ZERO_ASSIGN(layer_id, parse_number<uint32_t>(argv[5], "--layer"));
        return zero::benchmark_non_moe(argv[3], layer_id);
      }
      return zero::benchmark_non_moe(argv[3]);
    }
    if (mode == "--inspect-model") {
      if (argc != 4 || std::string_view(argv[2]) != "--model")
        return failure("usage: zero --inspect-model --model FILE");
      ZERO_CHECK(zero::inspect_gguf(argv[3], true));
      return 0;
    }
    std::string gguf_path;
    std::optional<uint32_t> layer;
    std::optional<uint32_t> batch;
    uint32_t grid = 0;
    bool xmx = false;
    bool single_dispatch = false;
    auto cache = zero::Nvfp4CacheMode::cold;
    for (int i = 2; i < argc; ++i) {
      const std::string arg = argv[i];
      if (arg == "--model" && i + 1 < argc) gguf_path = argv[++i];
      else if (arg == "--layer" && i + 1 < argc) {
        ZERO_ASSIGN(layer_id, parse_number<uint32_t>(argv[++i], "--layer"));
        layer = layer_id;
      }
      else if (arg == "--batch" && i + 1 < argc) {
        const std::string value = argv[++i];
        if (value != "4" && value != "6" && value != "8") return failure("invalid --batch");
        batch = uint32_t(value.front() - '0');
      }
      else if (arg == "--grid-workgroups" && i + 1 < argc) {
        ZERO_ASSIGN(value, parse_number<uint32_t>(argv[++i], "--grid-workgroups"));
        if (value < 2 || value > 24) return failure("invalid --grid-workgroups");
        grid = value;
      }
      else if (arg == "--xmx") xmx = true;
      else if (arg == "--warm-l2") cache = zero::Nvfp4CacheMode::warm;
      else if (arg == "--xmx-single-dispatch") {
        xmx = true;
        single_dispatch = true;
      }
      else return failure("unknown or incomplete option: " + arg);
    }
    if (mode != "--bench-active" && mode != "--bench-suite")
      return failure("usage: zero --bench-active|--bench-suite "
                                  "[--model FILE [--layer N] [--xmx|--xmx-single-dispatch] "
                                  "[--grid-workgroups N] [--batch 4|6|8] [--warm-l2]]\n"
                                  "       zero --inspect-model|--bench-non-moe --model FILE\n"
                                  "       zero --model FILE --dump-mermaid PATH.mmd [--mermaid-profile decode|prefill --prompt TEXT --mermaid-samples N] [--expert-prefill]");
    if (xmx && gguf_path.empty())
      return failure(single_dispatch ? "--xmx-single-dispatch requires --model FILE"
                                                  : "--xmx requires --model FILE");
    if (grid && gguf_path.empty()) return failure("--grid-workgroups requires --model FILE");
    const bool phased = xmx && !single_dispatch && !grid;
    if (batch && (gguf_path.empty() || !phased))
      return failure("--batch requires phase-split --xmx with --model FILE");
    if (cache == zero::Nvfp4CacheMode::warm && (!phased || gguf_path.empty()))
      return failure("--warm-l2 requires phase-split --xmx with --model FILE");
    if (!gguf_path.empty()) {
      using enum zero::Nvfp4RoutingFixture;
      const auto run_batch = [&](uint32_t m, zero::Nvfp4RoutingFixture fixture = spread) {
        const int first = zero::run_real_nvfp4(gguf_path, layer.value_or(0), xmx, true, grid, phased,
                                               m, fixture, cache);
        if (!xmx || layer) return first;
        const int second = zero::run_real_nvfp4(gguf_path, 6, true, true, grid, phased, m, fixture, cache);
        return int(first || second);
      };
      int result = run_batch(batch.value_or(4));
      if (!phased || mode != "--bench-suite") return result;
      if (!layer || *layer == 0 || *layer == 6) {
        for (uint32_t m : {4u, 6u, 8u}) {
          if (!batch || *batch == m) result |= run_batch(m, shared);
        }
      }
      if (!batch) result |= run_batch(8);
      return result;
    }
    if (mode == "--bench-active") return active(4);
    for (uint32_t m : {1u, 4u, 8u}) {
      ZERO_ASSIGN(result, active(m));
      if (result != 0) return 1;
    }
    return 0;
}
}
int main(int argc, char** argv) {
  // As in llama.cpp, one binary with subcommands. `bench` keeps llama-bench's
  // meanings of -p and -n, so it parses the arguments untranslated.
  const std::string_view command = argc > 1 ? argv[1] : "";
  if (command == "bench") return zero::run_inference_bench_cli(argc - 1, argv + 1);
  if (command == "help" || command == "--help" || command == "-h") {
    std::cout << zero::cli_help();
    return 0;
  }
  if (command.empty()) {
    std::cerr << zero::cli_help();
    return 1;
  }
  zero::CliArguments arguments(argc, argv);
  if (command == "serve") return zero::run_serve_cli(argc - 1, arguments.argv() + 1);
  const auto result = run_impl(argc, arguments.argv());
  if (result) return *result;
  std::cerr << "zero: " << result.error().message << '\n';
  return 1;
}
