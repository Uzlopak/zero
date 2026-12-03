#include "test_support.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include "q8_codec.hpp"
#include "startup_trace.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <iostream>

namespace zero {
namespace {
constexpr float canary = -713.25f;
struct FixtureMatrix {
  std::vector<float> decoded;
  Buffer payload, scales;
  ModelMatrix matrix;
  FixtureMatrix(VkDeviceContext& ctx, uint32_t k, uint32_t n, GgufType type, uint32_t seed)
      : decoded(size_t(k)*n) {
    for (size_t i = 0; i < decoded.size(); ++i)
      decoded[i] = float(int((i*7+seed)%19)-9)*0.0625f;
    if (type == GgufType::Q8_0) {
      std::vector<uint8_t> raw(size_t(k)*n/32*34);
      for (size_t b = 0; b < raw.size()/34; ++b) {
        const uint32_t slot = uint32_t((b+seed)%4);
        raw[b*34] = 0; raw[b*34+1] = uint8_t(0x28+4*slot);
        const float scale = std::ldexp(0.03125f,int(slot));
        for (uint32_t i = 0; i < 32; ++i) {
          const auto q = int8_t(decoded[b*32+i]*16);
          raw[b*34+2+i] = uint8_t(q);
          decoded[b*32+i] = float(q)*scale;
        }
      }
      const auto packed = test_value(pack_q8_rows(raw));
      payload = test_value(kernel_upload<uint32_t>(ctx,packed.payload));
      scales = test_value(kernel_upload<uint32_t>(ctx,packed.scales));
    } else if (type == GgufType::F32) payload = test_value(kernel_upload<float>(ctx,decoded));
    else {
      std::vector<uint16_t> bits(decoded.size());
      for (size_t i = 0; i < bits.size(); ++i)
        bits[i] = type == GgufType::F16 ? std::bit_cast<uint16_t>(_Float16(decoded[i]))
                                      : uint16_t(std::bit_cast<uint32_t>(decoded[i])>>16);
      payload = test_value(kernel_upload<uint16_t>(ctx,bits));
    }
    matrix = {&payload,type == GgufType::Q8_0 ? &scales : &payload,k,n,type};
  }
};
uint32_t groups(uint32_t n, uint32_t tile) { return (n+tile-1)/tile; }

void check_repeated_projection_weights(VkDeviceContext& ctx, ModelConfig cfg) {
  cfg.hidden=64;
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  auto input=test_value(kernel_buffer(ctx,64*sizeof(float)));
  auto batch=test_value(KernelBatch::create(ctx));
  auto gpu=test_value(ModelGpu::create(ctx,batch,cfg,step,1));
  FixtureMatrix qkv(ctx,64,24,GgufType::Q8_0,1),gate(ctx,64,8,GgufType::Q8_0,2);
  FixtureMatrix sink(ctx,64,1,GgufType::BF16,3),rel(ctx,64,4,GgufType::Q8_0,4);
  FixtureMatrix other(ctx,64,4,GgufType::Q8_0,5);
  for (const auto* relative : {&rel,&rel,&other})
    test_value(gpu.attention_projections({&input,&input,&input},qkv.matrix,gate.matrix,sink.matrix,
        relative->matrix,8,8,DecodeProjectionWeights::reuse_immutable));
  test_value(gpu.attention_projections({&input,&input,&input},qkv.matrix,gate.matrix,sink.matrix,rel.matrix,8,8));
  test_ok(batch.prepare());
  const auto& d=test_value(batch.recorded_graph())->dispatches;
  test_require(d.size()==4,"each visit must produce its own projections");
  for (uint32_t binding : {5u,6u}) {
    const auto id=[&](size_t i) {
      auto entry=std::ranges::find(d[i].buffers,binding,&DispatchBufferUse::binding);
      test_require(entry!=d[i].buffers.end(),"missing packed projection binding");
      return entry->buffer;
    };
    test_require(id(0)==id(1) && id(0)!=id(2) && id(0)!=id(3),
        "only identical immutable projection weights may share an auxiliary pack");
  }
  ModelAttentionWeightCache shared(ctx);
  StartupTrace trace;
  for (uint32_t width : {1u,4u,8u}) {
    auto replay=test_value(KernelBatch::create(ctx));
    auto header=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,width,0u,0u}));
    auto x=test_value(kernel_upload<float>(ctx,std::vector<float>(width*64,0.25f)));
    auto builder=test_value(ModelGpu::create(ctx,replay,cfg,header,width));
    const auto run=[&](DecodeProjectionWeights policy) {
      return test_value(builder.attention_projections({&x,&x,&x},qkv.matrix,gate.matrix,sink.matrix,
          rel.matrix,8,8,policy,&shared));
    };
    const auto reused=run(DecodeProjectionWeights::reuse_immutable), control=run(DecodeProjectionWeights::snapshot);
    test_ok(replay.run());
    for (size_t role=0;role<reused.size();++role)
      test_require(!std::memcmp(reused[role]->mapped(),control[role]->mapped(),reused[role]->size()),
          "shared weight pack changed graph output");
  }
  uint64_t builds=0;
  for (const auto& entry : trace.entries()) if (entry.name=="Build attention auxiliary pack") builds+=entry.calls;
  test_require(builds==4,"three independent snapshots and one shared pack for three graph lifetimes");

}

