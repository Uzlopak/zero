#include "model_gpu.hpp"
#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "test_support.hpp"
#include <array>
#include <algorithm>
#include <cstring>

int main() {
  using namespace zero;
  using namespace model_runner_test;
  {
    const auto invalid=open_fixture(16,top,true);
    const auto runner=ModelRunner::create(invalid,16,ModelRunner::Speculation::disabled);
    test_require(!runner && runner.error().message.find("ffn_gate_inp.weight")!=std::string::npos,
        "late model initialization did not return its missing-router error");
  }
  const auto file=open_fixture(16);
  auto ctx=test_value(VkDeviceContext::create(false));
  const auto config=test_value(ModelConfig::create(file));
  auto weights=test_value(ModelWeights::create(ctx,file));
  const auto packed=test_value(weights.qkv("blk.0.",hidden,heads*head_dim,kv_heads*head_dim));
  const auto payload=packed.payload->handle(),scales=packed.scales->handle();
  test_require(weights.repacker()!=nullptr,"preparation engine was not initialized");
  test_ok(weights.finish_preparation());
  test_ok(weights.finish_preparation());
  test_require(weights.repacker()==nullptr,"completed preparation retained staging resources");
  const auto cached=test_value(weights.qkv("blk.0.",hidden,heads*head_dim,kv_heads*head_dim));
  test_require(cached.payload->handle()==payload && cached.scales->handle()==scales && !weights.repacker(),
      "releasing preparation resources changed or reloaded cached weights");
  // Individual Q is not the cached, combined QKV tensor. A later upload must
  // recreate preparation resources and survive releasing them a second time.
  const auto query=test_value(weights.matrix("blk.0.attn_q.weight",hidden,heads*head_dim));
  test_require(weights.repacker()!=nullptr,"late Q8 upload failed to recreate its engine");
  test_ok(weights.finish_preparation());
  std::array<float,hidden> values{};
  for (size_t i=0;i<values.size();++i) values[i]=float(int(i%11)-5)*0.1f;
  auto input=test_value(kernel_upload<float>(ctx,values));
  auto step=test_value(kernel_buffer(ctx,INKLING_STEP_WORDS*sizeof(uint32_t)));
  std::fill_n(step.data<uint32_t>(),INKLING_STEP_WORDS,0u);
  step.data<uint32_t>()[1]=1;
  auto batch=test_value(KernelBatch::create(ctx));
  auto gpu=test_value(ModelGpu::create(ctx,batch,config,step,1));
  const auto* all=test_value(gpu.dense("retained QKV",input,cached));
  const auto* q=test_value(gpu.dense("late Q",input,query));
  test_ok(batch.run());
  test_require(std::memcmp(all->mapped(),q->mapped(),heads*head_dim*sizeof(float))==0,
      "retained or late-uploaded Q8 weights changed after preparation cleanup");
}
