// Screened draft proposals: the 2-bit screen ranks every output row, the rows
// near its best are scored exactly, and the argmax of those is proposed.
#include "qwen35_gpu.hpp"
#include "specialization_ids.hpp"

namespace zero {
namespace {
// Rows within this many logits of the screen's best are scored exactly.
constexpr uint32_t kScreenMargin=5;
}

Status Qwen35Gpu::record_screen() {
  ZERO_ASSIGN(output,matrix(c_.output_weight,c_.hidden,c_.vocab));
  const uint32_t blocks=c_.hidden/32, tiles=(c_.vocab+15)/16;
  // Per 16-row tile and block: 32 words of codes and 8 of FP16 steps.
  ZERO_ASSIGN(codes,keep(Buffer::device_local(*ctx_,size_t(tiles)*blocks*128,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)));
  ZERO_ASSIGN(steps,keep(Buffer::device_local(*ctx_,size_t(tiles)*blocks*32,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)));
  screen_codes_=codes; screen_steps_=steps;
  ZERO_ASSIGN(batch,KernelBatch::create(*ctx_,1));
  ZERO_CHECK(batch.add("screen pack","qwen35_screen_pack",{1,c_.hidden,c_.vocab,1,1},{(blocks*8+127)/128,tiles,1},
      {{1,*output.payload},{2,*output.scales},{3,*codes,true},{4,*steps,true}}));
  ZERO_CHECK(batch.prepare());
  return batch.run();
}

Status Qwen35Gpu::append_screened_argmax(Graph& g, const Buffer& partials, const Buffer& result) {
  ZERO_ASSIGN(output,matrix(c_.output_weight,c_.hidden,c_.vocab));
  const uint32_t blocks=c_.hidden/32, tiles=(c_.vocab+15)/16;
  ZERO_ASSIGN(activation,zeros(blocks+c_.hidden/4));
  ZERO_ASSIGN(approx,zeros(c_.vocab)); g.screen=approx;
  ZERO_ASSIGN(exact,zeros(c_.vocab)); g.logits=exact;
  ZERO_ASSIGN(coarse,zeros(1));
  ZERO_CHECK(g.batch->add("draft pack","qwen35_q8_pack",{1,c_.hidden,1,1,1},{(blocks+127)/128,1,1},
      {{0,*g.hidden},{3,*activation,true},{10,*g.step}}));
  ZERO_CHECK(g.batch->add("draft screen","qwen35_screen",{1,c_.hidden,c_.vocab,1,1},{(tiles+7)/8,1,1},
      {{0,*activation},{1,*screen_codes_},{2,*screen_steps_},{3,*approx,true}}));
  ZERO_CHECK(append_argmax(g,*approx,1,partials,*coarse));
  ZERO_CHECK(g.batch->add("draft rescore","qwen35_screen_rescore",{1,c_.hidden,c_.vocab,kScreenMargin,1},
      {(c_.vocab+7)/8,1,1},{{0,*g.hidden},{1,*output.payload},{2,*output.scales},{3,*exact,true},
       {4,*approx},{5,*coarse}}));
  return append_argmax(g,*exact,1,partials,result);
}
}