uint32_t check_case(VkDeviceContext& ctx, const ModelConfig& cfg, uint32_t m,
    bool staged, bool even_qkv, uint32_t formats, bool real_shape = false,
    GgufType qkv_type = GgufType::Q8_0, bool compact_decode_weights = true) {
  const uint32_t k = cfg.hidden;
  const uint32_t q = real_shape ? 3072 : even_qkv ? 16 : 13;
  const uint32_t kv = real_shape ? 1024 : even_qkv ? 6 : 7;
  const uint32_t gate_rows = real_shape ? 3072 : 17;
  const uint32_t sink_rows = real_shape ? 24 : 3, relative_rows = real_shape ? 384 : 19;
  const std::array rows{q,kv,kv,gate_rows,sink_rows,relative_rows};
  std::array<std::vector<float>,3> x;
  std::array<Buffer,3> inputs;
  for (uint32_t role = 0; role < 3; ++role) {
    x[role].resize(size_t(m)*k);
    for (size_t i = 0; i < x[role].size(); ++i)
      x[role][i] = float(int((i*11+role*13)%31)-15)*0.03125f*(1.f+float(i%5)*0.017f);
    if (m>=8) x[role][size_t(role+1)*k+k-1]=std::ldexp(1.f,-80);
    inputs[role] = test_value(kernel_upload<float>(ctx,x[role]));
  }
  FixtureMatrix weights(ctx,k,q+2*kv,qkv_type,1);
  // Format 4 is the real inventory: Q8 gate, BF16 sink, Q8 relative.
  // Formats 0/1/2 retain the independent float/half/all-Q8 coverage.
  FixtureMatrix gate(ctx,k,gate_rows,formats == 1 ? GgufType::BF16 : GgufType::Q8_0,2);
  FixtureMatrix sink(ctx,k,sink_rows,formats == 2 ? GgufType::Q8_0 : formats == 1 ? GgufType::F16 : GgufType::BF16,3);
  FixtureMatrix relative(ctx,k,relative_rows,formats ? GgufType::Q8_0 : GgufType::F32,4);
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{9u,m,0u,0u}));
  auto old = test_value(KernelBatch::create(ctx)), fused = test_value(KernelBatch::create(ctx));
  auto legacy = test_value(ModelGpu::create(ctx,old,cfg,step,m,staged)), candidate = test_value(ModelGpu::create(ctx,fused,cfg,step,m,staged));
  const std::array<const Buffer*,3> in{&inputs[0],&inputs[1],&inputs[2]};
  std::array<const Buffer*,3> qkv;
  std::array<Buffer,3> sliced;
  if (qkv_type == GgufType::Q8_0) qkv = test_value(legacy.qkv(in,weights.matrix,q,kv));
  else {
    // Legacy qkv() is Q8-only; its typed equivalent is three dense calls.
    const size_t element_bytes = qkv_type == GgufType::F32 ? 4 : 2;
    for (uint32_t role = 0; role < 3; ++role) {
      const uint32_t first = role == 1 ? q : role == 2 ? q+kv : 0;
      sliced[role] = test_value(kernel_buffer(ctx,size_t(rows[role])*k*element_bytes));
      std::memcpy(sliced[role].mapped(),weights.payload.data<uint8_t>()+size_t(first)*k*element_bytes,sliced[role].size());
      qkv[role] = &(*test_value(legacy.dense("legacy typed QKV",inputs[role],
          {&sliced[role],&sliced[role],k,rows[role],qkv_type})));
    }
  }
  const std::array<const Buffer*,6> expected{qkv[0],qkv[1],qkv[2],
      &(*test_value(legacy.dense("legacy gate",inputs[0],gate.matrix))),
      &(*test_value(legacy.dense("legacy sink",inputs[0],sink.matrix))),
      &(*test_value(legacy.dense("legacy relative",inputs[0],relative.matrix)))};
  const auto actual = test_value(candidate.attention_projections(in,weights.matrix,gate.matrix,sink.matrix,relative.matrix,q,kv,
      compact_decode_weights?DecodeProjectionWeights::compact:DecodeProjectionWeights::snapshot));
  const bool xmx=m>=8 && !staged && k%32==0 && ctx.xmx_moe_supported() && ctx.xmx_anv_accumulator_layout();
  test_require(fused.measurements().size()==(xmx?2u:1u),"attention projection preparation/dispatch count changed");
  test_ok(fused.prepare());
  const auto& graph = (*test_value(fused.recorded_graph()));
  uint32_t expected_groups = 0;
  for (uint32_t role = 0; role < 6; ++role) {
    const auto type = role < 3 ? qkv_type : role == 3 ? gate.matrix.type : role == 4 ? sink.matrix.type : relative.matrix.type;
    const bool staged_role = staged && (m == 4 || m == 8) && type == GgufType::Q8_0 &&
        (role >= 3 || ((q|kv)&1u) == 0);
    const uint32_t tokens = type == GgufType::Q8_0 && m > 1 ? (m >= 64 ? 16 : m == 8 ? 8 : 2) : 1;
    expected_groups += groups(rows[role],xmx && type==GgufType::Q8_0?64:staged_role?4:8)*(staged_role ? 1 : groups(m,tokens));
  }
  const auto& projection=graph.dispatches.back();
  const bool sliding_decode=compact_decode_weights && real_shape && m==1 && k==2304 && !staged && formats==4 &&
      ctx.xmx_anv_accumulator_layout() && require_kernel_subgroup(ctx.subgroup_support(),8,true);
  if (sliding_decode) {
    test_require(projection.shader=="fused_attention_proj_sliding_decode" && projection.requested_subgroup==8 &&
        projection.subgroup==8 && projection.slm_bytes==0 && projection.grfs<=32,
        "sliding decode must use the register-only SIMD8 projection");
    const auto packed=std::ranges::find(projection.buffers,15u,&DispatchBufferUse::binding);
    test_require(packed!=projection.buffers.end() && packed->bytes==(relative_rows*k/16+sink_rows*k*2),
        "only relative scales and sink weights need a private pack");
  }
  if (graph.dispatches.size() != (xmx?2u:1u) || projection.grid != std::array{expected_groups,1u,1u})
    test_require(false, "attention projection grid must reuse Q8 weights across prefill tokens");
  test_require(projection.workgroup == std::array{m >= 8 || sliding_decode ? 64u : 128u,1u,1u},
      "attention prefill must distribute token slices across SIMD8 subgroups");
  if (real_shape && m == 1 && expected_groups != 1075)
    test_require(false, "M1 production grid must contain 1075 WGs");
  if (real_shape && m == 64 && expected_groups != (xmx?728u:4480u))
    test_require(false, "M64 production grid changed");
  if (xmx) test_require(projection.shader=="fused_attention_proj_xmx","attention prefill bypassed cooperative matrices");
  const auto& resources = fused.measurements().back().diagnostics;
  test_require(resources.subgroup_size == (m >= 8 || sliding_decode ? 8u : 16u) && resources.registers <= 64 &&
      resources.spills == 0 && resources.fills == 0 && resources.workgroup_memory_stats &&
      resources.slm_bytes <= 16384, "attention projection executable exceeds Xe-LPG+ resources");
  const std::array<const std::vector<float>*,6> matrices{&weights.decoded,&weights.decoded,&weights.decoded,
      &gate.decoded,&sink.decoded,&relative.decoded};
  const std::array weight_rows{0u,q,q+kv,0u,0u,0u};
  // The same recorded graph is replayed after a cursor-only rewind. Outputs
  // have inactive-tail canaries, and all six distinct buffers are checked.
  std::vector<uint32_t> active_rows{m,m > 1 ? m-1 : 0u,0u,m};
  if (m == 1) active_rows.push_back(m);
  if (m >= 8) for (uint32_t tail : {1u,7u,8u,9u,15u,16u,17u})
    if (tail < m) active_rows.push_back(tail);
  uint32_t replay = 0;
  for (uint32_t active : active_rows) {
    // Reuse the production M1 graph with changed, then zero inputs. Distinct
    // Q/K/V values and independent decoded weights expose stale/address errors.
    if (m == 1 && active && ++replay > 1) {
      for (uint32_t role = 0; role < 3; ++role) {
        for (size_t i = 0; i < x[role].size(); ++i)
          x[role][i] = replay == 3 ? 0.f : float(int((i*23+role*17)%47)-23)*0.023f;
        std::ranges::copy(x[role],inputs[role].data<float>());
      }
    }
    step.data<uint32_t>()[0] = active == 0 ? 2 : 9;
    step.data<uint32_t>()[1] = active;
    for (const auto* out : actual) std::fill_n(out->data<float>(),out->size()/4,canary);
    test_ok(old.run()); test_ok(fused.run()); // Orchestrator serializes all GPU submissions.
    for (uint32_t role = 0; role < 6; ++role) {
      const size_t count = size_t(active)*rows[role];
      // SIMD8 changes the reduction tree; use the unchanged CPU bound for
      // its differential check. Legacy SIMD16 remains bit-exact.
      if (m >= 8) {
        const auto error = test_value(kernel_max_error({actual[role]->data<float>(),count},
            {expected[role]->data<float>(),count}));
        test_require(error <= 2e-5f,"SIMD8 projection exceeds the existing CPU accuracy limit");
      } else if (std::memcmp(actual[role]->mapped(),expected[role]->mapped(),count*4))
        test_require(false, "attention projection bit parity M="+std::to_string(m)+
            " role="+std::to_string(role)+" staged="+std::to_string(staged));
      for (size_t i = count; i < actual[role]->size()/4; ++i)
        if (actual[role]->data<float>()[i] != canary) test_require(false, "projection inactive tail changed");
      for (uint32_t t = 0; t < active; ++t) for (uint32_t r = 0; r < rows[role]; ++r) {
        double sum = 0;
        for (uint32_t c = 0; c < k; ++c)
          sum += double(x[role < 3 ? role : 0][t*k+c])*(*matrices[role])[(weight_rows[role]+r)*k+c];
        if (std::abs(double(actual[role]->data<float>()[t*rows[role]+r])-sum) > 2e-5)
          test_require(false, "attention projection independent CPU mismatch");
      }
    }
  }
  if (m==1 && real_shape && !staged && k==2304) {
    FixtureMatrix key(ctx,k,32,GgufType::BF16,5), value(ctx,k,32,GgufType::BF16,6);
    auto combined=test_value(KernelBatch::create(ctx)), control=test_value(KernelBatch::create(ctx));
    auto all=test_value(ModelGpu::create(ctx,combined,cfg,step,m));
    auto split=test_value(ModelGpu::create(ctx,control,cfg,step,m));
    const auto full=test_value(all.full_attention_projections(in,weights.matrix,gate.matrix,sink.matrix,
        relative.matrix,q,kv,key.matrix,value.matrix));
    const auto key_ref=test_value(split.dense("key taps",inputs[1],key.matrix));
    const auto value_ref=test_value(split.dense("value taps",inputs[2],value.matrix));
    test_ok(combined.prepare());test_ok(control.prepare());
    const auto* combined_graph=test_value(combined.recorded_graph());
    const auto& launches=combined_graph->dispatches;
    if (formats==4 && ctx.xmx_anv_accumulator_layout() && require_kernel_subgroup(ctx.subgroup_support(),8,true)) {
      test_require(launches.size()==1 && launches[0].shader=="fused_attention_proj_decode" &&
          launches[0].subgroup==8 && launches[0].requested_subgroup==8 &&
          launches[0].grid==std::array{1083u,1u,1u},"full attention must combine all eight projections on SIMD8");
    } else {
      test_require(launches.size()==3 && launches[0].shader=="fused_attention_proj" &&
          launches[1].shader=="dense_proj" && launches[2].shader=="dense_proj","unexpected full attention fallback");
    }
    uint32_t replay_index=0;
    for (uint32_t active : {1u,0u,1u}) {
      step.data<uint32_t>()[1]=active;
      for(uint32_t role=0;role<3;++role)
        for(uint32_t i=0;i<k;++i)
          inputs[role].data<float>()[i]=float(int((i*7+role*31+replay_index)%89)-44)*0.023f;
      ++replay_index;
      for(const auto* out:full) std::fill_n(out->data<float>(),out->size()/4,canary);
      test_ok(old.run());test_ok(control.run());test_ok(combined.run());
      for (uint32_t role=0;role<8;++role) {
        const auto* ref=role<6?expected[role]:role==6?key_ref:value_ref;
        // Standalone dense taps run one fixed row even when the attention step is inactive.
        if(active || (launches.size()==3 && role>=6))
          test_require(!std::memcmp(ref->mapped(),full[role]->mapped(),ref->size()),"full projection changed FP32 bits");
        else test_require(std::ranges::all_of(std::span(full[role]->data<float>(),full[role]->size()/4),
            [](float v){return v==canary;}),"inactive full projection wrote output");
        if (active && role>=6) {
          const auto& weights_cpu=role==6?key.decoded:value.decoded;
          const auto* input_cpu=inputs[role-5].data<float>();
          for (uint32_t r=0;r<32;++r) {
            double sum=0;
            for (uint32_t i=0;i<k;++i) sum+=double(input_cpu[i])*weights_cpu[r*k+i];
            test_require(std::abs(full[role]->data<float>()[r]-sum)<2e-5,"full attention tap CPU mismatch");
          }
        }
      }
    }
  }
  return resources.registers;
}
}

