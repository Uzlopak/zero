#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"
#include <algorithm>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
using namespace zero;
struct Runner {
  VkDeviceContext ctx;
  ComputePipeline pipe;
  VkCommandPool pool{};
  VkQueryPool queries{};
  VkDescriptorPool dp{};
  VkDescriptorSet set{};
  Buffer weights, output, state, handoff, eviction;
  Runner(uint32_t m) : pipe(ctx,"build/moe_megakernel.spv",PipelineSpec{m,2048,768,128}),
      weights(ctx,144,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      output(ctx,m*2048*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      state(ctx,4,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      handoff(ctx,16,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT),
      eviction(ctx,20u*1024u*1024u,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT) {
    VkCommandPoolCreateInfo ci{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO}; ci.queueFamilyIndex=ctx.queue_family(); ci.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    if(vkCreateCommandPool(ctx.device(),&ci,nullptr,&pool)!=VK_SUCCESS) throw std::runtime_error("command pool");
    VkQueryPoolCreateInfo qi{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO}; qi.queryType=VK_QUERY_TYPE_TIMESTAMP; qi.queryCount=2;
    if(vkCreateQueryPool(ctx.device(),&qi,nullptr,&queries)!=VK_SUCCESS) throw std::runtime_error("query pool");
    VkDescriptorPoolSize ps{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,4}; VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO}; di.maxSets=1; di.poolSizeCount=1; di.pPoolSizes=&ps;
    if(vkCreateDescriptorPool(ctx.device(),&di,nullptr,&dp)!=VK_SUCCESS) throw std::runtime_error("descriptor pool");
    VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO}; ai.descriptorPool=dp; ai.descriptorSetCount=1; VkDescriptorSetLayout layout=pipe.descriptor_set_layout(); ai.pSetLayouts=&layout;
    if(vkAllocateDescriptorSets(ctx.device(),&ai,&set)!=VK_SUCCESS) throw std::runtime_error("descriptor set");
    VkDescriptorBufferInfo bi[4]={{weights.handle(),0,weights.size()},{output.handle(),0,output.size()},{state.handle(),0,state.size()},{handoff.handle(),0,handoff.size()}}; VkWriteDescriptorSet ws[4]{};
    for(uint32_t i=0;i<4;++i){ws[i].sType=VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;ws[i].dstSet=set;ws[i].dstBinding=i;ws[i].descriptorCount=1;ws[i].descriptorType=VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;ws[i].pBufferInfo=&bi[i];} vkUpdateDescriptorSets(ctx.device(),4,ws,0,nullptr);
  }
  ~Runner(){if(dp)vkDestroyDescriptorPool(ctx.device(),dp,nullptr);if(queries)vkDestroyQueryPool(ctx.device(),queries,nullptr);if(pool)vkDestroyCommandPool(ctx.device(),pool,nullptr);}
  double run(uint32_t grid) {
    VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};ai.commandPool=pool;ai.level=VK_COMMAND_BUFFER_LEVEL_PRIMARY;ai.commandBufferCount=1;VkCommandBuffer c{};if(vkAllocateCommandBuffers(ctx.device(),&ai,&c)!=VK_SUCCESS)throw std::runtime_error("command buffer");
    *state.data<uint32_t>()=0; evict_cache(ctx,eviction); VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO}; if(vkBeginCommandBuffer(c,&bi)!=VK_SUCCESS)throw std::runtime_error("begin");
    vkCmdResetQueryPool(c,queries,0,2); vkCmdBindPipeline(c,VK_PIPELINE_BIND_POINT_COMPUTE,pipe.pipeline());vkCmdBindDescriptorSets(c,VK_PIPELINE_BIND_POINT_COMPUTE,pipe.layout(),0,1,&set,0,nullptr);vkCmdWriteTimestamp(c,VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,queries,0);pipe.dispatch(c,grid);vkCmdWriteTimestamp(c,VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,queries,1);if(vkEndCommandBuffer(c)!=VK_SUCCESS)throw std::runtime_error("end");ctx.submit_and_wait(c);
    uint64_t ts[2]{};if(vkGetQueryPoolResults(ctx.device(),queries,0,2,sizeof(ts),ts,sizeof(uint64_t),VK_QUERY_RESULT_64_BIT)!=VK_SUCCESS)throw std::runtime_error("timestamp");return double(ts[1]-ts[0])*ctx.properties().limits.timestampPeriod/1.0e6;
  }
};
double pct(std::vector<double> v,double p){std::sort(v.begin(),v.end());size_t i=static_cast<size_t>(p*(v.size()-1));return v[i];}
int active(uint32_t m){
  Runner r(m);for(int i=0;i<5;++i)r.run(2);std::vector<double> t;for(int i=0;i<30;++i)t.push_back(r.run(2));
  const double med=pct(t,.5);const double p95=pct(t,.95);const double unique=8*2654208.0/med/1e6;const double effective=m*8*2654208.0/med/1e6;
  std::cout<<std::fixed<<std::setprecision(6)<<"M="<<m<<" grid_workgroups=2 U=8 min_ms="<<pct(t,0)<<" median_ms="<<med<<" p95_ms="<<p95<<"\n";
  std::cout<<"modeled_unique_expert_GBps="<<unique<<" effective_token_expert_GBps="<<effective<<" peak_share_percent="<<effective/89.6*100.0<<"\n";
  std::cout<<"projected_48_layer_ms="<<med*48<<" projected_tokens_per_sec="<<(1000.0/(med*48))<<"\n";return med<.65?0:1;
}
}
int main(int argc,char**argv){try{std::string mode=argc>1?argv[1]:"--bench-active";if(mode=="--bench-active")return active(4);if(mode=="--bench-suite"){for(uint32_t m:{1u,4u,8u})if(active(m)!=0)return 1;return 0;}std::cerr<<"usage: megakernel_bench --bench-active|--bench-suite\n";return 2;}catch(const std::exception&e){std::cerr<<"benchmark failure: "<<e.what()<<"\n";return 1;}}
