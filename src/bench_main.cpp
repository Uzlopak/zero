#include "vk_buffer.hpp"
#include "vk_pipeline.hpp"
#include "moe_reference.hpp"
#include "gguf.hpp"
#include "nvfp4_codec.hpp"
#include <algorithm>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
#include <cstring>
#include <memory>
#include <unistd.h>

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

struct RealTensorRange {
  uint64_t start{};
  uint64_t offset{};
  uint64_t bytes{};
};

const GgufTensor& require_tensor(const GgufFile& file, const std::string& name) {
  for (const auto& tensor : file.tensors()) if (tensor.name == name) return tensor;
  throw std::runtime_error("missing GGUF tensor: " + name);
}

RealTensorRange tensor_range(const GgufFile& file, const GgufTensor& tensor) {
  const size_t page = static_cast<size_t>(sysconf(_SC_PAGESIZE));
  const uint64_t start = (tensor.byte_offset / page) * page;
  const uint64_t end = ((tensor.byte_offset + tensor.byte_size + page - 1u) / page) * page;
  return {start, tensor.byte_offset - start, end - start};
}

struct RealNvfp4Runner {
  uint32_t m;
  GgufFile model;
  VkDeviceContext ctx;
  std::unique_ptr<ComputePipeline> pipe;
  VkCommandPool pool{};
  VkQueryPool queries{};
  VkDescriptorPool descriptor_pool{};
  VkDescriptorSet descriptor_set{};
  HostImportedBuffer gate_up, down;
  Buffer input, norm, router, gate_scale, down_scale, handoff, output, state, routing, eviction;
  const GgufTensor* gate_tensor{};
  const GgufTensor* down_tensor{};
  RealTensorRange gate_range{}, down_range{};

