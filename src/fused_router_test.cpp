#include "test_support.hpp"
#include "model_moe.hpp"
#include "specialization_ids.hpp"
#include "non_moe_gpu.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <iostream>
#include <limits>
#include <numeric>
#include <vector>

namespace zero {
namespace {
constexpr uint32_t canary = 0x5a3917cdu;
constexpr uint32_t top = 8;
enum class Case { dot, ties, bias, nan_bias, nan_input, nan_scale, infinity };

Buffer guarded(VkDeviceContext& ctx, size_t bytes) {
  auto buffer = test_value(kernel_buffer(ctx,bytes+sizeof(uint32_t)));
  std::fill_n(buffer.data<uint32_t>(),buffer.size()/sizeof(uint32_t),canary);
  return buffer;
}
void check(bool condition, const char* message) {
  if (!condition) test_require(false, message);
}
void intact(const Buffer& buffer) {
  check(buffer.data<uint32_t>()[buffer.size()/sizeof(uint32_t)-1] == canary,
        "fused router changed buffer canary");
}
bool same_float(float a, float b) {
  return (std::isnan(a) && std::isnan(b)) || std::bit_cast<uint32_t>(a) == std::bit_cast<uint32_t>(b);
}

void cpu_check(const Buffer& input, const Buffer& router, const Buffer& bias,
               const Buffer& logits, const Buffer& routes, uint32_t m, uint32_t active,
               uint32_t hidden, uint32_t experts, float scale, Case kind) {
  for (uint32_t t = 0; t < m; ++t) {
    check(experts>0, "fused router needs experts");
    std::vector<float> probabilities(experts), scores(experts);
    std::vector<uint32_t> order(experts);
    std::iota(order.begin(),order.end(),0u);
    if (m == 1 || t < active) {
      for (uint32_t e = 0; e < experts; ++e) {
        double logit = 0;
        for (uint32_t c = 0; c < hidden; ++c)
          logit += double(input.data<float>()[t*hidden+c])*router.data<float>()[e*hidden+c];
        // Dyadic finite fixtures sum exactly regardless of the dot tree.
        check(same_float(logits.data<float>()[t*experts+e],float(logit)),
              "fused router CPU logit mismatch");
        probabilities[e] = float(1.0/(1.0+std::exp(-logit)));
        const float score = probabilities[e]+bias.data<float>()[e];
        scores[e] = std::isnan(score) ? -std::numeric_limits<float>::infinity() : score;
      }
      std::stable_sort(order.begin(),order.end(),[&](uint32_t a,uint32_t b) { return scores[a]>scores[b]; });
      float sum = 0;
      for (uint32_t i = 0; i < top; ++i) sum += probabilities[order[i]];
      const float denominator = sum + 1e-20f;
      for (uint32_t i = 0; i < top; ++i) {
        const auto actual = routes.data<ModelMoeRoute>()[t*top+i];
        const float weight = (probabilities[order[i]]/denominator)*scale;
        check(actual.expert == order[i],"fused router CPU stable selection mismatch");
        // The old GPU comparison below is bit-exact. CPU transcendentals can
        // differ by ulps; zero-logit tie/bias cases have exact binary weights.
        if (kind == Case::ties || kind == Case::bias || kind == Case::nan_bias)
          check(same_float(actual.weight,weight),"fused router CPU exact weight mismatch");
        else check((std::isnan(actual.weight) && std::isnan(weight)) ||
                   (std::isfinite(actual.weight) && std::abs(actual.weight-weight)<2e-6f),
                   "fused router CPU weight mismatch");
      }
    } else {
      for (uint32_t i = 0; i < top; ++i) {
        const auto route = routes.data<ModelMoeRoute>()[t*top+i];
        check(route.expert == UINT32_MAX && same_float(route.weight,0.0f),
              "fused router inactive route sentinel mismatch");
      }
      for (uint32_t e = 0; e < experts; ++e)
        check(logits.data<uint32_t>()[t*experts+e] == canary,"fused router inactive logit changed");
    }
  }
}

void routing(VkDeviceContext& ctx, uint32_t m, uint32_t experts, uint32_t hidden, Case kind, bool checked,
             bool parallel, uint32_t replays = 1, bool decode = false) {
  auto input = guarded(ctx,size_t(m)*hidden*sizeof(float));
  auto router = guarded(ctx,size_t(experts)*hidden*sizeof(float));
  auto bias = guarded(ctx,experts*sizeof(float));
  auto old_logits = guarded(ctx,size_t(m)*experts*sizeof(float));
  auto logits = guarded(ctx,size_t(m)*experts*sizeof(float));
  auto old_routes = guarded(ctx,size_t(m)*top*sizeof(ModelMoeRoute));
  auto routes = guarded(ctx,size_t(m)*top*sizeof(ModelMoeRoute));
  auto old_error = test_value(kernel_upload<uint32_t>(ctx,std::array{0x80u,canary,canary,canary}));
  auto error = test_value(kernel_upload<uint32_t>(ctx,std::array{0x80u,canary,canary,canary}));
  const auto step = test_value(kernel_upload<uint32_t>(ctx,std::array<uint32_t,132>{}));
  const float scale = kind == Case::nan_scale ? std::numeric_limits<float>::quiet_NaN() : 1.75f;
  const auto params = test_value(kernel_upload<float>(ctx,std::array{0.7f,1.2f,scale}));
  for (uint32_t i = 0; i < m*hidden; ++i) input.data<float>()[i] = float(int((i*7)%17)-8)/32;
  for (uint32_t e = 0; e < experts; ++e) {
    bias.data<float>()[e] = kind == Case::bias ? float((e*11)%13)/8 : 0;
    for (uint32_t c = 0; c < hidden; ++c)
      router.data<float>()[e*hidden+c] = kind == Case::ties || kind == Case::bias || kind == Case::nan_bias
          ? 0.0f : float(int((e*13+c*3+e*c)%31)-15)/64;
  }
  if (kind == Case::nan_bias) {
    std::fill_n(bias.data<float>(),experts,std::numeric_limits<float>::quiet_NaN());
    bias.data<float>()[experts-1] = 1.0f;
  }
  if (kind == Case::nan_input)
    input.data<float>()[0] = std::numeric_limits<float>::quiet_NaN();
  if (kind == Case::infinity) {
    // Positive input makes uniform +/-infinity router rows produce +/-infinity logits.
    std::fill_n(input.data<float>(),m*hidden,0.25f);
    std::fill_n(router.data<float>(),hidden,std::numeric_limits<float>::infinity());
    std::fill_n(router.data<float>()+hidden,hidden,-std::numeric_limits<float>::infinity());
  }
  const std::vector<uint32_t> saved_input(input.data<uint32_t>(),input.data<uint32_t>()+input.size()/4);
  const std::vector<uint32_t> saved_router(router.data<uint32_t>(),router.data<uint32_t>()+router.size()/4);
  const std::vector<uint32_t> saved_bias(bias.data<uint32_t>(),bias.data<uint32_t>()+bias.size()/4);
  auto old = test_value(KernelBatch::create(ctx)), fused = test_value(KernelBatch::create(ctx));
  test_ok(old.add("reference router","inkling_moe_router",{m,hidden,64,experts,0},{(experts+7)/8,m,1},
    {{0,input},{2,router},{7,old_logits,true},{10,step}}));
  test_ok(old.add("reference route","inkling_moe_route",{m,hidden,64,experts,checked ? 1u : 0u},{m,1,1},
    {{0,checked ? old_error : bias,checked},{1,bias},{7,old_logits},{8,params},
     {9,old_routes,true},{10,step}}));
  // The parallel router spreads experts over ceil(experts/8) groups per token
  // and its monotonic arrival counters survive every replay without a reset.
  const uint32_t groups = parallel ? (experts+7)/8 : 1u;
  auto arrivals = guarded(ctx,m*sizeof(uint32_t));
  std::fill_n(arrivals.data<uint32_t>(),m,0u);
  std::vector<uint32_t> expected_arrivals(m,0u);
  Buffer compact;
  if (decode) {
    std::vector<uint16_t> halves;
    for (size_t i=0;i<size_t(experts)*hidden;++i) halves.push_back(uint16_t(saved_router[i]>>16));
    compact=test_value(kernel_upload<uint16_t>(ctx,halves));
    test_ok(fused.add("router projection","inkling_router_bf16",{m,hidden,64,experts,0},{experts/(INKLING_ROUTER_LOCAL_SIZE/8),m,1},
        {{0,input},{2,compact},{7,logits,true},{10,step}}));
    test_ok(fused.add("router selection","inkling_route_top8",{m,hidden,64,experts,uint32_t(checked)},{m,1,1},
        {{0,checked?error:bias,checked},{1,bias},{7,logits},{8,params},{9,routes,true},{10,step}}));
  } else if (parallel)
    test_ok(fused.add("parallel router","fused_moe_route_parallel",
      {m,hidden,64,experts,checked ? 1u : 0u},{groups,m,1},
      {{0,input},{1,bias},{2,router},{3,checked ? error : bias,checked},{7,logits,true},
       {8,params},{9,routes,true},{10,step},{11,arrivals,true}}));
  else
    test_ok(fused.add("fused router","fused_moe_route",{m,hidden,64,experts,checked ? 1u : 0u},{m,1,1},
      {{0,input},{1,bias},{2,router},{3,checked ? error : bias,checked},{7,logits,true},
       {8,params},{9,routes,true},{10,step}}));
  for (uint32_t active : {m,m>1 ? m-1 : 0u,0u}) for (uint32_t replay = 0; replay < replays; ++replay) {
    step.data<uint32_t>()[1] = active;
    for (const Buffer* b : {&old_logits,&logits,&old_routes,&routes})
      std::fill_n(b->data<uint32_t>(),b->size()/4,canary);
    old_error.data<uint32_t>()[0] = error.data<uint32_t>()[0] = 0x80u;
    test_ok(old.run());
    test_ok(fused.run());
    if (parallel) {
      for (uint32_t t = 0; t < m; ++t) {
        if (m == 1 || t < active) expected_arrivals[t] += groups;
        check(arrivals.data<uint32_t>()[t] == expected_arrivals[t],
              "parallel router arrival count mismatch");
      }
      intact(arrivals);
    }
    check(std::memcmp(logits.mapped(),old_logits.mapped(),logits.size()) == 0,
          "fused router differs from old logits (including canaries)");
    check(std::memcmp(routes.mapped(),old_routes.mapped(),routes.size()) == 0,
          "fused router differs from old route IDs/weights (including canaries)");
    const bool invalid = (kind == Case::nan_input || kind == Case::nan_scale) && (m == 1 || active != 0);
    check(error.data<uint32_t>()[0] == (0x80u | uint32_t(checked && invalid)),
          "fused router nonfinite error bit mismatch");
    check(std::memcmp(error.mapped(),old_error.mapped(),error.size()) == 0,"fused router error publication mismatch");
    check(std::memcmp(bias.mapped(),saved_bias.data(),bias.size()) == 0,"disabled error buffer alias modified bias");
    check(std::memcmp(input.mapped(),saved_input.data(),input.size()) == 0,"fused router changed input");
    check(std::memcmp(router.mapped(),saved_router.data(),router.size()) == 0,"fused router changed router weights");
    for (const Buffer* b : {&input,&router,&bias,&logits,&routes,&error}) intact(*b);
    cpu_check(input,router,bias,logits,routes,m,active,hidden,experts,scale,kind);
  }
}
}

void check_model_router_storage(VkDeviceContext&);

bool run_fused_router_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  check_model_router_storage(ctx);
  for (bool parallel : {false,true}) {
    for (uint32_t m : {1u,4u,8u,64u}) {
      for (uint32_t experts : {8u,17u,128u,257u,512u})
        routing(ctx,m,experts,192,Case::dot,true,parallel);
      for (Case kind : {Case::ties,Case::bias,Case::nan_bias,Case::nan_input,Case::nan_scale,Case::infinity})
        for (bool checked : {false,true}) routing(ctx,m,128,64,kind,checked,parallel);
    }
    routing(ctx,1,128,2304,Case::dot,true,parallel);
    // Real K and token widths detect shared-activation indexing and a paired
    // expert tail that the small arithmetic fixtures cannot exercise together.
    routing(ctx,4,128,2304,Case::dot,true,parallel);
    routing(ctx,8,129,2304,Case::dot,true,parallel);
  }
  for (Case kind : {Case::dot,Case::ties,Case::bias,Case::nan_bias,Case::nan_input,Case::nan_scale,Case::infinity})
    for (bool checked : {false,true}) routing(ctx,1,128,2304,kind,checked,false,1,true);
  routing(ctx,4,128,2304,Case::dot,true,false,1,true);
  routing(ctx,8,128,2304,Case::nan_scale,true,false,1,true);
  // Repeated replays exercise the cross-workgroup logit publication.
  routing(ctx,1,128,2304,Case::dot,true,true,100);
  routing(ctx,8,128,2304,Case::dot,true,true,25);
  std::cout << "PASS fused router: exact old logits/routes, CPU reference, M=1/4/8/64, inactive rows, ties, NaNs and canaries\n";
  return true;
}
}
