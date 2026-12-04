#include "model_weights.hpp"
#include "model_runner_test_fixture.hpp"
#include "test_support.hpp"
#include <array>
#include <iostream>
#include <limits>
#include <string_view>

namespace {
using namespace zero;
using namespace model_runner_test;

void scalars() {
  for (const uint32_t type:{1u,3u,5u}) {
    const auto positive=open_integer_fixture("embedding_length",type,64);
    const auto value=positive.metadata().find("inkling2_loop.embedding_length");
    test_require(value!=positive.metadata().end() && value->second.signed_integer==64 &&
        value->second.integer==0,"parser did not store the signed scalar independently");
    test_require(test_value(ModelConfig::create(positive)).hidden==64,
        "positive signed metadata was read as unsigned storage");
    const auto zero=open_integer_fixture("rope.dimension_count",type,0);
    test_value(ModelConfig::create(zero));
    const auto negative=open_integer_fixture("rope.dimension_count",type,UINT64_MAX);
    const auto rejected=ModelConfig::create(negative);
    test_require(!rejected && rejected.error().message.find("negative")!=std::string::npos,
        "negative signed metadata needs an explicit nonnegative-value error");
  }
  for (const uint32_t type:{0u,2u,4u}) {
    const auto positive=open_integer_fixture("embedding_length",type,64);
    test_require(test_value(ModelConfig::create(positive)).hidden==64,"unsigned metadata lost its value");
    test_value(ModelConfig::create(open_integer_fixture("rope.dimension_count",type,0)));
    const auto maximum=type==0?UINT8_MAX:type==2?UINT16_MAX:UINT32_MAX;
    const auto config=test_value(ModelConfig::create(open_integer_fixture("context_length",type,maximum)));
    test_require(config.context==maximum,"unsigned maximum was narrowed or treated as signed");
  }
  // Keep the accepted type set unchanged; 64-bit metadata is not a supported
  // dimension encoding even when its value would fit into uint32_t.
  for (const uint32_t type:{10u,11u}) {
    test_require(!ModelConfig::create(open_integer_fixture("context_length",type,64)),
        "the metadata fix silently widened the supported type set");
    test_require(!ModelConfig::create(open_integer_fixture("context_length",type,uint64_t(UINT32_MAX)+1)),
        "out-of-range metadata was truncated to uint32_t");
  }
}

void arrays() {
  for (const uint32_t type:{4u,5u}) {
    const auto config=test_value(ModelConfig::create(open_integer_fixture("attention.head_count",type,heads,true)));
    test_require(config.attention.size()==layers,"layer array lost model layers");
    for (const auto& layer:config.attention)
      test_require(layer.heads==heads,"positive layer-array value changed");
    const auto zero=ModelConfig::create(open_integer_fixture("attention.head_count",type,0,true));
    test_require(!zero && zero.error().message.find("attention shape")!=std::string::npos,
        "zero layer count must reach shape validation without becoming a signed-value error");
  }
  for (const int64_t value:std::array<int64_t,3>{-1,-2,INT32_MIN}) {
    const auto negative=ModelConfig::create(open_integer_fixture("attention.head_count",5,uint64_t(value),true));
    test_require(!negative && negative.error().message.find("negative")!=std::string::npos,
        "negative INT32 layer value was reinterpreted as a large unsigned value");
  }
  const auto large_unsigned=ModelConfig::create(open_integer_fixture("attention.head_count",4,UINT32_MAX,true));
  test_require(!large_unsigned && large_unsigned.error().message.find("attention shape")!=std::string::npos,
      "UINT32 layer values must retain their unsigned interpretation before shape checks");
}

void attention_widths() {
  for (const auto* key:{"attention.value_length","attention.value_length_swa",
                        "attention.key_length","attention.key_length_swa"}) {
    const auto rejected=ModelConfig::create(open_integer_fixture(key,4,head_dim/2));
    test_require(!rejected && rejected.error().message.find("key/value")!=std::string::npos,
        "configuration accepted mismatched K/V head widths");
    test_value(ModelConfig::create(open_integer_fixture(key,4,head_dim)));
  }
}

void log_scale() {
  for (float value:{-1.f,-0.000001f,-INFINITY,std::numeric_limits<float>::quiet_NaN()}) {
    const auto rejected=ModelConfig::create(open_float_fixture("attention.log_scale_alpha",value));
    test_require(!rejected && rejected.error().message.find("log_scale_alpha")!=std::string::npos,
        "configuration accepted a negative or nonfinite attention.log_scale_alpha");
  }
  for (float value:{0.f,-0.f,0.1f,2.f}) {
    const auto config=test_value(ModelConfig::create(open_float_fixture("attention.log_scale_alpha",value)));
    test_require(config.log_alpha==value,"valid attention.log_scale_alpha changed");
  }
}
}

int main(int argc,char** argv) {
  const std::string_view mode=argc==2?argv[1]:"all";
  test_require(argc<=2 && (mode=="all" || mode=="scalar" || mode=="array" || mode=="attention" || mode=="alpha"),
      "usage: model_metadata_test [scalar|array|attention|alpha]");
  if (mode=="all" || mode=="scalar") scalars();
  if (mode=="all" || mode=="array") arrays();
  if (mode=="all" || mode=="attention") attention_widths();
  if (mode=="all" || mode=="alpha") log_scale();
  std::cout<<"metadata_signed_unsigned_and_layer_arrays=PASS\n";
}