bool run_attention_projection_tests() {
  const auto file = model_runner_test::open_fixture();
  auto cfg = test_value(ModelConfig::create(file));
  cfg.hidden = 160; // Odd Q8 block count exercises scale parity at row boundaries.
  auto ctx = test_value(VkDeviceContext::create());
  check_repeated_projection_weights(ctx,cfg);
  uint32_t maximum = 0;
  for (uint32_t m : {1u,4u,8u,64u}) for (bool staged : {false,true})
    for (bool even : {false,true}) for (uint32_t formats : {0u,1u,2u,4u})
      maximum = std::max(maximum,check_case(ctx,cfg,m,staged,even,formats));
  for (uint32_t m : {1u,4u,8u,64u})
    for (auto type : {GgufType::F32,GgufType::F16,GgufType::BF16})
      maximum = std::max(maximum,check_case(ctx,cfg,m,true,false,1,false,type));
  maximum = std::max(maximum,check_case(ctx,cfg,64,false,true,4,true));
  cfg.hidden = 2304;
  maximum = std::max(maximum,check_case(ctx,cfg,1,false,true,4,true,GgufType::Q8_0,false));
  maximum = std::max(maximum,check_case(ctx,cfg,1,false,true,0,true));
  maximum = std::max(maximum,check_case(ctx,cfg,4,true,true,0));
  maximum = std::max(maximum,check_case(ctx,cfg,8,true,true,1));
  maximum = std::max(maximum,check_case(ctx,cfg,8,true,false,4));
  maximum = std::max(maximum,check_case(ctx,cfg,64,false,true,0));
  for (uint32_t m : {1u,4u,8u,64u}) for (bool staged : {false,true})
    maximum = std::max(maximum,check_case(ctx,cfg,m,staged,true,4,m == 1));
  cfg.hidden=160;
  for (uint32_t m:{128u,256u,512u,768u,1024u})
    maximum=std::max(maximum,check_case(ctx,cfg,m,false,false,4));
  std::cout << "PASS attention projections old API/CPU, mixed formats, grids, tails and rewind; max GRFs="
            << maximum << ", zero spills/fills\n";
  return true;
}
}
