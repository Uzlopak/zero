// Screened draft proposals: a 2-bit copy of the output head ranks every vocabulary row, the rows near its best
// are scored exactly, and the argmax of those is proposed. Counterpart of qwen35_gpu_screen_record.cpp; the copy is
// packed once at load on the CPU (qwen35_screen_fit, the reference of shaders/qwen35_screen_pack.comp).
#include "qwen35_ze.hpp"
#include "qwen35_screen.hpp"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <stdfloat>
#include <thread>

namespace zero {
namespace {
// Rows within this many logits of the screen's best are scored exactly.
constexpr uint32_t kScreenMargin=5;
}

// Rows are interleaved in tiles of 16: group (row, block) lives at at=((row/16)*blocks+block)*16+row%16,
// with its code words at codes[2*at+h] and its FP16 step in half `at` of steps.
Status Qwen35Ze::record_screen() {
  const uint32_t blocks=c_.hidden/32, tiles=(c_.vocab+15)/16;
  ZERO_ASSIGN(t,tensor(c_.output_weight,GgufType::Q8_0,size_t(c_.hidden)*c_.vocab));
  const uint8_t* source=file_.data()+t->byte_offset;
  std::vector<uint32_t> codes(size_t(tiles)*blocks*16*2,0);
  std::vector<uint16_t> steps(size_t(tiles)*blocks*16,0);
  const size_t workers=std::max(1u,std::thread::hardware_concurrency());
  const auto fit_rows=[&](size_t first,size_t last) {
    for (size_t row=first;row<last;++row) for (uint32_t b=0;b<blocks;++b) {
      const uint8_t* block=source+(row*blocks+b)*34;
      uint16_t bits; std::memcpy(&bits,block,2);
      const float scale=float(std::bit_cast<std::float16_t>(bits));
      float weights[32];
      for (uint32_t i=0;i<32;++i) weights[i]=float(int8_t(block[2+i]))*scale;
      const auto fitted=qwen35_screen_fit(std::span<const float,32>(weights,32));
      const size_t at=((row/16)*blocks+b)*16+row%16;
      codes[2*at]=fitted.codes[0]; codes[2*at+1]=fitted.codes[1];
      steps[at]=fitted.step;
    }
  };
  {
    std::vector<std::jthread> threads;
    const size_t per=(c_.vocab+workers-1)/workers;
    for (size_t w=0;w<workers;++w) threads.emplace_back(fit_rows,std::min<size_t>(w*per,c_.vocab),std::min<size_t>((w+1)*per,c_.vocab));
  }
  ZERO_ASSIGN(code_buffer,zeros(codes.size()));
  ZERO_ASSIGN(step_buffer,zeros(steps.size()/2));
  ZERO_CHECK(ctx_->copy(code_buffer->mapped(),codes.data(),codes.size()*4));
  ZERO_CHECK(ctx_->copy(step_buffer->mapped(),steps.data(),steps.size()*2));
  screen_codes_=code_buffer; screen_steps_=step_buffer;
  return {};
}

Status Qwen35Ze::append_screened_argmax(Graph& g, const ZeBuffer& partials, const ZeBuffer& result) {
  ZERO_ASSIGN(output,matrix(c_.output_weight,c_.hidden,c_.vocab));
  const uint32_t blocks=c_.hidden/32, tiles=(c_.vocab+15)/16, argmax_tiles=(c_.vocab+1023)/1024;
  ZERO_ASSIGN(activation,zeros(blocks+c_.hidden/4));
  ZERO_ASSIGN(approx,zeros(c_.vocab)); g.screen=approx;
  ZERO_ASSIGN(exact,zeros(c_.vocab)); g.logits=exact;
  ZERO_ASSIGN(coarse,zeros(1));
  ZERO_CHECK(g.batch->add("draft pack",k_.q8_pack,{(blocks+127)/128,1,1},{128,1,1},
      {*g.hidden,*g.hidden,*activation,*g.step,ZeArg::u32(1),ZeArg::u32(c_.hidden),ZeArg::u32(1)}));
  ZERO_CHECK(g.batch->add("draft screen",k_.screen,{(tiles+7)/8,1,1},{128,1,1},
      {*activation,*screen_codes_,*screen_steps_,*approx,ZeArg::u32(c_.hidden),ZeArg::u32(c_.vocab)}));
  ZERO_CHECK(g.batch->add("argmax partials",k_.greedy,{argmax_tiles,1,1},{128,1,1},
      {*approx,partials,*coarse,ZeArg::u32(c_.vocab),ZeArg::u32(0),ZeArg::u32(argmax_tiles)}));
  ZERO_CHECK(g.batch->add("argmax merge",k_.greedy,{1,1,1},{128,1,1},
      {*approx,partials,*coarse,ZeArg::u32(c_.vocab),ZeArg::u32(1),ZeArg::u32(argmax_tiles)}));
  ZERO_CHECK(g.batch->add("draft rescore",k_.screen_rescore,{(c_.vocab+7)/8,1,1},{128,1,1},
      {*g.hidden,*output.payload,*output.scales,*exact,*approx,*coarse,ZeArg::u32(c_.hidden),ZeArg::u32(c_.vocab),
       ZeArg::f32(float(kScreenMargin))}));
  ZERO_CHECK(g.batch->add("argmax partials",k_.greedy,{argmax_tiles,1,1},{128,1,1},
      {*exact,partials,result,ZeArg::u32(c_.vocab),ZeArg::u32(0),ZeArg::u32(argmax_tiles)}));
  return g.batch->add("argmax merge",k_.greedy,{1,1,1},{128,1,1},
      {*exact,partials,result,ZeArg::u32(c_.vocab),ZeArg::u32(1),ZeArg::u32(argmax_tiles)});
}
}
