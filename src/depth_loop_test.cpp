#include "test_support.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <iostream>
#include <iomanip>
#include <sstream>

namespace zero {
namespace {
using Values = std::vector<float>;
constexpr uint32_t guards = 16;
constexpr float canary = -713.25f;
Values values(size_t count, uint32_t seed, float scale = 1.f) {
  Values out(count);
  for (size_t i = 0; i < count; ++i)
    out[i] = float(int((i*(seed+3)+i/17+seed*13)%239)-119)*scale/127.f;
  return out;
}
Buffer guarded(VkDeviceContext& ctx, uint32_t count) {
  return test_value(kernel_upload<float>(ctx,Values(size_t(count)+guards,canary)));
}
Values cpu_mix(const std::vector<Values>& x, const Values& query, uint32_t h, uint32_t selected) {
  std::vector<std::vector<double>> normalized(x.size(),std::vector<double>(h));
  std::vector<double> scores(x.size());
  for (size_t s = 0; s < x.size(); ++s) {
    double squares = 0;
    for (float v : x[s]) squares += double(v)*v;
    const double inv = 1/std::sqrt(squares/h+1e-6);
    for (uint32_t c = 0; c < h; ++c) {
      normalized[s][c] = x[s][c]*inv;
      scores[s] += normalized[s][c]*query[selected*h+c];
    }
  }
  const auto maximum = std::max_element(scores.begin(),scores.end());
  test_require(maximum != scores.end(),"depth reference requires at least one source");
  const double peak = *maximum;
  double sum = 0;
  for (auto& score : scores) { score = std::exp((score-peak)/std::sqrt(double(h))); sum += score; }
  Values out(h);
  for (uint32_t c = 0; c < h; ++c) {
    double v = 0;
    for (size_t s = 0; s < x.size(); ++s) v += normalized[s][c]*scores[s]/sum;
    out[c] = float(v);
  }
  return out;
}
std::array<Values,2> cpu_control(const Values& x, const Values& message, const Values& down,
    const Values& gain, const Values& forget, const Values& norm,
    uint32_t h, uint32_t r, uint32_t role, float epsilon) {
  std::array<Values,2> result{Values(r),Values(h)};
  double xs = 0, ms = 0;
  for (uint32_t c = 0; c < h; ++c) { xs += double(x[c])*x[c]; ms += double(message[role*h+c])*message[role*h+c]; }
  xs = 1/std::sqrt(xs/h+1e-6); ms = 1/std::sqrt(ms/h+1e-6);
  std::vector<double> rank(r), blend(h);
  for (uint32_t row = 0; row < r; ++row) {
    double current = 0, history = 0;
    for (uint32_t c = 0; c < h; ++c) {
      current += double(x[c])*down[2*row*h+c];
      history += double(message[role*h+c])*down[(2*row+1)*h+c];
    }
    rank[row] = current*xs+history*ms;
    result[0][row] = float(rank[row]);
  }
  double squares = 0;
  for (uint32_t c = 0; c < h; ++c) {
    double g = 0, f = 0;
    for (uint32_t row = 0; row < r; ++row) { g += rank[row]*gain[c*r+row]; f += rank[row]*forget[c*r+row]; }
    blend[c] = x[c]-std::tanh(f)*x[c]+std::tanh(g)*message[role*h+c];
    squares += blend[c]*blend[c];
  }
  const double inv = 1/std::sqrt(squares/h+epsilon);
  for (uint32_t c = 0; c < h; ++c) result[1][c] = float(blend[c]*norm[c]*inv);
  return result;
}
void exact(const Buffer& actual, const Buffer& expected, uint32_t count, const std::string& name) {
  for (uint32_t i = 0; i < count; ++i) {
    const float a = actual.data<float>()[i], e = expected.data<float>()[i];
    if (test_fp32_close(a,e)) continue;
    std::ostringstream message;
    message << name << " index=" << i << " actual=" << std::hexfloat << a << " expected=" << e
            << " actual_bits=0x" << std::hex << std::bit_cast<uint32_t>(a)
            << " expected_bits=0x" << std::bit_cast<uint32_t>(e);
    test_require(false, message.str());
  }
}
void check_guards(const Buffer& buffer, uint32_t count) {
  for (uint32_t i = count; i < count+guards; ++i)
    if (buffer.data<float>()[i] != canary) test_require(false, "depth/loop output canary changed");
}
uint32_t check(VkDeviceContext& ctx, ModelConfig cfg, uint32_t h, uint32_t r, uint32_t sources, uint32_t queries) {
  cfg.hidden = h; cfg.rank = r; cfg.epsilon = 3e-5f;
  std::vector<Values> x(sources);
  std::deque<Buffer> inputs;
  for (uint32_t s = 0; s < sources; ++s) { x[s] = values(h,3+s*7); inputs.push_back(test_value(kernel_upload<float>(ctx,x[s]))); }
  const auto query = values(size_t(queries)*h,29,0.25f), messages = values(size_t(4)*h,31);
  auto qb = test_value(kernel_upload<float>(ctx,query)), mb = test_value(kernel_upload<float>(ctx,messages));
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{19u,1u,0u,0u}));
  auto epsilon = test_value(kernel_upload<float>(ctx,std::array{1e-6f,0.f,1.f,0.f}));
  auto norm_params = test_value(kernel_upload<float>(ctx,std::array{cfg.epsilon,0.f,1.f,0.f}));
  std::array<Values,3> down, gain, forget, norm, retained_cpu;
  std::array<Buffer,3> db, gb, fb, nb, old_raw, old_rank, blend, expected, raw, rank;
  std::array<ModelMatrix,3> dm, gm, fm, nm;
  std::array<const Buffer*,3> old_input, new_input, supplied_rank;
  for (uint32_t b = 0; b < 3; ++b) {
    down[b] = values(size_t(2)*h*r,11+b*3,0.016f);
    gain[b] = values(size_t(h)*r,17+b*5,0.04f); forget[b] = values(size_t(h)*r,23+b*7,0.05f);
    norm[b] = values(h,29+b*11); for (auto& v : norm[b]) v += 0.75f;
    db[b] = test_value(kernel_upload<float>(ctx,down[b])); gb[b] = test_value(kernel_upload<float>(ctx,gain[b]));
    fb[b] = test_value(kernel_upload<float>(ctx,forget[b])); nb[b] = test_value(kernel_upload<float>(ctx,norm[b]));
    dm[b] = {&db[b],&db[b],2*h,r,GgufType::F32}; gm[b] = {&gb[b],&gb[b],r,h,GgufType::F32};
    fm[b] = {&fb[b],&fb[b],r,h,GgufType::F32}; nm[b] = {&nb[b],&nb[b],h,1,GgufType::F32};
    old_raw[b] = guarded(ctx,h); old_rank[b] = guarded(ctx,r); blend[b] = guarded(ctx,h);
    expected[b] = guarded(ctx,h); raw[b] = guarded(ctx,h); rank[b] = guarded(ctx,r);
    old_input[b] = &old_raw[queries == 1 ? 0 : b]; new_input[b] = &raw[b]; supplied_rank[b] = &rank[b];
  }
  std::array<const Buffer*,5> source; source.fill(&inputs.back());
  std::vector<const Buffer*> earlier;
  for (uint32_t s = 0; s+1 < sources; ++s) { source[s] = &inputs[s]; earlier.push_back(&inputs[s]); }
  auto old_mix = test_value(KernelBatch::create(ctx)), old_control = test_value(KernelBatch::create(ctx)), direct = test_value(KernelBatch::create(ctx)), production = test_value(KernelBatch::create(ctx));
  auto direct_gpu = test_value(ModelGpu::create(ctx,direct,cfg,step,1)), gpu = test_value(ModelGpu::create(ctx,production,cfg,step,1));
  auto normalized = test_value(kernel_buffer(ctx,size_t(sources)*h*4)), scores = test_value(kernel_buffer(ctx,size_t(sources)*queries*4));
  auto mixed = guarded(ctx,queries*h);
  test_ok(old_mix.add("old depth sources","block_ops",{sources,h,1,1,8},{sources,1,1},
      {{0,*source[0]},{1,*source[1]},{2,epsilon},{3,normalized,true},{4,*source[2]},{5,*source[3]},{6,*source[4]}}));
  test_ok(old_mix.add("old depth scores","dense_proj",{sources,h,queries,1,0},{1,sources,1},
      {{0,normalized},{1,qb},{2,qb},{3,scores,true}}));
  test_ok(old_mix.add("old depth mix","block_ops",{queries,h,sources,1,4},{(h+127)/128,queries,1},
      {{0,normalized},{1,scores},{3,mixed,true}}));
  for (uint32_t b = 0; b < queries; ++b)
    test_ok(old_mix.add("old select","block_ops",{1,h,b+1,queries,11},{(h+127)/128,1,1},
        {{0,mixed},{3,old_raw[b],true}}));
  test_ok(old_control.add("old rank QKV","loop_down_qkv",{1,h,r,1,0},{3*r,1,1},
      {{0,*old_input[0]},{1,mb},{2,db[0]},{3,old_rank[0],true},{4,*old_input[1]},
       {5,*old_input[2]},{6,db[1]},{7,db[2]},{8,old_rank[1],true},{9,old_rank[2],true}}));
  for (uint32_t b = 0; b < 3; ++b) {
    test_ok(old_control.add("old loop blend","loop_gate",{1,h,r,b+1,1},{(h+7)/8,1,1},
        {{0,old_rank[b]},{1,gb[b]},{2,fb[b]},{3,*old_input[b]},{4,mb},{5,blend[b],true}}));
    test_ok(old_control.add("old final norm","block_ops",{1,h,1,1,0},{1,1,1},
        {{0,blend[b]},{1,nb[b]},{2,norm_params},{3,expected[b],true}}));
  }
  Values packed = query;
  for (const auto& matrix : down) packed.insert(packed.end(),matrix.begin(),matrix.end());
  packed.insert(packed.end(),{1e-6f,0.f,0.f,0.f});
  auto packed_weights = test_value(kernel_upload<float>(ctx,packed));
  test_ok(direct.add("mix_loop_down_qkv","depth_loop_down",{1,h,r,sources,queries},{3*r,1,1},
      {{0,*source[0]},{1,*source[1]},{2,*source[2]},{3,*source[3]},{4,inputs.back()},
       {5,packed_weights},{6,mb},{7,raw[0],true},{8,raw[1],true},{9,raw[2],true},{10,step},
       {11,rank[0],true},{12,rank[1],true},{13,rank[2],true}}));
  const auto direct_result = test_value(direct_gpu.control_qkv_norm(new_input,mb,dm,gm,fm,nm,supplied_rank));
  const auto result = test_value(gpu.control_qkv_mix_norm(earlier,inputs.back(),{&qb,&qb,h,queries,GgufType::F32},mb,dm,gm,fm,nm));
  if (direct.measurements().size() != 2 || production.measurements().size() != 2 ||
      production.measurements()[0].name != "mix_loop_down_qkv")
    test_require(false, "depth/loop must record one rank producer and one gate/RMS consumer");
  test_ok(old_mix.prepare(0,true)); test_ok(old_control.prepare(0,true)); test_ok(direct.prepare(0,true)); test_ok(production.prepare(0,true));
  if ((*test_value(production.recorded_graph())).dispatches[0].grid != std::array{3*r,1u,1u})
    test_require(false, "depth/loop collapsed rank-row workgroups");
  uint32_t maximum = 0;
  test_require(production.measurements().front().diagnostics.subgroup_size==8 &&
      (*test_value(production.recorded_graph())).dispatches.front().workgroup==std::array{8u,1u,1u},
      "depth loop must use one logical subgroup8 per workgroup");
  for (const auto& measurement : production.measurements()) {
    const auto& d = measurement.diagnostics;
    if (!d.register_spill_stats || d.registers > 56 || d.spills || d.fills)
      test_require(false, measurement.name+" exceeds <=56 GRF zero-spill budget");
    maximum = std::max(maximum,d.registers);
  }
  for (uint32_t iteration = 0; iteration < 5; ++iteration) {
    const uint32_t active = iteration&1 ? 0 : 1;
    step.data<uint32_t>()[0] = std::array{19u,17u,29u,0u,7u}[iteration]; step.data<uint32_t>()[1] = active;
    for (uint32_t s = 0; s < sources; ++s) {
      x[s] = values(h,3+s*7+iteration*11);
      std::copy(x[s].begin(),x[s].end(),inputs[s].data<float>());
    }
    if (active) {
      test_ok(old_mix.run());
      for (uint32_t b = 0; b < 3; ++b) retained_cpu[b] = cpu_mix(x,query,h,queries == 1 ? 0 : b);
    }
    test_ok(old_control.run()); test_ok(direct.run()); test_ok(production.run()); // Only under the parent's GPU lease.
    for (uint32_t b = 0; b < 3; ++b) {
      exact(raw[b],*old_input[b],h,"depth/loop raw mix changed old FP32 bits role="+std::to_string(b)+
          " iteration="+std::to_string(iteration)+" active="+std::to_string(active));
      const auto cpu = cpu_control(retained_cpu[b],messages,down[b],gain[b],forget[b],norm[b],h,r,b,cfg.epsilon);
      test_ok(require_kernel_accuracy("depth/loop CPU mix",test_value(kernel_max_error({raw[b].data<float>(),h},retained_cpu[b])),4e-5f));
      test_ok(require_kernel_accuracy("depth/loop CPU rank",test_value(kernel_max_error({rank[b].data<float>(),r},cpu[0])),1e-4f));
      test_ok(require_kernel_accuracy("old depth/loop CPU rank",test_value(kernel_max_error({old_rank[b].data<float>(),r},cpu[0])),1e-4f));
      test_ok(require_kernel_accuracy("direct depth/loop CPU output",test_value(kernel_max_error({direct_result[b]->data<float>(),h},cpu[1])),2e-4f));
      test_ok(require_kernel_accuracy("depth/loop CPU output",test_value(kernel_max_error({result[b]->data<float>(),h},cpu[1])),2e-4f));
      for (const auto* buffer : {&raw[b],&blend[b],&expected[b]}) check_guards(*buffer,h);
      for (const auto* buffer : {&rank[b],&old_rank[b]}) check_guards(*buffer,r);
    }
  }
  return maximum;
}
}
bool run_depth_loop_tests() {
  const auto file = model_runner_test::open_fixture();
  const auto cfg = test_value(ModelConfig::create(file));
  auto ctx = test_value(VkDeviceContext::create());
  uint32_t maximum = 0;
  for (uint32_t h : {64u,2304u}) for (uint32_t rank : {8u,64u})
    for (uint32_t sources = 1; sources <= 5; ++sources) for (uint32_t queries : {1u,3u})
      maximum = std::max(maximum,check(ctx,cfg,h,rank,sources,queries));
  std::cout << "PASS depth/loop old bits, CPU raw/rank/normalized, retained zero rows and rank grids; max GRFs="
            << maximum << ", zero spills/fills\n";
  return true;
}
}
