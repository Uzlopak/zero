#include "model_cli.hpp"
#include "non_moe_gpu.hpp"
#include "gguf.hpp"
#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"
#include "moe_reference.hpp"
#include "nvfp4_gpu.hpp"
#include <algorithm>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
#include <cstring>
#include <optional>

namespace {
using namespace zero;
struct Runner {
  uint32_t m;
  VkDeviceContext ctx;
  ComputePipeline pipe;
  VkCommandPool pool{};
  VkQueryPool queries{};
  VkDescriptorPool dp{};
  VkDescriptorSet set{};
  Buffer input,norm,router,gate,up,down,handoff,output,state,routing,eviction;
  Runner(uint32_t m) : m(m), pipe(ctx,"build/moe_megakernel.spv",PipelineSpec{m,2048,768,128}),
      input(ctx,m*2048*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      norm(ctx,2048*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      router(ctx,128*2048*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      gate(ctx,128*768*8*144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      up(ctx,128*768*8*144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      down(ctx,128*2048*3*144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      handoff(ctx,m*8*768*2,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      output(ctx,m*2048*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      state(ctx,16,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT|VK_BUFFER_USAGE_TRANSFER_DST_BIT),
      routing(ctx,m*16u*sizeof(uint32_t)+m*2048u*sizeof(uint32_t),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      eviction(ctx,20u*1024u*1024u,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT) {
    auto fixture=make_fixture(m,2); fixture.norm.assign(2048,1.0f);
    std::memcpy(input.mapped(),fixture.input.data(),fixture.input.size()*sizeof(float));
    std::memcpy(norm.mapped(),fixture.norm.data(),norm.size());
    std::memcpy(router.mapped(),fixture.router.data(),fixture.router.size());
    std::memcpy(gate.mapped(),fixture.gate_q4k.data(),fixture.gate_q4k.size()*sizeof(float));
    std::memcpy(up.mapped(),fixture.up_q4k.data(),fixture.up_q4k.size()*sizeof(float));
    std::memcpy(down.mapped(),fixture.down_q4k.data(),fixture.down_q4k.size()*sizeof(float));
    VkCommandPoolCreateInfo ci{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO}; ci.queueFamilyIndex=ctx.queue_family(); ci.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    if(vkCreateCommandPool(ctx.device(),&ci,nullptr,&pool)!=VK_SUCCESS) throw std::runtime_error("command pool");
    VkQueryPoolCreateInfo qi{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO}; qi.queryType=VK_QUERY_TYPE_TIMESTAMP; qi.queryCount=2;
    if(vkCreateQueryPool(ctx.device(),&qi,nullptr,&queries)!=VK_SUCCESS) throw std::runtime_error("query pool");
    VkDescriptorPoolSize ps{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,12}; VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO}; di.maxSets=1; di.poolSizeCount=1; di.pPoolSizes=&ps;
    if(vkCreateDescriptorPool(ctx.device(),&di,nullptr,&dp)!=VK_SUCCESS) throw std::runtime_error("descriptor pool");
    VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO}; ai.descriptorPool=dp; ai.descriptorSetCount=1; VkDescriptorSetLayout layout=pipe.descriptor_set_layout(); ai.pSetLayouts=&layout;
    if(vkAllocateDescriptorSets(ctx.device(),&ai,&set)!=VK_SUCCESS) throw std::runtime_error("descriptor set");
    VkDescriptorBufferInfo bi[10]={{input.handle(),0,input.size()},{norm.handle(),0,norm.size()},{router.handle(),0,router.size()},{gate.handle(),0,gate.size()},{up.handle(),0,up.size()},{down.handle(),0,down.size()},{handoff.handle(),0,handoff.size()},{output.handle(),0,output.size()},{state.handle(),0,state.size()},{routing.handle(),0,routing.size()}}; VkWriteDescriptorSet ws[10]{};
    for(uint32_t i=0;i<10;++i){ws[i].sType=VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;ws[i].dstSet=set;ws[i].dstBinding=i;ws[i].descriptorCount=1;ws[i].descriptorType=VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;ws[i].pBufferInfo=&bi[i];} vkUpdateDescriptorSets(ctx.device(),10,ws,0,nullptr);
  }
  ~Runner(){if(dp)vkDestroyDescriptorPool(ctx.device(),dp,nullptr);if(queries)vkDestroyQueryPool(ctx.device(),queries,nullptr);if(pool)vkDestroyCommandPool(ctx.device(),pool,nullptr);}
  double run(uint32_t grid) {
    VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};ai.commandPool=pool;ai.level=VK_COMMAND_BUFFER_LEVEL_PRIMARY;ai.commandBufferCount=1;VkCommandBuffer c{};if(vkAllocateCommandBuffers(ctx.device(),&ai,&c)!=VK_SUCCESS)throw std::runtime_error("command buffer");
    std::memset(state.mapped(),0,state.size()); evict_cache(ctx,eviction); VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO}; if(vkBeginCommandBuffer(c,&bi)!=VK_SUCCESS)throw std::runtime_error("begin");
    vkCmdResetQueryPool(c,queries,0,2); vkCmdBindPipeline(c,VK_PIPELINE_BIND_POINT_COMPUTE,pipe.pipeline());vkCmdBindDescriptorSets(c,VK_PIPELINE_BIND_POINT_COMPUTE,pipe.layout(),0,1,&set,0,nullptr);vkCmdWriteTimestamp(c,VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,queries,0);pipe.dispatch(c,grid);vkCmdWriteTimestamp(c,VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,queries,1);if(vkEndCommandBuffer(c)!=VK_SUCCESS)throw std::runtime_error("end");ctx.submit_and_wait(c);
    uint64_t ts[2]{};if(vkGetQueryPoolResults(ctx.device(),queries,0,2,sizeof(ts),ts,sizeof(uint64_t),VK_QUERY_RESULT_64_BIT)!=VK_SUCCESS)throw std::runtime_error("timestamp");return double(ts[1]-ts[0])*ctx.properties().limits.timestampPeriod/1.0e6;
  }
};

double pct(std::vector<double> v,double p){std::sort(v.begin(),v.end());size_t i=static_cast<size_t>(p*(v.size()-1));return v[i];}
int active(uint32_t m){
  Runner r(m);const auto diag=r.pipe.diagnostics();std::cout<<"pipeline subgroup="<<diag.subgroup_size<<" registers="<<diag.registers<<" spills="<<diag.spills<<" fills="<<diag.fills<<" slm_bytes="<<diag.slm_bytes<<" stats_available="<<diag.available<<"\n";for(int i=0;i<2;++i)r.run(2);for(int i=0;i<5;++i)r.run(24);std::vector<double> t;for(int i=0;i<30;++i)t.push_back(r.run(24));
  const double med=pct(t,.5);const double p95=pct(t,.95);const double unique=8*2654208.0/med/1e6;const double effective=m*8*2654208.0/med/1e6;
  std::cout<<std::fixed<<std::setprecision(6)<<"M="<<m<<" grid_workgroups=24 producer_tasks="<<(m*8*12)<<" down_tasks="<<(m*128)<<" U=32 min_ms="<<pct(t,0)<<" median_ms="<<med<<" p95_ms="<<p95<<"\n";
  std::cout<<"modeled_unique_expert_GBps="<<unique<<" effective_token_expert_GBps="<<effective<<" peak_share_percent="<<effective/89.6*100.0<<"\n";
  std::cout<<"projected_48_layer_ms="<<med*48<<" projected_tokens_per_sec="<<(1000.0/(med*48))<<"\n";return med<.65?0:1;
}
}
int main(int argc, char** argv) {
  try {
    if (std::any_of(argv + 1, argv + argc, [](const char* arg) {
          return std::string_view(arg) == "--dump-mermaid";
        }))
      return zero::run_model_graph_cli(argc, argv);
    if (std::any_of(argv + 1, argv + argc, [](const char* arg) {
          return std::string_view(arg) == "--prompt";
        }))
      return zero::run_model_cli(argc, argv);
    const std::string mode = argc > 1 ? argv[1] : "--bench-active";
    if (mode == "--bench-non-moe") {
      if ((argc != 4 && argc != 6) || std::string_view(argv[2]) != "--gguf" ||
          (argc == 6 && std::string_view(argv[4]) != "--layer"))
        throw std::invalid_argument("usage: megakernel_bench --bench-non-moe --gguf FILE [--layer N]");
      if (argc == 6) {
        const std::string_view n = argv[5];
        if (n != "0" && n != "1" && n != "6" && n != "17")
          throw std::invalid_argument("invalid --bench-non-moe --layer");
        return zero::benchmark_non_moe(argv[3], std::stoul(argv[5]));
      }
      return zero::benchmark_non_moe(argv[3]);
    }
    if (mode == "--inspect-model") {
      if (argc != 4 || std::string_view(argv[2]) != "--gguf")
        throw std::invalid_argument("usage: megakernel_bench --inspect-model --gguf FILE");
      return zero::inspect_gguf(argv[3], true);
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
      if (arg == "--gguf" && i + 1 < argc) gguf_path = argv[++i];
      else if (arg == "--layer" && i + 1 < argc) layer = std::stoul(argv[++i]);
      else if (arg == "--batch" && i + 1 < argc) {
        const std::string value = argv[++i];
        if (value != "4" && value != "6" && value != "8") throw std::invalid_argument("invalid --batch");
        batch = uint32_t(value.front() - '0');
      }
      else if (arg == "--grid-workgroups" && i + 1 < argc) {
        const auto value = std::stoul(argv[++i]);
        if (value < 2 || value > 24) throw std::invalid_argument("invalid --grid-workgroups");
        grid = value;
      }
      else if (arg == "--xmx") xmx = true;
      else if (arg == "--warm-l2") cache = zero::Nvfp4CacheMode::warm;
      else if (arg == "--xmx-single-dispatch") {
        xmx = true;
        single_dispatch = true;
      }
      else throw std::invalid_argument("unknown or incomplete option: " + arg);
    }
    if (mode != "--bench-active" && mode != "--bench-suite")
      throw std::invalid_argument("usage: megakernel_bench --bench-active|--bench-suite "
                                  "[--gguf FILE [--layer N] [--xmx|--xmx-single-dispatch] "
                                  "[--grid-workgroups N] [--batch 4|6|8] [--warm-l2]]\n"
                                  "       megakernel_bench --inspect-model|--bench-non-moe --gguf FILE\n"
                                  "       megakernel_bench --gguf FILE --dump-mermaid PATH.mmd");
    if (xmx && gguf_path.empty())
      throw std::invalid_argument(single_dispatch ? "--xmx-single-dispatch requires --gguf FILE"
                                                  : "--xmx requires --gguf FILE");
    if (grid && gguf_path.empty()) throw std::invalid_argument("--grid-workgroups requires --gguf FILE");
    const bool phased = xmx && !single_dispatch && !grid;
    if (batch && (gguf_path.empty() || !phased))
      throw std::invalid_argument("--batch requires phase-split --xmx with --gguf FILE");
    if (cache == zero::Nvfp4CacheMode::warm && (!phased || gguf_path.empty()))
      throw std::invalid_argument("--warm-l2 requires phase-split --xmx with --gguf FILE");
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
    for (uint32_t m : {1u, 4u, 8u}) if (active(m) != 0) return 1;
    return 0;
  } catch (const std::exception& error) {
    std::cerr << "benchmark failure: " << error.what() << '\n';
    return 1;
  }
}
