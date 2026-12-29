// Joint gate/up and SiLU must reproduce the retained FP32 projections and FP16 pack bit for bit.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <cstring>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2 || argc==3,"usage: qwen4_ze_moe_joint_test KERNEL_DIR [BASELINE_KERNEL_DIR]");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(*context,argv[1],name)); };
  const auto group=load("moe_group"), pack=load("moe_tile_f16"), product=load("moe_iq4xs_f16");
  const auto joint=load("moe_iq4xs_joint"), down=load("moe_q4k_f16");
  const auto joint_rows=load("moe_iq4xs_joint_rows");
  test_require(joint_rows.kernel.info().subgroup_size==8 && joint_rows.kernel.info().registers==256 &&
      !joint_rows.kernel.info().spill_bytes && !joint_rows.kernel.info().private_bytes &&
      joint_rows.kernel.info().local_bytes==1024,"the rows kernel keeps the joint kernel's resources");
  const auto verify=load("moe_iq4xs_verify");
  const auto& vi=verify.kernel.info();
  test_require(vi.subgroup_size==8 && vi.registers==128 && vi.local_bytes==1024 &&
      !vi.spill_bytes && !vi.private_bytes,"IQ4_XS verify resources");
  const auto row_pack=load("f16_pack");
  const auto gate_row=load("moe_iq4xs_row");
  const auto& row_info=gate_row.kernel.info();
  test_require(row_info.registers==128 && row_info.subgroup_size==8 && row_info.local_bytes==1152 &&
      !row_info.spill_bytes && !row_info.private_bytes,"IQ4_XS row resources");
  const auto down_row=load("moe_q4k_row");
  const auto& info=down_row.kernel.info();
  test_require(info.registers==128 && info.subgroup_size==8 && !info.spill_bytes && !info.private_bytes,"Q4_K row resources");
  const auto baseline=test_value(Qwen4ZeKernel::load(*context,argc==3?argv[2]:argv[1],"moe_q4k_f16"));
  test_require(down.kernel.info().subgroup_size==8 && down.kernel.info().registers==256 &&
      !down.kernel.info().spill_bytes && !down.kernel.info().private_bytes && !down.kernel.info().local_bytes,
      "down kernel must retain SIMD8 and 256 GRFs without scratch");
  test_require(joint.kernel.info().subgroup_size==8,"joint kernel retains native SIMD8");
  test_require(joint.kernel.info().registers==256 && !joint.kernel.info().spill_bytes &&
      !joint.kernel.info().private_bytes && joint.kernel.info().local_bytes==1024,
      "joint kernel needs 256 GRFs, the 1 KiB pair table and no scratch");
  constexpr uint32_t experts=16, used=8, capacity=1032, hidden=2048, width=512, slots=capacity*used;
  const auto u=[](uint32_t value) { return ZeArg::u32(value); };
  const auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device)); };
  const auto upload=[&]<class T>(const std::vector<T>& values) {
    auto buffer=device(values.size()*sizeof(T));
    test_ok(context->copy(buffer.mapped(),values.data(),buffer.size()));
    return buffer;
  };
  {
    // Alternate which 256-channel block contributes in each eight-route tile.
    // The second block doubles d. Each eight-row group has its own high scale.
    constexpr uint32_t rows=256, padded=96;
    static_assert(qwen4_q4k_f16_groups(32)==1 && qwen4_q4k_f16_groups(33)==2);
    std::vector<uint8_t> raw(rows*2*144), packed(raw.size());
    for (uint32_t row=0;row<rows;++row) for (uint32_t block=0;block<2;++block) {
      auto* p=raw.data()+(row*2+block)*144;
      p[1]=block?0x40:0x3c;
      p[3]=0x3c;  // dmin = 1, with distinct low and high four-subblock minima.
      std::fill_n(p+8,4,2);
      std::fill_n(p+4,4,1);
      std::fill_n(p+12,4,0x32+row/8%4);
      std::fill_n(p+16,128,0x31);
    }
    test_ok(qwen4_ze_interleave_q4k(raw,rows,width,packed));
    std::vector<uint16_t> x(padded*width);
    std::vector<uint32_t> order(padded);
    for (uint32_t tile=0;tile<padded/8;++tile)
      std::fill_n(x.data()+tile*8*width+tile%2*8*256,8*256,0x3c00);
    const auto inputs=upload(x), weights=upload(packed), start=upload(std::vector{0u});
    for (const uint32_t active:{1u,8u,9u,16u,17u,24u,25u,32u,33u,65u,73u,81u,89u}) {
      for (uint32_t i=0;i<active;++i) order[i]=active-1-i;
      const auto ids=upload(order), count=upload(std::vector{active});
      const uint32_t groups=qwen4_q4k_f16_groups(active);
      std::vector<float> result(padded*rows,-1.f);
      auto output=upload(result);
      auto batch=test_value(ZeBatch::create(*context,1));
      test_ok(batch.add("alternating blocks",down.kernel,{groups,1,1},{64,1,1},
          {inputs,weights,count,ids,start,output,u(width),u(rows),u(padded)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      test_ok(context->copy(result.data(),output.mapped(),output.size()));
      for (uint32_t i=0;i<padded;++i) for (uint32_t row=0;row<rows;++row) {
        const auto slot=i<active?order[i]:i;
        // Each half contributes 128 values to its minimum term.
        const float want=i<active?float(256*(3+row/8%4)*(1+i/8%2))-128.f*(2+3):-1.f;
        test_require(result[slot*rows+row]==want,"Q4_K block or route tile mismatch");
      }
    }
  }
  std::mt19937 rng(61);
  std::vector<uint32_t> routes(size_t(capacity)*2*used), ids(experts-1);
  for (uint32_t e=0;e<ids.size();++e) ids[e]=e+1;
  for (uint32_t t=0;t<capacity;++t) {
    std::ranges::shuffle(ids,rng);
    for (uint32_t s=0;s<used;++s) routes[t*2*used+s]=s?ids[s-1]:0;
  }
  const auto rb=upload(routes), xb=upload(qwen4_test_noise(rng,size_t(capacity)*hidden,1.f));
  const auto weights=[&](GgufType type, uint32_t rows, uint32_t columns, uint32_t offset) {
    const bool iq=type==GgufType::IQ4_XS;
    auto raw=iq?qwen4_test_blocks(rng,size_t(experts)*rows*(columns/256),136,{0},0.0002f):
        qwen4_test_blocks(rng,size_t(experts)*rows*(columns/256),144,{0,2},0.0002f);
    // Cover all 256 codebook pairs in both nibble planes of expert zero.
    // The high plane runs backwards so swapping planes or byte order is visible.
    if (iq) for (size_t pair=0;pair<256;++pair) {
      const size_t block=pair*(columns/256)*136;
      raw[block+2]|=3;  // Keep the first 32-value scale nonzero.
      const size_t high=255-pair;
      raw[block+8]=uint8_t((pair&15) | ((high&15)<<4));
      raw[block+9]=uint8_t((pair>>4) | (high&0xf0));
    }
    // Unequal offsets expose accidental reuse of the gate view for the up weights.
    std::vector<uint8_t> interleaved(raw.size()+offset);
    const auto body=std::span(interleaved).subspan(offset);
    if (iq) test_ok(qwen4_ze_interleave_iq4xs(raw,size_t(experts)*rows,columns,body));
    else test_ok(qwen4_ze_interleave_q4k(raw,size_t(experts)*rows,columns,body));
    return upload(interleaved);
  };
  constexpr uint32_t gate_at=32, up_at=96, down_at=160;
  const auto gw=weights(GgufType::IQ4_XS,width,hidden,gate_at), uw=weights(GgufType::IQ4_XS,width,hidden,up_at);
  const auto dw=weights(GgufType::Q4_K,hidden,width,down_at);
  const ZeArg gate_weights(gw,gate_at), up_weights(uw,up_at), down_weights(dw,down_at);
  auto counts=device(experts*4), order=device(size_t(experts)*capacity*4), starts=device(experts*4);
  const size_t entries=size_t(slots)+8*experts;
  auto input=device(entries*hidden*2), gate=device(size_t(slots)*width*4), up=device(gate.size());
  auto expected=device(entries*width*2), got=device(expected.size()), got_rows=device(expected.size());
  auto rows=device(size_t(capacity)*hidden*2), low=device(rows.size()), far_order=device(order.size()*2);
  auto expected_down=device(size_t(slots)*hidden*4), got_down=device(expected_down.size());
  auto readback=test_value(ZeBuffer::create(*context,expected_down.size()));
  auto reference=test_value(ZeBuffer::create(*context,expected_down.size()));
  const auto same=[&](const char* label, const ZeBuffer& a, const ZeBuffer& b) {
    test_ok(context->copy(readback.mapped(),a.mapped(),a.size()));
    test_ok(context->copy(reference.mapped(),b.mapped(),b.size()));
    test_require(a.size()==b.size(),"comparison size differs");
    if (std::memcmp(readback.mapped(),reference.mapped(),a.size())!=0) {
      const auto* av=readback.data<uint16_t>();
      const auto* bv=reference.data<uint16_t>();
      size_t i=0;
      while (i<a.size()/2 && av[i]==bv[i]) ++i;
      test_require(i<a.size()/2,"byte comparison differed without a differing half");
      test_require(false,std::string(label)+" differs at half "+std::to_string(i)+
          ": got "+std::to_string(av[i])+", expected "+std::to_string(bv[i]));
    }
  };
  // Expert zero gets every token. Exercise both sides of each eight-entry
  // store tile, including alternating 32-entry down chunks and the 64-entry joint boundary.
  for (const uint32_t tokens:{0u,1u,2u,3u,4u,5u,6u,7u,8u,9u,15u,16u,17u,23u,24u,25u,31u,32u,33u,
      39u,40u,41u,47u,48u,49u,55u,56u,57u,63u,64u,65u,95u,96u,97u,127u,128u,129u,191u,192u,193u,255u,256u,257u,517u,1025u,0u}) {
    for (const auto* out:{&expected,&got,&expected_down,&got_down}) test_ok(context->fill_zero(out->mapped(),out->size()));
    auto batch=test_value(ZeBatch::create(*context,8));
    const auto live=upload(std::vector<uint32_t>{tokens});
    test_ok(batch.add("group",group.kernel,{1,1,1},{experts,1,1},
        {rb,counts,order,starts,live,u(used),u(capacity)}));
    const std::array<uint32_t,3> packing{experts,(capacity+7)/8,1}, products{(capacity+31)/32,width/128,experts};
    test_ok(batch.add("input pack",pack.kernel,packing,{64,1,1},
        {xb,xb,counts,order,starts,input,u(hidden),u(capacity),u(used),u(0)}));
    test_ok(batch.add("gate",product.kernel,products,{64,1,1},
        {input,gate_weights,counts,order,starts,gate,u(hidden),u(width),u(capacity)},false));
    test_ok(batch.add("up",product.kernel,products,{64,1,1},
        {input,up_weights,counts,order,starts,up,u(hidden),u(width),u(capacity)}));
    test_ok(batch.add("SiLU pack",pack.kernel,packing,{64,1,1},
        {gate,up,counts,order,starts,expected,u(width),u(capacity),u(1),u(1)}));
    // ABI: input, gate weights, counts, up weights, starts8, FP16 tiles, K, N, capacity.
    test_ok(batch.add("joint",joint.kernel,{(capacity+63)/64,width/32,experts},{32,1,1},
        {input,gate_weights,counts,up_weights,starts,got,u(hidden),u(width),u(capacity)}));
    const std::array<uint32_t,3> grid{2,hidden/256,experts};
    // An optional 128-GRF reference uses the original one-group-per-chunk grid.
    const std::array<uint32_t,3> old_grid{(capacity+23)/24,hidden/128,experts};
    test_ok(batch.add("reference down",baseline.kernel,baseline.kernel.info().registers==128?old_grid:grid,{64,1,1},
        {expected,down_weights,counts,order,starts,expected_down,u(width),u(hidden),u(capacity)}));
    test_ok(batch.add("down",down.kernel,grid,{64,1,1},
        {got,down_weights,counts,order,starts,got_down,u(width),u(hidden),u(capacity)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const std::string label="joint FP16 tiles for "+std::to_string(tokens)+" tokens";
    same(label.c_str(),got,expected);
    same("joint down outputs",got_down,expected_down);
    // The same products from the tokens' own FP16 rows, found through the lists. Rows past the live tokens stay NaN.
    {
      test_ok(context->fill_zero(got_rows.mapped(),got_rows.size()));
      const std::vector<uint16_t> unset(size_t(capacity)*hidden,0x7e00);
      test_ok(context->copy(rows.mapped(),unset.data(),rows.size()));
      auto again=test_value(ZeBatch::create(*context,2));
      if (tokens) test_ok(again.add("row pack",row_pack.kernel,{tokens*(hidden/256),1,1},{128,1,1},
          {xb,xb,rows,low,u(0)}));
      test_ok(again.add("joint rows",joint_rows.kernel,{(capacity+63)/64,width/32,experts},{32,1,1},
          {rows,gate_weights,counts,up_weights,starts,got_rows,u(hidden),u(width),u(capacity),order}));
      test_ok(again.prepare());
      test_ok(again.run());
      same(("joint rows for "+std::to_string(tokens)+" tokens").c_str(),got_rows,expected);
      // Lists as an expert cache gives them: the weights lie one slot past the expert's number (the length's upper half)
      // and order starts in the second half of its buffer.
      std::vector<uint32_t> far(experts);
      test_ok(context->copy(far.data(),counts.mapped(),counts.size()));
      for (uint32_t e=0;e+1<experts;++e) if (far[e]) far[e]|=1u<<16;
      const auto far_counts=upload(far);
      test_ok(context->fill_zero(far_order.mapped(),far_order.size()));
      test_ok(context->copy(static_cast<char*>(far_order.mapped())+order.size(),order.mapped(),order.size()));
      for (const auto* out:{&got,&got_rows}) test_ok(context->fill_zero(out->mapped(),out->size()));
      auto cached=test_value(ZeBatch::create(*context,2));
      test_ok(cached.add("far joint",joint.kernel,{(capacity+63)/64,width/32,experts},{32,1,1},
          {input,gate_weights,far_counts,up_weights,starts,got,u(hidden),u(width),u(capacity)}));
      test_ok(cached.add("far joint rows",joint_rows.kernel,{(capacity+63)/64,width/32,experts},{32,1,1},
          {rows,gate_weights,far_counts,up_weights,starts,got_rows,u(hidden),u(width),u(capacity),
           ZeArg(far_order,order.size())}));
      test_ok(cached.prepare());
      test_ok(cached.run());
      same(("cached lists for "+std::to_string(tokens)+" tokens").c_str(),got_rows,got);
      // The comparisons below read the tiles of the resident lists.
      test_ok(context->copy(got.mapped(),expected.mapped(),expected.size()));
    }
    if (tokens>=2 && tokens<=8) {
      // Rebuild the lists with the verifier's short stride. Expert zero is repeated
      // on every row, while shuffled routes exercise different first owners.
      constexpr uint32_t stride=8;
      for (const auto* out:{&got,&got_down}) test_ok(context->fill_zero(out->mapped(),out->size()));
      auto packed=test_value(ZeBatch::create(*context,3));
      test_ok(packed.add("short lists",group.kernel,{1,1,1},{experts,1,1},
          {rb,counts,order,starts,live,u(used),u(stride)}));
      test_ok(packed.add("verify",verify.kernel,{1,width/32,tokens*used},{32,1,1},
          {input,gate_weights,rb,up_weights,starts,got,u(hidden),u(width),u(stride),order}));
      test_ok(packed.add("down",down.kernel,{1,hidden/256,experts},{64,1,1},
          {got,down_weights,counts,order,starts,got_down,u(width),u(hidden),u(stride)}));
      test_ok(packed.prepare());
      test_ok(packed.run());
      same("verifier FP16 tiles",got,expected);
      same("verifier down outputs",got_down,expected_down);
    }
    if (tokens==1) {
      // Route IDs are shuffled and include zero. Dispatch one group plane per selected slot.
      for (const auto* out:{&got,&got_down}) test_ok(context->fill_zero(out->mapped(),out->size()));
      auto single=test_value(ZeBatch::create(*context,3));
      test_ok(context->fill_zero(input.mapped(),input.size()));
      test_ok(single.add("pack row",row_pack.kernel,{hidden/256,1,1},{128,1,1},
          {xb,xb,input,gate,u(0)}));
      test_ok(single.add("joint row",gate_row.kernel,{1,width/32,used},{64,1,1},
          {input,gate_weights,rb,up_weights,got}));
      test_ok(single.add("down row",down_row.kernel,{hidden/32,1,used},{32,1,1},
          {got,down_weights,rb,got_down}));
      test_ok(single.prepare());
      test_ok(single.run());
      test_ok(context->copy(readback.mapped(),got.mapped(),got.size()));
      test_ok(context->copy(reference.mapped(),expected.mapped(),expected.size()));
      for (uint32_t slot=0;slot<used;++slot) {
        const auto rank=std::count_if(routes.begin(),routes.begin()+used,
            [&](uint32_t id){ return id<routes[slot]; });
        constexpr size_t tile=8*width;
        for (size_t c=0;c<width;c+=16) {
          const auto* row=readback.data<uint16_t>()+slot*width+c;
          const auto* want=reference.data<uint16_t>()+size_t(rank)*tile+c*8;
          test_require(!std::memcmp(row,want,16*2),"direct joint tile differs from prefill");
        }
      }
      const auto* end=readback.data<uint16_t>()+used*width;
      test_require(std::all_of(end,end+width,[](uint16_t x){return x==0;}),
          "direct gate/up wrote past the last route");
      same("direct down outputs",got_down,expected_down);

      // expert_plan marks a route that is not in a pass with ~0. The kernels leave its rows alone, and two
      // passes over complementary lists write what one pass over every route writes.
      std::vector<uint32_t> cached(routes.begin(),routes.begin()+used), missed=cached;
      for (uint32_t slot=0;slot<used;++slot) (slot%3?cached:missed)[slot]=~0u;
      const auto first_ids=upload(cached), second_ids=upload(missed);
      std::vector<uint8_t> whole(got.size()), whole_down(got_down.size());
      test_ok(context->copy(whole.data(),got.mapped(),got.size()));
      test_ok(context->copy(whole_down.data(),got_down.mapped(),got_down.size()));
      for (const auto* out:{&got,&got_down}) test_ok(context->fill_zero(out->mapped(),out->size()));
      for (const auto* pass:{&first_ids,&second_ids}) {
        auto split=test_value(ZeBatch::create(*context,2));
        test_ok(split.add("joint row",gate_row.kernel,{1,width/32,used},{64,1,1},
            {input,gate_weights,*pass,up_weights,got}));
        test_ok(split.add("down row",down_row.kernel,{hidden/32,1,used},{32,1,1},
            {got,down_weights,*pass,got_down}));
        test_ok(split.prepare());
        test_ok(split.run());
        if (pass!=&first_ids) continue;
        test_ok(context->copy(readback.mapped(),got_down.mapped(),got_down.size()));
        for (uint32_t slot=0;slot<used;++slot) {
          const auto* row=readback.data<uint32_t>()+size_t(slot)*hidden;
          const bool wrote=std::any_of(row,row+hidden,[](uint32_t x){return x!=0;});
          test_require(wrote==(cached[slot]!=~0u),"a route outside the pass was not left alone");
        }
      }
      std::vector<uint8_t> parts(got.size()), parts_down(got_down.size());
      test_ok(context->copy(parts.data(),got.mapped(),got.size()));
      test_ok(context->copy(parts_down.data(),got_down.mapped(),got_down.size()));
      test_require(parts==whole && parts_down==whole_down,"two passes differ from one");
    }
    test_ok(context->copy(readback.mapped(),got_down.mapped(),got_down.size()));
    const size_t active=size_t(tokens)*used*hidden;
    for (size_t i=0;i<active;++i)
      test_require(std::isfinite(readback.data<float>()[i]),"non-finite joint down output");
    for (size_t i=active;i<got_down.size()/4;++i)
      test_require(readback.data<uint32_t>()[i]==0,"down projection wrote an inactive route");
  }
}
