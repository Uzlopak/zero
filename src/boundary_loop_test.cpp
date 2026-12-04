#include "test_support.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include "specialization_ids.hpp"
#include <cmath>
#include <cstring>
#include <iostream>

namespace zero {
namespace {
constexpr uint32_t guards = 16;
constexpr float sentinel = -32768.0f;
using Values = std::vector<float>;
Values fixture(size_t count, uint32_t seed, float scale = 1.0f) {
  Values values(count);
  for (size_t i = 0; i < count; ++i)
    values[i] = float(int((i*(seed+3)+i/17+seed*13)%239)-119)*scale/127.0f;
  return values;
}
Buffer guarded(VkDeviceContext& ctx, size_t count, uint32_t seed) {
  auto values = fixture(count,seed);
  values.resize(count+guards,sentinel);
  return test_value(kernel_upload<float>(ctx,values));
}
void exact(const Buffer& a, const Buffer& b, size_t count, const char* what) {
  if (std::memcmp(a.mapped(),b.mapped(),count*sizeof(float))) test_require(false, what);
}
void close_mix(const Buffer& a, const Buffer& b, size_t count, const char* what) {
  for (size_t i=0;i<count;++i) test_require(test_fp32_close(a.data<float>()[i],b.data<float>()[i]),what);
}
// Independent FP64 boundary reference: scalar chronological convolution,
// scalar L2/query sums and source-ordered depth mixing, without SIMD emulation.
std::array<Values,2> boundary_reference(uint32_t h, uint32_t taps, uint32_t frames, uint32_t past,
    const std::vector<Buffer>& bank, const Buffer& input, const Buffer& projected,
    const Buffer& weights, const Buffer& history, const Buffer& query, bool add) {
  std::vector<std::vector<double>> source(bank.size()+1,std::vector<double>(h));
  std::array<Values,2> result{Values(h),Values(h)};
  for (uint32_t c = 0; c < h; ++c) {
    double sum = 0;
    for (uint32_t t = 0; t < taps; ++t) {
      const uint32_t lag = taps-1-t;
      const double value = !lag ? projected.data<float>()[c] : lag > past ? 0 :
          history.data<float>()[((past-lag)%frames)*h+c];
      sum += value*weights.data<float>()[c*taps+t];
    }
    double value = (projected.data<float>()[c]+sum)/std::sqrt(double(taps+1));
    if (add) value += input.data<float>()[c];
    source.back()[c] = value; result[0][c] = float(value);
    for (size_t s = 0; s < bank.size(); ++s) source[s][c] = bank[s].data<float>()[c];
  }
  std::vector<double> score(source.size());
  for (size_t s = 0; s < source.size(); ++s) {
    double sum = 0;
    for (double value : source[s]) sum += value*value;
    const double inv = 1/std::sqrt(sum/h+1e-6);
    for (uint32_t c = 0; c < h; ++c) { source[s][c] *= inv; score[s] += source[s][c]*query.data<float>()[c]; }
  }
  const double peak = *std::max_element(score.begin(),score.end());
  double den = 0;
  for (auto& value : score) { value = std::exp((value-peak)/std::sqrt(double(h))); den += value; }
  for (uint32_t c = 0; c < h; ++c) {
    double value = 0;
    for (size_t s = 0; s < source.size(); ++s) value += source[s][c]*(score[s]/den);
    result[1][c] = float(value);
  }
  return result;
}
Values rank_reference(uint32_t h, uint32_t rank, const Values& mixed, const Buffer& messages, const Buffer& down) {
  double xn = 0, mn = 0;
  for (uint32_t c = 0; c < h; ++c) {
    xn += double(mixed[c])*mixed[c]; mn += double(messages.data<float>()[3*h+c])*messages.data<float>()[3*h+c];
  }
  const double xs = 1/std::sqrt(xn/h+1e-6), ms = 1/std::sqrt(mn/h+1e-6);
  Values out(rank);
  for (uint32_t r = 0; r < rank; ++r) {
    double x = 0, m = 0;
    for (uint32_t c = 0; c < h; ++c) {
      x += double(mixed[c])*down.data<float>()[2*r*h+c];
      m += double(messages.data<float>()[3*h+c])*down.data<float>()[(2*r+1)*h+c];
    }
    out[r] = float(x*xs+m*ms);
  }
  return out;
}

uint32_t check_case(VkDeviceContext& ctx, ModelConfig cfg, uint32_t h, uint32_t rank,
                    uint32_t sources, bool add, uint32_t taps = 4) {
  cfg.hidden = h; cfg.rank = rank; cfg.taps = taps;
  const uint32_t frames = taps-1+INKLING_EXPERT_PREFILL_BATCH;
  const uint32_t allocated = taps-1+INKLING_EXPERT_PREFILL_BATCH;
  auto input = guarded(ctx,h,1), projected = guarded(ctx,h,2), weights = guarded(ctx,h*taps,3);
  auto query = guarded(ctx,h,4), messages = guarded(ctx,4*h,5);
  auto down = test_value(kernel_upload<float>(ctx,fixture(size_t(2)*h*rank,7,0.016f)));
  auto state = guarded(ctx,size_t(allocated)*h,8), oldstate = guarded(ctx,size_t(allocated)*h,8);
  auto actual = guarded(ctx,h,9), expected = guarded(ctx,h,9);
  auto residual = guarded(ctx,h,10), oldresidual = guarded(ctx,h,10);
  auto actual_rank = guarded(ctx,rank,11), expected_rank = guarded(ctx,rank,11);
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,0u,0u,0u}));
  auto params = test_value(kernel_upload<float>(ctx,std::array{1e-6f,cfg.epsilon,float(taps),float(frames)}));
  std::vector<Buffer> bank;
  for (uint32_t s = 1; s < sources; ++s) bank.push_back(guarded(ctx,h,13+s));
  std::array<const Buffer*,5> x; x.fill(&input);
  for (size_t s = 0; s < bank.size(); ++s) x[s] = &bank[s];
  auto old = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx)), production = test_value(KernelBatch::create(ctx));
  test_ok(old.add("old boundary","fused_attention_boundary",{1,h,taps,sources,add?2u:0u},{1,1,1},
      {{0,*x[0]},{1,*x[1]},{2,*x[2]},{3,*x[3]},{4,*x[4]},{5,query},{6,input},{7,expected,true},
       {8,params},{10,step},{11,projected},{12,weights},{13,oldstate,true},{14,oldresidual,true},{15,input}}));
  test_ok(old.add("old FFN loop down","loop_down",{1,h,rank,4,0},{rank,1,1},
      {{0,expected},{1,messages},{2,down},{3,expected_rank,true}}));
  test_ok(candidate.add("boundary loop down","boundary_loop_down",{1,h,taps,sources,add?2u:0u},{rank,1,1},
      {{0,*x[0]},{1,*x[1]},{2,*x[2]},{3,*x[3]},{4,messages},{5,query},{6,down},
       {7,actual,true},{8,params},{9,actual_rank,true},{10,step},{11,projected},{12,weights},
       {13,state,true},{14,residual,true},{15,input}}));
  auto pstate = guarded(ctx,size_t(allocated)*h,8), prank = guarded(ctx,rank,11);
  auto gpu = test_value(ModelGpu::create(ctx,production,cfg,step,1));
  const ModelMatrix tw{&weights,nullptr,taps,h,GgufType::F32}, qw{&query,nullptr,h,1,GgufType::F32};
  const ModelLoopProjection loop{&messages,{&down,nullptr,2*h,rank,GgufType::F32},&prank};
  const std::span earlier(x.data(),bank.size());
  const auto result = test_value(gpu.attention_boundary(earlier,input,projected,tw,pstate,qw,nullptr,add,nullptr,&loop));
  std::copy_n(oldresidual.data<float>(),h,result[0]->data<float>());
  std::copy_n(expected.data<float>(),h,result[1]->data<float>());
  test_ok(production.prepare());
  if (production.measurements().size() != 1 || production.measurements().front().name != "boundary_loop_down" ||
      (*test_value(production.recorded_graph())).dispatches.front().grid != std::array{rank,1u,1u})
    test_require(false, "boundary/FFN loop down must retain one rank-row grid");
  const auto& d = candidate.measurements().front().diagnostics;
  test_require((*test_value(production.recorded_graph())).dispatches.front().workgroup==std::array{8u,1u,1u},
      "boundary loop must keep one subgroup8 per workgroup");
  if (!d.register_spill_stats || d.subgroup_size != 8 || !d.registers || d.registers > 56 ||
      d.spills || d.fills || !d.workgroup_memory_stats || d.slm_bytes > 64)
    test_require(false, "boundary loop exceeds SIMD8/56-GRF/zero-spill/tiny-SLM budget");
  Values cpu_mixed(expected.data<float>(),expected.data<float>()+h);
  Values cpu_residual(oldresidual.data<float>(),oldresidual.data<float>()+h);
  const std::array steps{std::array{0u,0u},std::array{0u,1u},std::array{1u,0u},std::array{frames-1,1u},
      std::array{frames,1u},std::array{frames+2,1u},std::array{frames+1,1u},std::array{frames+1,0u}};
  for (const auto [past,active] : steps) {
    step.data<uint32_t>()[0] = past; step.data<uint32_t>()[1] = active;
    if (active) {
      auto cpu = boundary_reference(h,taps,frames,past,bank,input,projected,weights,oldstate,query,add);
      cpu_residual = std::move(cpu[0]); cpu_mixed = std::move(cpu[1]);
    }
    const auto cpu_rank = rank_reference(h,rank,cpu_mixed,messages,down);
    Values cpu_state(oldstate.data<float>(),oldstate.data<float>()+oldstate.size()/4);
    if (active) std::copy_n(projected.data<float>(),h,cpu_state.data()+(past%frames)*h);
    for (const auto* b : {&actual_rank,&expected_rank,&prank}) std::fill_n(b->data<float>(),rank+guards,sentinel);
    test_ok(old.run()); test_ok(candidate.run()); test_ok(production.run()); // Only with the orchestrator's GPU lease.
    close_mix(actual,expected,h,"boundary loop mixed differs from old boundary");
    for (size_t i=h;i<h+guards;++i)
      test_require(actual.data<float>()[i]==expected.data<float>()[i],"boundary loop wrote guard");
    exact(residual,oldresidual,h+guards,"boundary loop residual/guard differs from old boundary");
    test_ok(require_kernel_accuracy("boundary loop old-rank FP64",
        test_value(kernel_max_error({expected_rank.data<float>(),rank},cpu_rank)),2e-5f));
    exact(state,oldstate,state.size()/4,"boundary loop full history/guard differs");
    exact(*result[0],oldresidual,h,"production boundary residual differs");
    close_mix(*result[1],expected,h,"production boundary mix differs");
    test_ok(require_kernel_accuracy("production boundary rank FP64",
        test_value(kernel_max_error({prank.data<float>(),rank},cpu_rank)),2e-5f));
    exact(pstate,oldstate,pstate.size()/4,"production boundary history differs");
    if (std::memcmp(state.mapped(),cpu_state.data(),state.size())) test_require(false, "CPU boundary ring mismatch");
    test_ok(require_kernel_accuracy("boundary loop CPU residual",test_value(kernel_max_error({residual.data<float>(),h},cpu_residual)),3e-6f));
    test_ok(require_kernel_accuracy("boundary loop CPU mix",test_value(kernel_max_error({actual.data<float>(),h},cpu_mixed)),2e-4f));
    test_ok(require_kernel_accuracy("boundary loop CPU rank",test_value(kernel_max_error({actual_rank.data<float>(),rank},cpu_rank)),2e-5f));
  }
  return d.registers;
}

