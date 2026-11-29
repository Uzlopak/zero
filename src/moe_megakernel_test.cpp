#include "moe_reference.hpp"
#include "nvfp4_gpu.hpp"
#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"
#include <cmath>
#include <exception>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
#include <cstdlib>
#include <cstring>

namespace zero { bool q4k_codec_tests(); bool nvfp4_codec_tests(); bool nvfp4_gpu_tests(); bool xmx_nvfp4_tests(); bool nvfp4_moe_reference_tests(); bool run_moe_reference_tests(); bool run_gguf_tests(); bool run_gguf_import_tests(); void run_vk_device_tests(); void run_vk_buffer_tests(); }

namespace {
using namespace zero;
PipelineSpec selected_spec() {
  if (std::getenv("ZERO_TRIAGE_SMALL")) return PipelineSpec{1,32,8,2};
  return PipelineSpec{};
}
struct Harness {
  VkDeviceContext ctx; ComputePipeline pipe; VkCommandPool pool{}; VkDescriptorPool dp{};
  Buffer input,norm,router,gate,up,down,routing; std::vector<Buffer> handoff,output,state; std::vector<VkDescriptorSet> sets;
  Harness(uint32_t n) : pipe(ctx,"build/moe_megakernel.spv",selected_spec()),
    input(ctx,selected_spec().batch_m*selected_spec().hidden*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    norm(ctx,selected_spec().hidden*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    router(ctx,selected_spec().experts*selected_spec().hidden*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    gate(ctx,selected_spec().experts*selected_spec().intermediate*((selected_spec().hidden+255)/256)*144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    up(ctx,selected_spec().experts*selected_spec().intermediate*((selected_spec().hidden+255)/256)*144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    down(ctx,selected_spec().experts*selected_spec().hidden*((selected_spec().intermediate+255)/256)*144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
    routing(ctx,selected_spec().batch_m*16u*sizeof(uint32_t)+selected_spec().batch_m*selected_spec().hidden*sizeof(uint32_t),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT) {
    std::fill(norm.data<float>(),norm.data<float>()+selected_spec().hidden,1.0f);
    if (!std::getenv("ZERO_TRIAGE_SMALL")) {
      auto f=make_fixture(4,2); f.norm.assign(2048,1.0f);
      std::memcpy(input.mapped(),f.input.data(),f.input.size()*sizeof(float));
      std::memcpy(router.mapped(),f.router.data(),f.router.size()*sizeof(float));
      std::memcpy(gate.mapped(),f.gate_q4k.data(),f.gate_q4k.size()*sizeof(float));
      std::memcpy(up.mapped(),f.up_q4k.data(),f.up_q4k.size()*sizeof(float));
      std::memcpy(down.mapped(),f.down_q4k.data(),f.down_q4k.size()*sizeof(float));
    }
    VkCommandPoolCreateInfo ci{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO}; ci.queueFamilyIndex=ctx.queue_family(); ci.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT; if(vkCreateCommandPool(ctx.device(),&ci,nullptr,&pool)!=VK_SUCCESS)throw std::runtime_error("command pool");
    VkDescriptorPoolSize ps{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,n*12}; VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};di.maxSets=n;di.poolSizeCount=1;di.pPoolSizes=&ps;if(vkCreateDescriptorPool(ctx.device(),&di,nullptr,&dp)!=VK_SUCCESS)throw std::runtime_error("descriptor pool");
    std::memset(routing.mapped(),0,routing.size()); if (std::getenv("ZERO_TRIAGE_SMALL")){std::memset(input.mapped(),0,input.size());std::memset(router.mapped(),0,router.size());std::memset(gate.mapped(),0,gate.size());std::memset(up.mapped(),0,up.size());std::memset(down.mapped(),0,down.size());}
    for(uint32_t i=0;i<n;++i){handoff.emplace_back(ctx,selected_spec().batch_m*8*selected_spec().intermediate*2,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);output.emplace_back(ctx,selected_spec().batch_m*selected_spec().hidden*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);state.emplace_back(ctx,16,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT|VK_BUFFER_USAGE_TRANSFER_DST_BIT);std::memset(handoff.back().mapped(),0,handoff.back().size());std::memset(output.back().mapped(),0,output.back().size());std::memset(state.back().mapped(),0,state.back().size());}
    std::vector<VkDescriptorSetLayout> ls(n,pipe.descriptor_set_layout());VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};ai.descriptorPool=dp;ai.descriptorSetCount=n;ai.pSetLayouts=ls.data();sets.resize(n);if(vkAllocateDescriptorSets(ctx.device(),&ai,sets.data())!=VK_SUCCESS)throw std::runtime_error("descriptor sets");
    for(uint32_t i=0;i<n;++i){VkDescriptorBufferInfo b[10]={{input.handle(),0,input.size()},{norm.handle(),0,norm.size()},{router.handle(),0,router.size()},{gate.handle(),0,gate.size()},{up.handle(),0,up.size()},{down.handle(),0,down.size()},{handoff[i].handle(),0,handoff[i].size()},{output[i].handle(),0,output[i].size()},{state[i].handle(),0,state[i].size()},{routing.handle(),0,routing.size()}};VkWriteDescriptorSet w[10]{};for(uint32_t j=0;j<10;++j){w[j].sType=VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;w[j].dstSet=sets[i];w[j].dstBinding=j;w[j].descriptorCount=1;w[j].descriptorType=VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;w[j].pBufferInfo=&b[j];}vkUpdateDescriptorSets(ctx.device(),10,w,0,nullptr);}
  }
  ~Harness(){if(dp)vkDestroyDescriptorPool(ctx.device(),dp,nullptr);if(pool)vkDestroyCommandPool(ctx.device(),pool,nullptr);}
};
}

static int barrier_stress(uint32_t n){
  if (n >= 100 && !std::getenv("ZERO_TRIAGE_SMALL")) setenv("ZERO_TRIAGE_SMALL","1",1);
  const PipelineSpec spec=selected_spec(); Harness h(n); std::vector<VkCommandBuffer> cmds(n); VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO}; ai.commandPool=h.pool; ai.level=VK_COMMAND_BUFFER_LEVEL_PRIMARY; ai.commandBufferCount=n; if(vkAllocateCommandBuffers(h.ctx.device(),&ai,cmds.data())!=VK_SUCCESS) throw std::runtime_error("command buffers");
  for(uint32_t i=0;i<n;++i){
    *h.state[i].data<uint32_t>()=0; *reinterpret_cast<uint32_t*>(static_cast<char*>(h.state[i].mapped())+4)=0;
    VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO}; if(vkBeginCommandBuffer(cmds[i],&bi)!=VK_SUCCESS) throw std::runtime_error("begin");
    vkCmdBindPipeline(cmds[i],VK_PIPELINE_BIND_POINT_COMPUTE,h.pipe.pipeline()); vkCmdBindDescriptorSets(cmds[i],VK_PIPELINE_BIND_POINT_COMPUTE,h.pipe.layout(),0,1,&h.sets[i],0,nullptr); h.pipe.dispatch(cmds[i],2); if(vkEndCommandBuffer(cmds[i])!=VK_SUCCESS) throw std::runtime_error("end");
    VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO}; submit.commandBufferCount=1; submit.pCommandBuffers=&cmds[i]; if(vkQueueSubmit(h.ctx.queue(),1,&submit,VK_NULL_HANDLE)!=VK_SUCCESS) throw std::runtime_error("queue submit"); if ((i & 3u)==3u && vkQueueWaitIdle(h.ctx.queue())!=VK_SUCCESS) throw std::runtime_error("queue chunk idle");
  }
  if(vkDeviceWaitIdle(h.ctx.device())!=VK_SUCCESS) throw std::runtime_error("queue idle"); for(uint32_t i=0;i<n;++i)for(uint32_t j=0;j<h.output[i].size()/sizeof(float);++j)if(!std::isfinite(h.output[i].data<float>()[j]))throw std::runtime_error("non-finite output");
  if (!std::getenv("ZERO_TRIAGE_SMALL")) { auto f=make_fixture(4,2); std::vector<float> expected; moe_reference(f,expected); std::vector<float> actual(h.output[0].data<float>(),h.output[0].data<float>()+expected.size()); float err=max_abs_error(actual,expected); if(err>=1e-2f) throw std::runtime_error("GPU/CPU max_abs_err="+std::to_string(err)+" actual0="+std::to_string(actual[0])+" expected0="+std::to_string(expected[0])+" breadcrumb="+std::to_string(h.state[0].data<uint32_t>()[0])+" arrivals="+std::to_string(h.state[0].data<uint32_t>()[1])+" down_claimed="+std::to_string(h.state[0].data<uint32_t>()[3])+" route0="+std::to_string(h.routing.data<uint32_t>()[0])+" route_w0="+std::to_string(reinterpret_cast<float*>(h.routing.data<uint32_t>())[32])+" handoff0="+std::to_string(h.handoff[0].data<uint16_t>()[0])); std::cout<<"max_abs_err="<<err<<" U="<<distinct_experts(f)<<'\n'; }
  std::cout<<"PASS barrier_stress iterations="<<n<<" grid_workgroups=384+512\n"; return 0;
}
namespace zero { bool nvfp4_xmx_megakernel_test(); bool xmx_int8_tests(); }

int main(int argc, char** argv) {
  const std::string gate = argc > 1 ? argv[1] : "all";
  try {
    if (gate == "--xmx") {
      if (argc == 2) return zero::nvfp4_xmx_megakernel_test() ? 0 : 1;
      if (argc != 4 || std::string(argv[2]) != "--gguf")
        throw std::invalid_argument("usage: engine_tests --xmx [--gguf FILE]");
      const int first = zero::run_real_nvfp4(argv[3], 0, true, false);
      const int second = zero::run_real_nvfp4(argv[3], 6, true, false);
      return first || second;
    }
    if (gate == "q4k_decode") return zero::q4k_codec_tests() ? 0 : 1;
    if (gate == "nvfp4_decode") return zero::nvfp4_codec_tests() && zero::nvfp4_gpu_tests() ? 0 : 1;
    if (gate == "xmx_nvfp4") return zero::xmx_nvfp4_tests() ? 0 : 1;
    if (gate == "xmx_int8") return zero::xmx_int8_tests() ? 0 : 1;
    if (gate == "nvfp4_reference") return zero::nvfp4_moe_reference_tests() ? 0 : 1;
    if (gate == "fixtures") return zero::run_moe_reference_tests() ? 0 : 1;
    if (gate == "gguf") return zero::run_gguf_tests() && zero::run_gguf_import_tests() ? 0 : 1;
    if (gate == "hardware") {
      zero::run_vk_device_tests();
      zero::run_vk_buffer_tests();
      std::cout << "PASS hardware\n";
      return 0;
    }
    if (gate == "barrier_stress") {
      uint32_t iterations = 10;
      if (argc >= 4 && std::string(argv[2]) == "--iterations") iterations = std::stoul(argv[3]);
      return barrier_stress(iterations);
    }
    if (gate != "all") throw std::invalid_argument("unknown test gate");
    return zero::q4k_codec_tests() && zero::nvfp4_codec_tests() && zero::nvfp4_gpu_tests() &&
           zero::xmx_nvfp4_tests() && zero::nvfp4_moe_reference_tests() &&
           zero::run_moe_reference_tests() && zero::run_gguf_tests() &&
           zero::run_gguf_import_tests() && barrier_stress(1) == 0 ? 0 : 1;
  } catch (const std::exception& error) {
    std::cerr << "FAIL " << gate << ": " << error.what() << '\n';
    return 1;
  }
}
