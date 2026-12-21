// What a prompt graph refuses before it loads anything. No GPU and no model needed.
#include "runner/prefill.hpp"
#include "runner/prefill_scratch.hpp"
#include "runner/prefill_adjacent.hpp"
#include "runner/ze.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <string_view>

int main() {
  using namespace zero;
  Qwen4Config config;
  config.layers=40;
  config.pool=4; config.heads=16; config.head_dim=256; config.shared_width=512;
  config.hidden=2048; config.hc_count=4; config.hc_rank=256; config.experts=512; config.experts_used=8;
  config.expert_width=512; config.key_heads=16; config.value_heads=32; config.state_size=128; config.inner=4096;
  config.kv_heads=2; config.indexer_top_k=2048;
  {
    auto model=config;
    model.experts=256;
    test_require(adjacent_supported(model,2048) && !adjacent_supported(model,2047) &&
                 !adjacent_supported(config,2048),"restrict the paired expert graph to its tested shape");
    test_require(adjacent_prompt(0,2048,512) && adjacent_prompt(0,2304,512) &&
                 !adjacent_prompt(0,2047,512) && !adjacent_prompt(0,2049,512) &&
                 !adjacent_prompt(0,2048,511) && !adjacent_prompt(1024,2048,512),
                 "keep short calls, leading remainders and sparse transitions separate");
    const auto plan=adjacent_scratch(model);
    test_require(plan.bytes()>0 && plan.bytes()<220u*1024*1024,"bounded extra prompt scratch");
    test_require(plan.outputs==0 && plan.slots==0,"borrow partials and expired PLE scratch");
    const auto bytes=adjacent_bytes(model,1024);
    test_require(bytes>plan.bytes() && adjacent_fits(bytes+4096,4096,bytes) &&
                 !adjacent_fits(bytes+4095,4096,bytes) && !adjacent_fits(1,4096,bytes),
                 "preserve headroom without unsigned underflow");
    test_require(adjacent_segments(3)==16 && adjacent_segments(4)==32 &&
                 adjacent_segments(8)==16 && adjacent_segments(15)==32,"per-chunk attention grids");
  }
  for (const size_t rows:{8u,256u,1024u}) for (const size_t stride:{1024u,65536u,1048576u}) {
    const auto layout=prefill_scratch(config,rows,stride,2*config.experts,config.layers);
    const auto owner=[&](std::string_view name) {
      const auto it=std::ranges::find(layout,name,&PrefillBuffer::name);
      test_require(it!=layout.end(),"missing graph buffer");
      return it->owner;
    };
    size_t original=0,allocated=0;
    for (const auto& b:layout) {
      original+=b.words;
      allocated+=b.capacity;
      test_require(b.owner<layout.size() && &layout[b.owner]<=&b,"owner must be allocated first");
      test_require(layout[b.owner].capacity>=b.words,"undersized shared buffer");
      test_require((b.capacity!=0)==(&b==&layout[b.owner]),"only the owner allocates");
    }
    if (rows==1024) test_require(original>=allocated+300u*1024*1024/4,"lost scratch savings");
    const auto separate=[&](std::initializer_list<std::string_view> names) {
      for (auto a:names) for (auto b:names) if (a!=b)
        test_require(owner(a)!=owner(b),"overlapping live scratch");
    };
    separate({"qkv","z","conv","delta","alpha","beta","ple_normed"});
    separate({"qg","q","k","v","partials","cells","ple_normed"});
    separate({"qg","q","scores","cells","ple_normed"});
    if (rows*stride>UINT32_MAX/4)
      test_require(owner("scores")!=owner("partials"),"a 4 GiB score buffer cannot back stateful partials");
    else test_require(owner("scores")==owner("partials"),"reuse scores after selection");
    separate({"shared","outputs","slot_tiles","x16_tiles","counts","cells","ple_normed"});
    separate({"key","embedding","value","query","key_normed","ple_gated"});
    separate({"ple_gated","ple_normed","residual"});
    test_require(layout[owner("counts")].capacity==2*config.experts*config.layers,"per-layer count views");
  }
  const auto accepted=[&](uint32_t layers, uint32_t positions, uint32_t width) {
    return bool(Qwen4ZePrefill::check(config,layers,positions,width,nullptr));
  };
  for (const uint32_t width:Qwen4ZePrefill::widths) {
    test_require(accepted(40,4096,width),"a chunk width was refused");
    const auto exact=Qwen4ZePrefill::widths_for(width);
    const auto below=Qwen4ZePrefill::widths_for(width-1);
    test_require(!exact.empty() && exact.front()==width,"a full context must fit one chunk");
    test_require(std::ranges::equal(exact.subspan(1),below),"smaller contexts must keep all narrower chunks");
    test_require(std::ranges::equal(exact,Qwen4ZePrefill::widths_for(width+1)),"spare position changed chunk widths");
  }
  test_require(Qwen4ZePrefill::widths_for(7).empty(),"a short context cannot fit any chunk");
  const auto runs=Qwen4ZePrefill::dense_segments;
  test_require(runs(0,8)==1 && runs(0,64)==1 && runs(1,64)==2,"dense 64-key boundary");
  test_require(runs(0,512)==8 && runs(512,512)==16,"dense segments include previous chunks");
  test_require(runs(1024,1024)==32 && runs(2048,8)==32,"dense attention segment cap");
  const auto slice=Qwen4ZePrefill::scheduled_width;
  test_require(slice(0,1024,512,512)==512 && slice(2048,1024,256,512)==256,
               "a shorter call keeps the dense or sparse attention decision");
  test_require(slice(1536,1024,512,512)==1024,"do not switch a sparse graph to dense attention");
  test_require(slice(0,1023,512,512)==511 && slice(0,769,256,512)==249,
               "keep the leading exact rows and an aligned remainder");
  test_require(slice(0,111,512,512)==111,"no padding of the final partial call");
  const auto pair=Qwen4ZePrefill::pair_width;
  test_require(pair(0,311,512)==311 && pair(0,512,512)==512,"preserve live rows in uneven prompt tiles");
  test_require(!pair(0,7,512) && !pair(0,513,512),"decline tiny or oversized segments");
  test_require(!pair(2040,32,512) && pair(2052,32,512)==32,"preserve the QSA boundary");
  const auto plan=Qwen4ZePrefill::plan;
  const auto split=plan(523,0,512,520);
  test_require(split.prefix==3 && split.combined==520,"merge only the rows that already used batched arithmetic");
  test_require(plan(519,0,512,512).prefix==7 && !plan(519,0,512,512).combined,"retain a full power of two");
  test_require(!plan(513,0,512,1024).prefix,"one leading row stays scalar");
  test_require(!plan(520,0,512,512).combined,"a combined graph must fit shared scratch");
  test_require(!plan(523,2049,512,1024).prefix,"keep the original steps across the sparse boundary");
  test_require(!plan(520,1532,512,1024).combined,"never move the sparse gate to an earlier chunk");
  test_require(!plan(7,0,512,1024).prefix,"short prompts retain their last-token selection");
  test_require(accepted(1,4096,8),"a one-layer graph was refused");
  test_require(accepted(40,1,1),"packed decode needs a single live row");
  const auto padded=Qwen4ZePrefill::projection_width;
  test_require(padded(1)==8 && padded(8)==8 && padded(9)==16 && padded(338)==344 &&
               padded(1023)==1024 && padded(1024)==1024,"round only the partial projection tile");
  for (uint32_t n=1;n<8;++n) {
    test_require(Qwen4ZePrefill::vision_width(328,n,512)==n,"batch every live tail row");
    test_require(Qwen4ZePrefill::vision_width(2051,n,512)==n,"a wholly sparse tail can batch");
    test_require(Qwen4ZePrefill::vision_width(0,328+n,512)==328+n,"merge a dense visual remainder");
    test_require(Qwen4ZePrefill::vision_width(2051,8+n,512)==8+n,"merge a sparse visual remainder");
    test_require(Qwen4ZePrefill::vision_width(2043,8+n,512)==8,"keep the last dense tile dense");
  }
  test_require(Qwen4ZePrefill::vision_width(2042,10,512)==8,"split before a tail crossing the sparse gate");
  test_require(Qwen4ZePrefill::vision_width(2044,10,512)==10,"keep the original sparse tile and tail together");
  test_require(Qwen4ZePrefill::vision_width(0,1023,512)==1023,"merge up to the scratch limit");
  test_require(Qwen4ZePrefill::vision_width(2048,7,512)==3,"stop before sparse attention starts");
  test_require(Qwen4ZePrefill::vision_width(2050,2,512)==1,"keep attention gates separate");
  test_require(Qwen4ZePrefill::single_batch(1,false,false) && Qwen4ZePrefill::single_batch(8,true,false) &&
               !Qwen4ZePrefill::single_batch(8,false,false),"preserve the single-slot and streaming schedules");
  test_require(Qwen4ZePrefill::single_batch(320,false,true) && Qwen4ZePrefill::single_batch(8,false,true),
               "resident multi-slot prefill must avoid a command queue per layer and width");
  const auto grouped=Qwen4ZePrefill::group_layers;
  test_require(grouped(true,false,false,true) && grouped(true,false,true,false) &&
               !grouped(false,false,false,true) && !grouped(true,true,false,true) && !grouped(true,false,false,false),
               "group multi-slot vision and NVFP4 queues while preserving activity capture and solo schedules");
  const auto midpoint=Qwen4ZePrefill::midpoint;
  test_require(midpoint(1024,40,false,true)==19 && midpoint(1024,1,false,true)==0 &&
               !midpoint(512,40,false,true) && !midpoint(1024,40,true,true) && !midpoint(1024,40,false,false),
               "only split full resident paged NVFP4 graphs at a layer boundary");
  const auto row=Qwen4ZePrefill::gdn_dispatch(1);
  const auto tile=Qwen4ZePrefill::gdn_dispatch(8);
  test_require(std::string_view(row.kernel)=="gdn_decode" && row.groups_per_head==4,
               "one-token DeltaNet must cover all 128 rows in pairs");
  test_require(std::string_view(tile.kernel)=="gdn_prefill" && tile.groups_per_head==1,
               "batched DeltaNet must advance the full tile per head");
  for (const uint32_t width:{0u,4u,12u,1032u,0x80000000u}) test_require(!accepted(40,4096,width),"a bad chunk width");
  test_require(!accepted(0,4096,8),"a graph of no layers was accepted");
  test_require(!accepted(41,4096,8),"more layers than the model has were accepted");
  test_require(!accepted(40,0,8),"a graph of no positions was accepted");
  // Shapes the batched kernels cannot take are refused here, before a layer records anything.
  const Qwen4Config whole=config;
  const std::pair<uint32_t Qwen4Config::*,uint32_t> bad[]{{&Qwen4Config::hc_rank,128},{&Qwen4Config::hc_count,2},
      {&Qwen4Config::hidden,2304},{&Qwen4Config::hidden,2176},{&Qwen4Config::experts,1025},{&Qwen4Config::experts_used,17},
      {&Qwen4Config::expert_width,192},{&Qwen4Config::inner,4160},{&Qwen4Config::state_size,65},
      {&Qwen4Config::head_dim,128},{&Qwen4Config::state_size,256},{&Qwen4Config::inner,4224},
      {&Qwen4Config::shared_width,384},{&Qwen4Config::heads,32}};
  for (const auto& [field,value]:bad) {
    config=whole;
    config.*field=value;
    test_require(!accepted(40,4096,8),"an unsupported shape was accepted");
  }
  // Exact rows in one run must all use the same attention path.
  const auto width=Qwen4ZePrefill::exact_width;
  test_require(width(519,32,512)==8 && width(0,7,512)==7,"DFlash2 tail and leading remainder");
  test_require(width(0,16,512)==8 && width(0,64,512)==8,"reuse the verifier for long exact tails");
  test_require(width(2048,32,512)==3 && width(2051,16,512)==8,"split long tails at the sparse boundary");
  test_require(Qwen4ZeVerify::max_width==8,"keep the speculative verifier limited to eight rows");
  test_require(width(550,1,512)==1 && width(123,0,512)==0,"short exact runs");
  test_require(width(2048,8,512)==3 && width(2050,8,512)==1,"stop before the first sparse row");
  test_require(width(2051,8,512)==8 && width(2059,5,512)==5,"exact sparse runs");
  // The whole prompt's last `tail` tokens use decode arithmetic across calls.
  const auto exact=Qwen4ZePrefill::exact_tokens;
  const Qwen4ZeOptions defaults;
  test_require(defaults.dflash2_exact_tail==0,"DFlash2 must use regular prefill by default");
  test_require(exact(32,1024,0)==32,"the end of a prompt is exact");
  test_require(exact(32,1024,1)==31,"tokens that follow count toward the tail");
  test_require(exact(32,1024,32)==0 && exact(32,1024,5000)==0,"a piece before the tail has no exact tokens");
  test_require(exact(32,17,1)==17 && exact(32,20,0)==20,"a piece inside the tail is all exact");
  test_require(exact(0,1024,0)==0,"no tail, no exact tokens");
  return 0;
}
