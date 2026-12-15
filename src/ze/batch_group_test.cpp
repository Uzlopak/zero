// Dependent command lists share device scratch and complete in one submission.
#include "ze/batch.hpp"
#include "core/test_support.hpp"

#include <array>
#include <cstring>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: ze_batch_group_test add.bin");
  auto ctx=test_value(ZeContext::create());
  auto module=test_value(ZeModule::load(*ctx,argv[1]));
  auto add=test_value(module.kernel("add"));
  constexpr uint32_t count=64, bytes=count*sizeof(float);
  const std::array<uint32_t,3> grid{count/8,1,1}, group{8,1,1};
  auto a=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device));
  auto b=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device));
  auto c=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device));
  auto d=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device));
  auto out=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device));
  auto gate=test_value(ZeGate::create(*ctx));
  std::array batches{test_value(ZeBatch::create(*ctx,1)),test_value(ZeBatch::create(*ctx,1)),
                     test_value(ZeBatch::create(*ctx,1))};
  test_ok(batches[0].add("c=a+b",add,grid,group,{a,b,c}));
  batches[1].set_gate(&gate);
  test_ok(batches[1].add("d=c+b",add,grid,group,{c,b,d}));
  batches[1].set_gate(nullptr);
  test_ok(batches[2].add("out=d+c",add,grid,group,{d,c,out}));
  std::array<float,count> input{}, bias{}, reference{}, got{};
  input.fill(3.f);
  bias.fill(10.f);
  test_ok(ctx->copy(a.mapped(),input.data(),bytes));
  test_ok(ctx->copy(b.mapped(),bias.data(),bytes));
  test_ok(batches[0].prepare());
  test_ok(batches[1].prepare());
  test_require(!ZeBatch::run_all(batches),"a group containing an unprepared list was accepted");
  test_ok(ctx->copy(got.data(),c.mapped(),bytes));
  for (const float value:got) test_require(value==0.f,"a refused group submitted its valid prefix");
  test_ok(batches[2].prepare());
  test_require(!ZeBatch::run_all({}),"an empty group was accepted");

  // Both gate states and changed inputs survive replay. The sequential path is
  // the oracle; device-only intermediates expose missing inter-list barriers.
  for (const bool open:{true,false}) {
    if (open) test_ok(gate.open()); else test_ok(gate.close());
    for (uint32_t i=0;i<count;++i) input[i]=float(i)+(open?100.f:200.f);
    test_ok(ctx->copy(a.mapped(),input.data(),bytes));
    test_ok(ctx->fill_zero(d.mapped(),bytes));
    for (auto& batch:batches) test_ok(batch.run(true));
    test_ok(ctx->copy(reference.data(),out.mapped(),bytes));
    for (uint32_t i=0;i<count;++i)
      test_require(reference[i]==(open?2*input[i]+30.f:input[i]+10.f),"the sequential oracle is wrong");
    test_ok(ctx->fill_zero(d.mapped(),bytes));
    test_ok(ZeBatch::run_all(batches));
    test_ok(ctx->copy(got.data(),out.mapped(),bytes));
    test_require(std::memcmp(got.data(),reference.data(),bytes)==0,"grouped results differ from sequential lists");
    for (auto& batch:batches) test_require(!batch.timings(),"grouped execution retained stale profiling times");
  }

  // Refused groups never submit a prefix or disturb an already running list.
  test_ok(batches[1].start());
  test_require(!ZeBatch::run_all(batches),"a running list was accepted");
  test_ok(batches[1].finish());
  {
    auto other=test_value(ZeContext::create());
    auto other_module=test_value(ZeModule::load(*other,argv[1]));
    auto other_add=test_value(other_module.kernel("add"));
    auto data=test_value(ZeBuffer::create(*other,bytes));
    auto foreign=test_value(ZeBatch::create(*other,1));
    test_ok(foreign.add("foreign",other_add,grid,group,{data,data,data}));
    test_ok(foreign.prepare());
    auto local=test_value(ZeBatch::create(*ctx,1));
    test_ok(local.add("local",add,grid,group,{a,b,c}));
    test_ok(local.prepare());
    std::array mixed{std::move(local),std::move(foreign)};
    test_require(!ZeBatch::run_all(mixed),"lists from different contexts were accepted");
  }
  {
    auto held=test_value(ZeBatch::create(*ctx,1));
    test_ok(held.hold());
    test_ok(held.add("held",add,grid,group,{a,b,c}));
    test_ok(held.prepare());
    test_require(!ZeBatch::run_all(std::span(&held,1)),"a held list was accepted");
    auto unordered=test_value(ZeBatch::create(*ctx,1));
    test_ok(unordered.add("unordered",add,grid,group,{a,b,c},false));
    test_ok(unordered.prepare());
    test_require(!ZeBatch::run_all(std::span(&unordered,1)),"a list without a final barrier was accepted");
    auto moved=std::move(held);
    test_require(!ZeBatch::run_all(std::span(&held,1)),"a moved-from list was accepted");
  }
}