void check_invalid(VkDeviceContext& ctx, ModelConfig cfg) {
  constexpr uint32_t h = 64, rank = 8, taps = 4, frames = taps-1+INKLING_PREFILL_BATCH;
  cfg.hidden = h; cfg.rank = rank; cfg.taps = taps;
  auto input = guarded(ctx,h,1), projected = guarded(ctx,h,2), history = guarded(ctx,frames*h,3);
  auto weights = guarded(ctx,h*taps,4), query = guarded(ctx,h,5), messages = guarded(ctx,4*h,6);
  auto down = test_value(kernel_buffer(ctx,2*h*rank*4)), ranks = guarded(ctx,rank,7);
  auto short_row = test_value(kernel_buffer(ctx,(h-1)*4)), short_messages = test_value(kernel_buffer(ctx,(4*h-1)*4));
  auto short_taps = test_value(kernel_buffer(ctx,(h*taps-1)*4)), short_history = test_value(kernel_buffer(ctx,(frames*h-1)*4));
  auto short_rank = test_value(kernel_buffer(ctx,(rank-1)*4)), short_down = test_value(kernel_buffer(ctx,(2*h*rank-1)*4));
  auto extra_down_row = test_value(kernel_buffer(ctx,2*h*(rank+1)*4));
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  auto short_step = test_value(kernel_upload<uint32_t>(ctx,std::array{0u}));
  Buffer empty;
  struct Arguments {
    ModelConfig cfg;
    uint32_t batch;
    std::vector<const Buffer*> earlier;
    const Buffer *input, *projected, *step;
    Buffer* history;
    ModelMatrix taps, query;
    ModelLoopProjection loop;
    bool final_norm = false;
  };
  const auto reject = [&](std::string_view name, auto mutate) {
    Arguments a{cfg,1,{&input,&input,&input,&input},&input,&projected,&step,&history,
      {&weights,nullptr,taps,h,GgufType::F32},{&query,nullptr,h,1,GgufType::F32},
      {&messages,{&down,nullptr,2*h,rank,GgufType::F32},&ranks}};
    mutate(a);
    auto batch = test_value(KernelBatch::create(ctx));
    auto gpu = test_value(ModelGpu::create(ctx,batch,a.cfg,*a.step,a.batch));
    const auto result = gpu.attention_boundary(a.earlier,*a.input,*a.projected,a.taps,*a.history,a.query,
        a.final_norm ? &a.query : nullptr,false,nullptr,&a.loop);
    test_require(!result && result.error().code == ErrorCode::invalid_argument,
                 "boundary loop accepted invalid "+std::string(name));
    test_require(batch.measurements().empty(),
                 "invalid boundary loop recorded a partial graph: "+std::string(name));
  };
  reject("zero width",[&](auto& a) { a.cfg.hidden = 0; });
  reject("non-quad width",[&](auto& a) { a.cfg.hidden = h-1; a.query.k = h-1; a.taps.n = h-1; });
  reject("zero taps",[&](auto& a) { a.cfg.taps = 0; });
  reject("zero rank",[&](auto& a) { a.cfg.rank = 0; });
  reject("rank grid limit",[&](auto& a) { a.cfg.rank = ctx.properties().limits.maxComputeWorkGroupCount[0]+1u; });
  reject("batch width",[&](auto& a) { a.batch = 4; a.input = &messages; a.projected = &messages; });
  reject("too many sources",[&](auto& a) { a.earlier.push_back(&input); });
  reject("final normalization",[&](auto& a) { a.final_norm = true; });
  for (uint32_t slot = 0; slot < 4; ++slot) for (const Buffer* b : std::array<const Buffer*,3>{nullptr,&empty,&short_row})
    reject("source slot "+std::to_string(slot),[&](auto& a) { a.earlier[slot] = b; });
  for (const Buffer* b : {&empty,&short_row}) {
    reject("input storage",[&](auto& a) { a.input = b; });
    reject("projected storage",[&](auto& a) { a.projected = b; });
  }
  reject("short history",[&](auto& a) { a.history = &short_history; });
  reject("empty history",[&](auto& a) { a.history = &empty; });
  reject("short Step",[&](auto& a) { a.step = &short_step; });
  reject("empty Step",[&](auto& a) { a.step = &empty; });
  for (const Buffer* b : std::array<const Buffer*,3>{nullptr,&empty,&short_messages})
    reject("messages",[&](auto& a) { a.loop.messages = b; });
  for (const Buffer* b : std::array<const Buffer*,3>{nullptr,&empty,&short_rank})
    reject("rank output",[&](auto& a) { a.loop.rank = b; });
  for (uint32_t kind = 0; kind < 3; ++kind) {
    const auto matrix = [&](Arguments& a) -> ModelMatrix& {
      return kind == 0 ? a.taps : kind == 1 ? a.query : a.loop.down;
    };
    const auto label = "matrix "+std::to_string(kind);
    reject(label+" null",[&](auto& a) { matrix(a).payload = nullptr; });
    reject(label+" empty",[&](auto& a) { matrix(a).payload = &empty; });
    reject(label+" short",[&](auto& a) {
      matrix(a).payload = kind == 0 ? &short_taps : kind == 1 ? &short_row : &short_down;
    });
    for (auto type : {GgufType::F16,GgufType::Q8_0})
      reject(label+" type",[&](auto& a) { matrix(a).type = type; });
    reject(label+" columns",[&](auto& a) { --matrix(a).k; });
    reject(label+" rows",[&](auto& a) { ++matrix(a).n; });
  }
  reject("extra descriptor rank",[&](auto& a) { a.loop.down.payload = &extra_down_row; });
  reject("descriptor/declared rank disagreement",[&](auto& a) { --a.cfg.rank; --a.loop.down.n; });
}

}
bool run_boundary_loop_tests() {
  auto file = model_runner_test::open_fixture(); const auto cfg = test_value(ModelConfig::create(file));
  auto ctx = test_value(VkDeviceContext::create());
  check_invalid(ctx,cfg);
  uint32_t registers = 0;
  for (uint32_t h : {64u,2304u}) for (uint32_t rank : {8u,64u})
    for (uint32_t sources = 1; sources <= 5; ++sources) for (bool add : {false,true})
      registers = std::max(registers,check_case(ctx,cfg,h,rank,sources,add));
  registers = std::max(registers,check_case(ctx,cfg,64,8,5,true,1));
  std::cout << "PASS boundary loop old bits/CPU, sources1..5, rank grids, retained-Mixed zero rows, rings/guards; max GRFs="
            << registers << '\n';
  return true;
}
}
