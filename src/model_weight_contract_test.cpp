#include "model_weights.hpp"
#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <iostream>
#include <string_view>
#include <unistd.h>

namespace {
using namespace zero;
using namespace model_runner_test;

void scale_contract() {
  for (const float stored:{0.f,-0.f,1.f,8.f,-2.f}) {
    const auto file=open_fixture(16,top,false,false,stored);
    const auto config=test_value(ModelConfig::create(file));
    test_require(config.route_scale==(stored==0.f?1.f:stored),
        "expert_weights_scale metadata zero must mean identity, not zero output");
  }
  const auto zero_file=open_fixture(16,top,false,false,0.f);
  const auto one_file=open_fixture(16,top,false,false,1.f);
  auto zero_runner=test_value(ModelRunner::create(zero_file,16));
  auto one_runner=test_value(ModelRunner::create(one_file,16));
  for (const uint32_t token:{7u,13u}) {
    const auto actual=test_value(zero_runner.forward(token));
    const auto expected=test_value(one_runner.forward(token));
    test_require(std::ranges::equal(actual,expected),"metadata scale zero and one produced different logits");
  }
}

void projection_scales() {
  auto ctx=test_value(VkDeviceContext::create(false));
  for (const auto* scale:{"blk.0.attn_q.scale","blk.0.attn_k.scale","blk.0.attn_v.scale",
                          "blk.0.attn_output.scale","blk.6.loop_msg_query.scale","output.scale",
                          "blk.0.attn_q.input_scale","output.input_scale",
                          "blk.0.ffn_gate_up_exps.input_scale","unused.input_scale"}) {
    const auto file=open_fixture(16,top,false,false,expert_scale,scale);
    const auto config=ModelConfig::create(file);
    test_require(!config && config.error().code==ErrorCode::unsupported &&
        config.error().message.find(scale)!=std::string::npos,
        "configuration silently accepted an unsupported scale tensor");
    const auto weights=ModelWeights::create(ctx,file);
    test_require(!weights && weights.error().code==ErrorCode::unsupported &&
        weights.error().message.find(scale)!=std::string::npos,
        "direct weight loader silently accepted an unsupported scale tensor");
  }
  // Legitimate MoE .scale tensors accompany 3D expert weights and stay allowed.
  const auto valid=open_fixture(16);
  test_value(ModelConfig::create(valid));
  auto checked=test_value(ModelWeights::create(ctx,valid));
  test_require(test_value(checked.matrix("output.weight",hidden,vocab)).q8_scales_finite,
      "head loader did not preserve the checked finite-scale proof");
}
}

int main(int argc,char** argv) {
  const std::string_view mode=argc==2?argv[1]:"all";
  test_require(argc<=2 && (mode=="all" || mode=="scale" || mode=="projection"),
      "usage: model_weight_contract_test [scale|projection]");
  if (mode!="projection") scale_contract();
  if (mode!="scale") projection_scales();
  const std::string path="/home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf";
  if (access(path.c_str(),R_OK)==0) {
    const auto file=test_value(GgufFile::open(path));
    const auto config=test_value(ModelConfig::create(file));
    const auto stored=file.metadata().find("inkling2_loop.expert_weights_scale");
    test_require(stored!=file.metadata().end(),"real model has no expert scale metadata");
    std::cout<<"real_model_stored_scale="<<stored->second.real<<" effective_scale="<<config.route_scale<<'\n';
  }
}
