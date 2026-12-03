#include "dispatch_traffic.hpp"
#include "test_support.hpp"
#include "specialization_ids.hpp"
#include "model_graph_capture.hpp"
#include <limits>

namespace {
using namespace zero;
RecordedDispatch projection(std::string shader, std::array<uint32_t,5> spec,
                            std::array<uint32_t,3> grid) {
  RecordedDispatch d{};
  d.shader=std::move(shader); d.specialization=spec; d.grid=grid; d.workgroup={128,1,1};
  for(uint32_t b=0;b<15;++b)d.buffers.push_back({b+1,b,1ull<<40,false});
  return d;
}
void expect(const RecordedDispatch& d,uint64_t read,uint64_t written,TrafficContext context={}) {
  const auto t=test_value(modeled_tensor_traffic(d,context));
  test_require(t && t->bytes_read==read && t->bytes_written==written,
      d.shader+" traffic differs from independent tensor arithmetic");
  test_require(t->provenance.find("algorithmic")!=std::string::npos,"missing traffic provenance");
}
void matrices() {
  auto d=projection("dense_proj",{2,64,9,1,8},{2,2,1});
  expect(d,2*9*(68+256),2*9*4,{1,20});
  auto decoded=projection("dense_proj",{1,3072,2304,1,8},{288,1,1});
  expect(decoded,3072ull*2304/32*34+2304ull*3072*4,2304*4);
  decoded.specialization[2]=2305; decoded.grid[0]=289;
  expect(decoded,3072ull*2305/32*34+2305ull*3072*4,2305*4);
  decoded.specialization[2]=2304; decoded.grid[0]=288; decoded.specialization[4]=0;
  expect(decoded,2ull*3072*2304*4,2304*4);
  for(uint32_t type:{0u,1u,30u}) {
    d.specialization[4]=type;
    expect(d,2*9*(64*(type==0?4:2)+256),2*9*4,{1,20});
  }
  d=projection("dense_prefill_simd",{64,64,9,1,8},{2,16,1});
  expect(d,2*9*68+8*9*256,5*9*4,{5,20});
  d.shader="dense_prefill";d.specialization[0]=8;d.grid[1]=4;
  expect(d,3*9*68+6*9*256,5*9*4,{5,20});
  d=projection("dense_prefill_xmx",{64,64,9,1,8},{1,4,1});
  test_require(!test_value(modeled_tensor_traffic(d,{5,20})),
      "XMX traffic guessed the number of exact FP32 fallback rows");
  d.shader="dense_prefill_fallback";d.grid={2,16,1};
  test_require(!test_value(modeled_tensor_traffic(d,{5,20})),"fallback traffic guessed runtime row flags");
  d=projection("dense_proj",{1,64,9,3,INKLING_DENSE_Q8_QKV},{4,1,1});
  // Direct Q/K/V activation loads now occur once per output row, without SLM reuse.
  expect(d,15*68+15*256,15*4);
  d=projection("fused_attention_proj",{64,64,9,3,8u|(1u<<5)|(8u<<10)|(30u<<15)},{148,1,1});
  d.tensor_shape.auxiliary_rows={2,1,3};
  // Q8 ranges share weights across sixteen tokens; float ranges use active rows.
  const uint64_t weights=(15+1)*68+5*(2+3)*128;
  expect(d,weights+5*((15+1)+(2+3))*256,5*21*4,{5,20});
  d.tensor_shape.auxiliary_rows={};
  test_require(!test_value(modeled_tensor_traffic(d,{5,20})),"guessed auxiliary shapes from capacities");
  const uint32_t all_q8=8u|(8u<<5)|(8u<<10)|(8u<<15);
  d=projection("fused_attention_proj",{1,64,9,3,all_q8},{7,1,1});
  d.tensor_shape.auxiliary_rows={2,1,3};
  expect(d,21*(68+256),21*4);
  d=projection("fused_attention_proj",{8,64,9,3,all_q8},{7,1,1});
  d.tensor_shape.auxiliary_rows={2,1,3};
  expect(d,21*68+5*21*256,5*21*4,{5,20});
  d=projection("fused_attention_proj",{8,64,10,4,all_q8|0x00f00000u},{8,1,1});
  d.tensor_shape.auxiliary_rows={2,1,3};
  expect(d,24*68+5*8*256,5*24*4,{5,20});
  d=projection("fused_attention_proj_decode",{1,2304,3072,1024,0},{1083,1,1});
  d.workgroup={64,1,1};
  d.buffers.push_back({16,15,32*4,true});
  expect(d,8576ull*(2304/32*34+2304*4)+88ull*2304*6,8664*4);
  expect(d,0,0,{0,20});
  d.buffers[6].bytes=1;
  test_require(!modeled_tensor_traffic(d),"full attention accepted short auxiliary weights");
  d=projection("fused_attention_proj_sliding_decode",{1,2304,3072,1024,0},{1075,1,1});
  d.workgroup={64,1,1};
  d.buffers.push_back({16,15,384*2304/16+24*2304*2,false});
  expect(d,8576ull*(2304/32*34+2304*4)+24ull*2304*6,8600*4);
  expect(d,0,0,{0,20});
  --d.buffers.back().bytes;
  test_require(!modeled_tensor_traffic(d),"sliding attention accepted short sink weights");
  d=projection("lm_head_q8_decode",{1,2304,256,1,INKLING_Q8_HEAD_EPILOGUE},{2,1,1});
  d.tensor_shape.head_visible_vocab=129;
  expect(d,256ull*2304/32*34+2*2304*4,256*4+2*8);
  d=projection("lm_head_q8",{8,64,9,1,3u|INKLING_Q8_HEAD_EPILOGUE},{2,4,1});
  d.tensor_shape.head_visible_vocab=7;
  expect(d,3*9*68+5*9*256,5*(9*4+8),{5,20});
  d.shader="lm_head_q8_staged";d.specialization[4]=INKLING_Q8_STAGED_OP|INKLING_Q8_HEAD_EPILOGUE;
  d.grid={3,1,1};
  expect(d,9*68+5*3*256,5*(9*4+2*8),{5,20});
  d.specialization[3]=11; // Staged metadata selects weight rows 10..18.
  d.buffers[1].bytes=9*64;
  test_require(!modeled_tensor_traffic(d,{5,20}),"staged offset escaped payload bounds validation");
  d.buffers[1].bytes=19*64;d.buffers[2].bytes=19*4;
  expect(d,9*68+5*3*256,5*(9*4+2*8),{5,20});
  d.specialization[4]=2;
  test_require(!test_value(modeled_tensor_traffic(d)),"embedding modeled the full vocabulary matrix");
}
void experts() {
  auto d=projection("inkling_moe_gate",{8,128,64,4,INKLING_MOE_Q8_FORMAT},{8,16,1});
  d.tensor_shape.moe_top_k=2;d.tensor_shape.moe_experts=4;
  expect(d,6*(2*64*136+64*128*4),6*64*4,{3,20});
  d.shader="inkling_moe_gate_virtual16";
  expect(d,6*(2*64*136+64*128*4),6*64*4,{3,20});
  d.shader="inkling_moe_gate";
  d.specialization[4]=INKLING_MOE_PACKED;
  expect(d,6*(2*64*72+64*128*4),6*64*4,{3,20});
  d.shader="inkling_moe_down";d.grid[0]=16;
  expect(d,6*(128*36+128*64*4),6*128*4,{3,20});
  d.shader="inkling_moe_down_output";d.specialization[0]=1;d.grid={16,1,1};
  d.specialization[3]=3|(16u<<INKLING_DOWN_EPILOGUE_SHIFT);
  expect(d,2*(128*36+128*64*4)+128*(2+3+1)*4,2*128*4,{1,20});
  expect(d,2*(128*36+128*64*4)+128*(3+1)*4,2*128*4,{1,0});
  d.specialization[3]=1;
  expect(d,2*(128*36+128*64*4),128*4,{1,20});
  auto decode=projection("inkling_moe_down_decode",{1,2304,1152,4u|(259u<<INKLING_DOWN_EPILOGUE_SHIFT),INKLING_MOE_PACKED},{288,1,1});
  decode.tensor_shape.moe_top_k=8; decode.tensor_shape.moe_experts=128;
  expect(decode,8ull*2304*(1152/64*36+1152*4)+2304*(3+4+1)*4,2*2304*4,{1,200});
  d.shader="inkling_moe_down_output_virtual16";
  expect(d,2*(128*36+128*64*4),128*4,{1,20});
  d.shader="inkling_moe_down_output";
  d.indirect_buffer=1;
  test_require(!test_value(modeled_tensor_traffic(d)),"unknown indirect routing produced traffic");
  d.indirect_buffer=0; d.buffers[5].bytes=4;
  test_require(!modeled_tensor_traffic(d),"accepted short MoE output tensor");
  d=projection("dense_proj",{UINT32_MAX,UINT32_MAX,UINT32_MAX,1,0},
      {(UINT32_MAX/8)+1,UINT32_MAX,1});
  test_require(!modeled_tensor_traffic(d),"traffic arithmetic wrapped at large shapes");
}
void capture() {
  DispatchGraph g;g.scopes={{"projection",0,0,0}};
  auto d=projection("dense_prefill_simd",{64,64,9,1,8},{2,16,1});
  d.name="projection";g.dispatches.push_back(d);g.commands={{false,0}};
  const auto identity=test_value(graph_identity(g));
  g.dispatches[0].tensor_shape.head_visible_vocab=1;
  test_require(test_value(graph_identity(g))!=identity,"tensor dimensions missing from graph identity");
  ModelProfile p;p.total_ms=1;p.entries={{"projection",1,0,0,0}};
  p.submissions.push_back({std::make_shared<const DispatchGraph>(g),0,1,1,0.01,5,20,true,false});
  auto captured=test_value(capture_model_profile(p,"tail",1,5));
  const auto& t=captured.sample.entries.front().traffic;
  test_require(t && t->bytes_read==19656 && t->bytes_written==180,
      "capture ignored the active five-token tail or tile padding");
  CaptureMetadata metadata;metadata.mode="prefill";metadata.workload_id="tail";
  const auto a=test_value(analyze_dispatches(captured.graph,metadata,std::span(&captured.sample,1)));
  test_require(a.dispatches[0].modeled_effective_gbs &&
      std::abs(*a.dispatches[0].modeled_effective_gbs-0.019836)<1e-10,
      "new projection traffic did not reach modeled bandwidth");
}
}

int main() {
  using namespace zero;
  RecordedDispatch d{"residual","block_ops",0,0,{2,3,1},{{0,0,4096,false},{1,1,4096,false},{2,3,4096,true}}};
  d.workgroup = {128,1,1}; d.specialization = {3,200,1,1,6};
  auto traffic = test_value(modeled_tensor_traffic(d));
  test_require(traffic && traffic->bytes_read == 4800 && traffic->bytes_written == 2400,
               "residual traffic ignored padded columns or repeated rows");
  d.shader = "unknown";
  test_require(!test_value(modeled_tensor_traffic(d)),"unknown shader modeled its bound capacity");
  d.shader = "block_ops"; d.grid = {3,1,1}; d.specialization[4] = 0;
  traffic = test_value(modeled_tensor_traffic(d));
  test_require(traffic && traffic->bytes_read == 7200 && traffic->bytes_written == 2400,
               "RMS model omitted repeated input reads or norm weights");
  d.buffers[0].bytes = 8;
  test_require(!modeled_tensor_traffic(d),"traffic model accepted an undersized tensor");
  matrices(); experts(); capture();
}
