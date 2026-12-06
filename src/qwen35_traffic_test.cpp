// Expected bytes are counted by hand from each shader's tensor accesses.
#include "dispatch_traffic.hpp"
#include "test_support.hpp"

namespace {
using namespace zero;
RecordedDispatch kernel(std::string shader, std::array<uint32_t,5> spec) {
  RecordedDispatch d{};
  d.shader=std::move(shader); d.specialization=spec; d.workgroup={128,1,1}; d.grid={1,1,1};
  for (uint32_t b=0;b<11;++b) d.buffers.push_back({b+1,b,1ull<<40,false});
  return d;
}
void expect(const RecordedDispatch& d,uint64_t read,uint64_t written,TrafficContext context) {
  const auto t=test_value(modeled_tensor_traffic(d,context));
  test_require(t && t->bytes_read==read && t->bytes_written==written,
      d.shader+" traffic differs from independent tensor arithmetic: "+
      (t?std::to_string(t->bytes_read)+"/"+std::to_string(t->bytes_written):"unmodeled"));
  test_require(t->provenance.find("algorithmic")!=std::string::npos,"missing traffic provenance");
}
}

int main() {
  const TrafficContext five{5,20};
  // Norm: stream twice, weight, and the delta when adding; 5 live rows of 256.
  expect(kernel("qwen35_norm",{64,256,1,1,1}),5*256*4*4,5*256*4*2,five);
  expect(kernel("qwen35_norm",{64,256,1,1,2}),5*256*3*4,5*256*4,five);
  expect(kernel("qwen35_norm",{64,256,1,1,5}),256*4*4,256*4*2,five);  // last row only
  // Conv: 3 heads of 128 channels, 3 history values and 4 taps per channel.
  expect(kernel("qwen35_conv",{64,128,3,2,1}),384*(3+4+5)*4,384*(5+3)*4,five);
  // Delta rule: 2 value heads; state once, then K twice, Q and one value per row and token.
  expect(kernel("qwen35_gdn",{64,128,2,1,1}),(2*128*128+5*2*128*(3*128+1))*4,(2*128*128+5*2*128)*4,five);
  expect(kernel("qwen35_gdn_out",{64,128,2,1,1}),5*2*128*3*4,5*2*128*4,five);
  expect(kernel("qwen35_swiglu",{64,1,300,1,1}),5*300*2*4,5*300*4,five);
  // Rotary prep: 4 query and 2 KV heads of 256, 64 rotary dims read their partner.
  expect(kernel("qwen35_attn_prep",{64,256,4,2,64}),
      5*4*(2*(256+64)+256)*4+5*2*(2*(256+64)+256+256)*4, 5*(4*256+2*2*256)*4,five);
  // Attention, three key segments: positions 20..24 see 21..25 keys. Each K and V
  // is read once per KV head, queries once per segment; partials carry two extras.
  auto attend=kernel("qwen35_attn",{64,256,4,2,1});
  attend.grid={2,64,3};
  expect(attend,((21+22+23+24+25)*2*256*2+5*4*256*3)*4,5*4*3*258*4,five);
  test_require(!test_value(modeled_tensor_traffic(attend,{5,{}})),"attention traffic needs the context position");
  // Two tokens per workgroup read each key once for both: pairs (21,22), (23,24), (25).
  auto pair=kernel("qwen35_attn",{64,256,4,2,2});
  pair.grid={3,64,1};
  expect(pair,((22+24+25)*2*256*2+5*4*256*1)*4,5*4*1*258*4,five);
  // Four tokens per workgroup: groups (21..24) and (25) read 24 and 25 keys.
  auto quad=kernel("qwen35_attn",{64,256,4,2,4});
  quad.grid={2,64,1};
  expect(quad,((24+25)*2*256*2+5*4*256*1)*4,5*4*1*258*4,five);
  expect(kernel("qwen35_attn_merge",{64,256,4,2,3}),5*4*(3*258+256)*4,5*4*256*4,five);
  // Pack: live rows twice; every row of scales and int8 written.
  expect(kernel("qwen35_q8_pack",{64,96,1,1,1}),5*96*2*4,64*3*4+64*96,five);
  // int8 multiply: 20 live tokens are two 16-token tiles; each re-reads the weights.
  expect(kernel("qwen35_q8_xmx",{64,96,72,1,1}),2*72*3*34+9*3*4*8*36,20*72*4,{20,0});
  auto small=kernel("qwen35_swiglu",{64,1,300,1,1});
  small.buffers[0].bytes=4;
  test_require(!modeled_tensor_traffic(small,five),"undersized tensor accepted");
  return 0;
}