  RealNvfp4Runner(const std::string& path, uint32_t batch, uint32_t layer)
      : m(batch), model(GgufFile::open(path, false)), ctx() {
    const std::string prefix = "blk." + std::to_string(layer) + ".";
    gate_tensor = &require_tensor(model, prefix + "ffn_gate_up_exps.weight");
    down_tensor = &require_tensor(model, prefix + "ffn_down_exps.weight");
    const auto& norm_tensor = require_tensor(model, prefix + "ffn_norm.weight");
    const auto& router_tensor = require_tensor(model, prefix + "ffn_gate_inp.weight");
    const auto& gate_scale_tensor = require_tensor(model, prefix + "ffn_gate_up_exps.scale");
    const auto& down_scale_tensor = require_tensor(model, prefix + "ffn_down_exps.scale");
    if (gate_tensor->type != GgufType::NVFP4 || down_tensor->type != GgufType::NVFP4 ||
        norm_tensor.type != GgufType::F32 || router_tensor.type != GgufType::F32 ||
        gate_scale_tensor.type != GgufType::F32 || down_scale_tensor.type != GgufType::F32)
      throw std::runtime_error("real runner requires F32 metadata and NVFP4 expert tensors");
    if (gate_tensor->shape != std::vector<uint64_t>{2304, 2304, 128} ||
        down_tensor->shape != std::vector<uint64_t>{1152, 2304, 128})
      throw std::runtime_error("unexpected Inkling Layer tensor shapes");

    pipe = std::make_unique<ComputePipeline>(ctx, "build/moe_megakernel.spv",
                                             PipelineSpec{m, 2304, 1152, 128, 1});
    gate_range = tensor_range(model, *gate_tensor);
    down_range = tensor_range(model, *down_tensor);
    // A file tensor is often only 32-byte aligned. The import object attempts
    // zero-copy first; its fallback copies exactly this tensor, so descriptors
    // always start at offset zero and satisfy storage-buffer alignment.
    gate_up = HostImportedBuffer(ctx, const_cast<uint8_t*>(model.data() + gate_tensor->byte_offset), gate_tensor->byte_size);
    down = HostImportedBuffer(ctx, const_cast<uint8_t*>(model.data() + down_tensor->byte_offset), down_tensor->byte_size);

    input = Buffer(ctx, static_cast<VkDeviceSize>(m) * 2304u * sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    norm = Buffer(ctx, 2304u * sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    router = Buffer(ctx, 128u * 2304u * sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    gate_scale = Buffer(ctx, 128u * sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    down_scale = Buffer(ctx, 128u * sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    handoff = Buffer(ctx, static_cast<VkDeviceSize>(m) * 8u * 1152u * sizeof(uint16_t), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    output = Buffer(ctx, static_cast<VkDeviceSize>(m) * 2304u * sizeof(float), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    state = Buffer(ctx, 16, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT | VK_BUFFER_USAGE_TRANSFER_DST_BIT);
    routing = Buffer(ctx, static_cast<VkDeviceSize>(m) * (16u + 2304u) * sizeof(uint32_t), VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    eviction = Buffer(ctx, 20u * 1024u * 1024u, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);

    std::memcpy(norm.mapped(), model.data() + norm_tensor.byte_offset, norm_tensor.byte_size);
    const float* source_router = reinterpret_cast<const float*>(model.data() + router_tensor.byte_offset);
    float* target_router = router.data<float>();
    // GGUF stores this matrix as [hidden, experts]; the shader consumes [experts, hidden].
    for (uint32_t k = 0; k < 2304; ++k)
      for (uint32_t e = 0; e < 128; ++e) target_router[e * 2304u + k] = source_router[k * 128u + e];
    std::memcpy(gate_scale.mapped(), model.data() + gate_scale_tensor.byte_offset, gate_scale_tensor.byte_size);
    std::memcpy(down_scale.mapped(), model.data() + down_scale_tensor.byte_offset, down_scale_tensor.byte_size);
    for (uint32_t t = 0; t < m; ++t)
      for (uint32_t k = 0; k < 2304; ++k)
        input.data<float>()[t * 2304u + k] = 0.1f * std::sin(0.013f * float((t + 1u) * (k + 1u)));
    std::memset(handoff.mapped(), 0, handoff.size()); std::memset(output.mapped(), 0, output.size());
    std::memset(state.mapped(), 0, state.size()); std::memset(routing.mapped(), 0, routing.size());

    VkCommandPoolCreateInfo pool_info{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
    pool_info.queueFamilyIndex = ctx.queue_family();
    pool_info.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    if (vkCreateCommandPool(ctx.device(), &pool_info, nullptr, &pool) != VK_SUCCESS)
      throw std::runtime_error("real runner command pool");
    VkQueryPoolCreateInfo query_info{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO};
    query_info.queryType = VK_QUERY_TYPE_TIMESTAMP; query_info.queryCount = 2;
    if (vkCreateQueryPool(ctx.device(), &query_info, nullptr, &queries) != VK_SUCCESS)
      throw std::runtime_error("real runner query pool");
    VkDescriptorPoolSize pool_size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 12};
    VkDescriptorPoolCreateInfo descriptor_info{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
    descriptor_info.maxSets = 1; descriptor_info.poolSizeCount = 1; descriptor_info.pPoolSizes = &pool_size;
    if (vkCreateDescriptorPool(ctx.device(), &descriptor_info, nullptr, &descriptor_pool) != VK_SUCCESS)
      throw std::runtime_error("real runner descriptor pool");
    VkDescriptorSetLayout layout = pipe->descriptor_set_layout();
    VkDescriptorSetAllocateInfo allocate{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
    allocate.descriptorPool = descriptor_pool; allocate.descriptorSetCount = 1; allocate.pSetLayouts = &layout;
    if (vkAllocateDescriptorSets(ctx.device(), &allocate, &descriptor_set) != VK_SUCCESS)
      throw std::runtime_error("real runner descriptor set");
    VkDescriptorBufferInfo infos[12] = {
      {input.handle(), 0, input.size()}, {norm.handle(), 0, norm.size()}, {router.handle(), 0, router.size()},
      {gate_up.handle(), 0, gate_tensor->byte_size}, {gate_up.handle(), 0, gate_tensor->byte_size},
      {down.handle(), 0, down_tensor->byte_size}, {handoff.handle(), 0, handoff.size()},
      {output.handle(), 0, output.size()}, {state.handle(), 0, state.size()}, {routing.handle(), 0, routing.size()},
      {gate_scale.handle(), 0, gate_scale.size()}, {down_scale.handle(), 0, down_scale.size()}};
    VkWriteDescriptorSet writes[12]{};
    for (uint32_t i = 0; i < 12; ++i) { writes[i].sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET; writes[i].dstSet = descriptor_set; writes[i].dstBinding = i; writes[i].descriptorCount = 1; writes[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER; writes[i].pBufferInfo = &infos[i]; }
    vkUpdateDescriptorSets(ctx.device(), 12, writes, 0, nullptr);
  }

  ~RealNvfp4Runner() { if (descriptor_pool) vkDestroyDescriptorPool(ctx.device(), descriptor_pool, nullptr); if (queries) vkDestroyQueryPool(ctx.device(), queries, nullptr); if (pool) vkDestroyCommandPool(ctx.device(), pool, nullptr); }

  double dispatch(uint32_t grid) {
    VkCommandBufferAllocateInfo allocate{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
    allocate.commandPool = pool; allocate.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY; allocate.commandBufferCount = 1;
    VkCommandBuffer command{}; if (vkAllocateCommandBuffers(ctx.device(), &allocate, &command) != VK_SUCCESS) throw std::runtime_error("real runner command buffer");
    std::memset(state.mapped(), 0, state.size()); std::memset(output.mapped(), 0, output.size());
    evict_cache(ctx, eviction);
    VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO}; vkBeginCommandBuffer(command, &begin);
    vkCmdResetQueryPool(command, queries, 0, 2); vkCmdBindPipeline(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipe->pipeline());
    vkCmdBindDescriptorSets(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipe->layout(), 0, 1, &descriptor_set, 0, nullptr);
    vkCmdWriteTimestamp(command, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, queries, 0); pipe->dispatch(command, grid); vkCmdWriteTimestamp(command, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, queries, 1);
    if (vkEndCommandBuffer(command) != VK_SUCCESS) throw std::runtime_error("real runner command end");
    ctx.submit_and_wait(command);
    uint64_t timestamps[2]{}; if (vkGetQueryPoolResults(ctx.device(), queries, 0, 2, sizeof(timestamps), timestamps, sizeof(uint64_t), VK_QUERY_RESULT_64_BIT) != VK_SUCCESS) throw std::runtime_error("real runner timestamp");
    return double(timestamps[1] - timestamps[0]) * ctx.properties().limits.timestampPeriod / 1.0e6;
  }
};
double pct(std::vector<double> v,double p){std::sort(v.begin(),v.end());size_t i=static_cast<size_t>(p*(v.size()-1));return v[i];}

float real_weight(const GgufFile& model, const GgufTensor& tensor, uint32_t expert,
                  uint32_t row, uint32_t col, uint32_t rows, uint32_t cols,
                  float expert_scale) {
  const uint32_t blocks = (cols + 63u) / 64u;
  const uint64_t stride = uint64_t(blocks) * sizeof(BlockNVFP4);
  const uint64_t offset = tensor.byte_offset + (uint64_t(expert) * rows + row) * stride +
                          uint64_t(col / 64u) * sizeof(BlockNVFP4);
  BlockNVFP4 block{};
  std::memcpy(&block, model.data() + offset, sizeof(block));
  return nvfp4_value(block, col & 63u) * expert_scale;
}

std::vector<float> real_reference(const RealNvfp4Runner& runner, uint32_t& unique_experts) {
  constexpr uint32_t hidden = 2304, intermediate = 1152, experts = 128, top_k = 8;
  const float* x = runner.input.data<float>();
  const float* norm_w = runner.norm.data<float>();
  const float* router_w = runner.router.data<float>();
  const float* gate_scale = runner.gate_scale.data<float>();
  const float* down_scale = runner.down_scale.data<float>();
  std::vector<float> output(size_t(runner.m) * hidden, 0.0f), normalized(hidden), logits(experts), probs(top_k), activation(intermediate);
  std::vector<uint32_t> ids(experts); std::vector<bool> used(experts, false); unique_experts = 0;
  for (uint32_t t = 0; t < runner.m; ++t) {
    float mean_square = 0.0f;
    for (uint32_t k = 0; k < hidden; ++k) mean_square += x[t * hidden + k] * x[t * hidden + k];
    const float inv_rms = 1.0f / std::sqrt(mean_square / float(hidden) + 1e-6f);
    for (uint32_t k = 0; k < hidden; ++k) normalized[k] = x[t * hidden + k] * inv_rms * norm_w[k];
    float max_logit = -INFINITY;
    for (uint32_t e = 0; e < experts; ++e) { float value = 0.0f; for (uint32_t k = 0; k < hidden; ++k) value += normalized[k] * router_w[e * hidden + k]; logits[e] = value; max_logit = std::max(max_logit, value); ids[e] = e; }
    std::sort(ids.begin(), ids.end(), [&](uint32_t a, uint32_t b) { return logits[a] > logits[b] || (logits[a] == logits[b] && a < b); });
    float denominator = 0.0f; for (float value : logits) denominator += std::exp(value - max_logit);
    for (uint32_t slot = 0; slot < top_k; ++slot) { probs[slot] = std::exp(logits[ids[slot]] - max_logit) / denominator; if (!used[ids[slot]]) { used[ids[slot]] = true; ++unique_experts; } }
    for (uint32_t slot = 0; slot < top_k; ++slot) {
      const uint32_t expert = ids[slot];
      for (uint32_t j = 0; j < intermediate; ++j) { float gate = 0.0f, up = 0.0f; for (uint32_t k = 0; k < hidden; ++k) { gate += real_weight(runner.model, *runner.gate_tensor, expert, j, k, 2u * intermediate, hidden, 1.0f) * normalized[k]; up += real_weight(runner.model, *runner.gate_tensor, expert, intermediate + j, k, 2u * intermediate, hidden, 1.0f) * normalized[k]; } activation[j] = gate / (1.0f + std::exp(-gate)) * up; }
      for (uint32_t k = 0; k < hidden; ++k) { float sum = 0.0f; for (uint32_t j = 0; j < intermediate; ++j) sum += real_weight(runner.model, *runner.down_tensor, expert, k, j, hidden, intermediate, gate_scale[expert] * down_scale[expert]) * activation[j]; output[t * hidden + k] += probs[slot] * sum; }
    }
  }
  return output;
}

int active_real(const std::string& path, uint32_t layer) {
  RealNvfp4Runner runner(path, 4, layer);
  const auto diag = runner.pipe->diagnostics();
  uint32_t unique = 0; const auto expected = real_reference(runner, unique);
  // The two-workgroup preflight is intentionally untimed; it exercises the
  // bounded device barrier 100 times before any larger-grid timing series.
  for (uint32_t i = 0; i < 100; ++i) runner.dispatch(2);
  for (uint32_t i = 0; i < 5; ++i) runner.dispatch(24);
  std::vector<double> timings; timings.reserve(30);
  for (uint32_t i = 0; i < 30; ++i) timings.push_back(runner.dispatch(24));
  float error = 0.0f, expected_peak = 0.0f, actual_peak = 0.0f;
  for (size_t i = 0; i < expected.size(); ++i) { const float actual = runner.output.data<float>()[i]; error = std::max(error, std::abs(actual - expected[i])); expected_peak = std::max(expected_peak, std::abs(expected[i])); actual_peak = std::max(actual_peak, std::abs(actual)); }
  const double median = pct(timings, .5), p95 = pct(timings, .95);
  const double unique_bytes = double(unique) * 3.0 * 2304.0 * 1152.0 * 36.0 / 64.0;
  const double effective_bytes = double(4u * 8u) * 3.0 * 2304.0 * 1152.0 * 36.0 / 64.0;
  std::cout << "real_model layer=" << layer << " format=NVFP4 hidden=2304 intermediate=1152 experts=128 top_k=8 gate_storage=" << (runner.gate_up.imported() ? "external_host" : "fallback_memcpy") << " down_storage=" << (runner.down.imported() ? "external_host" : "fallback_memcpy") << "\n";
  std::cout << "pipeline subgroup=" << diag.subgroup_size << " registers=" << diag.registers << " spills=" << diag.spills << " fills=" << diag.fills << " slm_bytes=" << diag.slm_bytes << " stats_available=" << diag.available << "\n";
  std::cout << std::scientific << std::setprecision(9) << "M=4 grid_workgroups=24 U=" << unique << " min_ms=" << pct(timings, 0) << " median_ms=" << median << " p95_ms=" << p95 << " max_abs_err=" << error << " actual0=" << runner.output.data<float>()[0] << " expected0=" << expected[0] << " actual_peak=" << actual_peak << " expected_peak=" << expected_peak << '\n';
  std::cout << "modeled_unique_expert_GBps=" << unique_bytes / median / 1.0e6 << " effective_token_expert_GBps=" << effective_bytes / median / 1.0e6 << "\n";
  return error < 1e-2f && expected_peak > 1e-15f && actual_peak > 1e-15f ? 0 : 1;
}
int validate_gguf_for_step1(const std::string& path){auto model=GgufFile::open(path,false);uint64_t hidden=0,intermediate=0,experts=0,topk=0;for(const auto& [key,value]:model.metadata()){if(key=="inkling2_loop.embedding_length")hidden=value.integer;if(key=="inkling2_loop.expert_feed_forward_length")intermediate=value.integer;if(key=="inkling2_loop.expert_count")experts=value.integer;if(key=="inkling2_loop.expert_used_count")topk=value.integer;}std::cout<<"gguf path="<<path<<" tensors="<<model.tensor_count()<<" hidden="<<hidden<<" intermediate="<<intermediate<<" experts="<<experts<<" top_k="<<topk<<"\n";for(const auto& t:model.tensors())if(t.name=="blk.0.ffn_gate_up_exps.weight"||t.name=="blk.0.ffn_down_exps.weight")std::cout<<"gguf tensor="<<t.name<<" type="<<gguf_type_name(t.type)<<" shape="<<t.shape[0]<<"x"<<t.shape[1]<<"x"<<t.shape[2]<<" offset="<<t.byte_offset<<" bytes="<<t.byte_size<<"\n";if(hidden!=2048||intermediate!=768||experts!=128||topk!=8)throw std::runtime_error("GGUF is incompatible with Step 1 pipeline: model uses 2304x1152 NVFP4 MoE tensors");return 0;}
int active(uint32_t m){
  Runner r(m);const auto diag=r.pipe.diagnostics();std::cout<<"pipeline subgroup="<<diag.subgroup_size<<" registers="<<diag.registers<<" spills="<<diag.spills<<" fills="<<diag.fills<<" slm_bytes="<<diag.slm_bytes<<" stats_available="<<diag.available<<"\n";for(int i=0;i<2;++i)r.run(2);for(int i=0;i<5;++i)r.run(24);std::vector<double> t;for(int i=0;i<30;++i)t.push_back(r.run(24));
  const double med=pct(t,.5);const double p95=pct(t,.95);const double unique=8*2654208.0/med/1e6;const double effective=m*8*2654208.0/med/1e6;
  std::cout<<std::fixed<<std::setprecision(6)<<"M="<<m<<" grid_workgroups=24 producer_tasks="<<(m*8*12)<<" down_tasks="<<(m*128)<<" U=32 min_ms="<<pct(t,0)<<" median_ms="<<med<<" p95_ms="<<p95<<"\n";
  std::cout<<"modeled_unique_expert_GBps="<<unique<<" effective_token_expert_GBps="<<effective<<" peak_share_percent="<<effective/89.6*100.0<<"\n";
  std::cout<<"projected_48_layer_ms="<<med*48<<" projected_tokens_per_sec="<<(1000.0/(med*48))<<"\n";return med<.65?0:1;
}
}
int main(int argc,char**argv){try{std::string mode=argc>1?argv[1]:"--bench-active";std::string gguf_path;uint32_t layer=0;for(int i=2;i<argc;++i){if(std::string(argv[i])=="--gguf"&&i+1<argc)gguf_path=argv[++i];else if(std::string(argv[i])=="--layer"&&i+1<argc)layer=std::stoul(argv[++i]);else{std::cerr<<"unknown option: "<<argv[i]<<"\n";return 2;}}if(mode=="--bench-active"&&!gguf_path.empty())return active_real(gguf_path,layer);if(mode=="--bench-active")return active(4);if(mode=="--bench-suite"){if(!gguf_path.empty())return active_real(gguf_path,layer);for(uint32_t m:{1u,4u,8u})if(active(m)!=0)return 1;return 0;}std::cerr<<"usage: megakernel_bench --bench-active|--bench-suite [--gguf FILE] [--layer N]\n";return 2;}catch(const std::exception&e){std::cerr<<"benchmark failure: "<<e.what()<<"\n";return 1;}}
